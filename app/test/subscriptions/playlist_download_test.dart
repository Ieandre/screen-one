import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/subscriptions/data/catalog_download.dart';
import 'package:screen_one/subscriptions/data/import_steps.dart';
import 'package:screen_one/subscriptions/data/open_guide.dart';
import 'package:screen_one/subscriptions/data/playlist_download.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:screen_one_sources/screen_one_sources.dart';

import '../support/provider.dart';

const _channels = '''
#EXTINF:-1 tvg-id="c1" group-title="FR| TNT",FR| TF1
SERVER/live/alice/s3cret/1.ts
#EXTINF:-1 group-title="FR| TNT",FR| France 2
SERVER/live/alice/s3cret/2.ts
''';
const _titles = '''
#EXTINF:-1 group-title="FR| FILMS",Dune (2021)
SERVER/movie/alice/s3cret/10.mkv
#EXTINF:-1 group-title="FR| SERIES",Dark S01 E02
SERVER/series/alice/s3cret/22.mkv
#EXTINF:-1 group-title="FR| SERIES",Dark S01 E01
SERVER/series/alice/s3cret/21.mkv
''';

void main() {
  const source = SourceId('list');
  late FakeProvider provider;
  late ScreenOneDatabase database;
  late Map<int, VideoPlace> places;
  late List<int> keptSizes;

  setUp(() async {
    provider = await FakeProvider.start()
      ..playlist =
          '#EXTM3U url-tvg="SERVER/${FakeProvider.ownGuidePath}"\n'
          '$_channels$_titles';
    database = ScreenOneDatabase.inMemory();
    addTearDown(database.close);
    places = {};
    keptSizes = [];
  });

  Future<List<String>> download({
    Set<ImportPart> parts = const {...ImportPart.values},
    bool withOpenGuide = false,
    Future<void> Function()? beforeKept,
  }) async {
    final clock = ManualClock(providerNow);
    final redactor = Redactor();
    final client = PlaylistClient(
      source: provider.playlistSubscription.source,
      redactor: redactor,
    );
    final guides = XmltvClient(redactor: redactor, clock: clock);
    addTearDown(client.close);
    addTearDown(guides.close);
    final told = <String>[];
    await downloadPlaylist(
      database,
      source: source,
      client: client,
      guides: guides,
      clock: clock,
      known: places,
      keepPlaces: (kept) async {
        await beforeKept?.call();
        places = kept;
        keptSizes.add(kept.length);
      },
      tell: (news) => told.add(switch (news) {
        PartBegun(:final part) => '${part.name} begun',
        PartReady(:final part, :final count) => '${part.name} $count',
        PartFailed(:final part, :final failure) =>
          '${part.name} failed: ${failure.runtimeType}',
      }),
      parts: parts,
      home: 'FR',
      openGuide: withOpenGuide
          ? (
              guide: OpenGuide(
                country: 'FR',
                link: provider.source.servers.single.replace(
                  path: FakeProvider.openGuidePath,
                ),
              ),
              client: guides,
            )
          : null,
    );
    return told;
  }

  test('imports the channels, the movies, the series and the guide', () async {
    expect(await download(), [
      'channels begun',
      'channels 2',
      'movies begun',
      'movies 1',
      'series begun',
      'series 1',
      'guide begun',
      'guide 2',
    ]);

    final sorted = await ChannelStore(database).channels(source);
    expect(
      [for (final channel in sorted) (channel.name, channel.countryNumber)],
      [('TF1', 1), ('France 2', 2)],
    );
    final videos = PlaylistVideoStore(database);
    final [dark] = await CatalogStore(database).series(source);
    final episodes = await videos.episodes(source, dark.seriesId);
    expect([for (final episode in episodes) episode.number], [1, 2]);

    // The address, put together again.
    final spots = await videos.spots(source, CatalogKind.series, [
      episodes.first.id,
    ]);
    final spot = spots.values.single;
    expect(
      places[spot.place]!.address(spot.file).path,
      '/series/alice/s3cret/21.mkv',
    );
  });

  test('stores no credential in the clear', () async {
    await download();

    for (final table in database.allTables) {
      final rows = await database
          .customSelect('SELECT * FROM "${table.actualTableName}"')
          .get();
      for (final row in rows) {
        expect(
          '${row.data}',
          isNot(anyOf(contains('s3cret'), contains('alice'))),
          reason: table.actualTableName,
        );
      }
    }
  });

  test('keeps the places before the videos that need them', () async {
    await download(
      beforeKept: () async {
        if (keptSizes.isNotEmpty) return;
        expect(await database.select(database.playlistVideos).get(), isEmpty);
      },
    );
    expect(keptSizes, [3]);

    // Nothing new: nothing to keep.
    await download();
    expect(keptSizes, [3]);

    // Another password: the new places first, then without the old ones.
    provider.playlist = provider.playlist.replaceAll('s3cret', 'n3w');
    await download();
    expect(keptSizes, [3, 6, 3]);
    expect(places.keys, [3, 4, 5]);
  });

  test('changes nothing when the places cannot be kept', () async {
    await expectLater(
      download(beforeKept: () => throw const VaultFailure.unwritable()),
      throwsA(isA<VaultFailure>()),
    );
    expect(await CatalogStore(database).importedAt(source), isEmpty);
  });

  test(
    'keeps the catalog when the playlist does not come, or is empty',
    () async {
      await download();
      provider.failing.add(FakeProvider.playlistPath);
      expect(await download(parts: {ImportPart.channels, ImportPart.movies}), [
        'channels begun',
        'channels failed: ServerUnreachable',
        'movies failed: ServerUnreachable',
      ]);

      provider.failing.clear();
      provider.playlist = '#EXTM3U\n';
      expect((await download()).where((said) => said.contains('failed')), [
        startsWith('channels failed'),
        startsWith('movies failed'),
        startsWith('series failed'),
        startsWith('guide failed'),
      ]);
      expect(await CatalogStore(database).movies(source), hasLength(1));
    },
  );

  test('imports the guide alone', () async {
    await download();
    provider.asked.clear();

    expect(await download(parts: {ImportPart.guide}), [
      'guide begun',
      'guide 3',
    ]);
  });

  test(
    'without a guide, the open one is found by the identifiers, then the names',
    () async {
      provider.playlist = '#EXTM3U\n$_channels';

      expect(
        await download(withOpenGuide: true),
        containsAllInOrder(['guide begun', 'guide 3']),
      );

      final [tf1, france2] = await ChannelStore(database).channels(source);
      final programs = await GuideStore(database).programs(
        source,
        [...tf1.guideIds, ...france2.guideIds],
        from: providerNow.subtract(const Duration(days: 1)),
        until: providerNow.add(const Duration(days: 1)),
      );
      expect(
        [
          for (final id in [...tf1.guideIds, ...france2.guideIds])
            [for (final program in programs[id]!) program.title],
        ],
        [
          ['Journal (open)', 'Midday news'],
          ['Midday show'],
        ],
      );
    },
  );

  test('without any guide, it is empty', () async {
    provider.playlist = '#EXTM3U\n$_channels';
    expect(await download(), contains('guide 0'));
  });

  group('GuideNames', () {
    final guide = OpenGuide(country: 'FR', link: Uri.parse('http://g.example'));
    SortedChannel channel(String name, List<String> ids, {String at = 'FR'}) =>
        SortedChannel(
          name: name,
          country: at,
          genre: ChannelGenre.general,
          versions: const [],
          guideIds: ids,
        );

    test('finds the channels by identifier, then by name', () {
      final names =
          GuideNames(guide, [
              channel('TF1', ['TF1.fr']),
              channel('France 2', ['F2']),
              channel('Canal+', [guideIdOfName('Canal+')]),
              channel('Arte', ['arte.de'], at: 'DE'),
            ])
            ..note(const GuideChannel(id: 'other', names: ['TF1']))
            ..note(const GuideChannel(id: 'tf1.fr', names: ['TF1']))
            ..note(const GuideChannel(id: 'fr2', names: ['FR 2', 'FRANCE 2']))
            ..note(const GuideChannel(id: 'fr2bis', names: ['France 2']))
            ..note(const GuideChannel(id: 'cplus', names: ['CANAL +']))
            ..note(const GuideChannel(id: 'arte', names: ['Arte']));

      expect(names.listed('tf1.fr'), 'tf1.fr');
      expect(names.listed('other'), isNull);
      expect(names.listed('fr2'), 'f2');
      expect(names.listed('fr2bis'), isNull);
      expect(names.listed('cplus'), guideIdOfName('Canal+'));
      expect(names.listed('arte'), isNull);
    });
  });

  test('counts the channels without the adult ones', () {
    SortedChannel of(ChannelGenre genre) => SortedChannel(
      name: 'A',
      country: 'FR',
      genre: genre,
      versions: const [],
    );
    expect(countShown([of(ChannelGenre.news), of(ChannelGenre.adult)]), 1);
  });
}

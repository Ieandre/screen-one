import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/subscriptions/data/catalog_download.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:screen_one_sources/screen_one_sources.dart';

import '../support/provider.dart';

/// What [news] tells, in words.
String _said(ImportNews news) => switch (news) {
  PartBegun(:final part) => '${part.name} begun',
  PartReady(:final part, :final count) => '${part.name} $count',
  PartFailed(:final part, :final failure) =>
    '${part.name} failed: ${failure.runtimeType}',
};

void main() {
  late FakeProvider provider;
  late ScreenOneDatabase database;

  setUp(() async {
    provider = await FakeProvider.start();
    database = ScreenOneDatabase.inMemory();
    addTearDown(database.close);
  });

  /// Imports [parts] from the provider; gives what was told.
  Future<List<String>> download({
    Set<ImportPart> parts = const {...ImportPart.values},
    List<Uri> guideLinks = const [],
  }) async {
    final clock = ManualClock(providerNow);
    final redactor = Redactor();
    final client = XtreamClient(
      source: provider.source,
      redactor: redactor,
      clock: clock,
    );
    final guides = XmltvClient(redactor: redactor, clock: clock);
    addTearDown(client.close);
    addTearDown(guides.close);
    final told = <String>[];
    await downloadCatalog(
      database,
      source: provider.source.id,
      client: client,
      guides: guides,
      clock: clock,
      tell: (news) => told.add(_said(news)),
      parts: parts,
      guideLinks: guideLinks,
    );
    return told;
  }

  const source = SourceId('provider');

  test(
    'imports the channels, the movies, the series, then the guide',
    () async {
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

      final catalog = CatalogStore(database);
      expect(
        (await catalog.importedAt(source)).keys,
        CatalogKind.values.toSet(),
      );
      expect(
        [
          for (final channel in await catalog.liveChannels(source))
            channel.name,
        ],
        ['FR| TF1', 'FR| France 2', 'FR| TF1 HD'],
      );
      expect((await catalog.movies(source)).single.name, 'Dune');
      expect((await catalog.series(source)).single.name, 'Dark');
      // Grouped into works, one for all the versions of a title.
      const french = MetadataLanguage(language: 'fr', country: 'FR');
      final works = WorkStore(database);
      for (final (kind, title) in [
        (CatalogKind.movie, 'Dune'),
        (CatalogKind.series, 'Dark'),
      ]) {
        final [shown] = await works.titles(
          source,
          kind,
          languages: const {},
          metadata: french,
        );
        expect(shown.work.title, title);
      }
      // Only the programs of the channels received.
      expect((await GuideStore(database).coverage(source))!.programs, 2);
      // The channels, sorted: clean names and numbers of the TNT.
      final sorted = await ChannelStore(database).channels(source);
      expect(
        [for (final channel in sorted) (channel.name, channel.countryNumber)],
        [('TF1', 1), ('France 2', 2)],
      );
      expect(
        (await ChannelStore(database).lastSorting(source))!.figures.entries,
        3,
      );
      // TF1 shows its versions.
      final [example] = await ChannelStore(database).examples(source);
      expect(example.kind, SortingExampleKind.versions);
      expect(example.channels.single.name, 'TF1');
    },
  );

  test('goes on when the provider does not give a part', () async {
    await download();
    provider.failing.add('get_vod_streams');

    expect(await download(), [
      'channels begun',
      'channels 2',
      'movies begun',
      'movies failed: ServerUnreachable',
      'series begun',
      'series 1',
      'guide begun',
      'guide 2',
    ]);
    // The movies received before stay.
    expect((await CatalogStore(database).movies(source)).single.name, 'Dune');
  });

  test('goes on without a guide', () async {
    provider.failing.add('xmltv.php');

    expect((await download()).last, 'guide failed: ServerUnreachable');
    expect(await GuideStore(database).coverage(source), isNull);
  });

  test("reads the user's own guide instead of the provider's", () async {
    provider.failing.add('xmltv.php');
    final own = provider.source.servers.single.replace(
      path: FakeProvider.ownGuidePath,
    );

    expect(await download(guideLinks: [own]), contains('guide 2'));
    expect(provider.asked, isNot(contains('xmltv.php')));
    expect((await GuideStore(database).coverage(source))!.programs, 2);
  });

  test('imports only the parts asked', () async {
    expect(await download(parts: {ImportPart.series}), [
      'series begun',
      'series 1',
    ]);
    expect(provider.asked, ['get_series_categories', 'get_series']);
  });

  test(
    'keeps the whole guide when the channels are not received now',
    () async {
      expect(await download(parts: {ImportPart.guide}), [
        'guide begun',
        'guide 3',
      ]);
    },
  );
}

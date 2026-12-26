import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:test/test.dart';

import 'support/catalog.dart';
import 'support/versions.dart';

const _channel = ListedVideo.channel(LiveEntry(streamId: 1, name: 'TF1'), (
  place: 0,
  file: '1.ts',
));
ListedVideo _movie(int id, String name) => ListedVideo.movie(
  MovieEntry(streamId: id, name: name),
  (place: 1, file: '$id.mkv'),
);
ListedVideo _episode(int id, int season, int number) => ListedVideo.episode(
  50,
  ProviderEpisode(id: id, season: season, number: number, title: 'E$number'),
  (place: 2, file: id == 11 ? '' : '$id.mp4'),
);
const _dark = SeriesEntry(seriesId: 50, name: 'Dark');

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late ScreenOneDatabase database;
  setUp(() => database = ScreenOneDatabase.inMemory());
  tearDown(() => database.close());

  Future<void> import(
    List<ListedVideo> videos, {
    List<SeriesEntry> series = const [],
    DateTime? at,
    SourceId of = source,
  }) async {
    final import = await CatalogImport.begin(
      database,
      source: of,
      clock: ManualClock(at ?? now),
    );
    await import.addPlaylist(Stream.fromIterable(videos), series: () => series);
    await import.commit();
  }

  test(
    'stores the channels, the movies and the series of a playlist',
    () async {
      await import(
        [_channel, _movie(1, 'Dune'), _episode(11, 1, 2), _episode(10, 1, 1)],
        series: [_dark],
      );

      final catalog = CatalogStore(database);
      expect((await catalog.liveChannels(source)).single.name, 'TF1');
      expect((await catalog.movies(source)).single.name, 'Dune');
      expect((await catalog.series(source)).single.name, 'Dark');
      expect(
        (await catalog.importedAt(source)).keys,
        CatalogKind.values.toSet(),
      );

      final videos = PlaylistVideoStore(database);
      expect(await videos.spots(source, CatalogKind.live, [1, 99]), {
        1: (place: 0, file: '1.ts'),
      });
      expect(await videos.spots(source, CatalogKind.movie, [1]), {
        1: (place: 1, file: '1.mkv'),
      });
      expect(
        [
          for (final episode in await videos.episodes(source, 50))
            (episode.id, episode.season, episode.number, episode.extension),
        ],
        [(10, 1, 1, 'mp4'), (11, 1, 2, null)],
      );
      expect(await videos.episodes(source, 51), isEmpty);
      expect(
        await videos.spots(const SourceId('x'), CatalogKind.live, [1]),
        isEmpty,
      );
      expect(await videos.episodes(const SourceId('x'), 50), isEmpty);
    },
  );

  test('finds more videos than one query can name', () async {
    await import([for (var id = 0; id < 1203; id++) _movie(id, 'Movie $id')]);

    final spots = await PlaylistVideoStore(
      database,
    ).spots(source, CatalogKind.movie, [for (var id = 0; id < 1203; id++) id]);
    expect(spots, hasLength(1203));
  });

  test('replaces the videos, only those of its source', () async {
    const other = SourceId('source-2');
    await import([_movie(1, 'Dune')]);
    await import([_movie(1, 'Dune')], of: other);
    await import([_channel]);

    final videos = PlaylistVideoStore(database);
    expect(await videos.spots(source, CatalogKind.movie, [1]), isEmpty);
    expect(await videos.spots(other, CatalogKind.movie, [1]), hasLength(1));
    expect(await CatalogStore(database).movies(source), isEmpty);
  });

  test('dates the titles that come after the first import', () async {
    await import([_movie(1, 'Dune')], at: december(1));
    await import([_movie(1, 'Dune'), _movie(2, 'Tenet')], at: december(2));
    await import([
      _movie(3, 'Heat'),
      _movie(1, 'Dune'),
      _movie(2, 'Tenet'),
    ], at: december(3));

    expect(
      [
        for (final movie in await CatalogStore(database).movies(source))
          (movie.name, movie.addedAt),
      ],
      [('Heat', december(3)), ('Tenet', december(2)), ('Dune', null)],
    );
  });

  test('receives a playlist alone', () async {
    final import = await CatalogImport.begin(
      database,
      source: source,
      clock: ManualClock(now),
    );
    await import.addMovies(const Stream.empty());
    await expectLater(
      import.addPlaylist(const Stream.empty(), series: () => const []),
      throwsStateError,
    );
    await import.abandon();
  });

  test('erases the videos with their source', () async {
    const other = SourceId('source-2');
    await import([_channel]);
    await import([_channel], of: other);

    await SourceDataEraser(database).erase(source);

    final left = await database.select(database.playlistVideos).get();
    expect(left, hasLength(1));
    expect(
      await PlaylistVideoStore(database).spots(other, CatalogKind.live, [1]),
      hasLength(1),
    );
  });

  test('adds the videos to a database made before them', () async {
    final folder = await Directory.systemTemp.createTemp('screen_one');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/test.db');
    final before = ScreenOneDatabase.openHere(file);
    await importAll(before);
    for (final statement in dropTableOfVersion17) {
      await before.customStatement(statement);
    }
    await before.customStatement('PRAGMA user_version = 16');
    await before.close();

    final after = ScreenOneDatabase.openHere(file);
    addTearDown(after.close);
    expect(await after.select(after.playlistVideos).get(), isEmpty);
    expect(await CatalogStore(after).movies(source), isNotEmpty);
  });
}

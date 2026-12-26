import 'dart:io';

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:test/test.dart';

import 'support/versions.dart';

const _source = SourceId('source-1');
const _other = SourceId('source-2');
const _profile = ProfileId('profile-1');
const _otherProfile = ProfileId('profile-2');
const _movie = WorkKey('odyssee|2026');
const _series = WorkKey('anneaux de pouvoir|');
final DateTime _monday = DateTime.utc(2026, 12, 7, 20);
final DateTime _tuesday = DateTime.utc(2026, 12, 8, 21);
final DateTime _wednesday = DateTime.utc(2026, 12, 9, 22);

WatchProgress _progress(
  WatchKey key,
  int minutes,
  DateTime at, {
  bool finished = false,
}) => WatchProgress(
  key: key,
  position: Duration(minutes: minutes),
  duration: const Duration(minutes: 69),
  finished: finished,
  modifiedAt: at,
);

void main() {
  late ScreenOneDatabase database;

  setUp(() => database = ScreenOneDatabase.inMemory());
  tearDown(() => database.close());

  group('WatchStore', () {
    late WatchStore store;
    setUp(() => store = WatchStore(database, profile: _profile));

    const film = WatchKey(kind: CatalogKind.movie, work: _movie);
    const episode1 = WatchKey(
      kind: CatalogKind.series,
      work: _series,
      season: 3,
      episode: 1,
    );
    const episode2 = WatchKey(
      kind: CatalogKind.series,
      work: _series,
      season: 3,
      episode: 2,
    );

    test('keeps the progress of a movie and of episodes', () async {
      expect(await store.progress(_source, film), isNull);

      await store.save(_source, _progress(film, 10, _monday));
      await store.save(_source, _progress(film, 28, _tuesday));
      await store.save(_source, _progress(episode2, 28, _tuesday));
      await store.save(
        _source,
        _progress(episode1, 69, _monday, finished: true),
      );

      expect(
        await store.progress(_source, film),
        _progress(film, 28, _tuesday),
      );
      expect(await store.progress(_other, film), isNull);
      expect(await store.ofWork(_source, CatalogKind.series, _series), [
        _progress(episode1, 69, _monday, finished: true),
        _progress(episode2, 28, _tuesday),
      ]);
    });

    test(
      'tells the last progress of each work, the most recent first',
      () async {
        await store.save(_source, _progress(film, 10, _monday));
        await store.save(
          _source,
          _progress(episode1, 69, _monday, finished: true),
        );
        await store.save(_source, _progress(episode2, 28, _wednesday));
        await store.save(_other, _progress(film, 50, _wednesday));

        expect(await store.latest(_source), [
          _progress(episode2, 28, _wednesday),
          _progress(film, 10, _monday),
        ]);
        expect(await store.latest(_source, limit: 1), hasLength(1));
      },
    );

    test('keeps the progress of each profile apart', () async {
      final other = WatchStore(database, profile: _otherProfile);
      await store.save(_source, _progress(film, 10, _monday));
      await other.save(_source, _progress(film, 50, _tuesday));

      expect(await store.progress(_source, film), _progress(film, 10, _monday));
      expect(await other.latest(_source), [_progress(film, 50, _tuesday)]);
      expect(await other.ofWork(_source, CatalogKind.movie, _movie), [
        _progress(film, 50, _tuesday),
      ]);
    });
  });

  group('MyListStore', () {
    late MyListStore store;
    setUp(() => store = MyListStore(database, profile: _profile));

    test('adds and removes works, the last added first', () async {
      await store.add(_source, CatalogKind.movie, _movie, at: _monday);
      await store.add(_source, CatalogKind.series, _series, at: _tuesday);

      expect(await store.contains(_source, CatalogKind.movie, _movie), true);
      expect(await store.contains(_other, CatalogKind.movie, _movie), false);
      expect(await store.entries(_source), [
        (kind: CatalogKind.series, work: _series, addedAt: _tuesday),
        (kind: CatalogKind.movie, work: _movie, addedAt: _monday),
      ]);
      expect(await store.entries(_source, kind: CatalogKind.movie), [
        (kind: CatalogKind.movie, work: _movie, addedAt: _monday),
      ]);

      await store.remove(_source, CatalogKind.movie, _movie, at: _wednesday);

      expect(await store.contains(_source, CatalogKind.movie, _movie), false);
      expect(await store.entries(_source), hasLength(1));
      // The removal is kept, with its time.
      final rows = await database.select(database.myListEntries).get();
      expect(
        rows.where((row) => row.removed).single.modifiedAt,
        _wednesday.millisecondsSinceEpoch ~/ 1000,
      );
    });

    test('keeps the list of each profile apart', () async {
      final other = MyListStore(database, profile: _otherProfile);
      await store.add(_source, CatalogKind.movie, _movie, at: _monday);

      expect(await other.contains(_source, CatalogKind.movie, _movie), false);
      expect(await other.entries(_source), isEmpty);
    });
  });

  group('TitleChoiceStore', () {
    late TitleChoiceStore store;
    setUp(() => store = TitleChoiceStore(database, profile: _profile));

    test('keeps the version and the delay of the subtitles apart', () async {
      expect(await store.choice(_source, CatalogKind.movie, _movie), isNull);

      await store.chooseVersion(
        _source,
        CatalogKind.movie,
        _movie,
        12,
        at: _monday,
      );
      await store.delaySubtitles(
        _source,
        CatalogKind.movie,
        _movie,
        const Duration(milliseconds: -400),
        at: _tuesday,
      );

      expect(
        await store.choice(_source, CatalogKind.movie, _movie),
        TitleChoice(
          version: 12,
          subtitleDelay: const Duration(milliseconds: -400),
          modifiedAt: _tuesday,
        ),
      );

      await store.chooseVersion(
        _source,
        CatalogKind.movie,
        _movie,
        13,
        at: _wednesday,
      );
      expect(
        await store.choice(_source, CatalogKind.movie, _movie),
        TitleChoice(
          version: 13,
          subtitleDelay: const Duration(milliseconds: -400),
          modifiedAt: _wednesday,
        ),
      );

      await store.delaySubtitles(
        _source,
        CatalogKind.series,
        _series,
        const Duration(seconds: 1),
        at: _monday,
      );
      expect(
        (await store.choice(_source, CatalogKind.series, _series))?.version,
        isNull,
      );
    });

    test('keeps the subtitles found online, and forgets them', () async {
      Future<void> keep(OnlineSubtitleChoice? subtitles) =>
          store.chooseOnlineSubtitles(
            _source,
            CatalogKind.movie,
            _movie,
            subtitles,
            at: _monday,
          );
      await keep((language: 'fr', id: 7));
      await store.chooseVersion(
        _source,
        CatalogKind.movie,
        _movie,
        12,
        at: _tuesday,
      );
      expect(
        await store.choice(_source, CatalogKind.movie, _movie),
        TitleChoice(
          version: 12,
          onlineSubtitles: (language: 'fr', id: 7),
          modifiedAt: _tuesday,
        ),
      );

      await keep(null);
      final left = await store.choice(_source, CatalogKind.movie, _movie);
      expect(left?.onlineSubtitles, isNull);
      expect(left?.version, 12);
    });

    test('keeps the choices made before the subtitles found online', () async {
      final folder = await Directory.systemTemp.createTemp('screen_one');
      addTearDown(() => folder.delete(recursive: true));
      final file = File('${folder.path}/test.db');
      final before = ScreenOneDatabase.openHere(file);
      await TitleChoiceStore(
        before,
        profile: _profile,
      ).chooseVersion(_source, CatalogKind.movie, _movie, 12, at: _monday);
      for (final statement in dropColumnsOfVersion18) {
        await before.customStatement(statement);
      }
      await before.customStatement('PRAGMA user_version = 17');
      await before.close();

      final after = ScreenOneDatabase.openHere(file);
      addTearDown(after.close);
      expect(
        await TitleChoiceStore(
          after,
          profile: _profile,
        ).choice(_source, CatalogKind.movie, _movie),
        TitleChoice(version: 12, modifiedAt: _monday),
      );
    });
  });
}

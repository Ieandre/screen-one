import 'dart:io';

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:test/test.dart';

import 'support/versions.dart';

const _source = SourceId('source-1');
const _french = MetadataLanguage(language: 'fr', country: 'FR');
final DateTime _monday = DateTime.utc(2026, 12, 7, 20);
final DateTime _tuesday = DateTime.utc(2026, 12, 8, 21);

Profile _profile(
  String id,
  String name, {
  DateTime? createdAt,
  KidLimit kid = KidLimit.none,
}) => Profile(
  id: ProfileId(id),
  name: name,
  color: 3,
  kid: kid,
  createdAt: createdAt ?? _monday,
  modifiedAt: createdAt ?? _monday,
);

Work _movie(String title, {int added = 1}) {
  final key = title.toLowerCase();
  return Work(
    key: WorkKey('$key|'),
    kind: CatalogKind.movie,
    title: title,
    titleKey: key,
    addedAt: DateTime.utc(2026, 1, added),
    languages: const {'fr'},
    versions: const [WorkVersion(id: 1)],
  );
}

// What version 12 kept, written as it wrote it.
const _watchedMovie =
    "INSERT INTO watch_progresses VALUES ('s', 1, 'odyssee|', 0, 0, "
    '600000, 4140000, 0, 1765137600)';
const _watchedEpisode =
    "INSERT INTO watch_progresses VALUES ('s', 2, 'voisins|', 1, 2, "
    '60000, 2700000, 1, 1765224000)';
const _listedMovie =
    "INSERT INTO my_list_entries VALUES ('s', 1, 'odyssee|', 0, 1765137600)";
const _unlistedSeries =
    "INSERT INTO my_list_entries VALUES ('s', 2, 'voisins|', 1, 1765224000)";
const _chosenVersion =
    "INSERT INTO title_choices VALUES ('s', 1, 'odyssee|', 12, -400, "
    '1765137600)';
const _recentChannel =
    "INSERT INTO recent_channels VALUES ('s', 'FR/TF1', 'mine', 1765137600)";

void main() {
  group('ProfileStore', () {
    late ScreenOneDatabase database;
    late ProfileStore store;

    setUp(() {
      database = ScreenOneDatabase.inMemory();
      store = ProfileStore(database);
    });
    tearDown(() => database.close());

    test('keeps the profiles, the first created first', () async {
      expect(await store.profiles(), isEmpty);

      final leo = _profile('b', 'Léo', createdAt: _tuesday);
      final camille = _profile('a', 'Camille');
      await store.save(leo);
      await store.save(camille);

      expect(await store.profiles(), [camille, leo]);
    });

    test('keeps a profile changed in place of the one before', () async {
      final camille = _profile('a', 'Camille');
      await store.save(camille);
      final changed = camille.copyWith(
        name: 'Cam',
        kid: KidLimit.upTo12,
        modifiedAt: _tuesday,
      );
      await store.save(changed);

      expect(await store.profiles(), [changed]);
    });

    test('keeps when a profile was chosen', () async {
      await store.save(_profile('a', 'Camille'));

      await store.chosen(const ProfileId('a'), at: _tuesday);

      expect((await store.profiles()).single.chosenAt, _tuesday);
    });

    test('deletes a profile with what it kept, and only that', () async {
      const camille = ProfileId('a');
      const leo = ProfileId('b');
      await store.save(_profile('a', 'Camille'));
      await store.save(_profile('b', 'Léo'));
      for (final profile in [camille, leo]) {
        await WatchStore(database, profile: profile).save(
          _source,
          WatchProgress(
            key: const WatchKey(kind: CatalogKind.movie, work: WorkKey('w')),
            position: Duration.zero,
            duration: Duration.zero,
            finished: false,
            modifiedAt: _monday,
          ),
        );
        await MyListStore(
          database,
          profile: profile,
        ).add(_source, CatalogKind.movie, const WorkKey('w'), at: _monday);
        await TitleChoiceStore(database, profile: profile).chooseVersion(
          _source,
          CatalogKind.movie,
          const WorkKey('w'),
          1,
          at: _monday,
        );
        await RecentChannelsStore(
          database,
          profile: profile,
        ).watched(_source, 'FR/TF1', list: 'mine', at: _monday);
        await RecentSearchesStore(
          database,
          profile: profile,
        ).searched('dune', at: _monday);
      }

      await store.delete(camille, at: _tuesday);

      expect((await store.profiles()).single.id, leo);
      for (final table in [
        'watch_progresses',
        'my_list_entries',
        'title_choices',
        'recent_channels',
        'recent_searches',
      ]) {
        final rows = await database
            .customSelect('SELECT profile_id FROM $table')
            .get();
        expect(
          [for (final row in rows) row.read<String>('profile_id')],
          [leo.value],
        );
      }
    });
  });

  group('AgeRatingStore and the works of a child', () {
    late ScreenOneDatabase database;
    late WorkStore works;
    late MetadataStore metadata;
    late AgeRatingStore ratings;

    setUp(() async {
      database = ScreenOneDatabase.inMemory();
      works = WorkStore(database);
      metadata = MetadataStore(database);
      ratings = AgeRatingStore(database);
      await works.replace(_source, CatalogKind.movie, [
        _movie('Alpha'),
        _movie('Bravo', added: 2),
        _movie('Charlie', added: 3),
        _movie('Delta', added: 4),
      ]);
      await metadata.saveSummaries(
        [
          for (final (id, title, popularity) in [
            (1, 'Alpha', 40.0),
            (2, 'Bravo', 30.0),
            (3, 'Charlie', 20.0),
          ])
            TitleSummary(
              id: id,
              kind: CatalogKind.movie,
              title: title,
              popularity: popularity,
            ),
        ],
        _french,
        at: _monday,
      );
      // Delta is not matched.
      for (final (key, id) in [('alpha|', 1), ('bravo|', 2), ('charlie|', 3)]) {
        await metadata.saveMatch(
          _source,
          CatalogKind.movie,
          WorkKey(key),
          WorkMatch(
            metadataId: id,
            method: MatchMethod.search,
            confidence: 1,
            matchedAt: _monday,
          ),
        );
      }
    });
    tearDown(() => database.close());

    const upTo10 = AgeLimit(maxAge: 10, country: 'FR');

    Future<List<String>> shown({AgeLimit? ages}) async => [
      for (final title in await works.titles(
        _source,
        CatalogKind.movie,
        languages: const {'fr'},
        metadata: _french,
        order: WorkOrder.title,
        ages: ages,
      ))
        title.work.title,
    ];

    test('tells the matched titles never rated, the most popular first', () {
      expect(
        ratings.unrated(
          _source,
          'FR',
          languages: const {'fr'},
          retryBefore: _monday,
        ),
        completion([
          (kind: CatalogKind.movie, id: 1),
          (kind: CatalogKind.movie, id: 2),
          (kind: CatalogKind.movie, id: 3),
        ]),
      );
    });

    test('tells a title without a rating again once it is old', () async {
      await ratings.save(CatalogKind.movie, 1, 'fr', age: 0, at: _monday);
      await ratings.save(CatalogKind.movie, 2, 'FR', age: null, at: _monday);

      Future<List<int>> unrated(DateTime retryBefore) async => [
        for (final title in await ratings.unrated(
          _source,
          'FR',
          languages: const {},
          retryBefore: retryBefore,
          limit: 10,
        ))
          title.id,
      ];

      expect(await unrated(_monday), [3]);
      expect(await unrated(_tuesday), [2, 3]);
      // In another country, nothing is rated yet.
      expect(
        await ratings.unrated(
          _source,
          'US',
          languages: const {'fr'},
          retryBefore: _monday,
          limit: 2,
        ),
        hasLength(2),
      );
    });

    test('show a child only the works rated for its age', () async {
      await ratings.save(CatalogKind.movie, 1, 'FR', age: 0, at: _monday);
      await ratings.save(CatalogKind.movie, 2, 'FR', age: 12, at: _monday);
      await ratings.save(CatalogKind.movie, 3, 'FR', age: null, at: _monday);
      // Rated for all in another country only.
      await ratings.save(CatalogKind.movie, 2, 'US', age: 0, at: _monday);

      expect(await shown(), ['Alpha', 'Bravo', 'Charlie', 'Delta']);
      // Without a rating, or not matched, a work does not show.
      expect(await shown(ages: upTo10), ['Alpha']);
      expect(await shown(ages: const AgeLimit(maxAge: 12, country: 'fr')), [
        'Alpha',
        'Bravo',
      ]);
      expect(
        await works.titlesOf(
          _source,
          CatalogKind.movie,
          const [WorkKey('bravo|'), WorkKey('alpha|')],
          metadata: _french,
          ages: upTo10,
        ),
        [isA<CatalogTitle>().having((t) => t.work.title, 'title', 'Alpha')],
      );
      expect(
        await works.titled(
          _source,
          CatalogKind.movie,
          {'alpha', 'bravo'},
          languages: const {},
          metadata: _french,
          ages: upTo10,
        ),
        hasLength(1),
      );
    });
  });

  group('the update to version 13', () {
    late Directory folder;
    late File file;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('profiles');
      file = File('${folder.path}${Platform.pathSeparator}screen_one.db');
    });
    tearDown(() => folder.delete(recursive: true));

    /// Makes a database of version 12, holding what [kept] writes.
    Future<void> version12(List<String> kept) async {
      final before = ScreenOneDatabase.openHere(file);
      for (final statement in [
        ...dropTablesOfVersion15,
        ...dropTablesOfVersion13,
        ...createPersonalTablesOfVersion12,
        ...kept,
        'PRAGMA user_version = 12',
      ]) {
        await before.customStatement(statement);
      }
      await before.close();
    }

    test(
      'gives what was kept to a first profile, without losing any',
      () async {
        await version12(const [
          // A movie (kind 1) started, an episode (kind 2) watched.
          _watchedMovie,
          _watchedEpisode,
          _listedMovie,
          // A series removed from the list.
          _unlistedSeries,
          _chosenVersion,
          _recentChannel,
        ]);

        final after = ScreenOneDatabase.openHere(
          file,
          firstProfile: 'Main',
          clock: ManualClock(_tuesday),
        );
        addTearDown(after.close);

        final profile = (await ProfileStore(after).profiles()).single;
        expect(profile.name, 'Main');
        expect(profile.kid, KidLimit.none);
        expect(profile.color, 0);
        expect(profile.createdAt, _tuesday);
        expect(profile.chosenAt, _tuesday);
        const source = SourceId('s');
        final watched = WatchStore(after, profile: profile.id);
        expect(await watched.latest(source), hasLength(2));
        expect(
          await watched.progress(
            source,
            const WatchKey(kind: CatalogKind.movie, work: WorkKey('odyssee|')),
          ),
          WatchProgress(
            key: const WatchKey(
              kind: CatalogKind.movie,
              work: WorkKey('odyssee|'),
            ),
            position: const Duration(minutes: 10),
            duration: const Duration(minutes: 69),
            finished: false,
            modifiedAt: DateTime.utc(2025, 12, 7, 20),
          ),
        );
        expect(
          await MyListStore(after, profile: profile.id).entries(source),
          hasLength(1),
        );
        expect(
          await TitleChoiceStore(
            after,
            profile: profile.id,
          ).choice(source, CatalogKind.movie, const WorkKey('odyssee|')),
          isA<TitleChoice>()
              .having((choice) => choice.version, 'version', 12)
              .having(
                (choice) => choice.subtitleDelay,
                'delay',
                const Duration(milliseconds: -400),
              ),
        );
        expect(
          await RecentChannelsStore(after, profile: profile.id).recent(source),
          hasLength(1),
        );
        // Each profile has its own from now on, the index of progress too.
        final index = await after
            .customSelect("PRAGMA index_info('watch_progresses_by_time')")
            .get();
        expect(
          [for (final column in index) column.read<String>('name')],
          ['profile_id', 'source_id', 'modified_at'],
        );
      },
    );

    test('makes no profile when nothing was kept', () async {
      await version12(const []);

      final after = ScreenOneDatabase.openHere(file);
      addTearDown(after.close);

      expect(await ProfileStore(after).profiles(), isEmpty);
      expect(
        await AgeRatingStore(after)
            .unrated(_source, 'FR', languages: const {}, retryBefore: _monday),
        isEmpty,
      );
    });
  });
}

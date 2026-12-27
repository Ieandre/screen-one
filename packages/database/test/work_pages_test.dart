import 'dart:io';

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:test/test.dart';

import 'support/versions.dart';

const _source = SourceId('source-1');
const _other = SourceId('source-2');
const _french = MetadataLanguage(language: 'fr', country: 'FR');
const _profile = ProfileId('profile-1');
const _lighthouse = WorkKey('the lighthouse keepers|');
const _phare = WorkKey('les gardiens du phare|');
final DateTime _monday = DateTime.utc(2026, 12, 7, 20);
final DateTime _tuesday = DateTime.utc(2026, 12, 8, 21);
final DateTime _wednesday = DateTime.utc(2026, 12, 9, 22);

Work _series(
  String title,
  String language,
  List<int> versions, {
  String suffix = '',
  int added = 1,
  Set<int> uhd = const {},
}) {
  final key = title.toLowerCase();
  return Work(
    key: WorkKey('$key|$suffix'),
    kind: CatalogKind.series,
    title: title,
    titleKey: key,
    addedAt: DateTime.utc(2026, 1, added),
    languages: {language},
    versions: [
      for (final id in versions)
        WorkVersion(
          id: id,
          tags: VersionTags(language: language, uhd: uhd.contains(id)),
        ),
    ],
  );
}

final Work _english = _series('The Lighthouse Keepers', 'en', [1, 2], added: 9);
final Work _frenchOne = _series('Les Gardiens du phare', 'fr', [3], added: 2);

void main() {
  late ScreenOneDatabase database;

  setUp(() => database = ScreenOneDatabase.inMemory());
  tearDown(() => database.close());

  Future<void> import(
    List<Work> works, {
    SourceId source = _source,
    ScreenOneDatabase? into,
  }) => WorkStore(into ?? database).replace(source, CatalogKind.series, works);

  Future<void> match(
    WorkKey work,
    int? title, {
    MatchMethod method = MatchMethod.search,
    double confidence = 0.85,
    SourceId source = _source,
    ScreenOneDatabase? into,
  }) => MetadataStore(into ?? database).saveMatch(
    source,
    CatalogKind.series,
    work,
    WorkMatch(
      metadataId: title,
      method: method,
      confidence: confidence,
      matchedAt: _monday,
    ),
  );

  Future<void> name(int id, String title, {ScreenOneDatabase? into}) =>
      MetadataStore(into ?? database).saveSummaries(
        [
          TitleSummary(
            id: id,
            kind: CatalogKind.series,
            title: title,
            originalTitle: 'The Lighthouse Keepers',
          ),
        ],
        _french,
        at: _monday,
      );

  Future<List<Work>> shown({
    Set<String> languages = const {},
    SourceId source = _source,
    ScreenOneDatabase? of,
  }) async => [
    for (final title in await WorkStore(of ?? database).titles(
      source,
      CatalogKind.series,
      languages: languages,
      metadata: _french,
    ))
      title.work,
  ];

  /// The two names of the series, matched with the same title.
  Future<void> together() async {
    await import([_english, _frenchOne]);
    await name(7, 'Les Gardiens du phare');
    await match(_lighthouse, 7);
    await match(_phare, 7);
  }

  Future<Work> only(WorkKey key) async {
    final [title] = await WorkStore(database)
        .titlesOf(_source, CatalogKind.series, [key], metadata: _french);
    return title.work;
  }

  group('one page for a title', () {
    test('holds the versions and the languages of all its names', () async {
      await together();

      final [page] = await shown();
      expect(page.key, _phare);
      expect(page.languages, {'fr', 'en'});
      expect(page.versions.map((version) => version.id), [3, 1, 2]);
      expect(page.addedAt, DateTime.utc(2026, 1, 9));
    });

    test('shows once, whatever the language of the lists', () async {
      await together();
      for (final language in ['fr', 'en']) {
        expect(await shown(languages: {language}), hasLength(1));
      }
      expect(await shown(languages: {'de'}), isEmpty);
    });

    test('has its best versions first', () async {
      await import([
        _series('The Lighthouse Keepers', 'en', [1, 2], uhd: {1}),
        _frenchOne,
      ]);
      await name(7, 'Les Gardiens du phare');
      await match(_lighthouse, 7);
      await match(_phare, 7);

      final [page] = await shown();
      expect(page.versions.map((version) => version.id), [1, 3, 2]);
    });

    test('answers for each of its names', () async {
      await together();
      expect((await only(_lighthouse)).key, _phare);
      expect((await only(_phare)).key, _phare);

      final works = WorkStore(database);
      expect(
        await works.titlesOf(_source, CatalogKind.series, [
          _lighthouse,
          _phare,
        ], metadata: _french),
        hasLength(1),
      );
      final [named] = await works.titled(
        _source,
        CatalogKind.series,
        {'the lighthouse keepers'},
        languages: const {'fr'},
        metadata: _french,
      );
      expect(named.work.key, _phare);
      final [matched] = await works.titlesMatched(
        _source,
        CatalogKind.series,
        {7},
        languages: const {},
        metadata: _french,
      );
      expect(matched.work.key, _phare);
    });

    test('is found once by the search, by any of its names', () async {
      await together();
      final search = TitleSearchStore(database);
      for (final word in ['gardiens', 'keepers']) {
        final found = await search.find(
          _source,
          CatalogKind.series,
          TitleTerms([
            (column: SearchColumn.words, terms: [(text: word, prefix: false)]),
          ]),
          languages: const {'fr'},
          metadata: _french,
        );
        expect(found.map((one) => one.title), ['Les Gardiens du phare']);
      }
    });

    test('outlives an import', () async {
      await together();
      await import([
        _frenchOne,
        _series('The Lighthouse Keepers', 'en', [1, 2, 8]),
      ]);

      final [page] = await shown();
      expect(page.key, _phare);
      expect(page.versions.map((version) => version.id), [3, 1, 2, 8]);
    });

    test('knows which of its works holds a version', () async {
      await together();
      final works = WorkStore(database);
      Future<WorkKey> holding(int version) =>
          works.holding(_source, CatalogKind.series, _phare, version);
      expect(await holding(3), _phare);
      expect(await holding(2), _lighthouse);
      expect(await holding(99), _phare);
    });

    test('is one for each source', () async {
      await import([_english]);
      await import([_frenchOne], source: _other);
      await match(_lighthouse, 7);
      await match(_phare, 7, source: _other);

      expect((await shown()).single.versions, hasLength(2));
      expect((await shown(source: _other)).single.versions, hasLength(1));
    });

    test('gathers three names', () async {
      const german = WorkKey('die leuchtturmwarter|');
      await import([
        _english,
        _frenchOne,
        _series('Die Leuchtturmwarter', 'de', [4]),
      ]);
      await match(_lighthouse, 7);
      await match(_phare, 7);
      await match(german, 7);
      expect((await shown()).single.languages, {'fr', 'en', 'de'});
    });
  });

  group('a match that changes', () {
    test('gives a work its page back, with its versions alone', () async {
      await together();
      await match(_lighthouse, 8, method: MatchMethod.manual);

      expect(await only(_lighthouse), _english);
      expect(await only(_phare), _frenchOne);
    });

    test('leaves the others together when the page goes', () async {
      const german = WorkKey('die leuchtturmwarter|');
      await together();
      await import([
        _english,
        _frenchOne,
        _series('Die Leuchtturmwarter', 'de', [4]),
      ]);
      await match(german, 7);
      await match(_phare, null, method: MatchMethod.manual);

      expect(await only(_phare), _frenchOne);
      expect((await only(german)).languages, {'de', 'en'});
      expect(await shown(), hasLength(2));
    });

    test('changes nothing when it says the same again', () async {
      await together();
      await match(_lighthouse, 7, method: MatchMethod.provider);
      await match(_lighthouse, 7, method: MatchMethod.provider);
      final [page] = await shown();
      expect(page.versions, hasLength(3));
    });
  });

  group('works of the same name', () {
    const second = WorkKey('the lighthouse keepers|#2');
    final homonym = _series('The Lighthouse Keepers', 'es', [5], suffix: '#2');

    test('stay apart when only a search tells they are one', () async {
      await import([_english, homonym, _frenchOne]);
      await match(_lighthouse, 7);
      await match(second, 7);
      await match(_phare, 7);

      expect(await shown(), hasLength(2));
      expect(await only(second), homonym);
      expect((await only(_phare)).languages, {'fr', 'en'});
    });

    test('come together when the user or the provider says so', () async {
      await import([_english, homonym]);
      await match(_lighthouse, 7, method: MatchMethod.provider);
      await match(second, 7, method: MatchMethod.manual);

      expect((await shown()).single.languages, {'en', 'es'});
    });
  });

  test('tells which works of a list were never matched', () async {
    await import([_english, _frenchOne]);
    await match(_lighthouse, null);
    final left = await WorkStore(database).unmatchedAmong(
      _source,
      CatalogKind.series,
      [_lighthouse, _phare, const WorkKey('gone|')],
    );
    expect(left, [_frenchOne]);
  });

  group('what is kept', () {
    WatchKey episode(WorkKey work, int number) => WatchKey(
      kind: CatalogKind.series,
      work: work,
      season: 1,
      episode: number,
    );
    WatchProgress progress(WorkKey work, int number, DateTime at) =>
        WatchProgress(
          key: episode(work, number),
          position: Duration(minutes: number),
          duration: const Duration(minutes: 50),
          finished: false,
          modifiedAt: at,
        );

    test('of the episodes is one, the last watched first', () async {
      final watched = WatchStore(database, profile: _profile);
      await import([_english, _frenchOne]);
      await watched.save(_source, progress(_lighthouse, 1, _wednesday));
      await watched.save(_source, progress(_lighthouse, 2, _monday));
      await watched.save(_source, progress(_phare, 2, _tuesday));
      expect(await watched.latest(_source), hasLength(2));

      await name(7, 'Les Gardiens du phare');
      await match(_lighthouse, 7);
      await match(_phare, 7);

      expect(await watched.latest(_source), [progress(_phare, 1, _wednesday)]);
      for (final work in [_phare, _lighthouse]) {
        expect(await watched.ofWork(_source, CatalogKind.series, work), [
          progress(work, 1, _wednesday),
          progress(work, 2, _tuesday),
        ]);
        expect(
          await watched.progress(_source, episode(work, 1)),
          progress(work, 1, _wednesday),
        );
      }

      await watched.save(_source, progress(_lighthouse, 1, _wednesday));
      await match(_lighthouse, 8, method: MatchMethod.manual);
      expect(await watched.latest(_source), hasLength(2));
    });

    test('of « Ma liste » is one, the last word said', () async {
      final list = MyListStore(database, profile: _profile);
      Future<bool> contains(WorkKey work) =>
          list.contains(_source, CatalogKind.series, work);
      await import([_english, _frenchOne]);
      await list.add(_source, CatalogKind.series, _lighthouse, at: _monday);
      await match(_lighthouse, 7);
      await match(_phare, 7);

      final [entry] = await list.entries(_source);
      expect(entry.work, _phare);
      expect(entry.addedAt, _monday);
      expect(await contains(_phare), isTrue);

      await list.remove(_source, CatalogKind.series, _phare, at: _monday);
      expect(await contains(_lighthouse), isFalse);
      expect(await list.entries(_source, kind: CatalogKind.series), isEmpty);

      await list.add(_source, CatalogKind.series, _lighthouse, at: _monday);
      expect(await list.entries(_source), hasLength(1));
    });

    test('of the choices is one', () async {
      final choices = TitleChoiceStore(database, profile: _profile);
      await import([_english, _frenchOne]);
      await choices.chooseVersion(
        _source,
        CatalogKind.series,
        _lighthouse,
        2,
        at: _monday,
      );
      await match(_lighthouse, 7);
      await match(_phare, 7);
      await choices.delaySubtitles(
        _source,
        CatalogKind.series,
        _phare,
        const Duration(seconds: 1),
        at: _tuesday,
      );

      final choice = await choices.choice(
        _source,
        CatalogKind.series,
        _lighthouse,
      );
      expect(choice?.version, 2);
      expect(choice?.subtitleDelay, const Duration(seconds: 1));
    });
  });

  test('an update of the app gathers the works already matched', () async {
    final folder = await Directory.systemTemp.createTemp('screen_one_');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/kept.db');
    final before = ScreenOneDatabase.openHere(file);
    await import([_english, _frenchOne], into: before);
    await match(_lighthouse, 7, into: before);
    await match(_phare, 7, into: before);
    // As the version before wrote them: each with its own page.
    await before.customStatement('DELETE FROM works');
    for (final statement in dropColumnsOfVersion20) {
      await before.customStatement(statement);
    }
    for (final (index, work) in [_english, _frenchOne].indexed) {
      await before.customStatement(
        'INSERT INTO works (id, source, kind, "key", title, title_key, '
        'languages, genres, versions) VALUES (?, 1, 2, ?, ?, ?, ?, ?, ?)',
        [
          index + 1,
          work.key.value,
          work.title,
          work.titleKey,
          ',${work.languages.single},',
          ',',
          '[]',
        ],
      );
    }
    await before.customStatement('PRAGMA user_version = 19');
    await before.close();

    final after = ScreenOneDatabase.openHere(file);
    addTearDown(after.close);
    expect((await shown(of: after)).single.languages, {'fr', 'en'});
  });
}

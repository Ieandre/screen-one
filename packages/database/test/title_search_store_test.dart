import 'dart:io';

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:screen_one_database/src/works/search_index.dart';
import 'package:test/test.dart';

import 'support/versions.dart';

const _source = SourceId('source-1');
const _other = SourceId('source-2');
const _french = MetadataLanguage(language: 'fr', country: 'FR');
final DateTime _now = DateTime.utc(2026, 12, 13, 21);

Work _work(
  String title, {
  CatalogKind kind = CatalogKind.movie,
  Set<String> languages = const {'fr'},
}) => Work(
  key: WorkKey(title.toLowerCase()),
  kind: kind,
  title: title,
  titleKey: searchKeyOf(title),
  languages: languages,
  versions: const [WorkVersion(id: 1)],
);

TitleSummary _summary(
  int id,
  String title, {
  String? original,
  double popularity = 1,
  CatalogKind kind = CatalogKind.movie,
}) => TitleSummary(
  id: id,
  kind: kind,
  title: title,
  originalTitle: original,
  popularity: popularity,
);

SearchClause _words(List<String> words, {bool prefix = true}) => (
  column: SearchColumn.words,
  terms: [for (final word in words) (text: word, prefix: prefix)],
);

SearchClause _joined(String joined, {bool prefix = true}) =>
    (column: SearchColumn.joined, terms: [(text: joined, prefix: prefix)]);

void main() {
  late ScreenOneDatabase database;
  late WorkStore works;
  late MetadataStore metadata;
  late TitleSearchStore search;

  setUp(() {
    database = ScreenOneDatabase.inMemory();
    works = WorkStore(database);
    metadata = MetadataStore(database);
    search = TitleSearchStore(database);
  });

  tearDown(() => database.close());

  Future<List<String>> find(
    TitleQuery query, {
    CatalogKind kind = CatalogKind.movie,
    Set<String> languages = const {},
    int limit = 40,
    SourceId source = _source,
  }) async => [
    for (final title in await search.find(
      source,
      kind,
      query,
      languages: languages,
      metadata: _french,
      limit: limit,
    ))
      title.title,
  ];

  Future<void> match(String title, TitleSummary summary) async {
    await metadata.saveSummaries([summary], _french, at: _now);
    await metadata.saveMatch(
      _source,
      summary.kind,
      WorkKey(title.toLowerCase()),
      WorkMatch(
        metadataId: summary.id,
        method: MatchMethod.search,
        confidence: 1,
        matchedAt: _now,
      ),
    );
  }

  test('finds the works by the beginning of their words', () async {
    await works.replace(_source, CatalogKind.movie, [
      _work('Spider-Man : Brand New Day'),
      _work("L'Odyssée"),
      _work('Dune'),
      _work('Dune : Deuxième partie'),
    ]);

    expect(
      await find(
        TitleTerms([
          _words(['dune']),
        ]),
      ),
      ['Dune', 'Dune : Deuxième partie'],
    );
    expect(
      await find(
        TitleTerms([
          _words(['odys']),
        ]),
      ),
      ["L'Odyssée"],
    );
    expect(
      await find(
        TitleTerms([
          _words(['spi']),
          _words(['brand']),
        ]),
      ),
      ['Spider-Man : Brand New Day'],
    );
    expect(await find(TitleTerms([_joined('spiderman')])), [
      'Spider-Man : Brand New Day',
    ]);
    expect(await find(TitleTerms([_joined('dune', prefix: false)])), ['Dune']);
    expect(
      await find(
        TitleTerms([
          _words(['dune', 'odyssee'], prefix: false),
        ]),
      ),
      ["L'Odyssée", 'Dune', 'Dune : Deuxième partie'],
    );
    expect(await find(const TitleTerms([])), isEmpty);
  });

  test('finds the works by the beginning of their title', () async {
    await works.replace(_source, CatalogKind.movie, [
      _work('Dune'),
      _work('Dumbo'),
      _work('Le Bureau'),
      _work('Batman'),
    ]);

    expect(await find(const TitleStart('du')), ['Dune', 'Dumbo']);
    expect(await find(const TitleStart('le b')), ['Le Bureau']);
    expect(await find(const TitleStart('')), isEmpty);
    expect(await find(const TitleStart('du'), source: _other), isEmpty);
  });

  test('knows the titles of the metadata source, once matched', () async {
    await works.replace(_source, CatalogKind.movie, [_work("L'Odyssée")]);
    expect(
      await find(
        TitleTerms([
          _words(['odyssey']),
        ]),
      ),
      isEmpty,
    );

    await match("L'Odyssée", _summary(7, "L'Odyssée", original: 'The Odyssey'));

    expect(
      await find(
        TitleTerms([
          _words(['odyssey']),
        ]),
      ),
      ["L'Odyssée"],
    );
    expect(await find(TitleTerms([_joined('theodyssey')])), ["L'Odyssée"]);
    final [found] = await search.find(
      _source,
      CatalogKind.movie,
      TitleTerms([
        _words(['odyssey']),
      ]),
      languages: const {},
      metadata: _french,
    );
    expect(found.originalTitle, 'The Odyssey');
    expect(found.metadataTitle, "L'Odyssée");
    final titles = await search.titles(_source, CatalogKind.movie, [
      found.id,
      999,
    ], metadata: _french);
    expect(titles.keys, [found.id]);
    expect(titles[found.id]?.metadata?.originalTitle, 'The Odyssey');
  });

  test('knows a summary saved after a match by the provider', () async {
    await works.replace(_source, CatalogKind.movie, [_work('Les Évadés')]);
    await metadata.saveMatch(
      _source,
      CatalogKind.movie,
      const WorkKey('les évadés'),
      WorkMatch(
        metadataId: 278,
        method: MatchMethod.provider,
        confidence: 1,
        matchedAt: _now,
      ),
    );
    expect(
      await find(
        TitleTerms([
          _words(['shawshank']),
        ]),
      ),
      isEmpty,
    );

    await metadata.saveSummaries(
      [_summary(278, 'Les Évadés', original: 'The Shawshank Redemption')],
      _french,
      at: _now,
    );

    expect(
      await find(
        TitleTerms([
          _words(['shawshank']),
        ]),
      ),
      ['Les Évadés'],
    );
  });

  test('gives the most popular first, in the languages asked', () async {
    await works.replace(_source, CatalogKind.movie, [
      _work('The One', languages: {'en'}),
      _work('The Two'),
      _work('The Three'),
    ]);
    await match('The Three', _summary(3, 'The Three', popularity: 30));
    await match('The Two', _summary(2, 'The Two', popularity: 20));

    expect(
      await find(
        TitleTerms([
          _words(['the']),
        ]),
      ),
      ['The Three', 'The Two', 'The One'],
    );
    expect(
      await find(
        TitleTerms([
          _words(['the']),
        ]),
        limit: 1,
      ),
      ['The Three'],
    );
    expect(
      await find(
        TitleTerms([
          _words(['the']),
        ]),
        languages: {'en'},
      ),
      ['The One'],
    );
    expect(await find(const TitleStart('th'), languages: {'fr'}), [
      'The Three',
      'The Two',
    ]);
  });

  test('reads the most popular along their order among many', () async {
    await works.replace(_source, CatalogKind.series, [
      for (var index = 0; index < 2100; index++)
        _work('The Show $index', kind: CatalogKind.series),
    ]);
    await match(
      'The Show 2042',
      _summary(42, 'The Show 2042', popularity: 99, kind: CatalogKind.series),
    );

    final words = await find(
      TitleTerms([
        _words(['the']),
      ]),
      kind: CatalogKind.series,
      limit: 3,
    );
    expect(words, hasLength(3));
    expect(words.first, 'The Show 2042');
    final start = await find(
      const TitleStart('th'),
      kind: CatalogKind.series,
      limit: 2,
      languages: {'fr'},
    );
    expect(start.first, 'The Show 2042');
  });

  test('follows the works replaced, and their row numbers', () async {
    await works.replace(_source, CatalogKind.movie, [_work('Dune')]);
    await works.replace(_source, CatalogKind.movie, [_work('Dumbo')]);
    await works.replace(_other, CatalogKind.movie, [_work('Dune')]);

    expect(
      await find(
        TitleTerms([
          _words(['du']),
        ]),
      ),
      ['Dumbo'],
    );
    expect(
      await find(
        TitleTerms([
          _words(['du']),
        ]),
        source: _other,
      ),
      ['Dune'],
    );
  });

  test('gives every word of the titles once', () async {
    await works.replace(_source, CatalogKind.movie, [
      _work('Dune'),
      _work('Dune : Deuxième partie'),
    ]);

    expect((await search.vocabulary())..sort(), ['deuxieme', 'dune', 'partie']);
  });

  test('finds the titles of the metadata source in the catalog', () async {
    await works.replace(_source, CatalogKind.movie, [
      _work('Inception'),
      _work('Interstellar'),
      _work('Tenet', languages: {'en'}),
    ]);
    await match('Inception', _summary(27205, 'Inception', popularity: 50));
    await match(
      'Interstellar',
      _summary(157336, 'Interstellar', popularity: 90),
    );
    await match('Tenet', _summary(577922, 'Tenet', popularity: 70));

    final found = await search.matched(
      _source,
      CatalogKind.movie,
      {27205, 157336, 577922, 1},
      languages: const {'fr'},
      metadata: _french,
    );
    expect(
      [for (final title in found) title.work.title],
      ['Interstellar', 'Inception'],
    );
    expect(
      await search.matched(
        _source,
        CatalogKind.movie,
        const {},
        languages: const {},
        metadata: _french,
      ),
      isEmpty,
    );
  });

  test('gives nothing for a source without works', () async {
    expect(
      await find(
        TitleTerms([
          _words(['dune']),
        ]),
      ),
      isEmpty,
    );
  });

  test('writes the query of the index, quoted', () {
    expect(
      workSearchMatch([
        _joined('dune'),
        _words(['a"b', 'c'], prefix: false),
      ]),
      'joined : ("dune"*) AND words : ("a""b" OR "c")',
    );
  });

  test('is made for a database of the version before', () async {
    final folder = await Directory.systemTemp.createTemp('search');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}${Platform.pathSeparator}screen_one.db');
    final before = ScreenOneDatabase.openHere(file);
    await WorkStore(before)
        .replace(_source, CatalogKind.movie, [_work('Dune')]);
    for (final statement in dropTablesOfVersion15) {
      await before.customStatement(statement);
    }
    await before.customStatement('PRAGMA user_version = 14');
    await before.close();

    final after = ScreenOneDatabase.openHere(file);
    addTearDown(after.close);
    final found = await TitleSearchStore(after).find(
      _source,
      CatalogKind.movie,
      TitleTerms([
        _words(['dune']),
      ]),
      languages: const {},
      metadata: _french,
    );
    expect([for (final title in found) title.title], ['Dune']);
    await RecentSearchesStore(after).searched('dune', at: _now);
    expect(await RecentSearchesStore(after).recent(), hasLength(1));
  });
}

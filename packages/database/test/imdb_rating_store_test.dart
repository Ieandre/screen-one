import 'dart:io';

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:test/test.dart';

import 'support/versions.dart';

const _source = SourceId('source-1');
const _other = SourceId('source-2');
const _french = MetadataLanguage(language: 'fr', country: 'FR');
final DateTime _now = DateTime.utc(2026, 12, 27, 20);

Work _movie(String title, {String language = 'fr'}) => Work(
  key: WorkKey(title),
  kind: CatalogKind.movie,
  title: title,
  titleKey: title,
  addedAt: _now,
  languages: {language},
  versions: const [
    WorkVersion(
      id: 1,
      tags: VersionTags(language: 'fr'),
      extension: 'mkv',
    ),
  ],
);

ImdbTitle _title(
  String work,
  int id, {
  int? imdb,
  double? average,
  int? votes,
}) => ImdbTitle(
  kind: CatalogKind.movie,
  id: id,
  work: WorkKey(work),
  imdb: imdb,
  rating: average == null
      ? null
      : ImdbRating(average: average, votes: votes ?? 90000),
);

void main() {
  late ScreenOneDatabase database;
  late ImdbRatingStore store;
  late WorkStore works;
  late MetadataStore metadata;

  setUp(() {
    database = ScreenOneDatabase.inMemory();
    store = ImdbRatingStore(database);
    works = WorkStore(database);
    metadata = MetadataStore(database);
  });

  tearDown(() => database.close());

  /// Keeps the works [titles] of [source], each matched with the title of
  /// the metadata source given: its popularity, rating and votes.
  Future<void> keep(
    Map<String, (int, {double popularity, double vote, int votes})> titles, {
    SourceId source = _source,
    String language = 'fr',
  }) async {
    await works.replace(source, CatalogKind.movie, [
      for (final title in titles.keys) _movie(title, language: language),
    ]);
    for (final MapEntry(key: title, value: match) in titles.entries) {
      await metadata.saveSummaries(
        [
          TitleSummary(
            id: match.$1,
            kind: CatalogKind.movie,
            title: title,
            popularity: match.popularity,
            voteAverage: match.vote,
            voteCount: match.votes,
          ),
        ],
        _french,
        at: _now,
      );
      await metadata.saveMatch(
        source,
        CatalogKind.movie,
        WorkKey(title),
        WorkMatch(
          method: MatchMethod.search,
          confidence: 1,
          matchedAt: _now,
          metadataId: match.$1,
        ),
      );
    }
  }

  Future<List<CatalogTitle>> bestRated([SourceId source = _source]) =>
      works.titles(
        source,
        CatalogKind.movie,
        languages: const {},
        metadata: _french,
        order: WorkOrder.rating,
      );

  List<String> names(List<CatalogTitle> titles) => [
    for (final title in titles) title.work.title,
  ];

  test('keeps what IMDb knows of a title', () async {
    expect(await store.of(CatalogKind.movie, 1), isNull);

    await store.save([
      _title('alpha', 1, imdb: 11, average: 8.3, votes: 642854),
      _title('bravo', 2),
    ], at: _now);

    expect(await store.of(CatalogKind.movie, 1), (
      imdb: 11,
      rating: const ImdbRating(average: 8.3, votes: 642854),
    ));
    expect(await store.of(CatalogKind.movie, 2), (imdb: null, rating: null));
    expect(await store.of(CatalogKind.series, 1), isNull);

    await store.save([_title('alpha', 1, imdb: 11)], at: _now);
    expect(await store.of(CatalogKind.movie, 1), (imdb: 11, rating: null));
  });

  test('the titles of the catalog carry their rating', () async {
    await keep({
      'alpha': (1, popularity: 1, vote: 7, votes: 900),
      'bravo': (2, popularity: 1, vote: 6, votes: 900),
    });
    await store.save([
      _title('alpha', 1, imdb: 11, average: 6.5, votes: 4000),
    ], at: _now);

    final [alpha] = await works.titlesOf(_source, CatalogKind.movie, const [
      WorkKey('alpha'),
    ], metadata: _french);
    expect(alpha.imdb, const ImdbRating(average: 6.5, votes: 4000));
    expect(alpha.metadata?.voteAverage, 7);
    expect((await bestRated()).last.imdb, isNull);
  });

  test('« Mieux notés » follows the rating shown', () async {
    await keep({
      'alpha': (1, popularity: 1, vote: 7, votes: 900),
      'bravo': (2, popularity: 1, vote: 8, votes: 900),
      'charlie': (3, popularity: 1, vote: 9, votes: 900),
    });
    expect(names(await bestRated()), ['charlie', 'bravo', 'alpha']);

    await store.save([
      _title('alpha', 1, imdb: 11, average: 9.2),
      _title('charlie', 3, imdb: 13, average: 5),
    ], at: _now);
    expect(names(await bestRated()), ['alpha', 'bravo', 'charlie']);

    // Too few votes on IMDb: the other rating shows, and ranks.
    await store.save([
      _title('alpha', 1, imdb: 11, average: 9.9, votes: 49),
    ], at: _now);
    expect(names(await bestRated()), ['bravo', 'alpha', 'charlie']);

    // The ranks come back with the next import of the catalog.
    await works.replace(_source, CatalogKind.movie, [
      _movie('charlie'),
      _movie('bravo'),
    ]);
    expect(names(await bestRated()), ['bravo', 'charlie']);
  });

  test('a movie few people know does not lead « Mieux notés »', () async {
    await keep({
      'known': (1, popularity: 1, vote: 7, votes: 900),
      'friends': (2, popularity: 1, vote: 0, votes: 3),
      'cult': (3, popularity: 1, vote: 0, votes: 3),
    });
    await store.save([
      _title('friends', 2, imdb: 12, average: 9.8, votes: 4999),
      _title('cult', 3, imdb: 13, average: 8, votes: 5000),
    ], at: _now);

    expect(names(await bestRated()), ['cult', 'known', 'friends']);
  });

  test('ranks the same work of every source', () async {
    const titles = {
      'alpha': (1, popularity: 1.0, vote: 7.0, votes: 900),
      'bravo': (2, popularity: 1.0, vote: 8.0, votes: 900),
    };
    await keep(titles);
    await keep(titles, source: _other);

    await store.save([_title('alpha', 1, imdb: 11, average: 9)], at: _now);

    expect(names(await bestRated()), ['alpha', 'bravo']);
    expect(names(await bestRated(_other)), ['alpha', 'bravo']);
  });

  test('gives the titles never looked up, the most popular first', () async {
    await keep({
      'alpha': (1, popularity: 1, vote: 7, votes: 900),
      'bravo': (2, popularity: 9, vote: 7, votes: 900),
      'charlie': (3, popularity: 5, vote: 7, votes: 900),
      // As popular as the first one: neither is skipped.
      'delta': (4, popularity: 1, vote: 7, votes: 900),
    });

    /// The titles left, then the last work gone through.
    Future<String> left({
      Set<String> languages = const {},
      CatalogKind kind = CatalogKind.movie,
      int days = 0,
      String? after,
      int among = 200,
    }) async {
      final page = await store.unlinked(
        _source,
        kind,
        languages: languages,
        retryBefore: _now.add(Duration(days: days)),
        after: after == null ? null : WorkKey(after),
        among: among,
      );
      final titles = [for (final title in page.titles) title.work.value];
      return '${titles.join(' ')} | ${page.reached?.value}';
    }

    expect(await left(), 'bravo charlie delta alpha | alpha');
    expect(await left(among: 3), 'bravo charlie delta | delta');
    expect(await left(after: 'delta'), 'alpha | alpha');
    expect(await left(after: 'alpha'), ' | null');
    expect(await left(after: 'gone'), ' | null');
    expect(await left(kind: CatalogKind.series), ' | null');
    expect(
      await left(languages: {'fr', 'en'}),
      'bravo charlie delta alpha | alpha',
    );
    // Gone through, though none is to look up.
    expect(await left(languages: {'en'}), ' | alpha');

    // Found; and unknown to IMDb, until it is worth asking again.
    await store.save([
      _title('bravo', 2, imdb: 12),
      _title('charlie', 3),
    ], at: _now);
    expect(await left(), 'delta alpha | alpha');
    expect(await left(among: 2), ' | charlie');
    expect(await left(days: 1), 'charlie delta alpha | alpha');
  });

  test('goes through the titles found, a page at a time', () async {
    await keep({
      for (final (index, name) in ['alpha', 'bravo', 'charlie'].indexed)
        name: (index + 1, popularity: 1, vote: 7, votes: 900),
    });
    final alpha = _title('alpha', 1, imdb: 11, average: 7);
    final charlie = _title('charlie', 3, imdb: 13);
    await store.save([charlie, alpha, _title('bravo', 2)], at: _now);

    expect(await store.linked(_source), [alpha, charlie]);
    expect(await store.linked(_source, limit: 1), [alpha]);
    expect(await store.linked(_source, after: alpha), [charlie]);
    expect(await store.linked(_source, after: charlie), isEmpty);
    expect(await store.linked(_other), isEmpty);
  });

  test('comes to a database made before it', () async {
    final folder = await Directory.systemTemp.createTemp('screen_one');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/test.db');
    final before = ScreenOneDatabase.openHere(file);
    for (final statement in dropColumnsOfVersion20) {
      await before.customStatement(statement);
    }
    await before.customStatement('DROP TABLE imdb_ratings');
    await before.customStatement('PRAGMA user_version = 18');
    await before.close();

    final after = ScreenOneDatabase.openHere(file);
    addTearDown(after.close);
    final ratings = ImdbRatingStore(after);
    await ratings.save([_title('alpha', 1, imdb: 11)], at: _now);
    expect(await ratings.of(CatalogKind.movie, 1), (imdb: 11, rating: null));
  });
}

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:test/test.dart';

const _source = SourceId('source-1');
const _work = WorkKey('alpha|2020');
const _french = MetadataLanguage(language: 'fr', country: 'FR');
final DateTime _monday = DateTime.utc(2026, 12, 7, 20);
final DateTime _tuesday = DateTime.utc(2026, 12, 8, 21);

void main() {
  late ScreenOneDatabase database;
  late MetadataStore store;

  setUp(() {
    database = ScreenOneDatabase.inMemory();
    store = MetadataStore(database);
  });

  tearDown(() => database.close());

  WorkMatch match(MatchMethod method, int? id, DateTime at) => WorkMatch(
    metadataId: id,
    method: method,
    confidence: id == null ? 0 : 0.9,
    matchedAt: at,
  );

  test('keeps the match of a work, even when nothing was found', () async {
    expect(await store.match(_source, CatalogKind.movie, _work), isNull);

    await store.saveMatch(
      _source,
      CatalogKind.movie,
      _work,
      match(MatchMethod.search, null, _monday),
    );
    expect(
      await store.match(_source, CatalogKind.movie, _work),
      match(MatchMethod.search, null, _monday),
    );

    await store.saveMatch(
      _source,
      CatalogKind.movie,
      _work,
      match(MatchMethod.provider, 42, _tuesday),
    );
    expect(
      await store.match(_source, CatalogKind.movie, _work),
      match(MatchMethod.provider, 42, _tuesday),
    );
    expect(await store.match(_source, CatalogKind.series, _work), isNull);
  });

  test('never replaces the match made by the user', () async {
    await store.saveMatch(
      _source,
      CatalogKind.movie,
      _work,
      match(MatchMethod.manual, 7, _monday),
    );
    await store.saveMatch(
      _source,
      CatalogKind.movie,
      _work,
      match(MatchMethod.provider, 42, _tuesday),
    );
    expect(
      (await store.match(_source, CatalogKind.movie, _work))?.metadataId,
      7,
    );

    await store.saveMatch(
      _source,
      CatalogKind.movie,
      _work,
      match(MatchMethod.manual, 8, _tuesday),
    );
    expect(
      (await store.match(_source, CatalogKind.movie, _work))?.metadataId,
      8,
    );
  });

  test('keeps the summaries of titles, in each language', () async {
    final summary = TitleSummary(
      id: 1,
      kind: CatalogKind.series,
      title: 'Les Anneaux de pouvoir',
      originalTitle: 'The Rings of Power',
      originalLanguage: 'en',
      releaseDate: DateTime.utc(2022, 9),
      overview: 'Bien avant…',
      genres: const {Genre.fantasy, Genre.adventure},
      voteAverage: 7.4,
      voteCount: 3000,
      popularity: 120.5,
      poster: Uri.parse('https://example.org/p.jpg'),
      backdrop: Uri.parse('https://example.org/b.jpg'),
    );
    await store.saveSummaries([summary], _french, at: _monday);
    await store.saveSummaries([], _french, at: _monday);

    expect(await store.summary(CatalogKind.series, 1, _french), summary);
    expect(await store.summary(CatalogKind.movie, 1, _french), isNull);
    expect(
      await store.summary(
        CatalogKind.series,
        1,
        const MetadataLanguage(language: 'en', country: 'US'),
      ),
      isNull,
    );

    await store.saveSummaries(
      [summary.copyWith(voteCount: 3100)],
      _french,
      at: _tuesday,
    );
    expect(
      (await store.summary(CatalogKind.series, 1, _french))?.voteCount,
      3100,
    );
  });

  test('keeps texts under their key', () async {
    expect(await store.read('tmdb|movie|1|fr-FR'), isNull);

    await store.write('tmdb|movie|1|fr-FR', '{"a":1}', at: _monday);
    await store.write('tmdb|movie|1|fr-FR', '{"a":2}', at: _tuesday);

    expect(
      await store.read('tmdb|movie|1|fr-FR'),
      CachedText(text: '{"a":2}', savedAt: _tuesday),
    );
  });
}

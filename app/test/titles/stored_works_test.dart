import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/titles/data/stored_works.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';

import '../support/titles.dart';

// Every value below is invented for the tests.

void main() {
  final source = titleSource.id;
  late ScreenOneDatabase database;

  setUp(() => database = ScreenOneDatabase.inMemory());
  tearDown(() => database.close());

  Future<void> importCatalog() async {
    final import = await CatalogImport.begin(
      database,
      source: source,
      clock: ManualClock(DateTime.utc(2026, 12, 11)),
    );
    import
      ..addCategories(CatalogKind.movie, const [
        CatalogCategory(id: '1', name: '[FR] FILMS', kind: CatalogKind.movie),
        CatalogCategory(id: '2', name: '[EN] MOVIES', kind: CatalogKind.movie),
      ])
      ..addCategories(CatalogKind.series, const [
        CatalogCategory(id: '3', name: '[FR] SÉRIES', kind: CatalogKind.series),
      ]);
    await import.addMovies(
      Stream.fromIterable(const [
        MovieEntry(streamId: 10, name: 'FR| Le Voyage - 2013', categoryId: '1'),
        MovieEntry(streamId: 11, name: 'Le Voyage (2013) 4K', categoryId: '1'),
        MovieEntry(streamId: 12, name: 'The Journey (2013)', categoryId: '2'),
      ]),
    );
    await import.addSeries(
      Stream.fromIterable(const [
        SeriesEntry(seriesId: 20, name: 'Les Revenants', categoryId: '3'),
      ]),
    );
    await import.commit();
  }

  Future<List<Work>> worksOf(CatalogKind kind) async => [
    for (final title in await WorkStore(
      database,
    ).titles(source, kind, languages: const {}, metadata: french))
      title.work,
  ];

  test('groups the versions of a catalog kept into works', () async {
    await importCatalog();
    expect(await worksOf(CatalogKind.movie), isEmpty);

    await groupWorksOf(database, source);

    final movies = await worksOf(CatalogKind.movie);
    expect(
      {for (final work in movies) work.title: work.versions.length},
      {'Le Voyage': 2, 'The Journey': 1},
    );
    final series = await worksOf(CatalogKind.series);
    expect([for (final work in series) work.title], ['Les Revenants']);
  });

  test('tells how far it is: each entry read, then written', () async {
    await importCatalog();
    final progress = <double>[];

    await groupWorksOf(database, source, progress: progress.add);

    // Three movies, then one series: each counts once read, once written.
    expect(progress, [3 / 8, 6 / 8, 7 / 8, 1, 1]);
  });

  test('tells only the end of an empty catalog', () async {
    final progress = <double>[];
    await groupWorksOf(database, source, progress: progress.add);
    expect(progress, [1]);
  });

  test('groups them again from scratch', () async {
    await importCatalog();
    await groupWorksOf(database, source);
    await groupWorksOf(database, source);
    expect(await worksOf(CatalogKind.movie), hasLength(2));
  });
}

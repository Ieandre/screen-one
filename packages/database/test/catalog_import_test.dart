import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:test/test.dart';

import 'support/catalog.dart';

void main() {
  // Some tests open two connections to one file on purpose, as the app and
  // an import do (each on its own isolate in the app).
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late ScreenOneDatabase database;
  late CatalogStore store;

  setUp(() {
    database = ScreenOneDatabase.inMemory();
    store = CatalogStore(database);
  });
  tearDown(() => database.close());

  /// The names of the entries of [kind], in the order they were stored.
  Future<List<String>> names(CatalogKind kind, {SourceId of = source}) async {
    final key = await database.sourceKey(of);
    if (key == null) return const [];
    final rows =
        await (database.select(database.catalogItems)
              ..where((i) => i.source.equals(key) & i.kind.equalsValue(kind))
              ..orderBy([(i) => OrderingTerm.asc(i.id)]))
            .get();
    return [for (final row in rows) row.name];
  }

  Future<List<String>> found(
    String text,
    CatalogKind kind, {
    SourceId of = source,
  }) async => [
    for (final entry in await store.search(of, text, kind: kind)) entry.name,
  ];

  Future<CatalogImportRow?> lastImport(CatalogKind kind) async {
    final key = await database.sourceKey(source);
    return await (database.select(database.catalogImports)
          ..where((c) => c.source.equals(key!) & c.kind.equalsValue(kind)))
        .getSingleOrNull();
  }

  Future<Map<String, int>> counts(CatalogKind kind) async => {
    for (final (:category, :count) in await store.categories(source, kind))
      category.name: count,
  };

  /// Fails when the search index does not match the catalog: rank 1 makes
  /// SQLite compare it with `catalog_items`.
  Future<void> expectSearchIndexRight() => expectLater(
    database.customStatement(
      'INSERT INTO catalog_search (catalog_search, rank) '
      "VALUES ('integrity-check', 1)",
    ),
    completes,
  );

  group('a first import', () {
    setUp(() => importAll(database));

    test("stores every part, in the provider's order", () async {
      expect(await names(CatalogKind.live), [
        for (final entry in channels) entry.name,
      ]);
      expect(await names(CatalogKind.movie), [
        for (final entry in movies) entry.name,
      ]);
      expect(await names(CatalogKind.series), [
        for (final entry in series) entry.name,
      ]);
    });

    test('records when each part was imported, and its size', () async {
      for (final (kind, size) in [
        (CatalogKind.live, channels.length),
        (CatalogKind.movie, movies.length),
        (CatalogKind.series, series.length),
      ]) {
        final row = (await lastImport(kind))!;
        expect(row.importedAt, toSeconds(now), reason: kind.name);
        expect(row.itemCount, size, reason: kind.name);
        expect(row.lastId! - row.firstId! + 1, size, reason: kind.name);
      }
    });

    test('keeps the categories of each part, with their size', () async {
      expect(await counts(CatalogKind.live), {'News': 2, 'Sports': 1});
      expect(await counts(CatalogKind.movie), {'Drama': 2, 'Action': 2});
      expect(await counts(CatalogKind.series), {'French series': 2});
    });

    test('fills the search index', () async {
      expect(await found('dune', CatalogKind.movie), ['Dune (2021)']);
      await expectSearchIndexRight();
    });
  });

  test('keeps the first of the entries listed twice', () async {
    final import = await beginImport(database);
    await import.addMovies(
      Stream.fromIterable([
        ...movies,
        const MovieEntry(streamId: 201, name: 'Dune, again'),
      ]),
    );
    await import.commit();

    expect(await names(CatalogKind.movie), [
      for (final entry in movies) entry.name,
    ]);
    expect((await lastImport(CatalogKind.movie))!.itemCount, movies.length);
    expect(await found('again', CatalogKind.movie), isEmpty);
    await expectSearchIndexRight();
  });

  group('a refresh', () {
    final later = december(10);

    setUp(() => importAll(database));

    test('replaces only the parts received', () async {
      final import = await beginImport(database, time: later);
      await import.addMovies(
        Stream.fromIterable([
          const MovieEntry(streamId: 205, name: 'Arrival', categoryId: '11'),
        ]),
      );
      await import.commit();

      expect(await names(CatalogKind.movie), ['Arrival']);
      expect(await names(CatalogKind.live), [
        for (final entry in channels) entry.name,
      ]);
      expect(await names(CatalogKind.series), [
        for (final entry in series) entry.name,
      ]);
      expect(
        (await lastImport(CatalogKind.movie))!.importedAt,
        toSeconds(later),
      );
      expect((await lastImport(CatalogKind.live))!.importedAt, toSeconds(now));
    });

    test('keeps the search index right', () async {
      final import = await beginImport(database, time: later);
      await import.addMovies(
        Stream.fromIterable([const MovieEntry(streamId: 205, name: 'Arrival')]),
      );
      await import.commit();

      expect(await found('dune', CatalogKind.movie), isEmpty);
      expect(await found('arrival', CatalogKind.movie), ['Arrival']);
      expect(await found('spider', CatalogKind.series), ['Spider Tales']);
      await expectSearchIndexRight();
    });

    test('updates the sizes of the categories kept', () async {
      final import = await beginImport(database, time: later);
      await import.addMovies(
        Stream.fromIterable([
          const MovieEntry(streamId: 205, name: 'Arrival', categoryId: '11'),
        ]),
      );
      await import.commit();

      expect(await counts(CatalogKind.movie), {'Drama': 0, 'Action': 1});
    });

    test('can replace the categories alone', () async {
      final import = await beginImport(database, time: later)
        ..addCategories(CatalogKind.live, const [
          CatalogCategory(id: '2', name: 'Sport', kind: CatalogKind.live),
          CatalogCategory(id: '1', name: 'Info', kind: CatalogKind.live),
          CatalogCategory(id: '10', name: 'Drama', kind: CatalogKind.movie),
        ]);
      await import.commit();

      expect(await counts(CatalogKind.live), {'Sport': 1, 'Info': 2});
      expect(await counts(CatalogKind.movie), {'Drama': 2, 'Action': 2});
      expect(await names(CatalogKind.live), hasLength(channels.length));
      expect((await lastImport(CatalogKind.live))!.importedAt, toSeconds(now));
    });

    test('empties a part received empty', () async {
      final import = await beginImport(database, time: later);
      await import.addSeries(const Stream.empty());
      await import.commit();

      expect(await names(CatalogKind.series), isEmpty);
      final row = (await lastImport(CatalogKind.series))!;
      expect((row.itemCount, row.firstId, row.lastId), (0, null, null));
      expect(await store.series(source), isEmpty);
      expect(await found('spider', CatalogKind.series), isEmpty);
      await expectSearchIndexRight();
    });

    test('leaves the other sources as they were', () async {
      const other = SourceId('source-2');
      await importAll(database, of: other);
      final import = await beginImport(database, time: later);
      await import.addMovies(
        Stream.fromIterable([const MovieEntry(streamId: 205, name: 'Arrival')]),
      );
      await import.commit();

      expect(await names(CatalogKind.movie, of: other), [
        for (final entry in movies) entry.name,
      ]);
      expect(await found('dune', CatalogKind.movie, of: other), [
        'Dune (2021)',
      ]);
      expect(await found('arrival', CatalogKind.movie, of: other), isEmpty);
      await expectSearchIndexRight();
    });
  });

  group('while the new catalog arrives', () {
    test('tells the progress, chunk by chunk', () async {
      final import = await beginImport(database);
      final progress = <int>[];

      final received = await import.addMovies(
        Stream.fromIterable([
          for (var id = 1; id <= 4500; id++)
            MovieEntry(streamId: id, name: 'Movie $id'),
        ]),
        onProgress: progress.add,
      );
      await import.commit();

      expect(received, 4500);
      expect(progress, [2000, 4000, 4500]);
      expect((await lastImport(CatalogKind.movie))!.itemCount, 4500);
    });

    test('changes nothing until the commit', () async {
      await importAll(database);
      final import = await beginImport(database);
      await import.addMovies(
        Stream.fromIterable([const MovieEntry(streamId: 205, name: 'Arrival')]),
      );

      expect(await names(CatalogKind.movie), hasLength(movies.length));
      await import.abandon();
    });

    test('refuses a part received twice', () async {
      final import = await beginImport(database);
      await import.addLiveChannels(Stream.fromIterable(channels));

      expect(
        () => import.addLiveChannels(Stream.fromIterable(channels)),
        throwsStateError,
      );
      await import.abandon();
    });

    test('lets the stream fail, and then the import be abandoned', () async {
      await importAll(database);
      final import = await beginImport(database);

      await expectLater(
        import.addMovies(Stream.error(const FormatException('cut off'))),
        throwsFormatException,
      );
      await import.abandon();

      expect(await names(CatalogKind.movie), hasLength(movies.length));
    });
  });

  group('once over', () {
    test('an abandoned import leaves the catalog as it was', () async {
      await importAll(database);
      final import = await beginImport(database);
      await import.addMovies(
        Stream.fromIterable([const MovieEntry(streamId: 205, name: 'Arrival')]),
      );
      await import.abandon();
      await import.abandon();

      expect(await names(CatalogKind.movie), hasLength(movies.length));
      expect(await found('arrival', CatalogKind.movie), isEmpty);
    });

    test('an import refuses anything more', () async {
      final import = await beginImport(database);
      await import.commit();

      expect(() => import.addMovies(const Stream.empty()), throwsStateError);
      expect(
        () => import.addCategories(CatalogKind.movie, categories),
        throwsStateError,
      );
      expect(import.commit, throwsStateError);
      await import.abandon();
    });

    test('another import can begin', () async {
      await (await beginImport(database)).abandon();
      await importAll(database);

      expect(await names(CatalogKind.movie), hasLength(movies.length));
    });
  });

  group('in a file', () {
    late Directory folder;
    late File file;
    late File staging;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('screen_one_');
      file = File('${folder.path}/catalog.sqlite');
      staging = File('${file.path}-import');
    });
    tearDown(() => folder.delete(recursive: true));

    test('stages next to the database, and cleans up', () async {
      final here = ScreenOneDatabase.openHere(file);
      addTearDown(here.close);

      final import = await beginImport(here);
      expect(staging.existsSync(), isTrue);
      await import.addMovies(Stream.fromIterable(movies));
      await import.commit();

      expect(staging.existsSync(), isFalse);
      expect(await CatalogStore(here).movies(source), hasLength(movies.length));
    });

    test('drops what an interrupted import left', () async {
      await staging.writeAsString('Not a database.');
      final here = ScreenOneDatabase.openHere(file);
      addTearDown(here.close);

      final import = await beginImport(here);
      await import.abandon();

      expect(staging.existsSync(), isFalse);
    });
  });
}

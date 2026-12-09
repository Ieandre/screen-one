import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:test/test.dart';

import 'support/catalog.dart';

void main() {
  // Some tests open two connections to one file on purpose, as the app and
  // an import do (each on its own isolate in the app).
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('the parts of the catalog keep their stored numbers', () {
    // Stored as numbers: reordering CatalogKind would mix up the catalog.
    expect(CatalogKind.values.map((kind) => kind.name), [
      'live',
      'movie',
      'series',
    ]);
  });

  test('stores each part under its number', () async {
    final database = ScreenOneDatabase.inMemory();
    addTearDown(database.close);
    await importAll(database);

    final rows = await database
        .customSelect(
          'SELECT kind, count(*) AS n FROM catalog_items GROUP BY kind',
        )
        .get();

    expect(
      {for (final row in rows) row.read<int>('kind'): row.read<int>('n')},
      {0: channels.length, 1: movies.length, 2: series.length},
    );
  });

  test('gives each source a key of its own, once', () async {
    final database = ScreenOneDatabase.inMemory();
    addTearDown(database.close);

    expect(await database.sourceKey(source), isNull);
    await importAll(database);
    await importAll(database, of: const SourceId('source-2'));
    await importAll(database);

    final first = await database.sourceKey(source);
    final second = await database.sourceKey(const SourceId('source-2'));
    expect(first, isNotNull);
    expect(second, isNot(first));
    expect(await database.select(database.sources).get(), hasLength(2));
  });

  group('in a file', () {
    late Directory folder;
    late File file;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('screen_one_');
      file = File('${folder.path}/catalog.sqlite');
    });
    tearDown(() => folder.delete(recursive: true));

    test('keeps the catalog between two openings', () async {
      final first = ScreenOneDatabase.openHere(file);
      await importAll(first);
      await first.close();

      final again = ScreenOneDatabase.open(file);
      addTearDown(again.close);
      expect(again.file, file);
      expect(
        await CatalogStore(again).movies(source),
        hasLength(movies.length),
      );
    });

    test('lets the app read while an import writes', () async {
      final import = ScreenOneDatabase.openHere(file);
      addTearDown(import.close);
      await importAll(import);
      final app = ScreenOneDatabase.open(file);
      addTearDown(app.close);

      final count = app.catalogItems.id.count();
      final watched = (app.selectOnly(
        app.catalogItems,
      )..addColumns([count])).map((row) => row.read(count)).watchSingle();
      final seen = <int?>[];
      final subscription = watched.listen(seen.add);
      addTearDown(subscription.cancel);
      await pumpUntil(() => seen.isNotEmpty);

      final refresh = await beginImport(import);
      await refresh.addMovies(Stream.fromIterable(movies.take(1)));
      expect(await CatalogStore(app).movies(source), hasLength(movies.length));
      await refresh.commit();

      app.catalogChanged();
      await pumpUntil(() => seen.length > 1);
      expect(seen, [
        channels.length + movies.length + series.length,
        channels.length + 1 + series.length,
      ]);
    });

    test('is in write-ahead log mode', () async {
      final database = ScreenOneDatabase.openHere(file);
      addTearDown(database.close);

      final row = await database
          .customSelect('PRAGMA journal_mode')
          .getSingle();

      expect(row.read<String>('journal_mode'), 'wal');
    });
  });
}

/// Lets the event loop run until [done] holds, for 5 s at most.
Future<void> pumpUntil(bool Function() done) async {
  final stopwatch = Stopwatch()..start();
  while (!done()) {
    if (stopwatch.elapsed > const Duration(seconds: 5)) {
      fail('Waited 5 s in vain.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

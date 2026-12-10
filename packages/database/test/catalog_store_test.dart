import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:test/test.dart';

import 'support/catalog.dart';

void main() {
  const unknown = SourceId('unknown');
  late ScreenOneDatabase database;
  late CatalogStore store;

  setUp(() async {
    database = ScreenOneDatabase.inMemory();
    store = CatalogStore(database);
    await importAll(database);
  });
  tearDown(() => database.close());

  List<String> namesOf(List<CatalogEntry> entries) => [
    for (final entry in entries) entry.name,
  ];

  group('categories', () {
    test("come in the provider's order, with their size", () async {
      final result = await store.categories(source, CatalogKind.live);

      expect(result, [
        (category: categories[0], count: 2),
        (category: categories[1], count: 1),
      ]);
    });

    test('are empty for an unknown source', () async {
      expect(await store.categories(unknown, CatalogKind.live), isEmpty);
    });
  });

  group('imports', () {
    test('say when each part was imported, even empty', () async {
      final later = now.add(const Duration(hours: 1));
      final refresh = await beginImport(database, time: later);
      await refresh.addSeries(const Stream.empty());
      await refresh.commit();

      expect(await store.importedAt(source), {
        CatalogKind.live: now,
        CatalogKind.movie: now,
        CatalogKind.series: later,
      });
    });

    test('miss the parts never imported', () async {
      const other = SourceId('other');
      final first = await beginImport(database, of: other);
      await first.addLiveChannels(Stream.fromIterable(channels));
      await first.commit();

      expect(await store.importedAt(other), {CatalogKind.live: now});
      expect(await store.importedAt(unknown), isEmpty);
    });
  });

  group('live channels', () {
    test("come in the provider's order, page by page", () async {
      expect(await store.liveChannels(source), channels);
      expect(namesOf(await store.liveChannels(source, offset: 1, limit: 1)), [
        'FR| France 2',
      ]);
      expect(await store.liveChannels(source, offset: 3), isEmpty);
    });

    test('can be those of one category', () async {
      expect(namesOf(await store.liveChannels(source, categoryId: '1')), [
        'FR| TF1 HD',
        'FR| France 2',
      ]);
      expect(
        namesOf(await store.liveChannels(source, categoryId: '1', offset: 1)),
        ['FR| France 2'],
      );
    });

    test('are empty for an unknown source, or a part never imported', () async {
      expect(await store.liveChannels(unknown), isEmpty);
      expect(await store.liveChannels(unknown, categoryId: '1'), isEmpty);

      final import = await beginImport(database, of: const SourceId('new'));
      await import.addMovies(Stream.fromIterable(movies));
      await import.commit();
      expect(await store.liveChannels(const SourceId('new')), isEmpty);
    });
  });

  group('movies', () {
    test('come last added first, undated ones at the end', () async {
      expect(namesOf(await store.movies(source)), [
        'Élève modèle',
        'Spider-Man',
        'Dune (2021)',
        'The Spider Story',
      ]);
      expect(namesOf(await store.movies(source, offset: 1, limit: 2)), [
        'Spider-Man',
        'Dune (2021)',
      ]);
    });

    test('can be those of one category', () async {
      expect(namesOf(await store.movies(source, categoryId: '10')), [
        'Élève modèle',
        'Dune (2021)',
      ]);
    });

    test('are read back as they were given', () async {
      final movie = (await store.movies(source, categoryId: '10')).last;

      expect(movie, movies.first);
    });

    test('are empty for an unknown source', () async {
      expect(await store.movies(unknown), isEmpty);
    });
  });

  group('series', () {
    test('come last updated first', () async {
      expect(namesOf(await store.series(source)), [
        'Les Revenants',
        'Spider Tales',
      ]);
      expect(namesOf(await store.series(source, categoryId: '20', limit: 1)), [
        'Les Revenants',
      ]);
    });

    test('are read back as they were given, without their plot', () async {
      final given = series.first.copyWith(plot: 'Comes with the details.');
      final import = await beginImport(database);
      await import.addSeries(Stream.fromIterable([given]));
      await import.commit();

      expect(await store.series(source), [given.copyWith(plot: null)]);
    });
  });

  group('one entry', () {
    test('is found by its kind and identifier', () async {
      expect(await store.entry(source, CatalogKind.live, 101), channels.first);
      expect(await store.entry(source, CatalogKind.movie, 201), movies.first);
      expect(await store.entry(source, CatalogKind.series, 302), series.last);
    });

    test('is null when the catalog does not hold it', () async {
      expect(await store.entry(source, CatalogKind.movie, 101), isNull);
      expect(await store.entry(source, CatalogKind.movie, 999), isNull);
      expect(await store.entry(unknown, CatalogKind.movie, 201), isNull);
    });
  });

  group('search', () {
    Future<List<String>> found(
      String text, {
      CatalogKind kind = CatalogKind.movie,
      int limit = 50,
    }) async =>
        namesOf(await store.search(source, text, kind: kind, limit: limit));

    test('ignores accents and case', () async {
      expect(await found('ELEVE'), ['Élève modèle']);
      expect(await found('équipe', kind: CatalogKind.live), ['FR| Équipe 21']);
      expect(await found('equipe', kind: CatalogKind.live), ['FR| Équipe 21']);
    });

    test('takes the last word as it is being typed', () async {
      expect(await found('dun'), ['Dune (2021)']);
      expect(await found('elève mod'), ['Élève modèle']);
    });

    test('needs every word', () async {
      expect(await found('spider story'), ['The Spider Story']);
      expect(await found('spider dune'), isEmpty);
    });

    test('puts the best matches first', () async {
      expect(await found('spider'), ['Spider-Man', 'The Spider Story']);
    });

    test('gives the matches of a letter or two at once', () async {
      expect(await found('s'), ['The Spider Story', 'Spider-Man']);
      expect(await found('d', limit: 1), ['Dune (2021)']);
    });

    test('looks only in the part asked', () async {
      expect(await found('spider', kind: CatalogKind.series), ['Spider Tales']);
      expect(await found('tf1', kind: CatalogKind.live), ['FR| TF1 HD']);
      expect(await found('tf1'), isEmpty);
    });

    test('gives full entries', () async {
      final [entry] = await store.search(source, 'tf1', kind: CatalogKind.live);

      expect(entry, channels.first);
    });

    test('gives nothing for a text without words', () async {
      expect(await found(' - '), isEmpty);
      expect(await found(''), isEmpty);
    });

    test('takes search syntax as plain words', () async {
      expect(await found('"dune" OR *'), isEmpty);
      expect(await found('NEAR(dune)'), isEmpty);
      expect(await found('dune AND'), isEmpty);
    });

    test('gives nothing for an unknown source', () async {
      expect(
        await store.search(unknown, 'dune', kind: CatalogKind.movie),
        isEmpty,
      );
    });
  });
}

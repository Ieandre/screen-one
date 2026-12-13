import 'dart:async';
import 'dart:io';

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';

/// The job of grouping again the versions of the movies and series of
/// [source] kept in the database [file], for `Isolate.run`: a function
/// made here carries the path and the source only.
FutureOr<void> Function() groupStoredWorksJob(File file, SourceId source) =>
    () => groupStoredWorks(file, source);

/// Groups the versions of the movies and series of [source] kept in the
/// database [file] into works, as the import does (`downloadCatalog`): for
/// a catalog imported before the works existed. Heavy work: run on another
/// isolate.
Future<void> groupStoredWorks(File file, SourceId source) async {
  final database = ScreenOneDatabase.openHere(file);
  try {
    await groupWorksOf(database, source);
  } finally {
    await database.close();
  }
}

/// Groups the versions of the movies and series of [source] kept in
/// [database] into works.
Future<void> groupWorksOf(ScreenOneDatabase database, SourceId source) async {
  final catalog = CatalogStore(database);
  final works = WorkStore(database);
  Future<List<T>> all<T>(
    Future<List<T>> Function({int offset, int limit}) page,
  ) async {
    final entries = <T>[];
    while (true) {
      final some = await page(offset: entries.length, limit: _page);
      entries.addAll(some);
      if (some.length < _page) return entries;
    }
  }

  Future<Map<String, String>> namesOf(CatalogKind kind) async => {
    for (final (:category, count: _) in await catalog.categories(source, kind))
      category.id: category.name,
  };

  final movies = await all(
    ({offset = 0, limit = _page}) =>
        catalog.movies(source, offset: offset, limit: limit),
  );
  await works.replace(
    source,
    CatalogKind.movie,
    groupMovies(movies, await namesOf(CatalogKind.movie)),
  );
  final series = await all(
    ({offset = 0, limit = _page}) =>
        catalog.series(source, offset: offset, limit: limit),
  );
  await works.replace(
    source,
    CatalogKind.series,
    groupSeries(series, await namesOf(CatalogKind.series)),
  );
}

/// How many entries are read at a time.
const int _page = 5000;

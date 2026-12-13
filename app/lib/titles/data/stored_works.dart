import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';

/// The job of grouping again the versions of the movies and series of
/// [source] kept in the database [file], for `Isolate.run`: a function
/// made here carries the path, the source and the port only. How far it
/// is, from 0 to 1, is sent to [progress] as it goes.
FutureOr<void> Function() groupStoredWorksJob(
  File file,
  SourceId source,
  SendPort progress,
) =>
    () => groupStoredWorks(file, source, progress: progress.send);

/// Groups the versions of the movies and series of [source] kept in the
/// database [file] into works, as the import does (`downloadCatalog`): for
/// a catalog imported before the works existed. Heavy work: run on another
/// isolate.
Future<void> groupStoredWorks(
  File file,
  SourceId source, {
  void Function(double done)? progress,
}) async {
  final database = ScreenOneDatabase.openHere(file);
  try {
    await groupWorksOf(database, source, progress: progress);
  } finally {
    await database.close();
  }
}

/// Groups the versions of the movies and series of [source] kept in
/// [database] into works.
///
/// [progress] is told how far it is, from 0 to 1: each entry is read, then
/// written within its work, and counts as much each time. The number of
/// entries comes from their categories: the progress is near, and kept
/// between 0 and 1.
Future<void> groupWorksOf(
  ScreenOneDatabase database,
  SourceId source, {
  void Function(double done)? progress,
}) async {
  final catalog = CatalogStore(database);
  final works = WorkStore(database);
  final categories = {
    for (final kind in [CatalogKind.movie, CatalogKind.series])
      kind: await catalog.categories(source, kind),
  };
  final entries = categories.values
      .expand((some) => some)
      .fold(0, (sum, category) => sum + category.count);
  var done = 0;
  void tell(int more) {
    done += more;
    if (entries > 0) progress?.call(min(1, done / (2 * entries)));
  }

  Future<List<T>> all<T>(
    Future<List<T>> Function({int offset, int limit}) page,
  ) async {
    final read = <T>[];
    while (true) {
      final some = await page(offset: read.length, limit: _page);
      read.addAll(some);
      tell(some.length);
      if (some.length < _page) return read;
    }
  }

  Map<String, String> namesOf(CatalogKind kind) => {
    for (final (:category, count: _) in categories[kind]!)
      category.id: category.name,
  };

  /// Writes [grouped], made of [read] entries: they count again as the
  /// works are written.
  Future<void> write(CatalogKind kind, List<Work> grouped, int read) {
    var told = 0;
    return works.replace(
      source,
      kind,
      grouped,
      written: (written) {
        final now = read * written ~/ grouped.length;
        tell(now - told);
        told = now;
      },
    );
  }

  final movies = await all(
    ({offset = 0, limit = _page}) =>
        catalog.movies(source, offset: offset, limit: limit),
  );
  await write(
    CatalogKind.movie,
    groupMovies(movies, namesOf(CatalogKind.movie)),
    movies.length,
  );
  final series = await all(
    ({offset = 0, limit = _page}) =>
        catalog.series(source, offset: offset, limit: limit),
  );
  await write(
    CatalogKind.series,
    groupSeries(series, namesOf(CatalogKind.series)),
    series.length,
  );
  progress?.call(1);
}

/// How many entries are read at a time.
const int _page = 5000;

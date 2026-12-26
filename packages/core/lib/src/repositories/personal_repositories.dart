import 'package:screen_one_core/src/catalog/catalog_entries.dart';
import 'package:screen_one_core/src/sources/xtream_source.dart';
import 'package:screen_one_core/src/titles/watching.dart';
import 'package:screen_one_core/src/titles/work.dart';

/// How far each movie and episode has been watched, for each source.
abstract interface class WatchRepository {
  /// Keeps [progress], in place of the progress of the same movie or
  /// episode.
  Future<void> save(SourceId source, WatchProgress progress);

  /// The progress of [key], if it was ever watched.
  Future<WatchProgress?> progress(SourceId source, WatchKey key);

  /// The progress of every episode of the work [work] (of the movie
  /// itself for a movie), by season then episode.
  Future<List<WatchProgress>> ofWork(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
  );

  /// The last progress of each work, the most recent first: what can be
  /// resumed.
  Future<List<WatchProgress>> latest(SourceId source, {int limit = 20});
}

/// A work in My list.
typedef MyListEntry = ({CatalogKind kind, WorkKey work, DateTime addedAt});

/// « Ma liste » of each source: the works added with + on their page.
abstract interface class MyListRepository {
  /// Adds the work [work] of [kind], [at] that time.
  Future<void> add(
    SourceId source,
    CatalogKind kind,
    WorkKey work, {
    required DateTime at,
  });

  /// Removes the work [work] of [kind], [at] that time.
  Future<void> remove(
    SourceId source,
    CatalogKind kind,
    WorkKey work, {
    required DateTime at,
  });

  /// Whether the work [work] of [kind] is in the list.
  Future<bool> contains(SourceId source, CatalogKind kind, WorkKey work);

  /// The works of the list, of [kind] when given, the last added first.
  Future<List<MyListEntry>> entries(SourceId source, {CatalogKind? kind});
}

/// What the user chose for each work: its version, the delay of its
/// subtitles, those found online.
abstract interface class TitleChoiceRepository {
  /// The choices made for the work [work] of [kind], if any.
  Future<TitleChoice?> choice(SourceId source, CatalogKind kind, WorkKey work);

  /// Keeps [version] as the chosen version of the work [work].
  Future<void> chooseVersion(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    int version, {
    required DateTime at,
  });

  /// Keeps [delay] as the delay of the subtitles of the work [work].
  Future<void> delaySubtitles(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    Duration delay, {
    required DateTime at,
  });

  /// Keeps [subtitles] as those shown for the work [work]; null for those of
  /// the video, or none.
  Future<void> chooseOnlineSubtitles(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    OnlineSubtitleChoice? subtitles, {
    required DateTime at,
  });
}

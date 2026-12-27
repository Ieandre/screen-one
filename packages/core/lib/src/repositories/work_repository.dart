import 'package:screen_one_core/src/catalog/catalog_entries.dart';
import 'package:screen_one_core/src/metadata/title_metadata.dart';
import 'package:screen_one_core/src/profiles/age_rating.dart';
import 'package:screen_one_core/src/sources/xtream_source.dart';
import 'package:screen_one_core/src/titles/genre.dart';
import 'package:screen_one_core/src/titles/watching.dart';
import 'package:screen_one_core/src/titles/work.dart';
import 'package:screen_one_core/src/titles/work_filter.dart';

/// The orders the works of the catalog can be read in.
enum WorkOrder {
  /// The last added first: « Nouveautés ».
  added,

  /// The most popular first, as the metadata source measures it; the works
  /// not matched yet come last.
  popular,

  /// The most recent first, by release date or year.
  released,

  /// The best rated first; the ratings under 50 votes come last
  /// (DECISIONS.md, point 6).
  rating,

  /// From A to Z, accents ignored.
  title,
}

/// The movies and the series of the catalog, grouped into works (one work
/// for all the versions of a title), as stored on the device.
///
/// Works the provider names differently (« Les Soprano », « The Sopranos »)
/// share one page once they are matched with the same title of the metadata
/// source: one of them shows, with the versions and the languages of all.
/// What is asked by the key of any of them answers for their page.
///
/// There can be tens of thousands of works: they are always read a page at
/// a time.
abstract interface class WorkRepository {
  /// Replaces the works of [kind] of [source] with [works], at import. What
  /// was kept about them (matches, progress, My list) is kept by their key.
  Future<void> replace(SourceId source, CatalogKind kind, List<Work> works);

  /// A page of the works of [kind], in [order]: those held by a list in one
  /// of [languages] (all of them when empty), of [genre] when given, that
  /// [filter] keeps, with their metadata in [metadata]; for a child's
  /// profile, only those [ages] lets show.
  Future<List<CatalogTitle>> titles(
    SourceId source,
    CatalogKind kind, {
    required Set<String> languages,
    required MetadataLanguage metadata,
    WorkOrder order = WorkOrder.added,
    Genre? genre,
    WorkFilter filter = const WorkFilter(),
    int offset = 0,
    int limit = 40,
    AgeLimit? ages,
  });

  /// The works of [kind] with the keys [keys], in that order, once each
  /// when they share a page; the keys that left the catalog, or that [ages]
  /// does not let show, are skipped.
  Future<List<CatalogTitle>> titlesOf(
    SourceId source,
    CatalogKind kind,
    List<WorkKey> keys, {
    required MetadataLanguage metadata,
    AgeLimit? ages,
  });

  /// The works of [kind] whose title key is one of [titleKeys], held by a
  /// list in one of [languages] (all when empty), and that [ages] lets
  /// show when given: to find in the catalog the titles of a list of the
  /// metadata source.
  Future<List<CatalogTitle>> titled(
    SourceId source,
    CatalogKind kind,
    Set<String> titleKeys, {
    required Set<String> languages,
    required MetadataLanguage metadata,
    AgeLimit? ages,
  });

  /// Works of [kind] held by a list in one of [languages] (all when empty)
  /// that were never matched with the metadata source, the last added
  /// first: what is left to match.
  Future<List<Work>> unmatched(
    SourceId source,
    CatalogKind kind, {
    required Set<String> languages,
    int limit = 50,
  });

  /// Those of [keys] that were never matched with the metadata source, the
  /// last added first.
  Future<List<Work>> unmatchedAmong(
    SourceId source,
    CatalogKind kind,
    List<WorkKey> keys,
  );

  /// The work that holds [version] (its provider identifier), among those
  /// that share the page of [work]: the one a match found by that version is
  /// about. [work] when none holds it.
  Future<WorkKey> holding(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    int version,
  );
}

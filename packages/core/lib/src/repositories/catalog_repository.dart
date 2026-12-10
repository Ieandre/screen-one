import 'package:screen_one_core/src/catalog/catalog_entries.dart';
import 'package:screen_one_core/src/sources/xtream_source.dart';

/// A category with its number of titles, counted at import.
typedef CategoryCount = ({CatalogCategory category, int count});

/// The catalog of the sources, as stored on the device.
///
/// The catalog can hold hundreds of thousands of titles: it is always read
/// a page at a time, never whole (DECISIONS.md, point 9).
abstract interface class CatalogRepository {
  /// The categories of [kind], in the provider's order, with their number
  /// of titles.
  Future<List<CategoryCount>> categories(SourceId source, CatalogKind kind);

  /// A page of live channels, in the provider's order, of a category or of
  /// all of them.
  Future<List<LiveEntry>> liveChannels(
    SourceId source, {
    String? categoryId,
    int offset = 0,
    int limit = 100,
  });

  /// A page of movies, the last added first, of a category or of all of
  /// them.
  Future<List<MovieEntry>> movies(
    SourceId source, {
    String? categoryId,
    int offset = 0,
    int limit = 60,
  });

  /// A page of series, the last updated first, of a category or of all of
  /// them.
  Future<List<SeriesEntry>> series(
    SourceId source, {
    String? categoryId,
    int offset = 0,
    int limit = 60,
  });

  /// The entry of [kind] with the provider's identifier [id], if the
  /// catalog still holds it.
  Future<CatalogEntry?> entry(SourceId source, CatalogKind kind, int id);

  /// When each part of the catalog of [source] was last imported, even
  /// empty. A part never imported is missing.
  Future<Map<CatalogKind, DateTime>> importedAt(SourceId source);

  /// The entries of [kind] whose name holds every word of [text], as typed:
  /// accents and case are ignored, and the last word may be incomplete. The
  /// best matches come first.
  ///
  /// One part of the catalog at a time: the search screen shows each part
  /// in its own row.
  Future<List<CatalogEntry>> search(
    SourceId source,
    String text, {
    required CatalogKind kind,
    int limit = 50,
  });
}

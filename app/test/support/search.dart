import 'package:screen_one/search/data/search_engine.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// « Recherches récentes », kept in memory.
final class MemoryRecentSearches implements RecentSearchesRepository {
  /// The searches kept, the last first.
  final List<RecentSearch> kept = [];

  @override
  Future<List<RecentSearch>> recent() async => [...kept];

  @override
  Future<void> searched(String query, {required DateTime at}) async {
    kept
      ..removeWhere((search) => search.query == query)
      ..insert(0, (query: query, searchedAt: at));
  }
}

/// The search of the device, that finds what it is told for each word
/// typed, joined: [answers].
final class ScriptedSearch implements SearchBackend {
  /// What each query finds, by its letters joined: « lesvoisins ».
  final Map<String, LocalFindings Function(SearchText query)> answers = {};

  /// The queries asked, joined.
  final List<String> asked = [];

  /// How many times the search was prepared.
  int prepared = 0;

  /// Whether it was closed.
  bool closed = false;

  @override
  Future<LocalFindings?> find(SearchRequest request) async {
    final query = request.query;
    asked.add(query.joined);
    return answers[query.joined]?.call(query) ?? LocalFindings(query: query);
  }

  @override
  Future<void> prepare(SearchRequest request) async => prepared++;

  @override
  Future<void> close() async => closed = true;
}

/// The titles of the catalog matched with the metadata source: [kept].
final class MatchedTitles implements TitleSearchRepository {
  /// The titles of the catalog, each with its match.
  final List<CatalogTitle> kept = [];

  /// The identifiers of the metadata source asked about, by kind.
  final List<(CatalogKind, Set<int>)> asked = [];

  @override
  Future<List<CatalogTitle>> matched(
    SourceId source,
    CatalogKind kind,
    Set<int> ids, {
    required Set<String> languages,
    required MetadataLanguage metadata,
  }) async {
    asked.add((kind, ids));
    return [
      for (final title in kept)
        if (title.work.kind == kind && ids.contains(title.metadata?.id)) title,
    ];
  }

  @override
  Future<List<TitleCandidate>> find(
    SourceId source,
    CatalogKind kind,
    TitleQuery query, {
    required Set<String> languages,
    required MetadataLanguage metadata,
    int limit = 40,
  }) async => const [];

  @override
  Future<Map<int, CatalogTitle>> titles(
    SourceId source,
    CatalogKind kind,
    List<int> ids, {
    required MetadataLanguage metadata,
  }) async => const {};

  @override
  Future<List<String>> vocabulary() async => const [];
}

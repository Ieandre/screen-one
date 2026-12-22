import 'dart:async';

import 'package:screen_one/search/data/search_engine.dart';
import 'package:screen_one/search/data/voice_input.dart';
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

  /// Where each was looked for.
  final List<SearchScope> scopes = [];

  /// How many times the search was prepared.
  int prepared = 0;

  /// Whether it was closed.
  bool closed = false;

  @override
  Future<LocalFindings?> find(SearchRequest request) async {
    final query = request.query;
    asked.add(query.joined);
    scopes.add(request.scope);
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

  /// The age limits they were asked with.
  final List<AgeLimit?> agesAsked = [];

  @override
  Future<List<CatalogTitle>> matched(
    SourceId source,
    CatalogKind kind,
    Set<int> ids, {
    required Set<String> languages,
    required MetadataLanguage metadata,
    AgeLimit? ages,
  }) async {
    asked.add((kind, ids));
    agesAsked.add(ages);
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
    AgeLimit? ages,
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

/// A device that listens, or not: the test says what is heard, in [voice].
final class FakeVoice implements VoiceInput {
  /// It listens when [available].
  new({this.available = true});

  /// Whether it can listen.
  final bool available;

  /// The language of each time it listened.
  final List<String> asked = [];

  /// What is heard now; closed once the viewer has spoken.
  late StreamController<VoiceEvent> voice;

  /// It is listening.
  bool get listening => asked.isNotEmpty && voice.hasListener;

  /// The viewer says [words], then stops speaking.
  void say(String words) {
    voice.add(VoiceWords(words));
    unawaited(voice.close());
  }

  @override
  Future<bool> isAvailable() async => available;

  @override
  Stream<VoiceEvent> listen({required String language}) {
    asked.add(language);
    voice = StreamController();
    return voice.stream;
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart' show immutable;
import 'package:logging/logging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/home/state/home_rows.dart';
import 'package:screen_one/live/state/guide_focus.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/read_once.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/search/data/people_search.dart';
import 'package:screen_one/search/data/search_engine.dart';
import 'package:screen_one/search/data/search_worker.dart';
import 'package:screen_one/titles/state/catalog_rows.dart';
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one/titles/state/title_upkeep.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'search_session.g.dart';

final _log = Logger('SearchSession');

/// Characters typed at most: longer, no title answers anyway.
const searchQueryLength = 30;

/// The search of what the device holds, on an isolate of its own, started
/// the first time the search is shown.
@Riverpod(keepAlive: true)
Future<SearchBackend> searchBackend(Ref ref) async {
  final worker = await SearchWorker.start(
    await ref.watch(databaseFileProvider.future),
  );
  ref.onDispose(() => unawaited(worker.close()));
  return worker;
}

/// The search of the actors and directors.
@Riverpod(keepAlive: true)
Future<PeopleSearch> peopleSearch(Ref ref) async => PeopleSearch(
  ref.watch(metadataServiceProvider),
  await ref.watch(titleSearchRepositoryProvider.future),
);

/// « Recherches récentes », the last first.
@riverpod
Future<List<RecentSearch>> recentSearches(Ref ref) async =>
    await (await ref.watch(recentSearchesRepositoryProvider.future)).recent();

/// « Tendances », before anything is typed: the trends of the week that
/// the catalog holds, a movie then a series.
@riverpod
Future<List<RowTitle>> searchTrends(Ref ref) async {
  final movies = ref.watch(trendingTitlesProvider(CatalogKind.movie).future);
  final series = ref.watch(trendingTitlesProvider(CatalogKind.series).future);
  return alternate([await movies, await series])
      .take(catalogRowLength)
      .toList();
}

/// What the search found for what is typed.
@immutable
final class SearchResults {
  /// What [typed] found: [findings] on the device, once known, and
  /// [people].
  const new({this.typed = '', this.findings, this.people = const []});

  /// What was typed, as it was.
  final String typed;

  /// What the device holds that answers; null until known.
  final LocalFindings? findings;

  /// The actors and directors that answer.
  final List<PersonFound> people;

  /// Something was typed.
  bool get hasQuery => SearchText(typed).joined.isNotEmpty;
}

/// How the search was last opened: from the TV guide, or from the menu, and
/// how many times it was from the guide.
typedef SearchOpened = ({bool fromGuide, int times});

/// Where the search was opened from. From the TV guide, it starts over, the
/// live channels come before the films and series, and Back goes back to the
/// guide.
@Riverpod(keepAlive: true)
class SearchOpening extends _$SearchOpening {
  @override
  SearchOpened build() => (fromGuide: false, times: 0);

  /// Opened from the TV guide: nothing is typed yet.
  void fromGuide() {
    ref.read(searchSessionProvider.notifier).clear();
    state = (fromGuide: true, times: state.times + 1);
  }

  /// Opened from the menu: as it was left.
  void fromMenu() => state = (fromGuide: false, times: state.times);
}

/// The search, while the app runs: what was typed, and what it found.
///
/// The device is searched at each letter; the people, on the metadata
/// source, once typing pauses. A search overtaken by a later one is
/// dropped.
@Riverpod(keepAlive: true)
class SearchSession extends _$SearchSession {
  /// How long typing pauses before the people are looked for.
  static const peoplePause = Duration(milliseconds: 400);

  var _asked = 0;
  Timer? _peopleWait;

  @override
  SearchResults build() {
    ref.onDispose(() => _peopleWait?.cancel());
    return const SearchResults();
  }

  /// Forgets what was typed, and what it found.
  void clear() {
    _asked++;
    _peopleWait?.cancel();
    state = const SearchResults();
  }

  /// Reads ahead what the search keeps in memory, before the first letter;
  /// [countryName] names a country in the language of the interface.
  Future<void> prepare({
    required String Function(String code) countryName,
  }) async {
    final backend = await ref.read(searchBackendProvider.future);
    final scope = await _scope(countryName);
    if (!ref.mounted) return;
    try {
      await backend.prepare(_request(SearchText(''), scope));
    } on SearchStopped catch (error) {
      _log.warning('The search could not prepare: $error');
    }
  }

  /// Searches [typed]; [countryName] names a country in the language of
  /// the interface.
  Future<void> search(
    String typed, {
    required String Function(String code) countryName,
  }) async {
    final asked = ++_asked;
    _peopleWait?.cancel();
    final query = SearchText(typed);
    if (query.isEmpty) {
      state = SearchResults(typed: typed);
      return;
    }
    // The people already found that still answer stay, until the metadata
    // source is asked again.
    state = SearchResults(
      typed: typed,
      findings: state.findings,
      people: _stillAnswering(query, state.people),
    );
    final backend = await ref.read(searchBackendProvider.future);
    final scope = await _scope(countryName);
    if (asked != _asked || !ref.mounted) return;
    final LocalFindings? findings;
    try {
      findings = await backend.find(_request(query, scope));
    } on SearchStopped catch (error) {
      _log.warning('The search failed: $error');
      return;
    }
    if (findings == null || asked != _asked || !ref.mounted) return;
    state = SearchResults(
      typed: typed,
      findings: findings,
      people: state.people,
    );
    _peopleWait = Timer(
      peoplePause,
      () => unawaited(_findPeople(asked, query, typed, scope)),
    );
  }

  Future<void> _findPeople(
    int asked,
    SearchText query,
    String typed,
    SearchScope scope,
  ) async {
    final search = await ref.read(peopleSearchProvider.future);
    final people = await search.find(query, typed, scope);
    if (asked != _asked || !ref.mounted) return;
    state = SearchResults(
      typed: state.typed,
      findings: state.findings,
      people: people,
    );
  }

  static List<PersonFound> _stillAnswering(
    SearchText query,
    List<PersonFound> people,
  ) => [
    for (final found in people)
      if (SearchScore.of(query, SearchText(found.person.name), typos: true)
          case final score when score > 0)
        (
          person: found.person,
          roles: found.roles,
          films: found.films,
          series: found.series,
          score: score,
        ),
  ];

  SearchRequest _request(SearchText query, SearchScope scope) =>
      (query: query, scope: scope, revision: ref.read(catalogRevisionProvider));

  Future<SearchScope> _scope(String Function(String code) countryName) async {
    final source = (await ref.once(titleSourceProvider.future))?.id;
    final counts = await ref.once(liveCountryCountsProvider.future);
    final access = await ref.once(channelAccessProvider.future);
    return SearchScope(
      now: ref.read(clockProvider).now(),
      source: source,
      languages: {
        for (final kind in [CatalogKind.movie, CatalogKind.series])
          kind: await ref.once(shownLanguagesProvider(kind).future),
      },
      metadata: ref.read(metadataLanguageProvider),
      numbers: await ref.once(myNumbersProvider.future),
      countries: await ref.once(liveCountriesProvider.future),
      countryNames: {for (final code in counts.keys) code: countryName(code)},
      countryChannels: counts,
      ages: await ref.once(ageLimitProvider.future),
      kidsOnly: access == ChannelAccess.kidsOnly,
    );
  }

  /// Keeps [typed] among « Recherches récentes »: a result of it was
  /// opened.
  Future<void> keep(String typed) async {
    final recent = await ref.read(recentSearchesRepositoryProvider.future);
    await recent.searched(typed, at: ref.read(clockProvider).now());
    if (ref.mounted) ref.invalidate(recentSearchesProvider);
  }

  /// The list of channels to watch [channel] in: « Mes chaînes » when it
  /// is one of them, else its genre in its country, which the guide then
  /// visits if it is not shown.
  Future<LiveList> listOf(SortedChannel channel) async {
    final numbers = await ref.once(myNumbersProvider.future);
    if (numbers.containsKey(channel.key)) return const MineList();
    final shown = await ref.once(liveCountriesProvider.future);
    final visit = ref.read(countryVisitProvider.notifier);
    if (shown.contains(channel.country)) {
      if (ref.read(countryVisitProvider) != null) visit.end();
    } else {
      visit.start(channel.country);
    }
    // The events of tonight hold only the matches to come: the subgroup of
    // the channel holds it, whatever it shows.
    if (channel.genre != ChannelGenre.events) return GenreList(channel.genre);
    return switch (channel.subgroup) {
      final subgroup? => GenreList.subgroup(channel.genre, subgroup),
      null => GenreList.others(channel.genre),
    };
  }

  /// Sets the TV guide on [program], on its channel, at its time: a
  /// programme of tonight still to come.
  Future<void> showInGuide(TonightProgram program) async {
    final list = await listOf(program.channel);
    final channels = await ref.once(liveChannelsProvider(list).future);
    if (!ref.mounted) return;
    final row = channels.indexWhere(
      (live) => live.channel.key == program.channel.key,
    );
    ref
        .read(guideNavigatorProvider.notifier)
        .showAt(
          list,
          row < 0 ? 0 : row,
          rows: channels.length,
          at: program.start,
        );
  }

  /// Sets the TV guide on the visit of [country].
  Future<void> visit(String country) =>
      ref.read(guideNavigatorProvider.notifier).visit(country);
}

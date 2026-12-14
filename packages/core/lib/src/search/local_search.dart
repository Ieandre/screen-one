import 'package:freezed_annotation/freezed_annotation.dart' show immutable;
import 'package:screen_one_core/src/catalog/catalog_entries.dart';
import 'package:screen_one_core/src/channels/sorted_channel.dart';
import 'package:screen_one_core/src/metadata/title_metadata.dart';
import 'package:screen_one_core/src/profiles/age_rating.dart';
import 'package:screen_one_core/src/repositories/title_search_repository.dart';
import 'package:screen_one_core/src/search/live_search.dart';
import 'package:screen_one_core/src/search/search_score.dart';
import 'package:screen_one_core/src/search/search_text.dart';
import 'package:screen_one_core/src/search/search_vocabulary.dart';
import 'package:screen_one_core/src/search/title_search.dart';
import 'package:screen_one_core/src/sources/xtream_source.dart';

/// Where the search looks, besides what was typed.
@immutable
final class SearchScope {
  /// The search of the catalog of [source], if any, at [now].
  const new({
    required this.now,
    this.source,
    this.languages = const {},
    this.metadata = const MetadataLanguage(language: 'en', country: 'US'),
    this.numbers = const {},
    this.countries = const {},
    this.countryNames = const {},
    this.countryChannels = const {},
    this.ages,
    this.kidsOnly = false,
  });

  /// The time of the search: programmes on air, or to come tonight.
  final DateTime now;

  /// The source whose catalog is searched; none without a subscription.
  final SourceId? source;

  /// The languages of the movies and series shown, for each kind: all of
  /// them when there are none.
  final Map<CatalogKind, Set<String>> languages;

  /// The language of the metadata of the titles found.
  final MetadataLanguage metadata;

  /// The numbers of « Mes chaînes », by the key of the channel.
  final Map<String, int> numbers;

  /// The countries and regions shown.
  final Set<String> countries;

  /// The names of the countries and regions of the subscription, by their
  /// code, in the language of the interface.
  final Map<String, String> countryNames;

  /// How many channels each country or region has, by its code.
  final Map<String, int> countryChannels;

  /// For a child's profile, the movies and series it sees: those rated
  /// this allows.
  final AgeLimit? ages;

  /// For a child's profile up to 10: the channels of Jeunesse only, and
  /// their programmes; no country to visit.
  final bool kidsOnly;
}

/// What the search found on the device, row by row (`Recherche.dc.html`).
@immutable
final class LocalFindings {
  /// What [query] found; with typing errors when [typos].
  const new({
    required this.query,
    this.typos = false,
    this.films = const [],
    this.series = const [],
    this.channels = const [],
    this.programs = const [],
    this.countries = const [],
  });

  /// What was typed.
  final SearchText query;

  /// Found only once typing errors were allowed: nothing answered without.
  final bool typos;

  /// « Films ».
  final List<FoundTitle> films;

  /// « Séries ».
  final List<FoundTitle> series;

  /// « Chaînes ».
  final List<FoundChannel> channels;

  /// « Ce soir à la TV ».
  final List<FoundProgram> programs;

  /// « Pays et régions ».
  final List<FoundCountry> countries;

  /// Nothing found.
  bool get isEmpty =>
      films.isEmpty &&
      series.isEmpty &&
      channels.isEmpty &&
      programs.isEmpty &&
      countries.isEmpty;

  /// The score of the first result of each row that has some.
  Map<SearchGroup, int> get best => {
    if (films.isNotEmpty) SearchGroup.films: films.first.score,
    if (series.isNotEmpty) SearchGroup.series: series.first.score,
    if (channels.isNotEmpty) SearchGroup.channels: channels.first.score,
    if (programs.isNotEmpty) SearchGroup.programs: programs.first.score,
    if (countries.isNotEmpty) SearchGroup.countries: countries.first.score,
  };
}

/// The search of what the device holds: the movies and series, through
/// their index; the channels and the programmes of tonight, held in
/// memory while the search is in use; the countries.
///
/// Typing errors are allowed only when nothing answers without
/// (DECISIONS.md, point 6, « Tolérance »).
final class LocalSearch {
  /// The search of the titles of the index `titles`, with the help of the
  /// words of [vocabulary], read once, when first needed.
  new({
    required this._titles,
    required Future<SearchVocabulary> Function() vocabulary,
  }) : _readVocabulary = vocabulary;

  final TitleSearchRepository _titles;
  final Future<SearchVocabulary> Function() _readVocabulary;
  Future<SearchVocabulary>? _vocabulary;

  /// The words of the titles, read once.
  Future<SearchVocabulary> get vocabulary => _vocabulary ??= _readVocabulary();

  /// What [query] finds in [scope], among [channels] and [programs].
  Future<LocalFindings> find(
    SearchText query,
    SearchScope scope, {
    List<SearchChannel> channels = const [],
    List<TonightProgram> programs = const [],
  }) async {
    if (query.isEmpty) return LocalFindings(query: query);
    final (seen, aired) = scope.kidsOnly
        ? (
            [
              for (final entry in channels)
                if (entry.channel.genre == ChannelGenre.kids) entry,
            ],
            [
              for (final program in programs)
                if (program.channel.genre == ChannelGenre.kids) program,
            ],
          )
        : (channels, programs);
    final exact = await _run(query, scope, seen, aired, typos: false);
    if (!exact.isEmpty || query.joined.length < SearchScore.longQuery) {
      return exact;
    }
    return await _run(query, scope, seen, aired, typos: true);
  }

  Future<LocalFindings> _run(
    SearchText query,
    SearchScope scope,
    List<SearchChannel> channels,
    List<TonightProgram> programs, {
    required bool typos,
  }) async {
    final questions = titleQueriesFor(
      query,
      typos: typos,
      vocabulary: typos ? await vocabulary : null,
    );
    final inside = !typos && query.joined.length >= SearchScore.longQuery;
    Future<List<FoundTitle>> titles(CatalogKind kind) async {
      final source = scope.source;
      if (source == null) return const [];
      final found = <TitleCandidate>[];
      var ranked = const <RankedCandidate>[];
      // Enough titles answer better than what is left to ask: stop.
      bool enough(int ceiling) =>
          ranked.length >= searchRowLength && ranked.last.score > ceiling;
      Future<void> ask(TitleQuestion question) async {
        found.addAll(
          await _titles.find(
            source,
            kind,
            question.query,
            languages: scope.languages[kind] ?? const {},
            metadata: scope.metadata,
            ages: scope.ages,
          ),
        );
        ranked = rankTitles(query, found, typos: typos);
      }

      for (final question in questions) {
        if (enough(question.ceiling)) break;
        await ask(question);
      }
      if (inside && !enough(SearchScore.insideWord)) {
        if (insideQuestionFor(query, await vocabulary) case final question?) {
          await ask(question);
        }
      }
      final read = await _titles.titles(source, kind, [
        for (final (:candidate, score: _) in ranked) candidate.id,
      ], metadata: scope.metadata);
      return [
        for (final (:candidate, :score) in ranked)
          if (read[candidate.id] case final title?)
            (title: title, score: score),
      ];
    }

    return LocalFindings(
      query: query,
      typos: typos,
      films: await titles(CatalogKind.movie),
      series: await titles(CatalogKind.series),
      channels: rankChannels(
        query,
        channels,
        typos: typos,
        numbers: scope.numbers,
        countries: scope.countries,
      ),
      programs: rankPrograms(query, programs, typos: typos, now: scope.now),
      countries: scope.kidsOnly
          ? const []
          : rankCountries(
              query,
              scope.countryNames,
              typos: typos,
              shown: scope.countries,
              channels: scope.countryChannels,
            ),
    );
  }
}

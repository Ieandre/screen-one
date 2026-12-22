import 'package:freezed_annotation/freezed_annotation.dart' show immutable;
import 'package:screen_one_core/src/channels/sorted_channel.dart';
import 'package:screen_one_core/src/guide/guide_items.dart';
import 'package:screen_one_core/src/metadata/people.dart';
import 'package:screen_one_core/src/search/search_score.dart';
import 'package:screen_one_core/src/search/search_text.dart';
import 'package:screen_one_core/src/search/title_search.dart';

/// The rows of results, in the order they come when their best results
/// answer as well (`Recherche.dc.html`).
enum SearchGroup {
  /// « Films ».
  films,

  /// « Séries ».
  series,

  /// « Acteurs et réalisateurs ».
  people,

  /// « Chaînes ».
  channels,

  /// « Ce soir à la TV ».
  programs,

  /// « Pays et régions ».
  countries;

  /// Of the live channels, not of the films and series.
  bool get isLive => this == channels || this == programs || this == countries;
}

/// The rows that have results, the one whose first result answers best
/// first, then in the order of [SearchGroup]: [best] gives the score of
/// the first result of each row. With [liveFirst], for a search opened from
/// the TV guide, those of the live channels come before the others.
List<SearchGroup> orderSearchGroups(
  Map<SearchGroup, int> best, {
  bool liveFirst = false,
}) {
  return [
    for (final group in SearchGroup.values)
      if (best[group] case final score? when score > 0) group,
  ]..sort(
    (a, b) => liveFirst && a.isLive != b.isLive
        ? (a.isLive ? -1 : 1)
        : best[a] != best[b]
        ? best[b]!.compareTo(best[a]!)
        : a.index.compareTo(b.index),
  );
}

/// Letters typed from which programmes are looked for: fewer find too
/// many.
const programQueryLength = 3;

/// Letters typed from which countries are looked for.
const countryQueryLength = 2;

/// Countries shown at most.
const countriesShown = 4;

/// A channel, as the search compares it: its [name], read once.
@immutable
final class SearchChannel {
  /// [channel], read for the search.
  new(this.channel) : name = SearchText(channel.name);

  /// The channel.
  final SortedChannel channel;

  /// Its name, as the search compares it.
  final SearchText name;
}

/// A channel found, and how well it answers.
typedef FoundChannel = ({SortedChannel channel, int score});

/// [channels] that answer [query], the best first; [limit] at most.
///
/// The number of a channel of « Mes chaînes » finds it first. Between two
/// that answer as well: those of « Mes chaînes », by their number
/// ([numbers], by the key of the channel), then those of the countries
/// shown ([countries]), then the others, in their order. Adult channels
/// are never found.
List<FoundChannel> rankChannels(
  SearchText query,
  Iterable<SearchChannel> channels, {
  required bool typos,
  required Map<String, int> numbers,
  required Set<String> countries,
  int limit = searchRowLength,
}) {
  final joined = query.joined;
  final typedNumber = _digits.hasMatch(joined) ? int.tryParse(joined) : null;
  final found = <({FoundChannel found, int rank, int index})>[];
  var index = 0;
  for (final entry in channels) {
    final channel = entry.channel;
    if (channel.genre == ChannelGenre.adult) continue;
    final number = numbers[channel.key];
    var score = SearchScore.of(query, entry.name, typos: typos);
    if (typedNumber != null && number == typedNumber) {
      score = SearchScore.number;
    }
    if (score > 0) {
      found.add((
        found: (channel: channel, score: score),
        rank:
            number ??
            (countries.contains(channel.country) ? _shownCountry : _elsewhere),
        index: index,
      ));
    }
    index++;
  }
  found.sort(
    (a, b) => a.found.score != b.found.score
        ? b.found.score.compareTo(a.found.score)
        : a.rank != b.rank
        ? a.rank.compareTo(b.rank)
        : a.index.compareTo(b.index),
  );
  return [for (final entry in found.take(limit)) entry.found];
}

final _digits = RegExp(r'^[0-9]+$');

/// Channels of the countries shown come after those of « Mes chaînes »,
/// whatever their number.
const int _shownCountry = 1 << 30;
const int _elsewhere = _shownCountry + 1;

/// A programme of tonight on a channel (« Ce soir à la TV »): from the TV
/// guide, or the match an event channel announces.
@immutable
final class TonightProgram {
  /// The programme [title] on [channel], from [start] to [end]; the match
  /// of an event channel has the name of its [competition].
  new({
    required this.channel,
    required this.title,
    required this.start,
    this.end,
    this.competition,
    this.image,
  }) : name = SearchText(title),
       words = SearchText.ofWords([
         ...searchWords(title),
         if (competition != null) ...searchWords(competition),
       ]);

  /// The channel.
  final SortedChannel channel;

  /// The title of the programme, or the teams of the match.
  final String title;

  /// When it starts.
  final DateTime start;

  /// When it ends, if known.
  final DateTime? end;

  /// The competition of a match: « Ligue 1 ».
  final String? competition;

  /// Its picture, if the guide gives one.
  final Uri? image;

  /// Its title, as the search compares it.
  final SearchText name;

  /// The words that find it: its title, and its competition for a match.
  final SearchText words;

  /// On air at [now].
  bool isLiveAt(DateTime now) => !start.isAfter(now);
}

/// The programmes of tonight on [channel], from its [programs] in order:
/// those not over at [now] that start before [until], each title once.
/// None on a channel that shows the same thing all day (24/7) or for
/// adults; an event channel without a guide gives its match.
List<TonightProgram> tonightOf(
  SortedChannel channel,
  List<GuideProgram> programs, {
  required DateTime now,
  required DateTime until,
}) {
  if (channel.genre == ChannelGenre.nonStop ||
      channel.genre == ChannelGenre.adult) {
    return const [];
  }
  final event = channel.event;
  if (programs.isEmpty) {
    final start = event?.start;
    if (event == null || start == null || !start.isBefore(until)) {
      return const [];
    }
    if (event.end case final end? when !end.isAfter(now)) return const [];
    return [
      TonightProgram(
        channel: channel,
        title: event.title,
        start: start,
        end: event.end,
        competition: event.competition,
      ),
    ];
  }
  final seen = <String>{};
  final tonight = <TonightProgram>[];
  for (final (index, program) in programs.indexed) {
    final end =
        program.end ??
        (index + 1 < programs.length ? programs[index + 1].start : null);
    if (end != null && !end.isAfter(now)) continue;
    if (!program.start.isBefore(until)) break;
    if (!seen.add(program.title)) continue;
    tonight.add(
      TonightProgram(
        channel: channel,
        title: program.title,
        start: program.start,
        end: end,
        image: program.image,
      ),
    );
  }
  return tonight;
}

/// A programme found, and how well it answers.
typedef FoundProgram = ({TonightProgram program, int score});

/// [programs] that answer [query], from three letters: the best first,
/// then those on air at [now], then the soonest; [limit] at most.
List<FoundProgram> rankPrograms(
  SearchText query,
  Iterable<TonightProgram> programs, {
  required bool typos,
  required DateTime now,
  int limit = searchRowLength,
}) {
  if (query.joined.length < programQueryLength) return const [];
  final found = <FoundProgram>[];
  for (final program in programs) {
    final score = SearchScore.of(query, program.words, typos: typos);
    if (score > 0) found.add((program: program, score: score));
  }
  found.sort((a, b) {
    if (a.score != b.score) return b.score.compareTo(a.score);
    final live = (b.program.isLiveAt(now) ? 1 : 0).compareTo(
      a.program.isLiveAt(now) ? 1 : 0,
    );
    return live != 0 ? live : a.program.start.compareTo(b.program.start);
  });
  return found.take(limit).toList();
}

/// A country found, by its code, and how well it answers.
typedef FoundCountry = ({String country, int score});

/// The countries of [names] (their names, by their code) that answer
/// [query] at least by the inside of a word, from two letters: not those
/// already [shown]. The best first, then those with the most channels
/// ([channels]); [countriesShown] at most.
List<FoundCountry> rankCountries(
  SearchText query,
  Map<String, String> names, {
  required bool typos,
  required Set<String> shown,
  required Map<String, int> channels,
}) {
  if (query.joined.length < countryQueryLength) return const [];
  final found = <FoundCountry>[];
  for (final MapEntry(key: country, value: name) in names.entries) {
    if (shown.contains(country)) continue;
    final score = SearchScore.of(query, SearchText(name), typos: typos);
    if (score >= SearchScore.insideWord) {
      found.add((country: country, score: score));
    }
  }
  found.sort(
    (a, b) => a.score != b.score
        ? b.score.compareTo(a.score)
        : (channels[b.country] ?? 0) != (channels[a.country] ?? 0)
        ? (channels[b.country] ?? 0).compareTo(channels[a.country] ?? 0)
        : a.country.compareTo(b.country),
  );
  return found.take(countriesShown).toList();
}

/// A person found, the titles of the catalog they took part in, by their
/// count, and how well their name answers.
typedef FoundPerson = ({PersonSummary person, int titles, int score});

/// [people] that answer [query], each with how many titles of the catalog
/// they took part in ([titles], by their identifier): only those with at
/// least one. The best first, then those with the most titles; [limit] at
/// most.
List<FoundPerson> rankPeople(
  SearchText query,
  Iterable<PersonSummary> people, {
  required Map<int, int> titles,
  int limit = searchRowLength,
}) {
  final found = <FoundPerson>[];
  for (final person in people) {
    final count = titles[person.id] ?? 0;
    if (count == 0) continue;
    final score = SearchScore.of(query, SearchText(person.name), typos: true);
    if (score > 0) found.add((person: person, titles: count, score: score));
  }
  found.sort(
    (a, b) => a.score != b.score
        ? b.score.compareTo(a.score)
        : b.titles.compareTo(a.titles),
  );
  return found.take(limit).toList();
}

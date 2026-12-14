import 'dart:math';

import 'package:screen_one_core/src/repositories/title_search_repository.dart';
import 'package:screen_one_core/src/search/search_score.dart';
import 'package:screen_one_core/src/search/search_text.dart';
import 'package:screen_one_core/src/search/search_vocabulary.dart';
import 'package:screen_one_core/src/titles/watching.dart';

/// A title found, and how well it answers.
typedef FoundTitle = ({CatalogTitle title, int score});

/// The results of a row: twelve at most (`Recherche.dc.html`).
const searchRowLength = 12;

/// The names [candidate] answers by: its title as the provider writes it,
/// the main one, then as the metadata source writes it, and its original
/// title.
List<SearchText> titleNamesOf(TitleCandidate candidate) => [
  SearchText(candidate.title),
  if (candidate.metadataTitle case final title?) SearchText(title),
  if (candidate.originalTitle case final original?) SearchText(original),
];

/// A title the index found, and how well it answers.
typedef RankedCandidate = ({TitleCandidate candidate, int score});

/// [candidates] that answer [query], the best first, then the most voted
/// for, then the most popular: [limit] at most, each once. Typing errors
/// count only when [typos] is true.
List<RankedCandidate> rankTitles(
  SearchText query,
  Iterable<TitleCandidate> candidates, {
  required bool typos,
  int limit = searchRowLength,
}) {
  final found = <({RankedCandidate found, int index})>[];
  final seen = <int>{};
  for (final candidate in candidates) {
    if (!seen.add(candidate.id)) continue;
    final score = SearchScore.best(
      query,
      titleNamesOf(candidate),
      typos: typos,
    );
    if (score > 0) {
      found.add((
        found: (candidate: candidate, score: score),
        index: found.length,
      ));
    }
  }
  found.sort((a, b) {
    final x = a.found;
    final y = b.found;
    if (x.score != y.score) return y.score.compareTo(x.score);
    final votes = y.candidate.votes.compareTo(x.candidate.votes);
    if (votes != 0) return votes;
    final popularity = y.candidate.popularity.compareTo(x.candidate.popularity);
    return popularity != 0 ? popularity : a.index.compareTo(b.index);
  });
  return [for (final entry in found.take(limit)) entry.found];
}

/// A question to the index, and the best score of what it can find: once
/// enough titles answer better, the next questions are not asked.
typedef TitleQuestion = ({TitleQuery query, int ceiling});

/// What the index is asked for, to find the titles that may answer
/// [query], the questions that can find the best first; [rankTitles] then
/// keeps those that do.
///
/// - One letter: the titles whose name begins with it.
/// - Two: the names that begin with them once their words are joined.
/// - From three: the same, then the names where each word typed begins a
///   word. From four, [insideQuestionFor] adds the words that hold them
///   inside.
/// - With [typos], from four letters: the words of [vocabulary] each word
///   typed matches with typing errors, then the names that begin as the
///   first three letters do.
List<TitleQuestion> titleQueriesFor(
  SearchText query, {
  required bool typos,
  SearchVocabulary? vocabulary,
}) {
  final joined = query.joined;
  if (joined.isEmpty) return const [];
  if (!typos) {
    if (joined.length == 1) {
      return [(query: TitleStart(joined), ceiling: SearchScore.exact)];
    }
    final start = (
      query: TitleTerms([
        (column: SearchColumn.joined, terms: [(text: joined, prefix: true)]),
      ]),
      ceiling: SearchScore.exact,
    );
    if (joined.length == 2) return [start];
    // A word of one letter is left to the score: the index does not look
    // for such short beginnings.
    final words = [
      for (final word in query.words)
        if (word.length > 1) (text: word, prefix: true),
    ];
    return [
      start,
      if (words.isNotEmpty)
        (
          query: TitleTerms([
            for (final word in words)
              (column: SearchColumn.words, terms: [word]),
          ]),
          ceiling: SearchScore.firstWord,
        ),
    ];
  }
  if (joined.length < SearchScore.longQuery) return const [];
  final clauses = <SearchClause>[];
  for (final typed in query.words) {
    if (typed.length < 2) continue;
    if (typed.length < SearchScore.longQuery) {
      clauses.add((
        column: SearchColumn.words,
        terms: [(text: typed, prefix: true)],
      ));
      continue;
    }
    final near = vocabulary?.near(typed) ?? const <String>[];
    if (near.isEmpty) {
      clauses.clear();
      break;
    }
    clauses.add((
      column: SearchColumn.words,
      terms: [for (final word in near) (text: word, prefix: false)],
    ));
  }
  return [
    if (clauses.isNotEmpty)
      (query: TitleTerms(clauses), ceiling: SearchScore.typos),
    (
      query: TitleTerms([
        (
          column: SearchColumn.joined,
          terms: [
            (text: joined.substring(0, min(3, joined.length)), prefix: true),
          ],
        ),
      ]),
      ceiling: SearchScore.joinedTypos,
    ),
  ];
}

/// The question for the titles with a word that holds [query] inside, from
/// four letters: the words of [vocabulary] that do. Null when there are
/// none.
TitleQuestion? insideQuestionFor(
  SearchText query,
  SearchVocabulary vocabulary,
) {
  final inside = vocabulary.inside(query.joined);
  if (inside.isEmpty) return null;
  return (
    query: TitleTerms([
      (
        column: SearchColumn.words,
        terms: [for (final word in inside) (text: word, prefix: false)],
      ),
    ]),
    ceiling: SearchScore.insideWord,
  );
}

import 'dart:math';

import 'package:screen_one_core/src/search/search_text.dart';

/// How well a name answers what was typed (`Recherche.dc.html`, DECISIONS.md
/// point 6, « Tolérance »), from the best:
/// - [exact]: the name, accents and case aside: « dune » for « Dune »;
/// - [start]: the beginning of the name: « odys » for « L'Odyssée » once
///   its words are joined, « spiderman » for « Spider-Man »;
/// - [firstWord] and [wordStarts]: every word typed begins a word of the
///   name, the first one included or not: « lord rings »;
/// - [insideWord]: from four letters, the inside of a word: « ssee »;
/// - from four letters, and only when nothing answers otherwise, a name
///   with typing errors: one from four letters, two from six (« brking
///   bad »). It scores [typos] less 4 for each error, or [joinedTypos] less
///   4 for each error when the words typed were joined.
///
/// A channel whose number in « Mes chaînes » is typed scores [number],
/// above all the others.
abstract final class SearchScore {
  /// The number of a channel of « Mes chaînes ».
  static const number = 101;

  /// The name itself.
  static const exact = 100;

  /// The beginning of the name.
  static const start = 92;

  /// The beginning of its words, from its first word.
  static const firstWord = 85;

  /// The beginning of its words.
  static const wordStarts = 78;

  /// The inside of a word.
  static const insideWord = 65;

  /// Typing errors, at most, in the words.
  static const typos = 50;

  /// Typing errors, at most, in the words joined.
  static const joinedTypos = 40;

  /// Taken off for each typing error.
  static const perTypo = 4;

  /// Taken off a name that is not the main one: the original title.
  static const otherName = 2;

  /// Letters typed from which the inside of words and typing errors count.
  static const longQuery = 4;

  /// The score of [name] for [query]; 0 when it does not answer. Typing
  /// errors count only when [typos] is true.
  static int of(SearchText query, SearchText name, {required bool typos}) {
    final q = query.joined;
    final j = name.joined;
    if (q.isEmpty || j.isEmpty) return 0;
    if (j == q) return exact;
    if (j.startsWith(q)) return start;
    final words = name.words;
    if (query.words.every((typed) => words.any((w) => w.startsWith(typed)))) {
      return words.first.startsWith(query.words.first) ? firstWord : wordStarts;
    }
    if (q.length >= longQuery && words.any((w) => w.indexOf(q) > 0)) {
      return insideWord;
    }
    if (!typos || q.length < longQuery) return 0;
    var total = 0;
    for (final typed in query.words) {
      final errors = wordErrors(typed, words);
      if (errors > typoTolerance(typed.length)) {
        total = -1;
        break;
      }
      total += errors;
    }
    if (total >= 0) return SearchScore.typos - total * perTypo;
    final errors = prefixErrors(q, j);
    return errors <= typoTolerance(q.length)
        ? joinedTypos - errors * perTypo
        : 0;
  }

  /// The best score of [names] for [query]: the first name is the main one,
  /// the others score [otherName] less.
  static int best(
    SearchText query,
    Iterable<SearchText> names, {
    required bool typos,
  }) {
    var best = 0;
    var main = true;
    for (final name in names) {
      final score = of(query, name, typos: typos) - (main ? 0 : otherName);
      if (score > best) best = score;
      main = false;
    }
    return best;
  }
}

/// The typing errors allowed in a word of [length] letters: none up to
/// three, one up to five, two from six.
int typoTolerance(int length) => length <= 3 ? 0 : (length <= 5 ? 1 : 2);

/// The fewest errors between [typed] and the beginning of one of [words],
/// or the whole of it; a word of three letters or less must begin one of
/// them as it is. Beyond two errors, the count stops at 3.
int wordErrors(String typed, Iterable<String> words) {
  var best = _beyond;
  for (final word in words) {
    if (typed.length <= 3) {
      if (word.startsWith(typed)) return 0;
      continue;
    }
    best = min(best, prefixErrors(typed, word));
    best = min(best, typoDistance(typed, word));
    if (best == 0) return 0;
  }
  return best;
}

/// The fewest errors between [typed] and the beginning of [word], cut at
/// the length of [typed] or one letter further. Beyond two, the count
/// stops at 3.
int prefixErrors(String typed, String word) {
  final n = typed.length;
  return min(
    typoDistance(typed, word.substring(0, min(n, word.length))),
    typoDistance(typed, word.substring(0, min(n + 1, word.length))),
  );
}

const _beyond = 3;

/// The typing errors between [a] and [b]: letters left out, added, changed,
/// or two side by side swapped (Damerau-Levenshtein distance). Beyond two,
/// the count stops at 3: the search never allows more.
int typoDistance(String a, String b) {
  final m = a.length;
  final n = b.length;
  if ((m - n).abs() > 2) return _beyond;
  if (a == b) return 0;
  var before = List<int>.filled(n + 1, 0);
  var previous = List<int>.generate(n + 1, (j) => j);
  var current = List<int>.filled(n + 1, 0);
  for (var i = 1; i <= m; i++) {
    current[0] = i;
    var lowest = i;
    final ai = a.codeUnitAt(i - 1);
    for (var j = 1; j <= n; j++) {
      final bj = b.codeUnitAt(j - 1);
      var value = min(
        min(previous[j] + 1, current[j - 1] + 1),
        previous[j - 1] + (ai == bj ? 0 : 1),
      );
      if (i > 1 &&
          j > 1 &&
          ai == b.codeUnitAt(j - 2) &&
          a.codeUnitAt(i - 2) == bj) {
        value = min(value, before[j - 2] + 1);
      }
      current[j] = value;
      if (value < lowest) lowest = value;
    }
    // Every way on is longer: stop.
    if (lowest > 2) return _beyond;
    final spare = before;
    before = previous;
    previous = current;
    current = spare;
  }
  return min(previous[n], _beyond);
}

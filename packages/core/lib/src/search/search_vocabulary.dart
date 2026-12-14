import 'dart:typed_data';

import 'package:screen_one_core/src/search/search_score.dart';

/// The words of every title of the catalog, once each, held while the
/// search is in use: the index finds the titles that begin with a word, and
/// these words lead it to those that hold it inside a word, or that hold it
/// with typing errors.
///
/// About a hundred thousand short words for a big catalog: a few megabytes,
/// read in a fraction of a second. Each one keeps the letters it holds, as
/// bits, so that most words are left out at once.
final class SearchVocabulary {
  /// The vocabulary of [words], as the search writes them (`searchWords`).
  new(Iterable<String> words) : _words = List.of(words) {
    _letters = Int64List(_words.length);
    for (final (index, word) in _words.indexed) {
      _letters[index] = lettersOf(word);
    }
  }

  final List<String> _words;
  late final Int64List _letters;

  /// How many words it holds.
  int get length => _words.length;

  /// The words that hold [part] inside, not at their start: from four
  /// letters (`SearchScore.longQuery`). The shortest first, [limit] at
  /// most: they are the closest to what was typed.
  List<String> inside(String part, {int limit = 40}) {
    if (part.length < SearchScore.longQuery) return const [];
    final wanted = lettersOf(part);
    final found = <String>[];
    for (var i = 0; i < _words.length; i++) {
      if (wanted & ~_letters[i] != 0) continue;
      final word = _words[i];
      if (word.length > part.length && word.indexOf(part) > 0) found.add(word);
    }
    return _shortest(found, limit);
  }

  /// The words that [typed] matches with typing errors, as the search
  /// allows them (`wordErrors`, `typoTolerance`): from four letters, the
  /// fewest errors first, then the shortest, [limit] at most.
  List<String> near(String typed, {int limit = 40}) {
    if (typed.length < SearchScore.longQuery) return const [];
    final allowed = typoTolerance(typed.length);
    final wanted = lettersOf(typed);
    final letters = _LetterCount(typed);
    final found = <(int, String)>[];
    for (var i = 0; i < _words.length; i++) {
      // Each error brings at most one letter that the word lacks: first
      // the letters it holds, then how many times, at its beginning.
      if (_count(wanted & ~_letters[i]) > allowed) continue;
      final word = _words[i];
      if (letters.lacking(word) > allowed) continue;
      final errors = wordErrors(typed, [word]);
      if (errors <= allowed) found.add((errors, word));
    }
    found.sort(
      (a, b) => a.$1 != b.$1
          ? a.$1.compareTo(b.$1)
          : a.$2.length != b.$2.length
          ? a.$2.length.compareTo(b.$2.length)
          : a.$2.compareTo(b.$2),
    );
    return [for (final (_, word) in found.take(limit)) word];
  }

  static List<String> _shortest(List<String> words, int limit) {
    words.sort(
      (a, b) =>
          a.length != b.length ? a.length.compareTo(b.length) : a.compareTo(b),
    );
    return words.length > limit ? words.sublist(0, limit) : words;
  }

  /// The letters [word] holds, one bit each: a to z, then the digits, then
  /// the letters of other alphabets, shared among the bits left.
  static int lettersOf(String word) {
    var bits = 0;
    for (var i = 0; i < word.length; i++) {
      final unit = word.codeUnitAt(i);
      final bit = switch (unit) {
        >= 0x61 && <= 0x7a => unit - 0x61,
        >= 0x30 && <= 0x39 => 26 + unit - 0x30,
        _ => 36 + unit % 27,
      };
      bits |= 1 << bit;
    }
    return bits;
  }

  static int _count(int bits) {
    var count = 0;
    var rest = bits;
    while (rest != 0) {
      rest &= rest - 1;
      count++;
    }
    return count;
  }
}

/// The letters of a word typed, counted, to tell at once how many a word
/// of the vocabulary lacks.
final class _LetterCount {
  new(this._typed) {
    for (var i = 0; i < _typed.length; i++) {
      _counts[_slot(_typed.codeUnitAt(i))]++;
    }
  }

  final String _typed;
  final _counts = Uint8List(_slots);
  final _taken = Uint8List(_slots);

  static const _slots = 64;

  static int _slot(int unit) => unit < 0x80 ? unit % _slots : unit % 61;

  /// How many letters of the word typed [word] lacks, at its beginning: one
  /// letter further than the word typed, or the whole of [word] when it is
  /// at most two letters longer, as `wordErrors` compares them. At least
  /// as many errors are needed to go from one to the other.
  int lacking(String word) {
    final n = _typed.length;
    final read = word.length <= n + 2 ? word.length : n + 1;
    var matched = 0;
    for (var i = 0; i < read; i++) {
      final slot = _slot(word.codeUnitAt(i));
      if (_taken[slot] < _counts[slot]) {
        _taken[slot]++;
        matched++;
      }
    }
    for (var i = 0; i < read; i++) {
      _taken[_slot(word.codeUnitAt(i))] = 0;
    }
    return n - matched;
  }
}

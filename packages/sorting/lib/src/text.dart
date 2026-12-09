import 'package:screen_one_sorting/src/accent_table.g.dart';

/// [text] without accents: the NFKD decomposition without its combining
/// marks, for every character that becomes plain ASCII (é → e, ² → 2,
/// ﬁ → fi, 𝐓 → T). Other characters are kept as they are.
String stripAccents(String text) {
  if (_isAscii(text)) return text;
  final out = StringBuffer();
  for (final rune in text.runes) {
    if (_isCombining(rune)) continue;
    final plain = accentFree[rune];
    if (plain == null) {
      out.writeCharCode(rune);
    } else {
      out.write(plain);
    }
  }
  return out.toString();
}

bool _isAscii(String text) {
  for (var i = 0; i < text.length; i++) {
    if (text.codeUnitAt(i) > 0x7f) return false;
  }
  return true;
}

bool _isCombining(int rune) {
  var low = 0;
  var high = combiningMarks.length ~/ 2 - 1;
  while (low <= high) {
    final middle = (low + high) ~/ 2;
    if (rune < combiningMarks[middle * 2]) {
      high = middle - 1;
    } else if (rune > combiningMarks[middle * 2 + 1]) {
      low = middle + 1;
    } else {
      return true;
    }
  }
  return false;
}

/// [text] in capitals, as Python writes it: ß becomes SS and ﬁ becomes FI,
/// where Dart keeps them.
String upper(String text) {
  final simple = text.toUpperCase();
  if (_isAscii(simple)) return simple;
  final out = StringBuffer();
  for (final rune in simple.runes) {
    final expansion = upperExpansions[rune];
    if (expansion == null) {
      out.writeCharCode(rune);
    } else {
      out.write(expansion);
    }
  }
  return out.toString();
}

final _capitalSigma = RegExp('Σ');
final _cased = RegExp(r'[\p{Lu}\p{Ll}\p{Lt}]', unicode: true);
final _caseIgnorable = RegExp(
  r"[\p{Mn}\p{Me}\p{Cf}\p{Lm}\p{Sk}'.:·’]",
  unicode: true,
);

/// [text] in lower case, as Python writes it: a capital sigma at the end of
/// a word becomes ς, where Dart always writes σ.
String lower(String text) {
  final simple = text.toLowerCase();
  if (!text.contains(_capitalSigma)) return simple;
  final runes = text.runes.toList();
  final out = simple.runes.toList();
  bool casedAround(int from, int step) {
    for (var i = from; i >= 0 && i < runes.length; i += step) {
      final char = String.fromCharCode(runes[i]);
      if (_caseIgnorable.hasMatch(char)) continue;
      return _cased.hasMatch(char);
    }
    return false;
  }

  // Lower-casing keeps the number of characters here: only İ grows, and
  // Dart writes it as a single i.
  if (out.length != runes.length) return simple;
  for (var i = 0; i < runes.length; i++) {
    if (runes[i] == 0x3a3 && casedAround(i - 1, -1) && !casedAround(i + 1, 1)) {
      out[i] = 0x3c2;
    }
  }
  return String.fromCharCodes(out);
}

/// [text] lower-cased, without accents and outer spaces, with straight
/// apostrophes: to compare names and match them with patterns.
String simplify(String text) =>
    lower(stripAccents(text.replaceAll('’', "'"))).trim();

final _notAlphanumeric = RegExp('[^a-z0-9]');

/// The key of a name: its letters and digits only, `+` read as « plus »
/// and `&` as « et ». « Canal+ Sport » and « CANAL PLUS SPORT » share it.
String nameKey(String text) =>
    simplify(text.replaceAll('+', ' plus ').replaceAll('&', ' et '))
        .replaceAll(_notAlphanumeric, '');

/// [text] without the characters of [characters] at its ends.
String stripChars(String text, String characters) {
  var start = 0;
  var end = text.length;
  while (start < end && characters.contains(text[start])) {
    start++;
  }
  while (end > start && characters.contains(text[end - 1])) {
    end--;
  }
  return text.substring(start, end);
}

/// The words of [text], split on spaces.
List<String> words(String text) {
  final trimmed = text.trim();
  return trimmed.isEmpty ? const [] : trimmed.split(_spaces);
}

final _spaces = RegExp(r'\s+', unicode: true);

const _wordClass = r'\p{L}\p{N}_';

/// A regular expression written as in the prototype, in Python: `\w`, `\W`
/// and `\b` stand for letters, digits and word boundaries of every script,
/// not only of English.
RegExp pattern(String source, {bool ignoreCase = false}) =>
    RegExp(_unicodeWords(source), caseSensitive: !ignoreCase, unicode: true);

String _unicodeWords(String source) {
  final out = StringBuffer();
  var inClass = false;
  for (var i = 0; i < source.length; i++) {
    final char = source[i];
    if (char == r'\' && i + 1 < source.length) {
      final next = source[++i];
      out.write(switch ((next, inClass)) {
        ('w', false) => '[$_wordClass]',
        ('w', true) => _wordClass,
        ('W', false) => '[^$_wordClass]',
        ('b', false) =>
          '(?:(?<=[$_wordClass])(?![$_wordClass])'
              '|(?<![$_wordClass])(?=[$_wordClass]))',
        _ => '\\$next',
      });
      continue;
    }
    if (char == '[' && !inClass) {
      inClass = true;
    } else if (char == ']' && inClass) {
      inClass = false;
    }
    out.write(char);
  }
  return out.toString();
}

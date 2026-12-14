import 'package:freezed_annotation/freezed_annotation.dart' show immutable;

/// Text as the search compares it (`Recherche.dc.html`): its words, in
/// lower case and without accents, and the same words joined, so that
/// « spiderman » finds « Spider-Man ».
@immutable
final class SearchText {
  /// The words of [text]: see [searchWords].
  factory(String text) => SearchText.ofWords(searchWords(text));

  /// Text made of [words], already as [searchWords] gives them.
  new ofWords(List<String> words)
    : words = List.unmodifiable(words),
      joined = words.join();

  /// Its words, in order.
  final List<String> words;

  /// Its words, joined without spaces.
  final String joined;

  /// Holds no word: nothing to search.
  bool get isEmpty => words.isEmpty;

  @override
  bool operator ==(Object other) =>
      other is SearchText &&
      other.words.length == words.length &&
      other.joined == joined &&
      _sameWords(other.words, words);

  @override
  int get hashCode => Object.hashAll(words);

  @override
  String toString() => 'SearchText(${words.join(' ')})';

  static bool _sameWords(List<String> a, List<String> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// The words of [text], as the search compares them: in lower case, accents
/// left out (« Odyssée » → `odyssee`), ligatures spelled out (« œ » →
/// `oe`), « + » and « & » said (`plus`, `et`), cut at every character that
/// is neither a letter nor a digit (« Spider-Man » → `spider`, `man`).
///
/// Letters of other alphabets are kept, in lower case: a channel named in
/// Arabic can still be found by its name.
List<String> searchWords(String text) {
  final out = StringBuffer();
  final words = <String>[];
  void cut() {
    if (out.isEmpty) return;
    words.add(out.toString());
    out.clear();
  }

  for (final rune in text.toLowerCase().runes) {
    if (_isCombining(rune)) continue;
    final plain = _plain[rune];
    if (plain != null) {
      if (plain.startsWith(' ')) {
        cut();
        words.add(plain.trim());
      } else {
        out.write(plain);
      }
    } else if (_isWordCharacter(rune)) {
      out.writeCharCode(rune);
    } else {
      cut();
    }
  }
  cut();
  return words;
}

/// The words of [text], joined by single spaces: the text indexed for the
/// search of the titles, which the database compares word by word.
String searchKeyOf(String text) => searchWords(text).join(' ');

bool _isWordCharacter(int rune) {
  if (rune < 0x80) {
    return (rune >= 0x61 && rune <= 0x7a) || (rune >= 0x30 && rune <= 0x39);
  }
  return _letter.hasMatch(String.fromCharCode(rune));
}

final _letter = RegExp(r'[\p{L}\p{N}]', unicode: true);

/// Combining accents, left alone after a letter: « e » + « ́ ».
bool _isCombining(int rune) =>
    (rune >= 0x0300 && rune <= 0x036f) || (rune >= 0x1ab0 && rune <= 0x1aff);

/// The plain spelling of the lower-case letters that carry an accent, and
/// of the signs that are said: a leading space marks a word of its own.
final Map<int, String> _plain = _plainLetters();

Map<int, String> _plainLetters() {
  const letters = <String, String>{
    'a': 'àáâãäåāăąǎǟǡǻȁȃȧ',
    'c': 'çćĉċč',
    'd': 'ďđ',
    'e': 'èéêëēĕėęěȅȇȩ',
    'g': 'ĝğġģǧǵ',
    'h': 'ĥħ',
    'i': 'ìíîïĩīĭįıǐȉȋ',
    'j': 'ĵǰ',
    'k': 'ķǩ',
    'l': 'ĺļľŀł',
    'n': 'ñńņňŉǹ',
    'o': 'òóôõöøōŏőǒǫǭǿȍȏȫȭȯȱ',
    'r': 'ŕŗřȑȓ',
    's': 'śŝşšș',
    't': 'ţťŧț',
    'u': 'ùúûüũūŭůűųǔǖǘǚǜȕȗ',
    'w': 'ŵẁẃẅ',
    'y': 'ýÿŷỳ',
    'z': 'źżž',
    'ae': 'æǽǣ',
    'oe': 'œ',
    'ss': 'ß',
    'th': 'þ',
    'dh': 'ð',
  };
  return {
    for (final MapEntry(key: plain, value: marked) in letters.entries)
      for (final rune in marked.runes) rune: plain,
    '+'.codeUnitAt(0): ' plus',
    '&'.codeUnitAt(0): ' et',
  };
}

import 'package:screen_one_core/screen_one_core.dart';

/// The most common words of each language the app offers, those it shares
/// with few others.
const _words = {
  'fr': "je vous est pas les une dans pour qui avec c'est mais nous",
  'en': "the you and is that it's what this i'm have are with for",
  'de': 'ich sie ist das nicht und ein wir mit auf es zu',
  'es': 'que el los una por qué está pero yo con las muy',
  'it': 'che non il di è per una sono mi ho gli cosa',
  'pt': 'que não você um uma para isso com eu está do mas',
  'nl': 'ik het een je dat niet van en wat zijn we voor',
  'tr': 'bir bu ne ve için ben değil mi çok var sen evet',
  'pl': 'nie się to jest na co że jak mnie tak ale mam',
  'sv': 'jag det är inte att du en och vad har vi för',
  'da': 'jeg det er ikke at du en og hvad har vi til',
  'no': 'jeg det er ikke å du en og hva har vi til',
};

final Map<String, Set<String>> _common = {
  for (final MapEntry(:key, :value) in _words.entries)
    key: value.split(' ').toSet(),
};

final _word = RegExp(r"[\p{L}'’]+", unicode: true);
final _scripts = {
  'ar': RegExp(r'\p{Script=Arabic}', unicode: true),
  'el': RegExp(r'\p{Script=Greek}', unicode: true),
};
final _letter = RegExp(r'\p{L}', unicode: true);

/// Too few words tell nothing.
const _leastWords = 50;

/// Whether [cues] are clearly in another language than [language]: some
/// files are filed under the wrong one.
bool isOtherLanguage(List<SubtitleCue> cues, String language) {
  final text = cues.map((cue) => cue.text).join('\n');
  if (_scripts[language] case final script?) {
    final letters = _letter.allMatches(text).length;
    return script.allMatches(text).length < letters / 2;
  }
  final own = _common[language];
  if (own == null) return false;
  final found = {for (final language in _common.keys) language: 0};
  var words = 0;
  for (final match in _word.allMatches(text)) {
    final word = match[0]!.toLowerCase().replaceAll('’', "'");
    words++;
    for (final MapEntry(:key, :value) in _common.entries) {
      if (value.contains(word)) found[key] = found[key]! + 1;
    }
  }
  if (words < _leastWords) return false;
  final mine = found[language]!;
  // Close languages share many words: only one far ahead tells.
  return found.values.any((other) => other > mine * 2) ||
      mine < words * _leastCommon;
}

/// In its own language, a text has more common words than this share.
const _leastCommon = 0.02;

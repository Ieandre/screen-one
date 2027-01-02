import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/src/place_names.dart';
import 'package:screen_one_sorting/src/similarity.dart';
import 'package:screen_one_sorting/src/text.dart';
import 'package:screen_one_sorting/src/title_reading.dart';

/// Reads the name of a movie or a series, as the provider writes it, with
/// the name of its category: « `FR| Iron Man 3 - 2013 [VOSTFR]` » in
/// « `[FR] FILMS` » gives « Iron Man 3 », 2013, French list, subtitled in
/// French.
///
/// - The title loses the provider's prefixes (« FR| », « IN| TAMIL| »), the
///   tags between brackets or parentheses that it recognizes (« `[4K]` »,
///   « (VOSTFR) », « `[MULTI-SUB]` »…), the year (« - 2013 », « (2013) »)
///   and the quality words at its end (« 4K », « FHD »). Brackets it does
///   not recognize are part of the title (« `[REC]` », « (500) Days of
///   Summer »). Its capitals are kept as the provider writes them.
/// - The year is read between 1900 and 2100 only, and only from those
///   forms: « Blade Runner 2049 » and « 1917 » have none.
/// - The language is the one of the category's prefix (« `[FR]` »), else
///   of the name's prefix (« FR| »); `null` for lists of several languages
///   (« `[MULTI-LANG]` », « `[EXYU]` »).
/// - The category gives the tags its whole list shares:
///   « `[FR] SERIES VOSTFR` » is subtitled, « `[FR] FILMS 4K` » is in 4K.
///   The name's own tags come first.
///
/// The title is never empty, unless [name] is blank: when nothing is left
/// once the tags are taken out, it is the trimmed name.
CleanTitle cleanTitle(String name, {String? categoryName}) {
  if (_categories.length >= _maxCategories) _categories.clear();
  return readTitle(
    name,
    _categories[categoryName] ??= readTitleCategory(categoryName),
  );
}

/// The categories read last: a list has a few hundred.
final Map<String?, TitleCategory> _categories = {};
const _maxCategories = 1024;

/// The key of [title]: its letters and digits, without accents, in lower
/// case and separated by single spaces, as [CleanTitle.key]. Every other
/// character separates words: « L'Odyssée » gives « l odyssee », « Fast &
/// Furious » gives « fast furious ». Ligatures are spelled out (« Cœur »
/// gives « coeur »).
///
/// It compares the titles of the catalog with those of the metadata source.
String titleKeyOf(String title) => _words(
  _decodeEntities(title),
  (word) => _isAscii(word) ? word.toLowerCase() : _lowerWord(word),
).join(' ');

String _lowerWord(String word) {
  final simple = lower(stripAccents(word));
  final spelled = simple.contains(_ligatures)
      ? simple.replaceAllMapped(_ligatures, (match) => _spelled[match[0]]!)
      : simple;
  // Spelling out can give other characters: « ½ » gives « 1⁄2 ».
  return _words(spelled, (part) => part).join(' ');
}

final RegExp _ligatures = RegExp('[œæß]');
const _spelled = {'œ': 'oe', 'æ': 'ae', 'ß': 'ss'};

/// The words of [text]: its runs of letters, digits and combining marks,
/// each written by [write]. A plain loop: the import reads hundreds of
/// thousands of names, too many for a Unicode regular expression.
List<String> _words(String text, String Function(String word) write) {
  final words = <String>[];
  var start = -1;
  var i = 0;
  while (i <= text.length) {
    var size = 1;
    var inWord = false;
    if (i < text.length) {
      var rune = text.codeUnitAt(i);
      if (rune >= 0xd800 && rune <= 0xdbff && i + 1 < text.length) {
        final low = text.codeUnitAt(i + 1);
        if (low >= 0xdc00 && low <= 0xdfff) {
          rune = 0x10000 + ((rune - 0xd800) << 10) + (low - 0xdc00);
          size = 2;
        }
      }
      inWord = _isWordRune(rune);
    }
    if (inWord && start < 0) {
      start = i;
    } else if (!inWord && start >= 0) {
      words.add(write(text.substring(start, i)));
      start = -1;
    }
    i += size;
  }
  return words;
}

bool _isWordRune(int rune) {
  if (rune < 0x80) {
    return rune >= 0x30 && rune <= 0x39 ||
        rune >= 0x41 && rune <= 0x5a ||
        rune >= 0x61 && rune <= 0x7a;
  }
  return _wordRunes[rune] ??= _wordCharacter.hasMatch(
    String.fromCharCode(rune),
  );
}

/// Whether each character met is part of a word: there are few of them.
final Map<int, bool> _wordRunes = {};
final RegExp _wordCharacter = RegExp(r'[\p{L}\p{N}\p{M}]', unicode: true);

bool _isAscii(String text) {
  for (var i = 0; i < text.length; i++) {
    if (text.codeUnitAt(i) >= 0x80) return false;
  }
  return true;
}

/// What the name of a category says about the entries it holds.
final class TitleCategory {
  /// Creates what a category says.
  const new({
    this.code,
    this.language,
    this.words = const [],
    this.audio,
    this.subtitles,
    this.uhd = false,
    this.hdr = false,
    this.adult = false,
    this.guessed = false,
  });

  /// The category's prefix, in capitals: « FR » for « `[FR] FILMS` ».
  final String? code;

  /// ISO 639-1 code of the language its prefix gives.
  final String? language;

  /// The words of the name after the prefix, in capitals and without
  /// accents.
  final List<String> words;

  /// How the sound of its entries is given, when its name says it
  /// (« SERIES VOSTFR »).
  final AudioVersion? audio;

  /// ISO 639-1 code of the subtitles its name gives (« VOSTFR »).
  final String? subtitles;

  /// Whether its name says its entries are in 4K, and only in 4K.
  final bool uhd;

  /// Whether its name says its entries are in HDR.
  final bool hdr;

  /// Whether it holds adult entries.
  final bool adult;

  /// Whether its [language] is only a guess, from the country it names or
  /// from most of its titles: the prefix of an entry is surer.
  final bool guessed;

  /// This category with [language], read elsewhere than in its prefix.
  TitleCategory withGuess(String? language) => TitleCategory(
    guessed: true,
    language: language,
    words: words,
    audio: audio,
    subtitles: subtitles,
    uhd: uhd,
    hdr: hdr,
    adult: adult,
  );
}

/// Reads the name of a category of movies or series (`null` when the entry
/// has none).
TitleCategory readTitleCategory(String? name) {
  if (name == null) return const TitleCategory();
  final text = _visible(name);
  String? code;
  var rest = text;
  final prefix =
      _bracketCategory.firstMatch(text) ?? _barCategory.firstMatch(text);
  final dash = prefix == null ? _dashCategory.firstMatch(text) : null;
  if (prefix != null) {
    code = upper(prefix[1]!);
    rest = prefix[2]!;
  } else if (dash != null && _languageCodes.containsKey(upper(dash[1]!))) {
    code = upper(dash[1]!);
    rest = dash[2]!;
  }
  final words = _tokens(rest);
  // « MULTI » names a list of several languages here, not several tracks.
  final tags = _TagReading()
    ..readWords([
      for (final word in words)
        if (_meaning(word) != _Word.multi) word,
    ]);
  final resolutions = words.where(_resolutions.contains).toSet();
  return TitleCategory(
    code: code,
    language: code == null ? null : _languageOf(code, words),
    words: words,
    audio: tags.audio,
    subtitles: tags.subtitles,
    uhd: tags.uhd && resolutions.every(_uhdWords.contains),
    hdr: tags.hdr,
    adult: _adult.hasMatch(upper(stripAccents(text))),
  );
}

final RegExp _bracketCategory = RegExp(r'^\s*\[\s*([^\]]+?)\s*\]\s*(.*)$');
final RegExp _barCategory = RegExp(
  r'^[\s|]*([A-Z]{2,5}(?:-[A-Z]{2,5})?)\s*\|\s*(.*)$',
);
final RegExp _dashCategory = RegExp(r'^\s*([A-Za-z]{2,3})\s*[-:]\s+(.*)$');
final RegExp _adult = RegExp(
  r'\b(ADULTS?|ADULTES?|XXX|PORNO?|PORN\w*|EROTI\w*|HENTAI)\b'
  r'|\+\s?18\b|\b18\s?\+',
);
const _resolutions = {
  '4K', 'UHD', '2160P', 'FHD', '1080P', '1080', 'HD', '720P', 'SD', //
};
const _uhdWords = {'4K', 'UHD', '2160P'};

/// Whether [name] says it is an adult entry (« XXX| »).
bool isAdultName(String name) => _adultName.hasMatch(name);

final RegExp _adultName = RegExp(r'^\W*XXX\s*\|', caseSensitive: false);

/// Reads [name] with what its category says, and the way its whole list is
/// written, that [reading] learned.
CleanTitle readTitle(
  String name,
  TitleCategory category, [
  TitleReading? reading,
]) {
  var text = _visible(_decodeEntities(name));
  String? code;
  // Second prefixes, such as « TELUGU » in « IN| TELUGU| Kara ».
  final seconds = <String>[];
  if (reading != null) text = reading.withoutOrigin(plainQualities(text));
  final lead = reading?.leadOf(text);
  final prefix = lead == null ? _prefix.firstMatch(text) : null;
  if (lead != null) {
    code = lead.code;
    seconds.addAll(lead.tags);
    text = lead.rest;
  } else if (prefix != null) {
    final found = upper(prefix[1]!);
    if (prefix[1] == found || _languageCodes.containsKey(found)) {
      code = found;
      if (prefix[2] != null) seconds.add(prefix[2]!);
      text = text.substring(prefix.end);
    }
  } else {
    final bracket = _bracketPrefix.firstMatch(text);
    if (bracket != null && _languageCodes.containsKey(upper(bracket[1]!))) {
      code = upper(bracket[1]!);
      text = text.substring(bracket.end);
    }
  }
  // The regular expressions run only when their characters are there: the
  // import reads hundreds of thousands of names.
  if (text.contains('|')) {
    text = text.replaceFirstMapped(_brokenTag, (match) => ' [${match[1]}]');
    final second = _secondPrefix.firstMatch(text);
    if (second != null) {
      seconds.add(second[1]!);
      text = text.substring(second.end);
    }
  }
  final tags = _TagReading();
  seconds.forEach(tags.readGroup);
  if (text.contains('[') || text.contains('(')) {
    text = text.replaceAllMapped(_groups, (match) {
      final content = match[1] ?? match[2]!;
      return tags.readGroup(content) ? ' ' : match[0]!;
    });
  }
  text = _readEnd(text, tags);
  if (text.contains('  ') || text.contains('\t')) {
    text = text.replaceAll(_spaces, ' ');
  }
  var title = _trimSeparators(text);
  if (title.isEmpty) title = name.trim();
  final language = _listLanguage(category, code, seconds);
  final audio = tags.audio ?? category.audio ?? AudioVersion.dubbed;
  return CleanTitle(
    title: title,
    key: titleKeyOf(title),
    year: tags.year,
    tags: VersionTags(
      language: language,
      audio: audio,
      subtitles: audio == AudioVersion.subtitled
          ? tags.subtitles ?? category.subtitles ?? language
          : null,
      uhd: tags.uhd || category.uhd,
      hdr: tags.hdr || category.hdr,
      recording: tags.recording,
    ),
  );
}

// Leading punctuation (« ¨PT| », « |FR| ») is skipped, not letters.
final RegExp _prefix = RegExp(
  r'^[^A-Za-z0-9\[(\u00c0-\uffff]*?([A-Za-z]{2,5}(?:-[A-Za-z]{2,5})?)'
  r'(?:\s+([A-Z]{3,12}))?\s*(?:\|+|\[(?=\s))\s*',
);
final RegExp _bracketPrefix = RegExp(r'^\s*\[([A-Za-z]{2,5})\]\s*');
final RegExp _secondPrefix = RegExp(
  r'^[\s|]*((?=[A-Z0-9]*[A-Z])[A-Z0-9]{2,12})\|+\s*',
);
final RegExp _brokenTag = RegExp(r'\s*\|\s*([^|\[\]]{1,24})\]\s*$');
// Providers mismatch the closing bracket at times: « [VOSTFR} ».
final RegExp _groups = RegExp(r'\[([^\[\](){}]*)[\])}]|\(([^\[\](){}]*)[\])}]');
final RegExp _spaces = RegExp(r'\s+');
final RegExp _yearSuffix = RegExp(r'(?:\s[-–—|]+\s*|[-–—|]+\s)(\d{4})$');

/// [text] without the year and the quality words at its end, which go into
/// [tags].
String _readEnd(String text, _TagReading tags) {
  var rest = text.trim();
  while (true) {
    var last = rest.length - 1;
    while (last > 0 && !_isSpace(rest.codeUnitAt(last))) {
      last--;
    }
    if (last > 0) {
      final word = rest.substring(last + 1).toUpperCase();
      if (_endWords.contains(word)) {
        tags.readWords([word]);
        rest = rest.substring(0, last).trim();
        continue;
      }
    }
    if (tags.year == null && _endsWithDigit(rest)) {
      final year = _yearSuffix.firstMatch(rest);
      final value = year == null ? null : _year(year[1]!);
      if (value != null &&
          _trimSeparators(rest.substring(0, year!.start)).isNotEmpty) {
        tags.year = value;
        rest = rest.substring(0, year.start).trim();
        continue;
      }
    }
    return rest;
  }
}

/// Words read as tags at the end of a title, outside brackets.
const _endWords = {
  '4K', 'UHD', '2160P', 'FHD', 'HD', 'SD', '1080P', '720P', 'HDR', //
  'HDR10', 'HEVC', 'VOSTFR', 'VOSTENG', 'MULTI', 'HDCAM', 'HDTS', //
  'TELESYNC', 'HQ', 'LQ',
};

bool _isSpace(int unit) => unit == 0x20 || unit == 0x09;

bool _endsWithDigit(String text) {
  if (text.isEmpty) return false;
  final unit = text.codeUnitAt(text.length - 1);
  return unit >= 0x30 && unit <= 0x39;
}

int? _year(String digits) {
  final year = int.parse(digits);
  return year >= 1900 && year <= 2100 ? year : null;
}

const _separators = ' -–—|:,;/_';

String _trimSeparators(String text) => stripChars(text, _separators);

final RegExp _invisible = RegExp(
  r'[\u0000-\u001f\u007f-\u009f\u200b-\u200f\u202a-\u202e'
  r'\u2060-\u2064\ufeff]',
);

/// [text] without invisible characters, with plain spaces.
String _visible(String text) {
  for (var i = 0; i < text.length; i++) {
    final unit = text.codeUnitAt(i);
    if (unit < 0x20 || unit > 0x7e) {
      return text.replaceAll(_invisible, '').replaceAll('\u00a0', ' ');
    }
  }
  return text;
}

final RegExp _entity = RegExp('&(amp|quot|apos|lt|gt|#[0-9]{1,6});');

/// [text] with its HTML entities decoded: « `Love &amp; Mercy` ».
String _decodeEntities(String text) {
  if (!text.contains('&')) return text;
  return text.replaceAllMapped(_entity, (match) {
    final entity = match[1]!;
    return switch (entity) {
      'amp' => '&',
      'quot' => '"',
      'apos' => "'",
      'lt' => '<',
      'gt' => '>',
      _ => switch (int.parse(entity.substring(1))) {
        final code when code > 0 && code <= 0x10ffff => String.fromCharCode(
          code,
        ),
        _ => match[0]!,
      },
    };
  });
}

/// The words of [text], in capitals and without accents.
List<String> _tokens(String text) => _words(
  text,
  (word) => _isAscii(word) ? word.toUpperCase() : upper(stripAccents(word)),
);

/// What a word of a tag means.
enum _Word {
  multi,
  sub,
  audio,
  vost,
  original,
  dubbed,
  uhd,
  hdr,
  camera,
  telesync,
  language,
  noise,
}

const Map<String, _Word> _vocabulary = {
  'MULTI': _Word.multi,
  'DUAL': _Word.multi,
  'MULTISUB': _Word.sub,
  'MULTISUBS': _Word.sub,
  'SUB': _Word.sub,
  'SUBS': _Word.sub,
  'SUBBED': _Word.sub,
  'SUBTITLED': _Word.sub,
  'HARDSUB': _Word.sub,
  'ENGHARDSUB': _Word.sub,
  'STFR': _Word.sub,
  'AUDIO': _Word.audio,
  'AUDIOS': _Word.audio,
  'LANG': _Word.audio,
  'LANGS': _Word.audio,
  'LANGUAGE': _Word.audio,
  'LANGUAGES': _Word.audio,
  'VO': _Word.original,
  'VOST': _Word.vost,
  'VOSTA': _Word.vost,
  'VOSTEN': _Word.vost,
  'VOSTENG': _Word.vost,
  'VOSTANG': _Word.vost,
  'VOSTER': _Word.vost,
  'V0STER': _Word.vost,
  'VOSTFR': _Word.vost,
  'V0STFR': _Word.vost,
  'VF': _Word.dubbed,
  'VFF': _Word.dubbed,
  'VFQ': _Word.dubbed,
  'VFI': _Word.dubbed,
  'TRUEFRENCH': _Word.dubbed,
  'DUB': _Word.dubbed,
  'DUBBED': _Word.dubbed,
  'مدبلج': _Word.dubbed,
  '4K': _Word.uhd,
  'UHD': _Word.uhd,
  '2160P': _Word.uhd,
  'HDR': _Word.hdr,
  'HDR10': _Word.hdr,
  'CAM': _Word.camera,
  'HDCAM': _Word.camera,
  'TS': _Word.telesync,
  'HDTS': _Word.telesync,
  'TELESYNC': _Word.telesync,
  'EN': _Word.language,
  'ENG': _Word.language,
  'FR': _Word.language,
  'FRE': _Word.language,
  'ES': _Word.language,
  'SPA': _Word.language,
  'NL': _Word.language,
  'DE': _Word.language,
  'GER': _Word.language,
  'IT': _Word.language,
  'ITA': _Word.language,
  'JPN': _Word.language,
  'JAP': _Word.language,
  'KOR': _Word.language,
  'PT': _Word.language,
  'AR': _Word.language,
  'HD': _Word.noise,
  'FHD': _Word.noise,
  'SD': _Word.noise,
  'HEVC': _Word.noise,
  'X264': _Word.noise,
  'X265': _Word.noise,
  'H264': _Word.noise,
  'H265': _Word.noise,
  'OPUS': _Word.noise,
  'AAC': _Word.noise,
  'RAW': _Word.noise,
  'RERIP': _Word.noise,
  'DVDRIP': _Word.noise,
  'DVDUP': _Word.noise,
  'BLURAY': _Word.noise,
  'WEBRIP': _Word.noise,
  'WEBDL': _Word.noise,
  'REMUX': _Word.noise,
  'HQ': _Word.noise,
  'LQ': _Word.noise,
  'UNC': _Word.noise,
  'UNCEN': _Word.noise,
  'UNCENSORED': _Word.noise,
  'ARABIC': _Word.noise,
  'ARABC': _Word.noise,
  'NIGERIAN': _Word.noise,
  'NORDIC': _Word.noise,
  'SWEDISH': _Word.noise,
  'NF': _Word.noise,
  'LA': _Word.noise,
};

/// Subtitle languages of the words that give one.
const _subtitleLanguages = {
  'VOSTFR': 'fr',
  'V0STFR': 'fr',
  'STFR': 'fr',
  'VOSTENG': 'en',
  'VOSTEN': 'en',
  'VOSTANG': 'en',
  'VOSTA': 'en',
  'ENGHARDSUB': 'en',
  'EN': 'en',
  'ENG': 'en',
  'FR': 'fr',
  'FRE': 'fr',
  'ES': 'es',
  'SPA': 'es',
  'NL': 'nl',
  'DE': 'de',
  'GER': 'de',
  'IT': 'it',
  'ITA': 'it',
  'JPN': 'ja',
  'JAP': 'ja',
  'KOR': 'ko',
  'PT': 'pt',
  'AR': 'ar',
};

final RegExp _crc = RegExp(r'^[0-9A-F]{8}$');
final RegExp _resolution = RegExp(r'^\d{3,4}P$');
final RegExp _bitDepth = RegExp(r'^\d{1,2}B$');

_Word? _meaning(String token) {
  final word = _vocabulary[token];
  if (word != null) return word;
  if (_resolution.hasMatch(token)) return _Word.noise;
  if (_bitDepth.hasMatch(token)) return _Word.noise;
  // « MUTLI », « MULIT », « MULTII »: providers misspell it often.
  if (token.length >= 4 &&
      token.length <= 6 &&
      token.startsWith('M') &&
      similarity(token, 'MULTI') >= 0.75) {
    return _Word.multi;
  }
  return null;
}

/// The tags read in a name, one group at a time.
final class _TagReading {
  AudioVersion? audio;
  String? subtitles;
  bool uhd = false;
  bool hdr = false;
  RecordingQuality recording = RecordingQuality.normal;
  int? year;

  /// Reads the text of a group between brackets or parentheses, or of a
  /// second prefix. Returns whether it holds only tags, to take it out of
  /// the title.
  bool readGroup(String content) {
    final tokens = _tokens(content);
    if (tokens.isEmpty) return true;
    if (tokens.length == 1) {
      final year = int.tryParse(tokens.single);
      if (year != null && tokens.single.length == 4) {
        final value = _year(tokens.single);
        if (value == null) return false;
        this.year ??= value;
        return true;
      }
      if (_crc.hasMatch(tokens.single)) return true;
    }
    final meanings = tokens.map(_meaning).toList();
    if (meanings.contains(null) ||
        meanings.every((meaning) => meaning == _Word.language)) {
      return false;
    }
    readWords(tokens);
    return true;
  }

  /// Reads the tags among [tokens]; the other words are skipped.
  void readWords(List<String> tokens) {
    final meanings = <_Word>{};
    String? language;
    for (final token in tokens) {
      final meaning = _meaning(token);
      if (meaning == null) continue;
      meanings.add(meaning);
      language ??= _subtitleLanguages[token];
    }
    if (meanings.contains(_Word.uhd)) uhd = true;
    if (meanings.contains(_Word.hdr)) hdr = true;
    if (meanings.contains(_Word.camera)) {
      recording = RecordingQuality.camera;
    } else if (meanings.contains(_Word.telesync) &&
        recording == RecordingQuality.normal) {
      recording = RecordingQuality.telesync;
    }
    final multi = meanings.contains(_Word.multi);
    final subtitled =
        meanings.contains(_Word.sub) || meanings.contains(_Word.vost);
    if (multi && (meanings.contains(_Word.audio) || !subtitled)) {
      _hear(AudioVersion.multi);
    } else if (subtitled) {
      _hear(AudioVersion.subtitled);
      if (audio == AudioVersion.subtitled) subtitles ??= language;
    } else if (meanings.contains(_Word.original)) {
      _hear(AudioVersion.original);
    } else if (meanings.contains(_Word.dubbed)) {
      _hear(AudioVersion.dubbed);
    }
  }

  /// Keeps the strongest of the sounds read: several audio tracks, then
  /// subtitles, then the original version, then a dubbed one.
  void _hear(AudioVersion heard) {
    if (audio == null || _strength[heard]! > _strength[audio]!) audio = heard;
  }

  static const Map<AudioVersion, int> _strength = {
    AudioVersion.dubbed: 0,
    AudioVersion.original: 1,
    AudioVersion.subtitled: 2,
    AudioVersion.multi: 3,
  };
}

/// ISO 639-1 codes of the prefixes of the providers. A prefix is a
/// language, or a country with one main language. The others are left out
/// and give no language: lists of several languages (« EXYU »,
/// « MULTI-LANG », « SC » for the Nordic countries, « AF » for Africa),
/// countries whose lists mix languages (« MY » Malaysia, « PH »
/// Philippines, « CA » Canada) and labels (« NF » for Netflix).
const Map<String, String> _languageCodes = {
  'FR': 'fr',
  'EN': 'en',
  'ENG': 'en',
  'UK': 'en',
  'GB': 'en',
  'US': 'en',
  'DE': 'de',
  // « [GE] SERIES » holds German series.
  'GE': 'de',
  'GER': 'de',
  'IT': 'it',
  'ES': 'es',
  // « [LT] LATINO MOVIES » holds Latin American Spanish movies.
  'LT': 'es',
  'LAT': 'es',
  'PT': 'pt',
  'BR': 'pt',
  'PT-BR': 'pt',
  'NL': 'nl',
  'PL': 'pl',
  'TR': 'tr',
  'AR': 'ar',
  'MA': 'ar',
  'GR': 'el',
  'RU': 'ru',
  'RO': 'ro',
  'BG': 'bg',
  'HU': 'hu',
  'DK': 'da',
  'SW': 'sv',
  'NO': 'no',
  'FI': 'fi',
  'JP': 'ja',
  'JA': 'ja',
  'KO': 'ko',
  'KR': 'ko',
  'TH': 'th',
  'ID': 'id',
  // India: Hindi, unless the list names another language (« TAMIL »).
  'IN': 'hi',
  'BL': 'hi',
  'IR': 'fa',
  'ALB': 'sq',
  'AL': 'sq',
  'KU': 'ku',
  'MT': 'mt',
  'IL': 'he',
  'PK': 'ur',
  // « [CH] CHINA » holds Chinese movies, not Swiss ones.
  'CH': 'zh',
  'CN': 'zh',
  'SOM': 'so',
};

/// The ISO 639-1 code of the language that lists mean by [code], if any.
String? languageOfCode(String? code) => _languageCodes[code];

/// Prefixes of the languages of India, in the lists that keep them in one
/// category: elsewhere they are countries.
const _indianCodes = {
  'TM': 'ta',
  'TG': 'te',
  'ML': 'ml',
  'KN': 'kn',
  'KD': 'kn',
  'PB': 'pa',
  'PU': 'pa',
  'GJ': 'gu',
  'MR': 'mr',
  'BN': 'bn',
};

/// Prefixes of regions of several languages, whose list may name its own:
/// « `[IN] TAMIL` », « IN| TELUGU| », « `[AF] SOMALI MOVIES` ».
const _regions = {'IN', 'AF'};

/// Languages a list of a region can name, misspelled at times
/// (« PENJABI », « TAML »).
const _regionLanguages = {
  'HINDI': 'hi',
  'BOLLYWOOD': 'hi',
  'TAMIL': 'ta',
  'TELUGU': 'te',
  'MALAYALAM': 'ml',
  'KANNADA': 'kn',
  'PUNJABI': 'pa',
  'GUJARATI': 'gu',
  'MARATHI': 'mr',
  'BENGALI': 'bn',
  'SOMALI': 'so',
};

/// The language of an entry's list: the category's, else the name's. The
/// [seconds] prefixes of the name can tell the language of a region.
String? _listLanguage(
  TitleCategory category,
  String? code,
  List<String> seconds,
) {
  final language = category.language;
  if (category.guessed && code != null) {
    final own = language == 'hi' ? _indianCodes[code] : null;
    return own ?? _languageOf(code, seconds) ?? language;
  }
  if (language != null) {
    return _regions.contains(category.code)
        ? _regionLanguage(seconds) ?? language
        : language;
  }
  if (code == null) return null;
  return _languageOf(code, [...seconds, ...category.words]);
}

/// The language of [code], or for a region, the one that [words] name.
String? _languageOf(String code, List<String> words) =>
    (_regions.contains(code) ? _regionLanguage(words) : null) ??
    _languageCodes[code];

/// The language that the words of a category name, as « PUNJABI ».
String? languageOfWords(List<String> words) => _regionLanguage(words);

String? _regionLanguage(List<String> words) {
  for (final word in words) {
    for (final MapEntry(key: name, value: language)
        in _regionLanguages.entries) {
      if (word[0] == name[0] && similarity(word, name) >= 0.8) return language;
    }
  }
  return null;
}

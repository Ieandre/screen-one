// Long regular expressions are split in adjacent strings.
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/src/text.dart';

/// What the name of one of the provider's entries says.
final class EntryName {
  /// Creates what a name says.
  const new({
    required this.base,
    this.prefix = '',
    this.quality = ChannelQuality.unknown,
    this.backup = false,
    this.eventOnly = false,
    this.info = '',
    this.loop = false,
  });

  /// The name without its prefix, quality and tags: « TF1 » for
  /// `FR| TF1 FHD [BK]`.
  final String base;

  /// The provider's prefix, upper-cased: « FR » for « FR| TF1 ».
  final String prefix;

  /// The picture quality the name gives.
  final ChannelQuality quality;

  /// Whether the provider marks the entry as a backup.
  final bool backup;

  /// Whether the provider says the channel shows events only.
  final bool eventOnly;

  /// The match information between brackets, such as « Lens vs Lille ».
  final String info;

  /// Whether the entry loops on one show (« OD DISNEY+ | THE CHI »).
  final bool loop;
}

/// Decorations that providers list as channels: « ✦●✦ FRANCE ✦●✦ ».
final RegExp separator = pattern(r'^\s*\W*[✦●★◆•#=─━▬*~_]{2,}|✦●✦');

/// The provider's own entries, such as « Account Information ».
final RegExp accountInformation = pattern(
  r'^\s*Acc?ou?nt Information',
  ignoreCase: true,
);

final RegExp _prefix = pattern(
  r'^\s*\|?\s*([A-Z0-9][A-Z0-9/+\-]{1,7})\s*[|:]\s*',
);
final RegExp _otherPrefix = pattern(
  r'^\s*\((FR|EN|AR|ES|PT)\)\s*|^\s*([A-Za-z]{2,6}-[A-Za-z]{2,8})\s*\|\s*',
);
final RegExp _loop = pattern(r'^OD\s+([^|]+)\|\s*(.+)$');
final RegExp _brackets = pattern(
  r'\s*\[([^\]]*\b(?:vs?\.?|x|@)\b[^\]]*|[^\]]*\d{4}-\d{2}-\d{2}[^\]]*|'
  r'[^\]]*\d{1,2}(?::\d{2})?\s*(?:am|pm)[^\]]*)\]',
  ignoreCase: true,
);
final RegExp _tags = pattern(
  r'\s*[\[(]\s*(NO EVENTS?|BK\d*|BACK-?UP|EVENT ONLY|LIVE ONLY|VIP|KM)\s*'
  r'[\])]|\s*-\s*\(?\s*(EVENT ONLY|LIVE ONLY)\s*\)?',
  ignoreCase: true,
);
final List<(RegExp, ChannelQuality)> _qualities = [
  (pattern(r'\b(4K|UHD)\b', ignoreCase: true), ChannelQuality.uhd),
  (
    pattern(r'\b(FHD|FULL ?HD|1080[PI]?)\b', ignoreCase: true),
    ChannelQuality.fullHd,
  ),
  (pattern(r'\b(HEVC|H\.?265)\b', ignoreCase: true), ChannelQuality.hevc),
  (pattern(r'\b(HD|720P)\b', ignoreCase: true), ChannelQuality.hd),
  (pattern(r'\bSD\b', ignoreCase: true), ChannelQuality.sd),
];
final RegExp _noise = pattern(
  r'\b(50 ?FPS|60 ?FPS|RAW|LQ|H\.?264)\b',
  ignoreCase: true,
);
final RegExp _emptyParentheses = pattern(r'\s*\(\s*\)\s*|\s+-\s*$|^\s*-\s+');
final RegExp _manySpaces = pattern(r'\s{2,}');
final RegExp _labelDash = pattern(r'^\((\w+)\)\s*-\s*');

/// Reads the name of one of the provider's entries.
EntryName readEntryName(String raw) {
  var s = raw.replaceAll('‎', '').trim();
  var prefix = '';
  for (var round = 0; round < 2; round++) {
    final match = _prefix.firstMatch(s) ?? _otherPrefix.firstMatch(s);
    if (match == null) break;
    if (prefix.isEmpty) {
      prefix = [
        for (var group = 1; group <= match.groupCount; group++) match[group],
      ].firstWhere((text) => text != null && text.isNotEmpty)!;
      prefix = upper(prefix);
    }
    s = s.substring(match.end);
  }
  final loop = _loop.firstMatch(s);
  if (loop != null) s = loop[2]!;
  var info = '';
  final brackets = _brackets.firstMatch(s);
  if (brackets != null) {
    info = brackets[1]!;
    s = s.substring(0, brackets.start) + s.substring(brackets.end);
  }
  final tags = [
    for (final match in _tags.allMatches(s))
      for (final group in [match[1], match[2]])
        if (group != null && group.isNotEmpty) upper(group),
  ];
  s = s.replaceAll(_tags, ' ');
  ChannelQuality? quality;
  for (final (words, wordQuality) in _qualities) {
    if (words.hasMatch(s)) {
      quality ??= wordQuality;
      s = s.replaceAll(words, ' ');
    }
  }
  s = s.replaceAll(_noise, ' ').replaceAll(_emptyParentheses, ' ');
  s = stripChars(s.replaceAll(_manySpaces, ' '), ' -|:');
  s = s.replaceFirstMapped(_labelDash, (match) => '${match[1]} ');
  return EntryName(
    base: s,
    prefix: prefix,
    quality: quality ?? ChannelQuality.unknown,
    backup: tags.any(
      (tag) => tag.startsWith('BK') || tag.replaceAll('-', '') == 'BACKUP',
    ),
    eventOnly: tags.any((tag) => tag.contains('ONLY')),
    info: info,
    loop: loop != null,
  );
}

/// Short words kept in lower case inside a name written in capitals.
const _smallWords = {
  'de', 'du', 'des', 'la', 'le', 'les', 'et', 'en', 'd', 'l', 'a', //
  'do', 'da', 'dos', 'e',
};

/// Acronyms kept in capitals.
const _acronyms = {
  'TV', 'HD', 'BFM', 'RMC', 'OCS', 'MTV', 'NRJ', 'RTL', 'KTO', 'IDF1', //
  'TV5', 'M6', 'W9', 'NBA', 'NFL', 'NHL', 'PPV', 'BBC', 'CNN', 'LCI', //
  'LCP', 'TMC', 'TFX', 'CGTN', 'RT', 'AB1', 'AB3', 'TV8', 'TVM3', 'TLC', //
  'HGTV', 'AMC', 'TNT', 'TBS', 'TCM', 'GNT', 'PFC', 'FFF', 'UFC', 'UEFA', //
  'FIFA', 'OL', 'OM', 'DAZN', 'SBT', 'RTS', 'RSI', 'SRF', 'VTM', 'VRT', //
  'NPO', 'TVA', 'RDS', 'LCN', 'ICI', 'RDI', 'ARTV', 'MCM', 'LFM', 'RFM', //
  'TVO', 'APTN', 'TFO', 'CPAC', 'EWTN', 'AHC', 'QUB', 'BX1', 'LN24', 'MNM', //
  'XITE', 'VOO', 'BBLACK', 'IOTV', 'KMT', 'TMA', 'MGGTV', 'ESPN', 'NCAA', //
  'VIP', 'USA', 'UK', 'F1', 'MX', 'FR', 'ID', 'TV2', 'TV4', 'SVT', 'ATP', //
  'WTA', 'TTV', 'DR', 'NRK', 'ORF', 'ZDF', 'ARD', 'RAI', 'MLB', 'MLS', //
  'WWE', 'AEW', 'PGA', 'UHD', 'BE1', 'E!', 'BIS', 'CNA',
};

/// French words whose accents a name in capitals loses.
const _frenchAccents = {
  'Tele': 'Télé',
  'Television': 'Télévision',
  'Meteo': 'Météo',
  'Decouverte': 'Découverte',
  'Cinema': 'Cinéma',
  'Serie': 'Série',
  'Series': 'Séries',
  'Premiere': 'Première',
  'Ecran': 'Écran',
  'Equipe': 'Équipe',
  'Evenement': 'Événement',
  'Evenements': 'Événements',
};

/// The countries whose channel names are in French.
const Set<String> frenchSpeaking = {'FR', 'BE', 'CH', 'QC'};

final RegExp _threeCapitals = pattern('[A-Z]{3}');
final RegExp _notAcronymCharacter = pattern('[^A-Z0-9!]');
final RegExp _numberedWord = pattern(r'^[A-Z]?\d+[A-Z]?\+?$');
final RegExp _digit = pattern(r'\d');
final RegExp _elision = pattern(r"\bL'(\w)");
final List<(RegExp, String)> _frenchAccentPatterns = [
  for (final MapEntry(:key, :value) in _frenchAccents.entries)
    (pattern('\\b$key\\b'), value),
];

/// [name] in mixed case when it is written in capitals: « CANAL+ SPORT »
/// becomes « Canal+ Sport », acronyms and numbers kept. French words get
/// their accents back when [french] holds.
String smartCase(String name, {required bool french}) {
  if (name != upper(name) || !_threeCapitals.hasMatch(name)) {
    return brandCase(name);
  }
  final out = <String>[];
  for (final (index, word) in words(name).indexed) {
    final bare = word.replaceAll(_notAcronymCharacter, '');
    if (_acronyms.contains(bare) ||
        _numberedWord.hasMatch(word) ||
        _digit.hasMatch(word) && word.runes.length <= 4) {
      out.add(word);
    } else if (index > 0 && _smallWords.contains(lower(word))) {
      out.add(lower(word));
    } else {
      out.add(word.split('-').map(_capitalized).join('-'));
    }
  }
  var text = out
      .join(' ')
      .replaceAllMapped(_elision, (match) => "L'${upper(match[1]!)}");
  if (french) {
    for (final (word, accented) in _frenchAccentPatterns) {
      text = text.replaceAll(word, accented);
    }
  }
  return brandCase(text);
}

String _capitalized(String word) {
  if (word.isEmpty) return word;
  final first = String.fromCharCode(word.runes.first);
  return first + lower(word.substring(first.length));
}

final RegExp _beinSports = pattern(r'^bein[ -]sports?\b', ignoreCase: true);
final RegExp _numberedBrand = pattern(
  r'\b(MAX|EXTRA) ?(\d+)\b',
  ignoreCase: true,
);

/// [name] with the official spelling of a few brands, whatever its case:
/// « Bein Sports MAX4 » becomes « beIN SPORTS MAX 4 ».
String brandCase(String name) => name
    .replaceFirst(_beinSports, 'beIN SPORTS')
    .replaceAllMapped(
      _numberedBrand,
      (match) => '${match[1]!.toUpperCase()} ${match[2]}',
    );

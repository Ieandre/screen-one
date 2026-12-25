import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/src/categories.dart';
import 'package:screen_one_sorting/src/names.dart';
import 'package:screen_one_sorting/src/text.dart';

/// How the groups of playlists write countries and languages, besides the
/// words of the categories of providers. The order matters: languages come
/// last, « BELGIQUE FRANCAISE » is Belgium.
const _groupWords = <String, String>{
  'QUEBEC': 'QC',
  'UNITED STATES': 'US',
  'ETATS-UNIS': 'US',
  'US': 'US',
  'UNITED KINGDOM': 'GB',
  'ROYAUME-UNI': 'GB',
  'ESPAGNE': 'ES',
  'ALLEMAGNE': 'DE',
  'ITALIE': 'IT',
  'PAYS-BAS': 'NL',
  'BELGIQUE': 'BE',
  'SUISSE': 'CH',
  'AUTRICHE': 'AT',
  'IRLANDE': 'IE',
  'POLOGNE': 'PL',
  'ROUMANIE': 'RO',
  'GRECE': 'GR',
  'TURKEY': 'TR',
  'TURQUIE': 'TR',
  'CZECHIA': 'CZ',
  'ISRAEL': 'IL',
  'BRESIL': 'BR',
  'MEXIQUE': 'MX',
  'INDE': 'IN',
  'JAPON': 'JP',
  'CHINE': 'CN',
  'THAILAND': 'TH',
  'PHILIPPINES': 'PH',
  'MAROC': 'MA',
  'ALGERIE': 'DZ',
  'TUNISIE': 'TN',
  'EGYPTE': 'EG',
  'LIBAN': 'LB',
  'SAUDI ARABIA': 'SA',
  'CAMEROUN': 'CM',
  'FR': 'FR',
  'FRENCH': 'FR',
  'FRANCAIS': 'FR',
  'FRANCAISE': 'FR',
  'FRANCAISES': 'FR',
  'ARABIC': Regions.arabWorld,
  'ARABE': Regions.arabWorld,
};

/// The genres of the groups, besides those of the categories of providers.
final List<(RegExp, ChannelGenre)> _groupGenres = [
  (pattern(r'XXX|18 ?\+|\+ ?18'), ChannelGenre.adult),
  (pattern(r'\bINFOS?\b|ACTUALITE'), ChannelGenre.news),
  (pattern('JEUNESSE|CHILDREN|ANIMATION'), ChannelGenre.kids),
  (pattern(r'\bFILMS?\b'), ChannelGenre.movies),
  (pattern('RELIGI'), ChannelGenre.other),
];

final RegExp _events = pattern('PPV|EVENT|FIXTURE');
final RegExp _codeFirst = pattern(r'^[\[(|\s]*([A-Z]{2})\s*[|:\-\])]\s*');
final RegExp _guideCountry = RegExp(r'\.([a-z]{2})(?:@.*)?$');
final RegExp _bracketCode = pattern(r'^\s*\[([A-Z]{2})\]\s*');
final RegExp _remarks = pattern(
  r'\s*\[(?:not 24/7|geo-?blocked)\]',
  ignoreCase: true,
);
final RegExp _smallPicture = pattern(
  r'\((?:240|360|404|432|480|540|576)[pi]\)',
  ignoreCase: true,
);

/// The codes that the sorting writes and that are not those of ISO 3166.
const _ownCodes = {'QC', 'YU', 'KU', 'SC', 'LA', 'CB'};

/// The country of the prefix [code], as providers write it: `AR` is the
/// Arab world.
String? _countryOfPrefix(String code) => switch (code) {
  'UK' => 'GB',
  'AR' => Regions.arabWorld,
  'AF' => Regions.africa,
  _ when code.length == 2 && continents.containsKey(code) => code,
  _ => null,
};

/// Reads the group of a playlist, such as « France », « FR: Sport » or
/// « Kids ». Playlists have no common form: unlike `readCategory`, it says
/// no genre rather than sports when it does not know.
CategoryInfo readGroup(String group) {
  final category = readCategory(group);
  if (category.junk ||
      category.country != Regions.international ||
      category.genre == ChannelGenre.adult ||
      category.genre == ChannelGenre.nonStop ||
      category.subgroup != null) {
    return category;
  }
  final (country, left) = _countryIn(stripAccents(upper(group.trim())));
  return CategoryInfo(
    name: category.name,
    country: country ?? Regions.international,
    genre: left.isEmpty ? null : genreIn(left, _groupGenres) ?? genreIn(left),
    eventLike: _events.hasMatch(left),
  );
}

/// The country that [label] tells, and what is left of it.
(String?, String) _countryIn(String label) {
  if (_codeFirst.firstMatch(label) case final match?) {
    if (_countryOfPrefix(match[1]!) case final country?) {
      return (country, label.substring(match.end).trim());
    }
  }
  for (final (find, country) in _countries) {
    if (find.firstMatch(label) case final match?) {
      return (country, label.replaceRange(match.start, match.end, ' ').trim());
    }
  }
  return (null, label);
}

final List<(RegExp, String)> _countries = [
  for (final (word, country) in [
    ...countryWords,
    for (final MapEntry(:key, :value) in _groupWords.entries) (key, value),
  ])
    (RegExp('(?<![A-Z])${RegExp.escape(word)}(?![A-Z])'), country),
];

/// [name], an entry of a playlist, as providers would write it: its country
/// first (« FR| TF1 »), a known quality (« TF1 (576p) »), and without the
/// remarks that public lists add in square brackets.
String entryNameOfPlaylist(String name) => name
    .replaceFirstMapped(_bracketCode, (match) => '${match[1]}| ')
    .replaceAll(_remarks, '')
    .replaceAll(_smallPicture, 'SD');

/// The country of an entry of a playlist whose group tells none: the prefix
/// of its [name], else the end of [guideId], its identifier in the TV guide
/// (« TF1.fr »). Null when neither tells it.
String? countryOfEntry(EntryName name, String? guideId) {
  final prefix = name.prefix.split('-').first;
  if (_countryOfPrefix(prefix) case final country?) return country;
  final match = _guideCountry.firstMatch(guideId?.toLowerCase() ?? '');
  final code = match?[1]?.toUpperCase();
  if (code == 'UK') return 'GB';
  return code != null &&
          !_ownCodes.contains(code) &&
          continents.containsKey(code)
      ? code
      : null;
}

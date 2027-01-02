import 'package:screen_one_sorting/src/categories.dart';
import 'package:screen_one_sorting/src/text.dart';

/// How lists name countries and regions, besides the words of
/// `readCategory`: in English, in French and in their own language, in
/// capitals and without accents.
const _places = <String, String>{
  'CANADA FRANCAISE': 'QC',
  'FRENCH CANADA': 'QC',
  'CANADA FRENCH': 'QC',
  'QUEBEC': 'QC',
  'UNITED STATES': 'US',
  'ETATS-UNIS': 'US',
  'ETATS UNIS': 'US',
  'LATIN AMERICA': 'LA',
  'AMERICA LATINA': 'LA',
  'SOUTH AMERICA': 'LA',
  'AMERICA': 'US',
  'UNITED KINGDOM': 'GB',
  'ROYAUME-UNI': 'GB',
  'ROYAUME UNI': 'GB',
  'GREAT BRITAIN': 'GB',
  'ENGLAND': 'GB',
  'ANGLETERRE': 'GB',
  'ESPANA': 'ES',
  'ESPAGNE': 'ES',
  'DEUTSCHLAND': 'DE',
  'ALLEMAGNE': 'DE',
  'ITALIA': 'IT',
  'ITALIE': 'IT',
  'NEDERLAND': 'NL',
  'NETHERLAND': 'NL',
  'HOLLAND': 'NL',
  'PAYS-BAS': 'NL',
  'PAYS BAS': 'NL',
  'BELGIQUE': 'BE',
  'BELGIE': 'BE',
  'SUISSE': 'CH',
  'SWISS': 'CH',
  'SCHWEIZ': 'CH',
  'SVIZZERA': 'CH',
  'AUTRICHE': 'AT',
  'OSTERREICH': 'AT',
  'IRLANDE': 'IE',
  'POLOGNE': 'PL',
  'POLSKA': 'PL',
  'ROUMANIE': 'RO',
  'BULGARIE': 'BG',
  'HONGRIE': 'HU',
  'HUNGARIA': 'HU',
  'MAGYAR': 'HU',
  'GRECE': 'GR',
  'HELLAS': 'GR',
  'CHYPRE': 'CY',
  'TURKEY': 'TR',
  'TURKIYE': 'TR',
  'TURQUIE': 'TR',
  'RUSSIE': 'RU',
  'CZECHIA': 'CZ',
  'TCHEQUIE': 'CZ',
  'SLOVAQUIE': 'SK',
  'SUEDE': 'SE',
  'SVERIGE': 'SE',
  'DANEMARK': 'DK',
  'DANMARK': 'DK',
  'NORVEGE': 'NO',
  'NORGE': 'NO',
  'FINLANDE': 'FI',
  'SUOMI': 'FI',
  'ISLANDE': 'IS',
  'SCANDINAVIA': 'SC',
  'NORDIC': 'SC',
  'ALBANIE': 'AL',
  'SHQIP': 'AL',
  'KOSOVO': 'AL',
  'GEORGIE': 'GE',
  'ARMENIE': 'AM',
  'AZERBAYCAN': 'AZ',
  'KURDISTAN': 'KU',
  'SERBIA': 'YU',
  'SRBIJA': 'YU',
  'SERBIE': 'YU',
  'CROATIA': 'YU',
  'HRVATSKA': 'YU',
  'CROATIE': 'YU',
  'BOSNIA': 'YU',
  'BOSNIE': 'YU',
  'SLOVENIA': 'YU',
  'SLOVENIE': 'YU',
  'MACEDONIA': 'YU',
  'MACEDOINE': 'YU',
  'MONTENEGRO': 'YU',
  'YUGOSLAVIA': 'YU',
  'EX-YU': 'YU',
  'EX YU': 'YU',
  'BALKAN': 'YU',
  'BRASIL': 'BR',
  'BRESIL': 'BR',
  'MEXIQUE': 'MX',
  'ARGENTINE': 'AR',
  'COLOMBIE': 'CO',
  'PEROU': 'PE',
  'CHILI': 'CL',
  'DOMINICANA': 'DO',
  'LATIN': 'LA',
  'LATAM': 'LA',
  'CARRIBEAN': 'CB',
  'CARAIBES': 'CB',
  'INDE': 'IN',
  'JAPON': 'JP',
  'CHINE': 'CN',
  'COREE': 'KR',
  'THAILAND': 'TH',
  'THAILANDE': 'TH',
  'PHILIPPINES': 'PH',
  'PHILIPENNES': 'PH',
  'ISRAEL': 'IL',
  'AUSTRALIE': 'AU',
  'NOUVELLE-ZELANDE': 'NZ',
  'MAROC': 'MA',
  'ALGERIE': 'DZ',
  'TUNISIE': 'TN',
  'LIBYE': 'LY',
  'EGYPTE': 'EG',
  'LIBAN': 'LB',
  'SYRIE': 'SY',
  'SAUDI ARABIA': 'SA',
  'SAOUDI': 'SA',
  'KSA': 'SA',
  'IRAK': 'IQ',
  'UAE': 'AE',
  'CAMEROUN': 'CM',
  'SOMALIE': 'SO',
  'AFRICA': Regions.africa,
  'AFRIQUE': Regions.africa,
  'MALI': Regions.africa,
};

/// The languages that tell a country when no country is named: « CHAÎNES
/// FRANÇAISES ». English is of too many countries to tell one.
const _languages = <String, String>{
  'FRENCH': 'FR',
  'FRANCAIS': 'FR',
  'FRANCAISE': 'FR',
  'FRANCAISES': 'FR',
  'GERMAN': 'DE',
  'DEUTSCH': 'DE',
  'ITALIAN': 'IT',
  'ITALIANO': 'IT',
  'SPANISH': 'ES',
  'ESPANOL': 'ES',
  'PORTUGUESE': 'PT',
  'PORTUGUES': 'PT',
  'DUTCH': 'NL',
  'BELGISCH': 'BE',
  'POLISH': 'PL',
  'POLSKIE': 'PL',
  'SWEDISH': 'SE',
  'SVENSKA': 'SE',
  'DANISH': 'DK',
  'DANSK': 'DK',
  'NORWEGIAN': 'NO',
  'NORSK': 'NO',
  'FINNISH': 'FI',
  'GREEK': 'GR',
  'TURKISH': 'TR',
  'RUSSIAN': 'RU',
  'ALBANIAN': 'AL',
  'ROMANIAN': 'RO',
  'BULGARIAN': 'BG',
  'HUNGARIAN': 'HU',
  'PERSIAN': 'IR',
  'HINDI': 'IN',
  'BOLLYWOOD': 'IN',
  'ARABIC': Regions.arabWorld,
  'ARABE': Regions.arabWorld,
  'ARABES': Regions.arabWorld,
  'ARAB': Regions.arabWorld,
};

/// Codes of lists that are not those of ISO 3166, and the ones that lists
/// use in another sense: `AR` is the Arab world far more often than
/// Argentina.
const _codes = <String, String>{
  'UK': 'GB',
  'ENG': 'GB',
  'USA': 'US',
  'FRA': 'FR',
  'GER': 'DE',
  'DEU': 'DE',
  'ITA': 'IT',
  'SPA': 'ES',
  'ESP': 'ES',
  'POR': 'PT',
  'NED': 'NL',
  'BEL': 'BE',
  'SUI': 'CH',
  'AUT': 'AT',
  'SWE': 'SE',
  'SW': 'SE',
  'NOR': 'NO',
  'DEN': 'DK',
  'DNK': 'DK',
  'FIN': 'FI',
  'POL': 'PL',
  'ROM': 'RO',
  'ROU': 'RO',
  'BGR': 'BG',
  'HUN': 'HU',
  'GRE': 'GR',
  'GRC': 'GR',
  'TUR': 'TR',
  'RUS': 'RU',
  'CZE': 'CZ',
  'UKR': 'UA',
  'ALB': 'AL',
  'ARM': 'AM',
  'EXYU': 'YU',
  'EX-YU': 'YU',
  'RS': 'YU',
  'SRB': 'YU',
  'HR': 'YU',
  'BA': 'YU',
  'BIH': 'YU',
  'MK': 'YU',
  'AR': Regions.arabWorld,
  'ARA': Regions.arabWorld,
  'ARB': Regions.arabWorld,
  'AF': Regions.africa,
  'AFR': Regions.africa,
  'LAT': 'LA',
  'LATINO': 'LA',
  'LATAM': 'LA',
  'CAR': 'CB',
  'ARG': 'AR',
  'BRA': 'BR',
  'MEX': 'MX',
  'COL': 'CO',
  'CHI': 'CL',
  'PER': 'PE',
  'ECU': 'EC',
  'URU': 'UY',
  'VEN': 'VE',
  'CAN': 'CA',
  'AUS': 'AU',
  'NZL': 'NZ',
  'IND': 'IN',
  'PAK': 'PK',
  'AFG': 'AF',
  'IRN': 'IR',
  'ISR': 'IL',
  'JPN': 'JP',
  'KOR': 'KR',
  'CHN': 'CN',
  'KSA': 'SA',
  'UAE': 'AE',
  'EGY': 'EG',
  'MAR': 'MA',
  'ALG': 'DZ',
  'TUN': 'TN',
  'SOM': 'SO',
  'SEN': 'SN',
};

/// The codes that the sorting gives a sense of its own: a list that writes
/// them means the country of ISO 3166, unknown to the sorting.
const _ownCodes = {'LA', 'SC', 'KU', 'CB', 'YU', 'QC'};

/// The country that the code [code] stands for in most lists, if any.
String? countryOfCode(String code) =>
    _codes[code] ??
    (code.length == 2 && continents.containsKey(code) ? code : null);

/// The country of [code] as a guide identifier writes it after its dot
/// (« TF1.fr »): an internet domain, never a region.
String? countryOfDomain(String code) => switch (code) {
  'UK' => 'GB',
  'RS' || 'HR' || 'BA' || 'MK' || 'SI' || 'ME' => 'YU',
  _ when _ownCodes.contains(code) => null,
  _ => continents.containsKey(code) ? code : null,
};

final List<(RegExp, String)> _placePatterns = _patterns([
  for (final MapEntry(:key, :value) in _places.entries) (key, value),
  for (final (word, code) in countryWords)
    // Too short to be read anywhere in a name: they are codes.
    if (word.length > 2) (word, code),
]);
final List<(RegExp, String)> _languagePatterns = _patterns([
  for (final MapEntry(:key, :value) in _languages.entries) (key, value),
]);

/// The longest words first: « CANADA FRANCAIS » before « CANADA ».
List<(RegExp, String)> _patterns(List<(String, String)> words) => [
  for (final (word, code) in [
    ...words,
  ]..sort((a, b) => b.$1.length.compareTo(a.$1.length)))
    (RegExp('(?<![A-Z])${RegExp.escape(word)}(?![A-Z])'), code),
];

/// The countries that the words of [label] name, in capitals and without
/// accents, those of its languages last, and what is left of it.
({List<String> countries, String left}) placesIn(String label) {
  var left = label;
  final countries = <String>[];
  for (final (find, code) in _placePatterns.followedBy(_languagePatterns)) {
    if (!find.hasMatch(left)) continue;
    left = left.replaceAll(find, ' ');
    if (!countries.contains(code)) countries.add(code);
  }
  return (countries: countries, left: left.replaceAll(_spaces, ' ').trim());
}

final RegExp _spaces = RegExp(r'\s+');

/// [label] as [placesIn] reads it.
String foldedLabel(String label) => stripAccents(upper(plainLetters(label)));

/// [text] with its raised, styled and circled letters written plainly
/// (« TF1 ᴴᴰ » gives « TF1 HD ») and its flags as codes between brackets
/// (« 🇫🇷 TF1 » gives « `[FR] TF1` »). Accents are kept.
String plainLetters(String text) {
  if (!text.contains(_styled)) return text;
  return text
      .replaceAllMapped(_flag, (match) {
        final [first, second] = match[0]!.runes.toList();
        final code = String.fromCharCodes([
          first - _firstFlagLetter + 0x41,
          second - _firstFlagLetter + 0x41,
        ]);
        return '[$code] ';
      })
      .replaceAllMapped(_raisedWord, (match) {
        final plain = stripAccents(match[0]!);
        final start = match.start;
        final glued = start > 0 && !_space.hasMatch(text[start - 1]);
        return glued ? ' $plain' : plain;
      })
      .replaceAll(_spaces, ' ')
      .trim();
}

/// [title] with only its raised quality words written plainly (« Dune ⁴ᴷ »):
/// other raised letters are part of it (« `[REC]⁴` »).
String plainQualities(String title) => title.contains(_styled)
    ? title.replaceAllMapped(_raisedWord, (match) {
        final plain = stripAccents(match[0]!).toUpperCase();
        return _qualityWord.hasMatch(plain) ? ' $plain ' : match[0]!;
      })
    : title;

final RegExp _qualityWord = RegExp(r'^(?:4K|8K|UHD|FHD|HD|SD|HEVC|HDR|RAW)$');

const _firstFlagLetter = 0x1f1e6;
const _raisedLetters =
    r'\u02b0-\u02b8\u1d2c-\u1d6a\u1d9c-\u1dbf\u2070-\u209c\u2c7c\u2c7d'
    r'\u{1d400}-\u{1d7ff}';
const _flagLetters = r'\u{1f1e6}-\u{1f1ff}';
final RegExp _styled = RegExp('[$_raisedLetters$_flagLetters]', unicode: true);
final RegExp _raisedWord = RegExp('[$_raisedLetters]+', unicode: true);
final RegExp _flag = RegExp('[$_flagLetters]{2}', unicode: true);
final RegExp _space = RegExp(r'[\s\[(|]');

// Long regular expressions are split in adjacent strings.
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/src/text.dart';

/// The parts of the world in which the screens list the countries.
enum Continent {
  /// Europe.
  europe,

  /// North, Central and South America.
  americas,

  /// The Arab world.
  arabWorld,

  /// Africa.
  africa,

  /// Asia and Oceania.
  asiaOceania,

  /// Channels of no country, mostly big sports events.
  international,
}

/// A country or region as it can appear in a category name.
typedef _CountryWord = (String word, String code, Continent continent);

/// The countries and regions read in category names. The order matters:
/// the most precise words come first.
const List<_CountryWord> _countryWords = [
  ('CANADA FRANÇAIS', 'QC', Continent.americas),
  ('CANADA', 'CA', Continent.americas),
  ('USA', 'US', Continent.americas),
  ('FRANCE', 'FR', Continent.europe),
  ('SPAIN', 'ES', Continent.europe),
  ('GERMANY', 'DE', Continent.europe),
  ('PORTUGAL', 'PT', Continent.europe),
  ('NETHERLANDS', 'NL', Continent.europe),
  ('ITALY', 'IT', Continent.europe),
  ('MALTA', 'MT', Continent.europe),
  // Before UK, which it starts with.
  ('UKRAINE', 'UA', Continent.europe),
  ('UK', 'GB', Continent.europe),
  ('IRELAND', 'IE', Continent.europe),
  ('AUSTRIA', 'AT', Continent.europe),
  ('BELGIUM', 'BE', Continent.europe),
  ('SWEDEN', 'SE', Continent.europe),
  ('DENMARK', 'DK', Continent.europe),
  ('FINLAND', 'FI', Continent.europe),
  ('NORWAY', 'NO', Continent.europe),
  ('POLAND', 'PL', Continent.europe),
  ('ICELAND', 'IS', Continent.europe),
  ('SWITZERLAND', 'CH', Continent.europe),
  ('ROMANIA', 'RO', Continent.europe),
  ('HUNGARY', 'HU', Continent.europe),
  ('BULGARIA', 'BG', Continent.europe),
  ('GREECE', 'GR', Continent.europe),
  ('CYPRUS', 'CY', Continent.europe),
  ('RUSSIA', 'RU', Continent.europe),
  ('CZECH', 'CZ', Continent.europe),
  ('LITHUANIA', 'LT', Continent.europe),
  ('LATVIA', 'LV', Continent.europe),
  ('SLOVAKIA', 'SK', Continent.europe),
  ('GEORGIA', 'GE', Continent.europe),
  ('ALBANIA', 'AL', Continent.europe),
  ('EXYU', 'YU', Continent.europe),
  ('TURK', 'TR', Continent.europe),
  ('KURDISH', 'KU', Continent.europe),
  ('EZIDXAN', 'KU', Continent.europe),
  ('AZERBAIJAN', 'AZ', Continent.europe),
  ('ARMENIA', 'AM', Continent.europe),
  ('ESTONIA', 'EE', Continent.europe),
  ('SCANDINAVE', 'SC', Continent.europe),
  ('LATINO', 'LA', Continent.americas),
  ('MEXICO', 'MX', Continent.americas),
  ('CARIBBEAN', 'CB', Continent.americas),
  ('SURINAME', 'SR', Continent.americas),
  ('PANAMA', 'PA', Continent.americas),
  ('ARGENTINA', 'AR', Continent.americas),
  ('BOLIVIA', 'BO', Continent.americas),
  ('BRAZIL', 'BR', Continent.americas),
  ('CHILE', 'CL', Continent.americas),
  ('COLOMBIA', 'CO', Continent.americas),
  ('ECUADOR', 'EC', Continent.americas),
  ('EL SALVADOR', 'SV', Continent.americas),
  ('COSTA RICA', 'CR', Continent.americas),
  ('HONDURAS', 'HN', Continent.americas),
  ('PARAGUAY', 'PY', Continent.americas),
  ('PERU', 'PE', Continent.americas),
  ('URUGUAY', 'UY', Continent.americas),
  ('VENEZUELA', 'VE', Continent.americas),
  ('HAITI', 'HT', Continent.americas),
  ('DOMINICAN', 'DO', Continent.americas),
  ('GUATEMALA', 'GT', Continent.americas),
  ('NICARAGUA', 'NI', Continent.americas),
  ('INDIA', 'IN', Continent.asiaOceania),
  ('PAKISTAN', 'PK', Continent.asiaOceania),
  ('IRAN', 'IR', Continent.asiaOceania),
  ('ISRA', 'IL', Continent.asiaOceania),
  ('AFGHANISTAN', 'AF', Continent.asiaOceania),
  ('KAZAKHSTAN', 'KZ', Continent.asiaOceania),
  ('AUSTRALIA', 'AU', Continent.asiaOceania),
  ('JAPAN', 'JP', Continent.asiaOceania),
  ('INDONESIA', 'ID', Continent.asiaOceania),
  ('MALAYSIA', 'MY', Continent.asiaOceania),
  ('BANGLADESH', 'BD', Continent.asiaOceania),
  ('PHILIPPINE', 'PH', Continent.asiaOceania),
  ('SRI LANKA', 'LK', Continent.asiaOceania),
  ('VIETNAM', 'VN', Continent.asiaOceania),
  ('SINGAPORE', 'SG', Continent.asiaOceania),
  ('KOREA', 'KR', Continent.asiaOceania),
  ('THAILLAND', 'TH', Continent.asiaOceania),
  ('CHINA', 'CN', Continent.asiaOceania),
  ('TAIWAN', 'TW', Continent.asiaOceania),
  ('HONG KONG', 'HK', Continent.asiaOceania),
  ('NEPAL', 'NP', Continent.asiaOceania),
  ('CAMBODIA', 'KH', Continent.asiaOceania),
  ('NEW ZEALAND', 'NZ', Continent.asiaOceania),
  ('MOROCCO', 'MA', Continent.arabWorld),
  ('ALGERIA', 'DZ', Continent.arabWorld),
  ('TUNISIA', 'TN', Continent.arabWorld),
  ('MAURITANIA', 'MR', Continent.arabWorld),
  ('LIBYA', 'LY', Continent.arabWorld),
  ('EGYPT', 'EG', Continent.arabWorld),
  ('SUDAN', 'SD', Continent.arabWorld),
  ('PALESTINE', 'PS', Continent.arabWorld),
  ('LEBANON', 'LB', Continent.arabWorld),
  ('SYRIA', 'SY', Continent.arabWorld),
  ('JORDAN', 'JO', Continent.arabWorld),
  ('IRAQ', 'IQ', Continent.arabWorld),
  ('SAUDI', 'SA', Continent.arabWorld),
  ('KUWAIT', 'KW', Continent.arabWorld),
  ('BAHRAIN', 'BH', Continent.arabWorld),
  ('OMAN', 'OM', Continent.arabWorld),
  ('EMIRATES', 'AE', Continent.arabWorld),
  ('QATAR', 'QA', Continent.arabWorld),
  ('YEMEN', 'YE', Continent.arabWorld),
  ('SENEGAL', 'SN', Continent.africa),
  ('SOMALIA', 'SO', Continent.africa),
  ('CAMEROON', 'CM', Continent.africa),
  ('GHANA', 'GH', Continent.africa),
  ('ETHIOPIA', 'ET', Continent.africa),
  ('KENYA', 'KE', Continent.africa),
  ('CONGO', 'CG', Continent.africa),
  ('NIGERIA', 'NG', Continent.africa),
  ('UGANDA', 'UG', Continent.africa),
];

/// The regions that are not countries: the sorting writes them with a
/// code of its own.
abstract final class Regions {
  /// Channels of no country, mostly big sports events.
  static const international = 'INT';

  /// The Arab world, when the category names no country.
  static const arabWorld = 'ARB';

  /// Africa, when the category names no country.
  static const africa = 'AFR';
}

/// The continent of each country and region that the sorting writes.
///
/// Codes are those of ISO 3166, except for regions: `INT`, `ARB`, `AFR`,
/// `QC` (Quebec), `YU` (former Yugoslavia), `KU` (Kurdistan), `SC`
/// (Scandinavia), `LA` (Latin America) and `CB` (Caribbean).
final Map<String, Continent> continents = {
  for (final (_, code, continent) in _countryWords) code: continent,
  Regions.arabWorld: Continent.arabWorld,
  Regions.africa: Continent.africa,
  Regions.international: Continent.international,
};

/// The country of the « 24/7 » categories, from their language.
const Map<String, String> _nonStopLanguages = {
  'FRENCH': 'FR',
  'ENGLISH': 'US',
  'GERMANY': 'DE',
  'ARABE': Regions.arabWorld,
  'PORTUGAL': 'PT',
  'CHINA': 'CN',
  'GREECE': 'GR',
  'SPAIN': 'ES',
  'MALASIA': 'MY',
  'TURKEY': 'TR',
  'INDIA': 'IN',
};

/// Genres read in what is left of a category name once the country is
/// removed. The patterns tolerate the misspellings found in real lists.
final List<(RegExp, ChannelGenre)> _genreWords = [
  (pattern('ON DEMAND'), ChannelGenre.nonStop),
  (pattern('ADULT'), ChannelGenre.adult),
  (pattern('PPV|EVENT|FIXTURE'), ChannelGenre.events),
  (pattern('REGIONAL|LOCAL|DOM TOM'), ChannelGenre.regional),
  (
    pattern(r'GENERAL|GENERALE|GERAL|GJENERAL|ULUSAL|ΓΕΝΙΚΑ|^$'),
    ChannelGenre.general,
  ),
  (pattern('NEWS|INFORMATION|HABER|LAJME'), ChannelGenre.news),
  (pattern('DOCU|DOKUMENT|BELGESEL'), ChannelGenre.documentaries),
  (pattern('KIDS|ENFANT|INFANTIL|COCUK|FEMIJET|ΠΑΙΔ'), ChannelGenre.kids),
  (pattern('CINEMA|FILMA|SINEMA|ΚΙΝΗΜ|MOVIE'), ChannelGenre.movies),
  (pattern('MUSI|MUZI|ΡΑΔΙΟ'), ChannelGenre.music),
  (
    pattern(r'\bENT[A-Z]*|DIVERTISSEMENT|ENTRETENIMENTO|ΨΥΧΑΓ|DIGER'),
    ChannelGenre.entertainment,
  ),
  (
    pattern(
      r'SPORT|SPOR\b|DESPORTO|ΑΘΛΗΤ|FOOTBALL|CRICKET|HOCKEY|HANDBOLL|'
      'INNEBANDY|DART|F1|UFC|UEFA|OLYMPIC|EUROLEAGUE|FIFA|'
      'NFL|NBA|MLB|MLS|NHL|NCAA|WHL|OHL|QMJHL|MILB|BTN|EFL|EPL|LALIGA|'
      r'LCAMPEONES|SERIE [AB]|DAZN|LIGUE\+|TENNIS|'
      'MAX|PRIME|DISNEY|PEACOCK|ESPN|FLO|VICTORY|TRILLER|FANDUEL|'
      r'DIRTVISION|PARAMOUNT|VIAPLAY|PLAY\+|SVTPLAY|ETTAN|'
      'EXPRESSEN|FANSEAT|MAGENTA|DYN|SPORTTOTAL|MYTEAMTV|MYSPORTS|'
      'BLUE SPORT|SKY',
    ),
    ChannelGenre.sports,
  ),
  (pattern('ISLAM|CHRISTIAN|DINI'), ChannelGenre.other),
  (pattern('CHRISTMAS|RAMADAN'), ChannelGenre.other),
];

/// The subgroups of the VIP categories of no country, by what follows
/// « VIP| ».
const _vipSubgroups = <String, ChannelSubgroup>{
  'FIFA PLUS': ChannelSubgroup.brand('FIFA+'),
  'FOOTBALL PPV': ChannelSubgroup.named(SubgroupName.football),
  'LATIN SPORT PPV': ChannelSubgroup.named(SubgroupName.latinSports),
  'ASIAN SPORT PPV': ChannelSubgroup.named(SubgroupName.asianSports),
  'UEFA PPV': ChannelSubgroup.brand('UEFA'),
  'PPV-SPORT EVENTS': ChannelSubgroup.named(SubgroupName.multisport),
  'UFC PPV': ChannelSubgroup.brand('UFC'),
  'EUROLEAGUE': ChannelSubgroup.brand('EuroLeague'),
  'OLYMPICS': ChannelSubgroup.named(SubgroupName.olympics),
  'F1 AND MOTOGP': ChannelSubgroup.named(SubgroupName.formula1AndMotoGp),
  'CHRISTMAS': ChannelSubgroup.named(SubgroupName.christmas),
};

/// What a category name says: country or region, genre and subgroup.
final class CategoryInfo {
  /// Creates what a category says.
  const new({
    required this.name,
    this.junk = false,
    this.country = Regions.international,
    this.genre,
    this.subgroup,
    this.eventLike = false,
    this.countryOnly = false,
  });

  /// The category name, trimmed.
  final String name;

  /// Whether the category holds no channel, such as the provider's
  /// « Account Information ».
  final bool junk;

  /// The country or region.
  final String country;

  /// The genre, if the name gives one.
  final ChannelGenre? genre;

  /// The subgroup, for some categories of no country.
  final ChannelSubgroup? subgroup;

  /// Whether its numbered channels are event channels.
  final bool eventLike;

  /// Whether it names a country and nothing else: its channels are general
  /// when nothing else tells their genre.
  final bool countryOnly;
}

final RegExp _accountInformation = pattern(
  '^Acc?ou?nt Information',
  ignoreCase: true,
);
final RegExp _greekCapital = pattern('[Α-Ω]');
final RegExp _arabWorldVip = pattern('SHAHID|AR CINEMA|RAMADAN');

/// The words of the categories whose numbered channels show events.
final RegExp eventLike = pattern(
  r'PPV|EVENT|FIXTURE|DAZN|MAX|PRIME|DISNEY|LIGUE\+|TENNIS|BLUE SPORT|SKY|'
  r'PEACOCK|ESPN|FLO|PARAMOUNT|VIAPLAY|CANAL\+ SPORTS|LIVE',
);

/// Each country word without accents, with the pattern that finds it.
final List<(RegExp, String, String)> _countryPatterns = [
  for (final (word, code, _) in _countryWords)
    (
      pattern('(^|\\s)${_escape(stripAccents(word))}(\\s|\$)'),
      stripAccents(word),
      code,
    ),
];

/// The words of the countries, without accents, each with its country.
final List<(String, String)> countryWords = [
  for (final (word, code, _) in _countryWords) (stripAccents(word), code),
];

/// The genre that the words of [text] tell, among [words] or those of the
/// categories of providers. Null when they tell none.
ChannelGenre? genreIn(String text, [List<(RegExp, ChannelGenre)>? words]) {
  for (final (find, genre) in words ?? _genreWords) {
    if (find.hasMatch(text)) return genre;
  }
  return null;
}

/// Reads a category name such as « FRANCE| SPORTS » or « VIP| UEFA PPV ».
CategoryInfo readCategory(String categoryName) {
  final name = categoryName.trim();
  if (_accountInformation.hasMatch(name)) {
    return CategoryInfo(name: name, junk: true);
  }
  final bar = name.indexOf('|');
  final head = upper((bar < 0 ? name : name.substring(0, bar)).trim());
  final rest = bar < 0 ? '' : name.substring(bar + 1).trim();
  final label = _greekCapital.hasMatch(rest)
      ? upper(rest)
      : stripAccents(upper(rest));
  if (head == 'XX') {
    return CategoryInfo(name: name, genre: ChannelGenre.adult);
  }
  if (head == '24/7') {
    return CategoryInfo(
      name: name,
      country: _nonStopLanguages[label] ?? Regions.international,
      genre: ChannelGenre.nonStop,
    );
  }
  String? country;
  if (head == 'VIP' || head == 'BAB') {
    country = _arabWorldVip.hasMatch(label)
        ? Regions.arabWorld
        : Regions.international;
  }
  var left = label;
  if (country == null) {
    for (final (find, word, code) in _countryPatterns) {
      if (find.hasMatch(label) || label.startsWith(word)) {
        country = code;
        left = label.replaceFirst(word, '').trim();
        break;
      }
    }
  }
  country ??= switch (head) {
    'AR' => Regions.arabWorld,
    'AF' => Regions.africa,
    _ => Regions.international,
  };
  left = left.replaceAll('SPORTS/EVENTS', 'SPORTS EVENTS');
  var genre = genreIn(left);
  if (country == Regions.international &&
      (genre == null || genre == ChannelGenre.general)) {
    genre = ChannelGenre.sports;
  }
  return CategoryInfo(
    name: name,
    country: country,
    genre: genre,
    subgroup: country == Regions.international && head == 'VIP'
        ? _vipSubgroups[label]
        : null,
    eventLike: eventLike.hasMatch(left) || head == 'VIP',
  );
}

/// [text] with the characters that patterns read as syntax escaped.
String _escape(String text) =>
    text.replaceAllMapped(RegExp(r'[\\^$.*+?()[\]{}|/]'), (m) => '\\${m[0]}');

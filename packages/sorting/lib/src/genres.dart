// Long regular expressions are split in adjacent strings.
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/src/names.dart';
import 'package:screen_one_sorting/src/text.dart';

/// Brands of event channels, read in their simplified name.
final List<(RegExp, String)> _eventBrands = [
  (pattern('^bein sports max'), 'beIN SPORTS MAX'),
  (pattern(r'^canal\+ live'), 'Canal+ Live'),
  (pattern('^rmc sport live'), 'RMC Sport Live'),
  (pattern(r'^ligue 1\+'), 'Ligue 1+'),
  (pattern("^l'equipe live"), "L'Équipe Live"),
  (pattern('^dazn'), 'DAZN'),
  (pattern(r'^max\b'), 'MAX'),
  (pattern(r'^prime\b'), 'Prime Video'),
  (pattern('^disney'), 'Disney+'),
  (pattern('^roland garros'), 'Roland-Garros'),
  (pattern('^tennis'), 'Tennis TV'),
  (pattern('^skweek'), 'Skweek'),
  (pattern('^magnus'), 'Magnus'),
  (pattern('^fff'), 'FFF TV'),
  (pattern('^blue sport'), 'Blue Sport'),
  (pattern('^sky sport'), 'Sky Sport'),
  (pattern('^uefa'), 'UEFA'),
  (pattern('^ufc'), 'UFC'),
];

/// Brands of sports channels.
final List<(RegExp, String)> _sportsBrands = [
  (pattern('^bein sports'), 'beIN SPORTS'),
  (
    pattern(r'^canal\+ (sport|foot|premier|league|360|motogp|docs)'),
    'Canal+ Sport',
  ),
  (pattern('^rmc (sport|talk)'), 'RMC Sport'),
  (pattern('^eurosport'), 'Eurosport'),
  (pattern(r'^ligue 1\+'), 'Ligue 1+'),
  (pattern('^dazn'), 'DAZN'),
  (pattern('^(rds|tva sports)'), 'RDS & TVA Sports'),
  (pattern('^mysports'), 'MySports'),
  (pattern('^blue sport'), 'Blue Sport'),
  (pattern('^(play sports|voo sport)'), 'Play & VOO Sport'),
];

final RegExp _religious = pattern(
  r'\b(aparecida|rede vida|gospel|novo tempo|pai eterno|terceiro anjo|'
  r'cancao nova|mao amiga|kto|god|church|quran|coran|islam|evangeli\w*)\b',
);

const ChannelSubgroup Function(String) _brand = ChannelSubgroup.brand;

/// Subgroups of the other genres.
final List<(ChannelGenre, RegExp, ChannelSubgroup)> _otherBrands = [
  (ChannelGenre.movies, pattern(r'^cine\+'), _brand('Ciné+')),
  (ChannelGenre.movies, pattern('^ocs'), _brand('OCS')),
  (
    ChannelGenre.movies,
    pattern(r'^canal\+ (cinema|grand ecran|box office)'),
    _brand('Canal+ Cinéma'),
  ),
  (ChannelGenre.movies, pattern('^super ecran'), _brand('Super Écran')),
  (ChannelGenre.movies, pattern('^canal play'), _brand('Canal Play')),
  (ChannelGenre.movies, pattern('^a la carte'), _brand('À la carte')),
  (ChannelGenre.documentaries, pattern(r'^planete\+'), _brand('Planète+')),
  (
    ChannelGenre.documentaries,
    pattern('^(discovery|investigation discovery)'),
    _brand('Discovery'),
  ),
  (
    ChannelGenre.documentaries,
    pattern('^(national geo|nat geo)'),
    _brand('National Geographic'),
  ),
  (ChannelGenre.kids, pattern('^disney'), _brand('Disney')),
  (ChannelGenre.kids, pattern('^nick'), _brand('Nickelodeon')),
  (
    ChannelGenre.kids,
    pattern('^(cartoon|boomerang|cartoonito)'),
    _brand('Cartoon Network'),
  ),
  (
    ChannelGenre.regional,
    pattern(r'^(france 3|f3)\b'),
    _brand('France 3 Régions'),
  ),
  (
    ChannelGenre.regional,
    pattern('^bfm (?!business|tv)'),
    _brand('BFM Régions'),
  ),
  (
    ChannelGenre.regional,
    pattern(r'(la )?1ere$|1ère$'),
    const ChannelSubgroup.named(SubgroupName.overseas),
  ),
  (ChannelGenre.music, pattern('^trace'), _brand('Trace')),
  (ChannelGenre.music, pattern('^mezzo'), _brand('Mezzo')),
  (
    ChannelGenre.general,
    pattern('^(ici tele|ici radio)'),
    _brand('ICI Radio-Canada'),
  ),
  (ChannelGenre.general, pattern(r'^tva\b'), _brand('TVA')),
  (ChannelGenre.general, pattern('^noovo'), _brand('Noovo')),
  (ChannelGenre.general, pattern(r'^record\b'), _brand('Record')),
  (ChannelGenre.general, pattern(r'^sbt\b'), _brand('SBT')),
  (ChannelGenre.general, pattern(r'^band\b'), _brand('Band')),
  (ChannelGenre.general, pattern('^globo'), _brand('Globo')),
  (ChannelGenre.sports, pattern(r'^premiere\b'), _brand('Premiere')),
  (ChannelGenre.sports, pattern('^conmebol'), _brand('Conmebol TV')),
  (ChannelGenre.entertainment, pattern('^fazenda'), _brand('A Fazenda')),
  (
    ChannelGenre.other,
    _religious,
    const ChannelSubgroup.named(SubgroupName.religious),
  ),
];

/// Subgroups of the channels that loop day and night.
final List<(RegExp, ChannelSubgroup)> _nonStopBrands = [
  (pattern('box ?office'), _brand('Canal+ Box Office')),
  (pattern('netflix'), _brand('Netflix Première')),
  (pattern('^play'), _brand('Play')),
];

/// Brands and words of channel names, in every country: they give the
/// genre when the category says nothing.
final List<(ChannelGenre, RegExp)> _nameWords = [
  (
    ChannelGenre.kids,
    pattern(
      r'\b(cartoon|toon|nick|nickelodeon|disney (jr|junior|xd|channel)|'
      'baby ?tv|boomerang|gloob|zoomoo|ra tim bum|gulli|tiji|piwi|boing|'
      r'discovery kids|nat geo kids|kids?)\b|cartoonito',
    ),
  ),
  (
    ChannelGenre.documentaries,
    pattern(
      r'\b(discovery|nat ?geo|national geographic|history|h2|'
      r'animal planet|smithsonian|curiosity|science|ushuaia|planete)\b',
    ),
  ),
  (
    ChannelGenre.sports,
    pattern(
      r'\b(sports?|espn|premiere|combate|conmebol|dazn|eurosport|bein|'
      r'sportv|ufc|nba|nfl|golf|tennis|football|futebol|futbol)\b',
    ),
  ),
  (
    ChannelGenre.news,
    pattern(
      r'\b(news|noticias|cnn|globonews|bandnews|euronews|al jazeera|'
      r'france 24|bbc world|info)\b',
    ),
  ),
  (
    ChannelGenre.music,
    pattern(r'\b(music|musica|mtv|bis|multishow|trace|mezzo|vh1|hits)\b'),
  ),
  (
    ChannelGenre.movies,
    pattern(
      r'\b(hbo\+?|cine|cinema|film|films|movies?|megapix|tcm|amc|space|'
      r'studio universal|paramount|telecine|star channel)\b',
    ),
  ),
  (
    ChannelGenre.series,
    pattern(
      r'\b(tnt series|tnt|warner|universal|sony|axn|syfy|fx|a&e|lifetime|'
      r'series)\b',
    ),
  ),
  (
    ChannelGenre.entertainment,
    pattern(r'\b(comedy|e!|food|hgtv|tlc|h&h|fazenda|reality)\b|^e!$'),
  ),
  (
    ChannelGenre.general,
    pattern(
      '^(globo|record|sbt|band|rede ?tv|tv brasil|tv cultura|tv gazeta|'
      'anhanguera|tv tem|tv tribuna|tv vanguarda|tv verdes mares|'
      r'tv diario|tv galega)\b',
    ),
  ),
];

/// The genre that the words of [name] suggest, if any.
ChannelGenre? genreOfName(String name) {
  final simple = simplify(name);
  for (final (genre, words) in _nameWords) {
    if (words.hasMatch(simple)) return genre;
  }
  return null;
}

final RegExp _trailingNumber = pattern(r'\s*\d+$');

/// The brand of an event channel: a known one, else its name without its
/// number (« DAZN 12 » → « DAZN »).
String eventBrand(String name, {required bool french}) {
  final simple = simplify(name);
  for (final (words, brand) in _eventBrands) {
    if (words.hasMatch(simple)) return brand;
  }
  final stem = name.replaceAll(_trailingNumber, '').trim();
  return stem.isEmpty ? '' : smartCase(stem, french: french);
}

/// The brand of a sports channel, if any.
ChannelSubgroup? sportsBrand(String simpleName) {
  for (final (words, brand) in _sportsBrands) {
    if (words.hasMatch(simpleName)) return ChannelSubgroup.brand(brand);
  }
  return null;
}

/// The subgroup of a channel of [genre] other than events, sports and
/// channels that loop, if any.
ChannelSubgroup? otherBrand(ChannelGenre genre, String simpleName) {
  for (final (brandGenre, words, subgroup) in _otherBrands) {
    if (brandGenre == genre && words.hasMatch(simpleName)) return subgroup;
  }
  return null;
}

/// The brand of a channel that loops, if any.
ChannelSubgroup? nonStopBrand(String simpleName) {
  for (final (words, subgroup) in _nonStopBrands) {
    if (words.hasMatch(simpleName)) return subgroup;
  }
  return null;
}

/// The genre of each category of the iptv-org database.
const referenceGenres = <String, ChannelGenre>{
  'general': ChannelGenre.general,
  'news': ChannelGenre.news,
  'legislative': ChannelGenre.news,
  'business': ChannelGenre.news,
  'weather': ChannelGenre.news,
  'sports': ChannelGenre.sports,
  'movies': ChannelGenre.movies,
  'classic': ChannelGenre.movies,
  'series': ChannelGenre.series,
  'kids': ChannelGenre.kids,
  'animation': ChannelGenre.kids,
  'family': ChannelGenre.kids,
  'documentary': ChannelGenre.documentaries,
  'science': ChannelGenre.documentaries,
  'travel': ChannelGenre.documentaries,
  'outdoor': ChannelGenre.documentaries,
  'education': ChannelGenre.documentaries,
  'music': ChannelGenre.music,
  'entertainment': ChannelGenre.entertainment,
  'comedy': ChannelGenre.entertainment,
  'lifestyle': ChannelGenre.entertainment,
  'cooking': ChannelGenre.entertainment,
  'culture': ChannelGenre.entertainment,
  'auto': ChannelGenre.entertainment,
  'religious': ChannelGenre.other,
  'shop': ChannelGenre.other,
  'relax': ChannelGenre.other,
  'public': ChannelGenre.general,
  'xxx': ChannelGenre.adult,
};

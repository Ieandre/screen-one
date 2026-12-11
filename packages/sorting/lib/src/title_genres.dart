import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/src/titles.dart';

/// The genres of a provider's genre text, such as « Drame, Crime » or
/// « Science-Fiction & Fantastique / Drame ».
///
/// The provider gives the names of TMDB, in French or in English, split by
/// commas or slashes. A genre that joins two gives both (« Action &
/// Adventure »), but « War & Politics » gives [Genre.war] only. Unknown
/// names, and names in other languages, are skipped.
Set<Genre> genresOf(String providerGenre) {
  final genres = <Genre>{};
  for (final part
      in providerGenre.replaceAll('&amp;', '&').split(_partSeparators)) {
    final whole = _genreNames[titleKeyOf(part)];
    if (whole != null) {
      genres.addAll(whole);
      continue;
    }
    for (final piece in part.split(_pieceSeparators)) {
      genres.addAll(_genreNames[titleKeyOf(piece)] ?? const []);
    }
  }
  return genres;
}

final RegExp _partSeparators = RegExp('[,/;|،]');
final RegExp _pieceSeparators = RegExp(
  r'&|\s(?:and|et)\s',
  caseSensitive: false,
);

/// The genres of TMDB by the key of their names, in English and in French,
/// for movies and series, with a few spellings providers use.
const Map<String, List<Genre>> _genreNames = {
  'action': [Genre.action],
  'action adventure': [Genre.action, Genre.adventure],
  'action aventure': [Genre.action, Genre.adventure],
  'adventure': [Genre.adventure],
  'aventure': [Genre.adventure],
  'animation': [Genre.animation],
  'comedy': [Genre.comedy],
  'comedie': [Genre.comedy],
  'crime': [Genre.crime],
  'policier': [Genre.crime],
  'documentary': [Genre.documentary],
  'documentaire': [Genre.documentary],
  'drama': [Genre.drama],
  'drame': [Genre.drama],
  'family': [Genre.family],
  'familial': [Genre.family],
  'famille': [Genre.family],
  'fantasy': [Genre.fantasy],
  'fantastique': [Genre.fantasy],
  'history': [Genre.history],
  'historical': [Genre.history],
  'histoire': [Genre.history],
  'horror': [Genre.horror],
  'horreur': [Genre.horror],
  'kids': [Genre.kids],
  'enfants': [Genre.kids],
  'music': [Genre.music],
  'musique': [Genre.music],
  'mystery': [Genre.mystery],
  'mystere': [Genre.mystery],
  'news': [Genre.news],
  'actualites': [Genre.news],
  'reality': [Genre.reality],
  'telerealite': [Genre.reality],
  'tele realite': [Genre.reality],
  'romance': [Genre.romance],
  'romantic': [Genre.romance],
  'science fiction': [Genre.scienceFiction],
  'sci fi': [Genre.scienceFiction],
  'sci fi fantasy': [Genre.scienceFiction, Genre.fantasy],
  'sf fantasy': [Genre.scienceFiction, Genre.fantasy],
  'science fiction fantasy': [Genre.scienceFiction, Genre.fantasy],
  'science fiction fantastique': [Genre.scienceFiction, Genre.fantasy],
  'soap': [Genre.soap],
  'feuilleton': [Genre.soap],
  'talk': [Genre.talk],
  'talk show': [Genre.talk],
  'thriller': [Genre.thriller],
  'tv movie': [Genre.tvMovie],
  'telefilm': [Genre.tvMovie],
  'war': [Genre.war],
  'guerre': [Genre.war],
  'war politics': [Genre.war],
  'guerre politique': [Genre.war],
  'western': [Genre.western],
};

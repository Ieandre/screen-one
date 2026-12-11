import 'package:screen_one_core/screen_one_core.dart';

/// The genres of TMDB movies, by their TMDB id.
const _movieGenres = <int, Set<Genre>>{
  28: {Genre.action},
  12: {Genre.adventure},
  16: {Genre.animation},
  35: {Genre.comedy},
  80: {Genre.crime},
  99: {Genre.documentary},
  18: {Genre.drama},
  10751: {Genre.family},
  14: {Genre.fantasy},
  36: {Genre.history},
  27: {Genre.horror},
  10402: {Genre.music},
  9648: {Genre.mystery},
  10749: {Genre.romance},
  878: {Genre.scienceFiction},
  10770: {Genre.tvMovie},
  53: {Genre.thriller},
  10752: {Genre.war},
  37: {Genre.western},
};

/// The genres of TMDB series, by their TMDB id. A genre that joins two gives
/// both; « War & Politics » gives war only.
const _seriesGenres = <int, Set<Genre>>{
  10759: {Genre.action, Genre.adventure},
  16: {Genre.animation},
  35: {Genre.comedy},
  80: {Genre.crime},
  99: {Genre.documentary},
  18: {Genre.drama},
  10751: {Genre.family},
  10762: {Genre.kids},
  9648: {Genre.mystery},
  10763: {Genre.news},
  10764: {Genre.reality},
  10765: {Genre.scienceFiction, Genre.fantasy},
  10766: {Genre.soap},
  10767: {Genre.talk},
  10768: {Genre.war},
  37: {Genre.western},
};

/// The genres meant by the TMDB genre [id] of a movie or a series ([kind]).
/// An unknown id means none.
Set<Genre> genresOf(CatalogKind kind, int id) =>
    (kind == CatalogKind.series ? _seriesGenres : _movieGenres)[id] ?? const {};

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_metadata/src/tmdb_genres.dart';
import 'package:test/test.dart';

void main() {
  test('every genre of movies', () {
    expect(
      {
        for (final id in [
          28, 12, 16, 35, 80, 99, 18, 10751, 14, 36, //
          27, 10402, 9648, 10749, 878, 10770, 53, 10752, 37,
        ])
          id: genresOf(CatalogKind.movie, id),
      },
      {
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
      },
    );
  });

  test('every genre of series, the joined ones giving both', () {
    expect(
      {
        for (final id in [
          10759, 16, 35, 80, 99, 18, 10751, 10762, //
          9648, 10763, 10764, 10765, 10766, 10767, 10768, 37,
        ])
          id: genresOf(CatalogKind.series, id),
      },
      {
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
      },
    );
  });

  test('an id unknown, or of the other kind, means none', () {
    expect(genresOf(CatalogKind.movie, 1), isEmpty);
    expect(genresOf(CatalogKind.movie, 10759), isEmpty);
    expect(genresOf(CatalogKind.series, 28), isEmpty);
  });
}

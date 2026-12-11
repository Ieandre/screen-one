import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';
import 'package:test/test.dart';

void main() {
  group('genresOf', () {
    test('reads the French names of TMDB', () {
      expect(genresOf('Drame, Policier'), {Genre.drama, Genre.crime});
      expect(genresOf('Comédie / Familial'), {Genre.comedy, Genre.family});
      expect(genresOf('Téléfilm'), {Genre.tvMovie});
      expect(genresOf('Mystère; Histoire'), {Genre.mystery, Genre.history});
      expect(genresOf('Guerre'), {Genre.war});
    });

    test('reads the English names of TMDB', () {
      expect(genresOf('Drama, Crime'), {Genre.drama, Genre.crime});
      expect(genresOf('Science Fiction'), {Genre.scienceFiction});
      expect(genresOf('TV Movie'), {Genre.tvMovie});
      expect(genresOf('Talk | Soap'), {Genre.talk, Genre.soap});
      expect(genresOf('Reality, News, Kids'), {
        Genre.reality,
        Genre.news,
        Genre.kids,
      });
    });

    test('reads the genres of series that join two', () {
      expect(genresOf('Action & Adventure'), {Genre.action, Genre.adventure});
      expect(genresOf('Science-Fiction & Fantastique'), {
        Genre.scienceFiction,
        Genre.fantasy,
      });
      expect(genresOf('Sci-Fi &amp; Fantasy'), {
        Genre.scienceFiction,
        Genre.fantasy,
      });
      expect(genresOf('War & Politics'), {Genre.war});
      expect(genresOf('Guerre & Politique'), {Genre.war});
    });

    test('splits the genres a provider joined itself', () {
      expect(genresOf('Horror and Thriller'), {Genre.horror, Genre.thriller});
      expect(genresOf('Western et Musique'), {Genre.western, Genre.music});
      expect(genresOf('Romance & Animation'), {Genre.romance, Genre.animation});
    });

    test('skips unknown names and other languages', () {
      expect(genresOf('Drama, Unknown'), {Genre.drama});
      expect(genresOf('Komödie'), isEmpty);
      expect(genresOf('دراما'), isEmpty);
      expect(genresOf(''), isEmpty);
      expect(genresOf(' , / '), isEmpty);
    });
  });
}

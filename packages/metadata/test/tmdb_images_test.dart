import 'package:screen_one_metadata/src/tmdb_images.dart';
import 'package:test/test.dart';

// Every path below is invented for the tests.

Map<String, Object?> _picture(String path, String? language, [num? votes]) => {
  'file_path': path,
  'iso_639_1': language,
  'vote_average': votes,
};

Uri _image(String size, String path) =>
    Uri.parse('https://image.tmdb.org/t/p/$size$path');

void main() {
  group('sizes', () {
    test('fit a TV screen, never the original', () {
      expect(TmdbImageSize.poster, 'w342');
      expect(TmdbImageSize.largePoster, 'w780');
      expect(TmdbImageSize.backdrop, 'w1280');
      expect(TmdbImageSize.logo, 'w500');
      expect(TmdbImageSize.profile, 'w185');
      expect(TmdbImageSize.still, 'w300');
    });
  });

  group('addresses', () {
    test('of a picture in a size', () {
      expect(
        tmdbImage('/abc.jpg', TmdbImageSize.poster),
        _image('w342', '/abc.jpg'),
      );
      expect(
        tmdbImage(' abc.jpg ', TmdbImageSize.still),
        _image('w300', '/abc.jpg'),
      );
    });

    test('of no picture', () {
      for (final path in [null, '', '  ', 42]) {
        expect(tmdbImage(path, TmdbImageSize.poster), isNull);
      }
    });
  });

  group('logo', () {
    test('in the language asked, else in English, else without text', () {
      final logos = [
        _picture('/none.png', null, 9),
        _picture('/en.png', 'en', 8),
        _picture('/fr.png', 'fr', 0),
      ];

      expect(chooseLogo(logos, 'FR'), _image('w500', '/fr.png'));
      expect(chooseLogo(logos, 'de'), _image('w500', '/en.png'));
      expect(
        chooseLogo(logos.take(1).toList(), 'fr'),
        _image('w500', '/none.png'),
      );
    });

    test('a PNG first, then the best rated', () {
      final logos = [
        _picture('/svg-best.svg', 'fr', 9),
        _picture('/png-low.png', 'fr', 1),
        _picture('/png-high.PNG', 'fr', 4),
        _picture('/png-tie.png', 'fr', 4),
      ];

      expect(chooseLogo(logos, 'fr'), _image('w500', '/png-high.PNG'));
    });

    test('an SVG asked as a PNG', () {
      final logos = [
        _picture('/only.svg', 'en', 3),
        _picture('/only-low.SVG', 'en', 1),
      ];

      expect(chooseLogo(logos, 'fr'), _image('w500', '/only.png'));
    });

    test('none without logos', () {
      expect(chooseLogo(null, 'fr'), isNull);
      expect(chooseLogo([_picture('/it.png', 'it', 5)], 'fr'), isNull);
      expect(
        chooseLogo([
          {'iso_639_1': 'fr'},
          'not an object',
        ], 'fr'),
        isNull,
      );
    });
  });

  group('poster', () {
    test("keeps TMDB's own in the language asked or without text", () {
      final posters = [
        _picture('/fr.jpg', 'fr', 1),
        _picture('/none.jpg', null, 1),
        _picture('/fr-best.jpg', 'fr', 9),
      ];

      expect(choosePoster('/fr.jpg', posters, 'fr'), _image('w342', '/fr.jpg'));
      expect(
        choosePoster('/none.jpg', posters, 'fr'),
        _image('w342', '/none.jpg'),
      );
    });

    test(
      'replaces one in another language: asked first, then without text',
      () {
        final posters = [
          _picture('/en.jpg', 'en', 9),
          _picture('/none.jpg', null, 8),
          _picture('/fr-low.jpg', 'fr', 1),
          _picture('/fr-high.jpg', 'fr', 2),
        ];

        expect(
          choosePoster('/en.jpg', posters, 'fr'),
          _image('w342', '/fr-high.jpg'),
        );
        expect(
          choosePoster('/en.jpg', posters, 'de'),
          _image('w342', '/none.jpg'),
        );
        expect(
          choosePoster('/ko.jpg', posters.take(1).toList(), 'fr'),
          _image('w342', '/ko.jpg'),
        );
        expect(choosePoster(null, null, 'fr'), isNull);
      },
    );
  });

  group('backdrop', () {
    test('keeps one without text', () {
      expect(
        chooseBackdrop('/plain.jpg', [
          _picture('/plain.jpg', null, 1),
          _picture('/other.jpg', null, 9),
        ]),
        _image('w1280', '/plain.jpg'),
      );
    });

    test('replaces one with text by the best rated without text', () {
      final backdrops = [
        _picture('/en.jpg', 'en', 9),
        _picture('/plain-low.jpg', null, 2),
        _picture('/plain-high.jpg', null, 6),
      ];

      expect(
        chooseBackdrop('/en.jpg', backdrops),
        _image('w1280', '/plain-high.jpg'),
      );
      expect(
        chooseBackdrop('/en.jpg', backdrops.take(1).toList()),
        _image('w1280', '/en.jpg'),
      );
    });
  });

  test('a poster of TMDB is asked larger to fill a screen, others are not', () {
    expect(
      largePoster(tmdbImage('/abc.jpg', TmdbImageSize.poster)!),
      Uri.parse('https://image.tmdb.org/t/p/w780/abc.jpg'),
    );
    for (final other in [
      'https://image.tmdb.org/t/p/w600_and_h900_bestv2/abc.jpg',
      'https://pictures.example/t/p/w342/abc.jpg',
    ]) {
      expect(largePoster(Uri.parse(other)), Uri.parse(other));
    }
  });
}

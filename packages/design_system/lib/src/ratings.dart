import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/rating_art.dart';
import 'package:screen_one_design_system/src/text.dart';

/// The sites whose ratings are shown, by the logo that goes with each.
enum RatingBrand {
  /// IMDb.
  imdb(RatingArt.imdb, 26),

  /// Rotten Tomatoes, for a title most critics liked.
  freshTomato(RatingArt.tomato, 30),

  /// Rotten Tomatoes, for the others: the green splat.
  rottenTomato(RatingArt.splat, 30),

  /// Metacritic.
  metacritic(RatingArt.metacritic, 30),

  /// TMDB. Its logo is long: smaller, it weighs as much as the others.
  tmdb(RatingArt.tmdb, 12);

  new(this._box, this._height);

  /// The box of its drawing.
  final Size _box;

  /// How high its logo is on the screen.
  final double _height;

  /// The size of its logo on the screen.
  Size get size => Size(_height * _box.width / _box.height, _height);
}

/// A rating: the site it comes from, its name, and the score as the site
/// writes it: « 8,3 », « 94 % », « 88 ».
typedef TitleRating = ({RatingBrand brand, String name, String score});

/// The ratings of a title on one line, each after the logo of its site.
class RatingsLine extends StatelessWidget {
  /// The line of [ratings], in their order.
  const new(this.ratings, {this.logos = showLogos, super.key});

  /// The ratings.
  final List<TitleRating> ratings;

  /// The sites show by their logos, rather than by their names.
  final bool logos;

  /// Off, every page names the sites instead: the logos are trademarks, and
  /// an owner may ask to take them off (DECISIONS.md, point 6).
  static const showLogos = true;

  /// The height of the line.
  static const height = 36.0;

  static const _gap = 36.0;
  static const _scoreGap = 11.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: _gap,
      children: [
        for (final rating in ratings)
          Semantics(
            label: '${rating.name} ${rating.score}',
            excludeSemantics: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: _scoreGap,
              children: [
                if (logos)
                  RatingLogo(rating.brand)
                else
                  Text(rating.name, style: ScreenOnePictureText.ratingDetail),
                Text(rating.score, style: ScreenOnePictureText.rating),
              ],
            ),
          ),
      ],
    ),
  );
}

/// The logo of a site whose ratings are shown.
class RatingLogo extends StatelessWidget {
  /// The logo of [brand].
  const new(this.brand, {super.key});

  /// The site.
  final RatingBrand brand;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: brand.size, painter: _LogoPainter(brand));
}

class _LogoPainter extends CustomPainter {
  const new(this._brand);

  final RatingBrand _brand;

  // The colors of the owners: they belong to no palette of the app.
  static const _imdbYellow = Color(0xFFF6C700);
  static const _black = Color(0xFF000000);
  static const _tomatoRed = Color(0xFFF93208);
  static const _leafGreen = Color(0xFF02902E);
  static const _splatGreen = Color(0xFF0FC755);
  static const _metacriticBlue = Color(0xFF001B36);
  static const _metacriticYellow = Color(0xFFFFCC00);
  static const _white = Color(0xFFFFFFFF);
  static const _tmdb = LinearGradient(
    colors: [Color(0xFF90CEA1), Color(0xFF3CBEC9), Color(0xFF00B3E5)],
    stops: [0, 0.56, 1],
  );

  @override
  void paint(Canvas canvas, Size size) {
    final box = _brand._box;
    canvas.scale(size.width / box.width, size.height / box.height);
    void fill(Path path, Color color) =>
        canvas.drawPath(path, Paint()..color = color);
    switch (_brand) {
      case RatingBrand.imdb:
        fill(RatingArt.imdbPlate, _imdbYellow);
        fill(RatingArt.imdbLetters, _black);
      case RatingBrand.freshTomato:
        fill(RatingArt.tomatoBody, _tomatoRed);
        fill(RatingArt.tomatoLeaf, _leafGreen);
      case RatingBrand.rottenTomato:
        fill(RatingArt.splatShape, _splatGreen);
      case RatingBrand.metacritic:
        const center = Offset(44, 44);
        canvas
          ..drawCircle(center, 43.9, Paint()..color = _metacriticYellow)
          ..drawCircle(center, 39.3, Paint()..color = _metacriticBlue);
        fill(RatingArt.metacriticLetter, _white);
      case RatingBrand.tmdb:
        canvas.drawPath(
          RatingArt.tmdbLetters,
          Paint()..shader = _tmdb.createShader(Offset.zero & box),
        );
    }
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old._brand != _brand;
}

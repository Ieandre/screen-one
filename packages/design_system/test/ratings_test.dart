import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart' as helpers;

const List<TitleRating> _ratings = [
  (brand: RatingBrand.imdb, name: 'IMDb', score: '8,3'),
  (brand: RatingBrand.freshTomato, name: 'Rotten Tomatoes', score: '94 %'),
  (brand: RatingBrand.rottenTomato, name: 'Rotten Tomatoes', score: '30 %'),
  (brand: RatingBrand.metacritic, name: 'Metacritic', score: '88'),
  (brand: RatingBrand.tmdb, name: 'TMDB', score: '8,0'),
];

void main() {
  Future<void> show(WidgetTester tester, RatingsLine line) {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return helpers.show(tester, line);
  }

  testWidgets('each score comes after the logo of its site', (tester) async {
    await show(tester, const RatingsLine(_ratings));

    expect(find.text('IMDb'), findsNothing);
    var left = 0.0;
    for (final (index, rating) in _ratings.indexed) {
      final logo = tester.getRect(find.byType(RatingLogo).at(index));
      final score = tester.getRect(find.text(rating.score));
      expect(logo.left, greaterThanOrEqualTo(left));
      expect(score.left, greaterThan(logo.right));
      expect(logo.center.dy, moreOrLessEquals(score.center.dy, epsilon: 1));
      left = score.right;
    }
    expect(tester.getSize(find.byType(RatingsLine)).height, RatingsLine.height);
  });

  testWidgets('without the logos, the sites are named', (tester) async {
    await show(tester, const RatingsLine(_ratings, logos: false));

    expect(find.byType(RatingLogo), findsNothing);
    expect(find.text('IMDb'), findsOneWidget);
    expect(find.text('Rotten Tomatoes'), findsNWidgets(2));
  });

  testWidgets('a screen reader names the site', (tester) async {
    await show(tester, RatingsLine(_ratings.take(1).toList()));

    expect(find.bySemanticsLabel('IMDb 8,3'), findsOneWidget);
  });
}

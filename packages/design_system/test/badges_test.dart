import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  testWidgets('version badges show each label, in order', (tester) async {
    await show(tester, const VersionBadges(['4K', 'HDR', 'VF']));

    final labels = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data)
        .toList();
    expect(labels, ['4K', 'HDR', 'VF']);
  });

  testWidgets('a rating shows a champagne star, the score and its detail', (
    tester,
  ) async {
    await show(
      tester,
      const RatingLine(score: '8,0', detail: 'sur 10 · 5 903 votes'),
    );

    final star = tester.widget<ScreenOneIcon>(find.byType(ScreenOneIcon));
    expect(star.shape, ScreenOneIcons.star);
    expect(star.color, ScreenOneColors.champagne);
    expect(
      tester.widget<Text>(find.text('8,0')).style,
      ScreenOnePictureText.rating,
    );
    expect(find.text('sur 10 · 5 903 votes'), findsOneWidget);
  });

  testWidgets('a rating may come alone', (tester) async {
    await show(tester, const RatingLine(score: '8,0'));

    expect(find.byType(Text), findsOneWidget);
  });
}

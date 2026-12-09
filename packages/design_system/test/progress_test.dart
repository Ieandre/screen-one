import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  group('the playback bar', () {
    Widget bar({bool selected = false, String? aim, String? jump}) => SizedBox(
      width: 600,
      child: PlaybackBar(
        played: 0.4,
        buffered: 0.52,
        elapsed: '28:12',
        remaining: '−40:48',
        selected: selected,
        aim: aim,
        jump: jump,
      ),
    );

    double knobScale(WidgetTester tester) =>
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;

    double bubbleOpacity(WidgetTester tester) =>
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;

    testWidgets('shows the time played and the time left', (tester) async {
      await show(tester, bar());

      expect(find.text('28:12'), findsNWidgets(2));
      expect(textColor(tester, '−40:48'), ScreenOneColors.playbackTimeLeft);
      expect(knobScale(tester), 0);
      expect(bubbleOpacity(tester), 0);
    });

    testWidgets('thickens and shows its knob when selected', (tester) async {
      await show(tester, bar());
      final thin = tester.getSize(find.byType(AnimatedContainer)).height;

      await show(tester, bar(selected: true));
      await tester.pumpAndSettle();

      expect(knobScale(tester), 1);
      expect(
        tester.getSize(find.byType(AnimatedContainer)).height,
        greaterThan(thin),
      );
      final knob = tester.getCenter(
        find.descendant(
          of: find.byType(AnimatedScale),
          matching: find.byType(DecoratedBox),
        ),
      );
      final bar0 = tester.getTopLeft(find.byType(PlaybackBar));
      expect(knob.dx - bar0.dx, closeTo(600 * 0.4, 1e-6));
    });

    testWidgets('shows the time aimed at and the jump in a bubble', (
      tester,
    ) async {
      await show(tester, bar(selected: true, aim: '29:12', jump: '+1 min'));
      await tester.pumpAndSettle();

      expect(bubbleOpacity(tester), 1);
      expect(find.text('29:12'), findsOneWidget);
      expect(find.text('+1 min'), findsOneWidget);
      expect(textColor(tester, '+1 min'), ScreenOneColors.champagne);
      expect(tester.widget<Glass>(find.byType(Glass)).overVideo, isTrue);
    });

    testWidgets('casts no shadow under its knob with light effects', (
      tester,
    ) async {
      await show(tester, bar(selected: true), level: EffectsLevel.light);
      await tester.pumpAndSettle();

      final knob = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(AnimatedScale),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect((knob.decoration as BoxDecoration).boxShadow, isNull);
    });
  });

  group('a progress line', () {
    testWidgets('fills in champagne as far as the progress', (tester) async {
      await show(tester, const SizedBox(width: 260, child: ProgressLine(0.41)));

      expect(tester.getSize(find.byType(ProgressLine)), const Size(260, 5));
      expect(
        tester.getSize(find.byType(FractionallySizedBox)).width,
        closeTo(260 * 0.41, 1e-6),
      );
    });

    testWidgets('is thinner for a new attempt', (tester) async {
      await show(
        tester,
        const SizedBox(width: 260, child: ProgressLine.thin(2)),
      );

      expect(tester.getSize(find.byType(ProgressLine)), const Size(260, 3));
      expect(tester.getSize(find.byType(FractionallySizedBox)).width, 260);
    });
  });
}

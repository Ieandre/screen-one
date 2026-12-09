import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  group('a notification', () {
    testWidgets('fades in, rising, and out', (tester) async {
      await show(
        tester,
        const NotificationToast('Liste mise à jour', visible: false),
      );
      double opacity() =>
          tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;
      expect(opacity(), 0);
      final low = tester.getTopLeft(find.text('Liste mise à jour'));

      await show(
        tester,
        const NotificationToast('Liste mise à jour', visible: true),
      );
      await tester.pumpAndSettle();

      expect(opacity(), 1);
      expect(
        tester.getTopLeft(find.text('Liste mise à jour')).dy,
        lessThan(low.dy),
      );
    });

    testWidgets('is read by screen readers as it shows', (tester) async {
      final semantics = tester.ensureSemantics();
      await show(
        tester,
        const NotificationToast('Liste mise à jour', visible: true),
      );

      expect(
        tester.getSemantics(find.text('Liste mise à jour')),
        isSemantics(isLiveRegion: true),
      );
      semantics.dispose();
    });
  });

  testWidgets('a hint shows what lies above', (tester) async {
    await show(tester, const UpHint('Menu'));

    expect(
      tester.widget<ScreenOneIcon>(find.byType(ScreenOneIcon)).shape,
      ScreenOneIcons.chevronUp,
    );
    expect(textColor(tester, 'Menu'), ScreenOneColors.textSecondary);
  });

  group('the loading ring', () {
    testWidgets('turns, and is named for screen readers', (tester) async {
      final semantics = tester.ensureSemantics();
      await show(tester, const LoadingRing(label: 'Connexion'));
      double turns() => tester
          .widget<RotationTransition>(find.byType(RotationTransition))
          .turns
          .value;

      await tester.pump(ScreenOneMotion.spin ~/ 4);
      final quarter = turns();
      await tester.pump(ScreenOneMotion.spin ~/ 4);

      expect(turns(), greaterThan(quarter));
      expect(find.bySemanticsLabel('Connexion'), findsOneWidget);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  testWidgets('the search field shows what is typed, and its caret', (
    tester,
  ) async {
    await show(tester, const SearchField('dune'));

    expect(
      tester.widget<Text>(find.text('dune')).style,
      ScreenOneListText.searchQuery,
    );
    expect(tester.getSize(find.byType(SearchField)).width, 620);
    final champagne = tester
        .widgetList<ColoredBox>(find.byType(ColoredBox))
        .where((box) => box.color == ScreenOneColors.champagne);
    expect(champagne, hasLength(2));
  });
}

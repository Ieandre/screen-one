import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  group('a tip of « Bonne séance »', () {
    Border? rule(WidgetTester tester) =>
        (tester.widget<Container>(find.byType(Container)).decoration
                    as BoxDecoration?)
                ?.border
            as Border?;

    testWidgets('shows its keys, its title and its line', (tester) async {
      await show(
        tester,
        const GoodShowTip(
          '↑ ↓',
          title: 'Zapper',
          text: '← pour la chaîne précédente.',
          first: true,
        ),
      );

      expect(tester.getSize(find.byType(GoodShowTip)).width, 340);
      expect(textColor(tester, '↑ ↓'), ScreenOneColors.text);
      expect(
        tester.getTopLeft(find.text('Zapper')).dy -
            tester.getTopLeft(find.text('↑ ↓')).dy,
        36 + 8,
      );
      expect(find.text('← pour la chaîne précédente.'), findsOneWidget);
      // The first tip has no rule before it.
      expect(rule(tester), isNull);
    });

    testWidgets('is set apart from the tip before it by a rule', (
      tester,
    ) async {
      await show(
        tester,
        const GoodShowTip(
          '1 2 3',
          title: 'Aller à un numéro',
          text: '13 pour BFMTV.',
        ),
      );

      expect(tester.getSize(find.byType(GoodShowTip)).width, 376);
      expect(rule(tester)?.left.width, 1);
      // The rule, then 36 to the text.
      expect(
        tester.getTopLeft(find.text('1 2 3')).dx -
            tester.getTopLeft(find.byType(GoodShowTip)).dx,
        1 + 36,
      );
    });
  });

  testWidgets('lays out « Bonne séance », fading the title and the tips in', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1920, 1080));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      WidgetsApp(
        color: ScreenOneColors.background,
        builder: (context, _) => const GoodShowLayout(
          title: 'Bonne séance',
          tips: [
            SizedBox(key: Key('tip 0'), width: 340, height: 40),
            SizedBox(key: Key('tip 1'), width: 376, height: 80),
          ],
          actions: SizedBox(key: Key('actions'), width: 200, height: 76),
        ),
      ),
    );

    double opacity() => tester.widget<Opacity>(find.byType(Opacity)).opacity;
    Offset at(String key) => tester.getTopLeft(find.byKey(Key(key)));
    expect(opacity(), 0);
    expect(
      tester.getTopLeft(find.text('Bonne séance')),
      const Offset(120, 470),
    );
    expect(at('tip 0'), const Offset(120, 636));
    expect(at('tip 1'), const Offset(120 + 340, 636));
    // The tips are as high as the tallest one, for their rules.
    expect(tester.getSize(find.byKey(const Key('tip 0'))).height, 80);
    expect(at('actions'), const Offset(120, 860));

    await tester.pump(ScreenOneMotion.showStart ~/ 2);
    expect(opacity(), inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(opacity(), 1);
  });
}

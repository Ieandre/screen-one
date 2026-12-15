import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  Widget layout({required bool menuShown, bool hintShown = false}) => SizedBox(
    width: 1920,
    height: 1080,
    child: MenuLayout(
      menuShown: menuShown,
      hintShown: hintShown,
      hint: const UpHint('Menu'),
      menu: const Focus(child: Text('Accueil')),
      page: const Text('La page'),
    ),
  );

  double opacityOf(WidgetTester tester, String text) => tester
      .widget<AnimatedOpacity>(
        find.ancestor(
          of: find.text(text),
          matching: find.byType(AnimatedOpacity),
        ),
      )
      .opacity;

  testWidgets('hides the menu above its place, out of reach of pointers', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(tester, layout(menuShown: false));
    await tester.pumpAndSettle();

    expect(opacityOf(tester, 'Accueil'), 0);
    expect(
      tester.getTopLeft(find.text('Accueil')).dy,
      closeTo(ScreenOneSpace.menuTop - 24, 1e-6),
    );
    expect(find.text('La page'), findsOneWidget);
    expect(find.bySemanticsLabel('Accueil'), findsNothing);
    semantics.dispose();
  });

  testWidgets('drops the menu into place, going up', (tester) async {
    await show(tester, layout(menuShown: false));
    await tester.pumpAndSettle();

    await show(tester, layout(menuShown: true));
    await tester.pump();
    await tester.pump(ScreenOneMotion.menuSlide ~/ 2);
    final halfway = tester.getTopLeft(find.text('Accueil')).dy;
    await tester.pumpAndSettle();

    expect(opacityOf(tester, 'Accueil'), 1);
    expect(halfway, lessThan(ScreenOneSpace.menuTop));
    expect(tester.getTopLeft(find.text('Accueil')).dy, ScreenOneSpace.menuTop);
  });

  testWidgets('lets the hidden menu take the focus', (tester) async {
    await show(tester, layout(menuShown: false));

    Focus.of(tester.element(find.text('Accueil'))).requestFocus();
    await tester.pump();

    expect(Focus.of(tester.element(find.text('Accueil'))).hasFocus, isTrue);
  });

  testWidgets('shows the hint while the page is at its top', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester, layout(menuShown: false, hintShown: true));
    await tester.pumpAndSettle();

    expect(opacityOf(tester, 'Menu'), 1);
    expect(
      tester.getTopLeft(find.byType(UpHint)).dy,
      ScreenOneSpace.menuHintTop,
    );
    // Screen readers say the menu itself, once it shows.
    expect(find.bySemanticsLabel('Menu'), findsNothing);
    semantics.dispose();

    await show(tester, layout(menuShown: true));
    await tester.pumpAndSettle();
    expect(opacityOf(tester, 'Menu'), 0);
  });

  testWidgets('says what concerns all the pages at the bottom, centered', (
    tester,
  ) async {
    await show(
      tester,
      const SizedBox(
        width: 1920,
        height: 1080,
        child: MenuLayout(
          menuShown: false,
          hintShown: false,
          hint: UpHint('Menu'),
          menu: Focus(child: Text('Accueil')),
          page: Text('La page'),
          notification: NotificationToast(
            'Screen One 0.1.2 est disponible',
            visible: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final screen = tester.getRect(find.byType(MenuLayout));
    final toast = tester.getRect(find.byType(NotificationToast));
    expect(toast.bottom, screen.bottom - ScreenOneSpace.notificationBottom);
    expect(toast.center.dx, screen.center.dx);
    expect(find.text('La page'), findsOneWidget);
  });
}

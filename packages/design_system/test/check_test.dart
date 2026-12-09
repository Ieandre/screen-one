import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  group('a line of « Vérification »', () {
    double opacity(WidgetTester tester) =>
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;

    testWidgets('waits, faint and without a mark', (tester) async {
      await show(
        tester,
        const CheckLine('Serveur', state: CheckLineState.waiting),
      );

      expect(opacity(tester), 0.2);
      expect(find.byType(ScreenOneIcon), findsNothing);
      expect(tester.getSize(find.byType(CheckLine)).height, 88);
    });

    testWidgets('being checked, has a dot that breathes', (tester) async {
      await show(
        tester,
        const CheckLine('Serveur', state: CheckLineState.running),
      );

      expect(opacity(tester), 0.6);
      // The fade of the line, and the breath of the dot.
      expect(find.byType(FadeTransition), findsNWidgets(2));
    });

    testWidgets('being checked with light effects, has a still dot', (
      tester,
    ) async {
      await show(
        tester,
        const CheckLine('Serveur', state: CheckLineState.running),
        level: EffectsLevel.light,
      );

      // The fade of the line only.
      expect(find.byType(FadeTransition), findsOneWidget);
    });

    testWidgets('checked, has a tick and what was found', (tester) async {
      await show(
        tester,
        const CheckLine(
          'Actif jusqu’au 14 mars 2027',
          state: CheckLineState.done,
          detail: 'encore 97 jours',
        ),
      );

      expect(opacity(tester), 1);
      expect(
        tester.widget<ScreenOneIcon>(find.byType(ScreenOneIcon)).shape,
        ScreenOneIcons.check,
      );
      expect(find.text('encore 97 jours'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('encore 97 jours')).style,
        ScreenOneFirstLaunchText.checkDetail,
      );
    });

    testWidgets('puts what was found against its right edge', (tester) async {
      await show(
        tester,
        const SizedBox(
          width: 1100,
          child: CheckLine(
            'Le serveur répond',
            state: CheckLineState.done,
            detail: 'tv.example.net:8080',
          ),
        ),
      );

      expect(
        tester.getTopRight(find.text('tv.example.net:8080')).dx,
        tester.getTopRight(find.byType(CheckLine)).dx,
      );
      // The title, whole, from its start.
      expect(
        tester.getSize(find.text('Le serveur répond')).width,
        lessThan(1100 * 0.6),
      );
    });

    testWidgets('failed, has a cross', (tester) async {
      await show(
        tester,
        const CheckLine('Identifiants refusés', state: CheckLineState.failed),
      );

      final cross = tester.widget<ScreenOneIcon>(find.byType(ScreenOneIcon));
      expect(cross.shape, ScreenOneIcons.cross);
      expect(cross.color, ScreenOneColors.alert);
    });
  });

  group('« Vérification »', () {
    Future<void> layOut(WidgetTester tester, Widget screen) async {
      tester.view
        ..physicalSize = const Size(1920, 1080)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await show(tester, SizedBox(width: 1920, height: 1080, child: screen));
    }

    Offset at(WidgetTester tester, Finder finder) =>
        tester.getTopLeft(finder) - tester.getTopLeft(find.byType(CheckLayout));

    testWidgets('places each part as the mock-up does', (tester) async {
      final semantics = tester.ensureSemantics();
      await layOut(
        tester,
        const CheckLayout(
          title: 'Vérification',
          lines: [
            CheckLine('Serveur', state: CheckLineState.running),
            CheckLine('Identifiants', state: CheckLineState.waiting),
          ],
          actions: SizedBox(key: Key('actions'), width: 10, height: 10),
          notification: NotificationToast('Un instant', visible: true),
        ),
      );

      expect(at(tester, find.text('Vérification')), const Offset(120, 196));
      // Under the rule at the top.
      expect(at(tester, find.byType(CheckLine).first), const Offset(120, 331));
      expect(tester.getSize(find.byType(CheckLine).first).width, 1100);
      expect(at(tester, find.byKey(const Key('actions'))).dy, 930);
      expect(at(tester, find.byType(NotificationToast)).dy, 56);
      expect(tester.getCenter(find.byType(NotificationToast)).dx, 1920 / 2);
      expect(
        tester.getSemantics(find.text('Vérification')),
        matchesSemantics(isHeader: true, isLiveRegion: true),
      );
      semantics.dispose();
    });

    testWidgets('draws no rule without lines', (tester) async {
      await layOut(
        tester,
        const CheckLayout(title: 'Il manque le mot de passe', lines: []),
      );

      expect(
        find.descendant(
          of: find.byType(CheckLayout),
          matching: find.byType(DecoratedBox),
        ),
        findsNothing,
      );
    });
  });

  testWidgets('a button not ready yet is faded', (tester) async {
    double opacity() =>
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;

    await show(
      tester,
      const NotReady(ready: false, child: SizedBox(width: 10, height: 10)),
    );
    expect(opacity(), 0.45);

    await show(
      tester,
      const NotReady(ready: true, child: SizedBox(width: 10, height: 10)),
    );
    expect(opacity(), 1);
  });
}

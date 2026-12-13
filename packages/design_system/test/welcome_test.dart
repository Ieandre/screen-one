import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';
import 'package:screen_one_design_system/src/logo_art.dart';

import 'helpers.dart';

void main() {
  group('the logo of the app', () {
    RenderObject drawing(WidgetTester tester) => tester.renderObject(
      find.descendant(
        of: find.byType(ScreenOneLogo),
        matching: find.byType(CustomPaint),
      ),
    );
    bool shaded(Symbol method, List<dynamic> arguments) =>
        method == #drawPath && (arguments[1] as Paint).shader != null;

    testWidgets('is large on « Bienvenue », its 1 in champagne material', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await show(tester, const ScreenOneLogo.large('Screen One'));

      final size = tester.getSize(find.byType(ScreenOneLogo));
      expect(size.height, ScreenOneLogo.largeHeight);
      expect(size.width, closeTo(718.8, 0.1));
      expect(
        drawing(tester),
        paints
          ..path(color: ScreenOneColors.text)
          ..something(shaded),
      );
      expect(find.bySemanticsLabel('Screen One'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('is small on the next screens, its 1 in plain champagne', (
      tester,
    ) async {
      await show(tester, const ScreenOneLogo.small('Screen One'));

      final size = tester.getSize(find.byType(ScreenOneLogo));
      expect(size.height, ScreenOneLogo.smallHeight);
      expect(size.width, closeTo(172.3, 0.1));
      expect(
        drawing(tester),
        paints
          ..path(color: ScreenOneColors.text)
          ..path(color: ScreenOneColors.champagne)
          ..everything((method, arguments) => !shaded(method, arguments)),
      );
    });

    test('is drawn in the box of its ink', () {
      const box = Rect.fromLTWH(0, 0, LogoArt.width, LogoArt.height);

      expect(
        LogoArt.letters.getBounds(),
        rectMoreOrLessEquals(box, epsilon: 0.001),
      );
      // The 1 is half as tall as the S, and lines up with its top.
      final one = LogoArt.one.getBounds();
      expect(one.top, 0);
      expect(one.height, closeTo(75, 0.01));
      expect(box.contains(one.topLeft) && box.contains(one.bottomRight), true);
    });
  });

  testWidgets('the main button goes without an icon, if asked', (tester) async {
    await show(
      tester,
      PrimaryButton(label: 'Commencer', icon: null, onPressed: () {}),
    );

    expect(find.byType(ScreenOneIcon), findsNothing);
    expect(find.text('Commencer'), findsOneWidget);
  });

  testWidgets('buttons side by side stand 18 apart', (tester) async {
    await show(
      tester,
      const ButtonRow(
        children: [
          SizedBox(key: Key('a'), width: 100, height: 10),
          SizedBox(key: Key('b'), width: 100, height: 10),
        ],
      ),
    );

    expect(
      tester.getTopLeft(find.byKey(const Key('b'))).dx -
          tester.getTopRight(find.byKey(const Key('a'))).dx,
      18,
    );
  });

  group('the screens of the first launch', () {
    Future<void> layOut(WidgetTester tester, Widget screen) async {
      tester.view
        ..physicalSize = const Size(1920, 1080)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await show(tester, SizedBox(width: 1920, height: 1080, child: screen));
    }

    Offset at(WidgetTester tester, Finder finder, Type screen) =>
        tester.getTopLeft(finder) - tester.getTopLeft(find.byType(screen));

    testWidgets('« Bienvenue » places each part as the mock-up does', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await layOut(
        tester,
        const WelcomeLayout(
          logo: SizedBox(key: Key('logo'), width: 10, height: 10),
          actions: SizedBox(key: Key('actions'), width: 10, height: 10),
          legal: 'Lecteur gratuit et open source.',
          caption: 'Dune (2021)',
        ),
      );

      expect(
        at(tester, find.byKey(const Key('logo')), WelcomeLayout),
        const Offset(120, 660),
      );
      expect(
        at(tester, find.byKey(const Key('actions')), WelcomeLayout),
        const Offset(120, 820),
      );
      expect(
        at(tester, find.text('Lecteur gratuit et open source.'), WelcomeLayout),
        const Offset(120, 986),
      );
      expect(tester.getTopRight(find.text('Dune (2021)')).dx, 1920 - 120);
      expect(
        tester.getSemantics(find.byKey(const Key('logo'))),
        matchesSemantics(isHeader: true),
      );
      semantics.dispose();
    });

    testWidgets('« Bienvenue » shows no caption without a picture', (
      tester,
    ) async {
      await layOut(
        tester,
        const WelcomeLayout(
          logo: SizedBox(),
          actions: SizedBox(),
          legal: 'Lecteur gratuit et open source.',
        ),
      );

      expect(
        find.descendant(
          of: find.byType(WelcomeLayout),
          matching: find.byType(Text),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the next ones show the small mark at the top left', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await layOut(
        tester,
        const FirstLaunchFrame(
          logo: ScreenOneLogo.small('Screen One'),
          child: SizedBox.expand(key: Key('screen')),
        ),
      );

      expect(
        at(tester, find.byType(ScreenOneLogo), FirstLaunchFrame),
        const Offset(120, 62),
      );
      expect(tester.getSize(find.byKey(const Key('screen'))).width, 1920);
      // The screen says its own title: the mark is not read twice.
      expect(find.bySemanticsLabel('Screen One'), findsNothing);
      semantics.dispose();
    });
  });
}

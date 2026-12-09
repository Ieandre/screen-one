import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  group('the mark of the app', () {
    Size bar(WidgetTester tester) => tester.getSize(
      find.descendant(
        of: find.byType(ScreenOneLogo),
        matching: find.byType(DecoratedBox),
      ),
    );
    List<BoxShadow>? glow(WidgetTester tester) =>
        (tester
                    .widget<DecoratedBox>(
                      find.descendant(
                        of: find.byType(ScreenOneLogo),
                        matching: find.byType(DecoratedBox),
                      ),
                    )
                    .decoration
                as BoxDecoration)
            .boxShadow;

    testWidgets('is large on « Bienvenue », and glows', (tester) async {
      await show(tester, const ScreenOneLogo.large('Screen One'));

      expect(bar(tester), const Size(112, 47));
      expect(find.text('Screen One'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('Screen One')).style,
        ScreenOneFirstLaunchText.logoLarge,
      );
      expect(glow(tester), ScreenOneShadows.logoGlow);
    });

    testWidgets('does not glow with light effects', (tester) async {
      await show(
        tester,
        const ScreenOneLogo.large('Screen One'),
        level: EffectsLevel.light,
      );

      expect(glow(tester), isNull);
    });

    testWidgets('is small on the next screens, without a glow', (tester) async {
      await show(tester, const ScreenOneLogo.small('Screen One'));

      expect(bar(tester), const Size(46, 19));
      expect(
        tester.widget<Text>(find.text('Screen One')).style,
        ScreenOneFirstLaunchText.logoSmall,
      );
      expect(glow(tester), isNull);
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

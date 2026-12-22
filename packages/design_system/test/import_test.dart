import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  group('the import behind the setup', () {
    testWidgets('says what comes, over a line that fills up', (tester) async {
      await show(
        tester,
        const ImportFollower('Import des films', progress: 0.5),
      );

      expect(find.text('Import des films'), findsOneWidget);
      expect(find.byType(ScreenOneIcon), findsNothing);
      expect(
        tester
            .widget<AnimatedFractionallySizedBox>(
              find.byType(AnimatedFractionallySizedBox),
            )
            .widthFactor,
        0.5,
      );
    });

    testWidgets('is ticked once everything is there', (tester) async {
      await show(
        tester,
        const ImportFollower('Catalogue complet', progress: 1, done: true),
      );

      expect(find.byType(ScreenOneIcon), findsOneWidget);
    });
  });

  group('a line of the import', () {
    Color colorOf(WidgetTester tester, String text) => tester
        .widget<DefaultTextStyle>(
          find
              .ancestor(
                of: find.text(text),
                matching: find.byType(DefaultTextStyle),
              )
              .first,
        )
        .style
        .color!;

    testWidgets('says where its part stands, on its right', (tester) async {
      await show(
        tester,
        const SizedBox(
          width: 600,
          child: ImportLine(
            'Chaînes',
            state: ImportLineState.ready,
            status: '23 823',
          ),
        ),
      );

      expect(tester.getSize(find.byType(ImportLine)).height, 76);
      expect(
        tester.getTopRight(find.text('23 823')).dx,
        tester.getTopRight(find.byType(ImportLine)).dx,
      );
      expect(colorOf(tester, '23 823'), ScreenOneColors.champagne);
      expect(colorOf(tester, 'Chaînes'), ScreenOneColors.text);
    });

    testWidgets('is faint until its part begins', (tester) async {
      await show(
        tester,
        const SizedBox(
          width: 600,
          child: ImportLine(
            'Films',
            state: ImportLineState.next,
            status: 'Ensuite',
          ),
        ),
      );

      expect(colorOf(tester, 'Films').a, lessThan(0.5));
      expect(colorOf(tester, 'Ensuite').a, lessThan(0.5));
    });

    testWidgets('says in alert what was not received', (tester) async {
      await show(
        tester,
        const SizedBox(
          width: 600,
          child: ImportLine(
            'Guide TV',
            state: ImportLineState.failed,
            status: 'Non reçu',
          ),
        ),
      );

      expect(colorOf(tester, 'Non reçu'), ScreenOneColors.alert);
    });

    testWidgets('sweeps its rule while its part arrives', (tester) async {
      await show(
        tester,
        const SizedBox(
          width: 600,
          child: ImportLine(
            'Séries',
            state: ImportLineState.running,
            status: 'En cours',
          ),
        ),
      );

      // Where the light is along the rule.
      double light() => tester
          .widget<Transform>(
            find
                .descendant(
                  of: find.byType(ImportLine),
                  matching: find.byType(Transform),
                )
                .last,
          )
          .transform
          .getTranslation()
          .x;
      final start = light();
      await tester.pump(ScreenOneMotion.importSweep * 0.5);
      expect(light(), isNot(start));
    });

    testWidgets('keeps its light still with light effects', (tester) async {
      await show(
        tester,
        const SizedBox(
          width: 600,
          child: ImportLine(
            'Séries',
            state: ImportLineState.running,
            status: 'En cours',
          ),
        ),
        level: EffectsLevel.light,
      );

      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  testWidgets('the import places each part', (tester) async {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await show(
      tester,
      const SizedBox(
        width: 1920,
        height: 1080,
        child: ImportLayout(
          title: 'Votre catalogue arrive',
          lines: [
            ImportLine(
              'Chaînes',
              state: ImportLineState.next,
              status: 'Ensuite',
            ),
          ],
          actions: SizedBox(key: Key('actions'), width: 10, height: 10),
          notification: NotificationToast(
            'L’import continue en arrière-plan',
            visible: true,
          ),
        ),
      ),
    );

    Offset at(Finder finder) =>
        tester.getTopLeft(finder) -
        tester.getTopLeft(find.byType(ImportLayout));

    expect(at(find.text('Votre catalogue arrive')), const Offset(120, 176));
    expect(at(find.byType(ImportLine)), const Offset(120, 400));
    expect(tester.getSize(find.byType(ImportLine)).width, 600);
    expect(at(find.byKey(const Key('actions'))), const Offset(120, 920));
    expect(at(find.byType(NotificationToast)).dy, 56);
  });
}

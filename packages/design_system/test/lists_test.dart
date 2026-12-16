import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  group('a setting row', () {
    testWidgets('shows its label, its value and a chevron', (tester) async {
      await show(
        tester,
        SizedBox(
          width: 820,
          child: SettingRow(
            label: 'Qualité',
            value: 'La meilleure possible',
            onPressed: () {},
          ),
        ),
      );

      expect(textColor(tester, 'Qualité'), ScreenOneColors.text);
      expect(
        textColor(tester, 'La meilleure possible'),
        ScreenOneColors.settingValue,
      );
      expect(
        tester.widget<ScreenOneIcon>(find.byType(ScreenOneIcon)).shape,
        ScreenOneIcons.chevron,
      );
    });

    testWidgets('turns white when selected', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await show(
        tester,
        SizedBox(
          width: 820,
          child: SettingRow(
            label: 'Sous-titres',
            value: 'Si l’audio n’est pas en français',
            focusNode: node,
            onPressed: () {},
          ),
        ),
      );

      node.requestFocus();
      await tester.pumpAndSettle();

      expect(textColor(tester, 'Sous-titres'), ScreenOneColors.onSelection);
      expect(
        textColor(tester, 'Si l’audio n’est pas en français'),
        ScreenOneColors.settingValueOnSelection,
      );
    });

    testWidgets('says a deletion in red', (tester) async {
      await show(
        tester,
        SizedBox(
          width: 820,
          child: SelectedPreview(
            selected: true,
            child: SettingRow(
              label: 'Supprimer l’abonnement',
              end: SettingEnd.none,
              danger: true,
              onPressed: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        textColor(tester, 'Supprimer l’abonnement'),
        ScreenOneColors.alertOnSelection,
      );
      expect(find.byType(ScreenOneIcon), findsNothing);
    });

    testWidgets('ends with a padlock or a switch', (tester) async {
      await show(
        tester,
        SizedBox(
          width: 820,
          child: Column(
            children: [
              SettingRow(
                label: 'Contenus pour adultes',
                value: 'Masqués',
                end: SettingEnd.lock,
                onPressed: () {},
              ),
              SettingRow(
                label: 'Épisode suivant automatique',
                end: SettingEnd.switchOn,
                onPressed: () {},
              ),
              SettingRow(
                label: 'Fréquence de l’écran',
                end: SettingEnd.switchOff,
                autofocus: true,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<ScreenOneIcon>(find.byType(ScreenOneIcon)).shape,
        ScreenOneIcons.lock,
      );
      final switches = tester
          .widgetList<ToggleSwitch>(find.byType(ToggleSwitch))
          .toList();
      expect(switches.map((toggle) => toggle.on), [true, false]);
      expect(switches.map((toggle) => toggle.onSelection), [false, true]);
    });

    testWidgets('is pressed with OK', (tester) async {
      var presses = 0;
      await show(
        tester,
        SizedBox(
          width: 820,
          child: SettingRow(
            label: 'Qualité',
            autofocus: true,
            onPressed: () => presses++,
          ),
        ),
      );
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.select);

      expect(presses, 1);
    });
  });

  group('a choice in a panel', () {
    testWidgets('checks the choice in use, in champagne', (tester) async {
      await show(
        tester,
        SizedBox(
          width: 600,
          child: Column(
            children: [
              PanelChoice(
                label: 'Chaque nuit',
                current: true,
                onPressed: () {},
              ),
              PanelChoice(label: 'À chaque démarrage', onPressed: () {}),
            ],
          ),
        ),
      );

      final check = tester.widget<ScreenOneIcon>(find.byType(ScreenOneIcon));
      expect(check.shape, ScreenOneIcons.check);
      expect(check.color, ScreenOneColors.champagne);
      expect(
        tester.widget<Text>(find.text('Chaque nuit')).style?.fontWeight,
        FontWeight.w600,
      );
      expect(
        tester.widget<Text>(find.text('À chaque démarrage')).style?.fontWeight,
        FontWeight.w500,
      );
    });

    testWidgets('turns white when selected, its check dark', (tester) async {
      final semantics = tester.ensureSemantics();
      await show(
        tester,
        SizedBox(
          width: 600,
          child: PanelChoice(
            label: 'Chaque nuit',
            current: true,
            autofocus: true,
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(textColor(tester, 'Chaque nuit'), ScreenOneColors.onSelection);
      expect(
        tester.widget<ScreenOneIcon>(find.byType(ScreenOneIcon)).color,
        ScreenOneColors.onSelection,
      );
      expect(
        tester.getSemantics(find.text('Chaque nuit')),
        isSemantics(isChecked: true),
      );
      semantics.dispose();
    });

    testWidgets('says a deletion in red', (tester) async {
      await show(
        tester,
        SizedBox(
          width: 600,
          child: PanelChoice(
            label: 'Supprimer',
            danger: true,
            onPressed: () {},
          ),
        ),
      );

      expect(textColor(tester, 'Supprimer'), ScreenOneColors.alert);
    });
  });

  group('a side panel', () {
    Widget panel({required bool open}) => SizedBox(
      width: 1920,
      height: 1080,
      child: SidePanel(
        open: open,
        title: 'Mise à jour de la liste',
        text: 'Quand la liste est mise à jour.',
        choices: [
          PanelChoice(
            label: 'Chaque nuit',
            current: true,
            autofocus: true,
            onPressed: () {},
          ),
        ],
      ),
    );

    testWidgets('slides in from the right, over a darker screen', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await show(tester, panel(open: false));
      await tester.pumpAndSettle();
      expect(find.text('Mise à jour de la liste'), findsNothing);
      expect(focused?.context?.widget, isNot(isA<Focus>()));

      await show(tester, panel(open: true));
      await tester.pump();
      await tester.pump(ScreenOneMotion.panel ~/ 2);
      final halfway = tester.getTopLeft(find.text('Mise à jour de la liste'));
      await tester.pumpAndSettle();
      final open = tester.getTopLeft(find.text('Mise à jour de la liste'));

      expect(open, const Offset(1920 - SidePanel.width + 64, 128));
      expect(halfway.dx, greaterThan(open.dx));
      expect(find.text('Quand la liste est mise à jour.'), findsOneWidget);
      expect(
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
        1,
      );
    });

    testWidgets('lets nothing in it be selected once closed', (tester) async {
      await show(tester, panel(open: true));
      await tester.pumpAndSettle();
      bool choiceFocused() =>
          Focus.of(tester.element(find.text('Chaque nuit'))).hasFocus;
      expect(choiceFocused(), isTrue);

      await show(tester, panel(open: false));
      await tester.pump();

      expect(choiceFocused(), isFalse);
      await tester.pumpAndSettle();
      expect(find.text('Chaque nuit'), findsNothing);
    });

    testWidgets('casts no shadow with light effects', (tester) async {
      await show(tester, panel(open: true), level: EffectsLevel.light);
      await tester.pumpAndSettle();

      final shadows = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(SidePanel),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .where((decoration) => decoration.boxShadow != null);
      expect(shadows, isEmpty);
    });

    testWidgets('scrolls to keep the choice selected in sight', (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Widget languages(int selected) => SizedBox(
        width: 1920,
        height: 1080,
        child: SidePanel(
          open: true,
          title: 'Langue de l’audio',
          choices: [
            for (var index = 0; index < 15; index++)
              PanelChoice(
                label: 'Langue $index',
                selected: index == selected,
                onPressed: () {},
              ),
          ],
        ),
      );
      double bottomOf(String label) =>
          tester.getBottomLeft(find.text(label)).dy;

      await show(tester, languages(0));
      await tester.pumpAndSettle();
      expect(bottomOf('Langue 14'), greaterThan(1080));
      final top = tester.getTopLeft(find.text('Langue 0')).dy;

      await show(tester, languages(14));
      await tester.pumpAndSettle();
      expect(bottomOf('Langue 14'), lessThanOrEqualTo(1080));

      await show(tester, languages(0));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Langue 0')).dy, top);
    });
  });
}

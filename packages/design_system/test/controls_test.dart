import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  group('a switch', () {
    testWidgets('is champagne, its knob on the right, when on', (tester) async {
      Future<(Color?, AlignmentGeometry)> look({required bool on}) async {
        await show(tester, ToggleSwitch(on: on));
        await tester.pumpAndSettle();
        final track = tester.widget<AnimatedContainer>(
          find.byType(AnimatedContainer),
        );
        final knob = tester.widget<AnimatedAlign>(find.byType(AnimatedAlign));
        return ((track.decoration! as BoxDecoration).color, knob.alignment);
      }

      expect(await look(on: true), (
        ScreenOneColors.champagne,
        AlignmentDirectional.centerEnd,
      ));
      final (off, start) = await look(on: false);
      expect(off, isNot(ScreenOneColors.champagne));
      expect(start, AlignmentDirectional.centerStart);
    });
  });

  group('the top menu', () {
    const items = [
      TopMenuItem.icon(ScreenOneIcons.search, label: 'Recherche'),
      TopMenuItem.text('Accueil'),
      TopMenuItem.text('Films'),
      TopMenuItem.text('Séries'),
      TopMenuItem.icon(ScreenOneIcons.settings, label: 'Paramètres'),
    ];

    testWidgets('shows the current page in champagne', (tester) async {
      await show(tester, TopMenu(items: items, current: 2, onPressed: (_) {}));

      expect(textColor(tester, 'Films'), ScreenOneColors.champagne);
      expect(textColor(tester, 'Accueil'), ScreenOneColors.textMenu);
      expect(find.byType(Glass), findsOneWidget);
      expect(find.bySemanticsLabel('Paramètres'), findsOneWidget);
    });

    testWidgets('tells which item is pressed', (tester) async {
      final pressed = <int>[];
      await show(
        tester,
        TopMenu(items: items, current: 1, onPressed: pressed.add),
      );

      await tester.tap(find.text('Séries'));
      await tester.tap(find.byType(ScreenOneIcon).last);

      expect(pressed, [3, 4]);
    });

    testWidgets('turns the selected item white', (tester) async {
      await show(tester, TopMenu(items: items, current: 2, onPressed: (_) {}));

      Focus.of(tester.element(find.text('Films'))).requestFocus();
      await tester.pumpAndSettle();
      expect(textColor(tester, 'Films'), ScreenOneColors.onSelection);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(textColor(tester, 'Films'), ScreenOneColors.champagne);
      expect(textColor(tester, 'Séries'), ScreenOneColors.onSelection);
    });

    testWidgets('lets an item be selected from elsewhere', (tester) async {
      final nodes = [for (final _ in items) FocusNode()];
      addTearDown(() {
        for (final node in nodes) {
          node.dispose();
        }
      });
      await show(
        tester,
        TopMenu(items: items, current: 2, focusNodes: nodes, onPressed: (_) {}),
      );

      nodes[3].requestFocus();
      await tester.pumpAndSettle();

      expect(textColor(tester, 'Séries'), ScreenOneColors.onSelection);
    });
  });

  group('a tab', () {
    testWidgets('underlines the choice in use, until selected', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      var presses = 0;
      await show(
        tester,
        ChoiceTab(
          label: 'Populaires',
          current: true,
          focusNode: node,
          onPressed: () => presses++,
        ),
      );
      double line() => tester.widget<Opacity>(find.byType(Opacity)).opacity;
      expect(textColor(tester, 'Populaires'), ScreenOneColors.champagne);
      expect(line(), 1);

      node.requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.select);

      expect(line(), 0);
      expect(textColor(tester, 'Populaires'), ScreenOneColors.onSelection);
      expect(presses, 1);
    });

    testWidgets('is dimmed when not in use', (tester) async {
      await show(
        tester,
        ChoiceTab(label: 'A à Z', current: false, onPressed: () {}),
      );

      expect(textColor(tester, 'A à Z'), ScreenOneColors.textSecondary);
      expect(find.byType(Opacity), findsNothing);
    });
  });
}

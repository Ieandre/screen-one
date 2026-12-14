import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  group('a button', () {
    testWidgets('is pressed with OK, Enter, or a click', (tester) async {
      var presses = 0;
      await show(
        tester,
        PrimaryButton(
          label: 'Lecture',
          autofocus: true,
          onPressed: () => presses++,
        ),
      );
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.tap(find.text('Lecture'));

      expect(presses, 3);
    });

    testWidgets('steps forward while it is selected', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await show(
        tester,
        GlassButton(label: 'Réessayer', focusNode: node, onPressed: () {}),
      );
      double scale() =>
          tester.widget<SmoothScale>(find.byType(SmoothScale)).scale;
      expect(scale(), 1);
      expect(textColor(tester, 'Réessayer'), ScreenOneColors.text);

      node.requestFocus();
      await tester.pumpAndSettle();

      expect(scale(), ScreenOneScale.button);
      expect(textColor(tester, 'Réessayer'), ScreenOneColors.onSelection);
    });

    testWidgets('can be shown selected without the focus', (tester) async {
      Future<Color?> colorWhen({required bool selected}) async {
        await show(
          tester,
          SelectedPreview(
            selected: selected,
            child: GlassButton(label: 'Réessayer', onPressed: () {}),
          ),
        );
        await tester.pumpAndSettle();
        return textColor(tester, 'Réessayer');
      }

      expect(await colorWhen(selected: true), ScreenOneColors.onSelection);
      expect(await colorWhen(selected: false), ScreenOneColors.text);
      expect(focused?.context?.widget, isNot(isA<Focus>()));
    });

    testWidgets('cannot be selected without an action', (tester) async {
      await show(
        tester,
        const PrimaryButton(label: 'Lecture', autofocus: true, onPressed: null),
      );
      await tester.pump();

      expect(focused?.context?.widget, isNot(isA<Focus>()));
      expect(find.byType(SmoothScale), findsOneWidget);
      expect(tester.widget<SmoothScale>(find.byType(SmoothScale)).scale, 1);
    });

    testWidgets('lets the arrows move the selection', (tester) async {
      await show(
        tester,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PrimaryButton(label: 'Lecture', autofocus: true, onPressed: () {}),
            GlassButton(label: 'Détails', onPressed: () {}),
          ],
        ),
      );
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();

      expect(textColor(tester, 'Détails'), ScreenOneColors.onSelection);
    });
  });

  group('the main button', () {
    testWidgets('shows what was seen, to resume', (tester) async {
      await show(
        tester,
        PrimaryButton.resume(
          label: 'Reprendre',
          progress: 0.4,
          detail: 'S3 · É2',
          onPressed: () {},
        ),
      );

      expect(find.text('Reprendre'), findsOneWidget);
      expect(find.text('S3 · É2'), findsOneWidget);
      final bars = tester
          .widgetList<Container>(find.byType(Container))
          .map((bar) => bar.constraints?.maxWidth)
          .toList();
      expect(bars, containsAll([64, closeTo(25.6, 0.001)]));
    });

    testWidgets('casts its glow only with full effects', (tester) async {
      Future<List<BoxShadow>?> shadows(EffectsLevel level) async {
        await show(
          tester,
          PrimaryButton(label: 'Lecture', onPressed: () {}),
          level: level,
        );
        final box = tester.widget<DecoratedBox>(
          find
              .descendant(
                of: find.byType(PrimaryButton),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        return (box.decoration as BoxDecoration).boxShadow;
      }

      expect(await shadows(EffectsLevel.full), ScreenOneShadows.mainButton);
      expect(await shadows(EffectsLevel.light), isNull);
    });
  });

  group('a button in glass', () {
    testWidgets('is in glass, until it turns white', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await show(
        tester,
        GlassButton(label: 'Réessayer', focusNode: node, onPressed: () {}),
      );
      expect(find.byType(Glass), findsOneWidget);

      node.requestFocus();
      await tester.pumpAndSettle();

      expect(find.byType(Glass), findsNothing);
    });

    testWidgets('is discreet without glass', (tester) async {
      await show(
        tester,
        GlassButton.discreet(label: 'Détails', onPressed: () {}),
      );

      expect(find.byType(Glass), findsNothing);
      expect(textColor(tester, 'Détails'), ScreenOneColors.textDiscreet);
    });

    testWidgets('shows an icon before its label', (tester) async {
      await show(
        tester,
        GlassButton(
          label: 'Rechercher',
          icon: ScreenOneIcons.search,
          onPressed: () {},
        ),
      );

      expect(find.byType(ScreenOneIcon), findsOneWidget);
    });
  });

  group('a round button', () {
    testWidgets('shows its label under it once selected', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await show(
        tester,
        RoundButton(
          icon: ScreenOneIcons.add,
          label: 'Ajouter à Ma liste',
          focusNode: node,
          onPressed: () {},
        ),
      );
      double opacity() =>
          tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;
      expect(opacity(), 0);
      expect(tester.getSize(find.byType(RoundButton)), const Size.square(80));

      node.requestFocus();
      await tester.pumpAndSettle();

      expect(opacity(), 1);
      expect(tester.getSize(find.byType(RoundButton)), const Size.square(80));
      expect(find.bySemanticsLabel('Ajouter à Ma liste'), findsWidgets);
    });

    testWidgets('widens with its label in the player', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await show(
        tester,
        RoundButton(
          icon: ScreenOneIcons.subtitles,
          label: 'Audio et sous-titres',
          size: RoundButtonSize.player,
          focusNode: node,
          onPressed: () {},
        ),
      );
      expect(tester.getSize(find.byType(RoundButton)), const Size.square(64));
      expect(find.text('Audio et sous-titres'), findsNothing);

      node.requestFocus();
      await tester.pumpAndSettle();

      final size = tester.getSize(find.byType(RoundButton));
      expect(size.height, 64);
      expect(size.width, greaterThan(64 + 12 + 9));
    });

    testWidgets('widens and narrows at once in the player, at any pace', (
      tester,
    ) async {
      // While a film plays, the screen shows 24 frames a second: a button
      // that moved over several frames moved by jolts. The player moves the
      // selection itself, as here.
      Future<void> select(String? button) => show(
        tester,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            RoundButton(
              key: const Key('subtitles'),
              icon: ScreenOneIcons.subtitles,
              label: 'Audio et sous-titres',
              size: RoundButtonSize.player,
              overVideo: true,
              selected: button == 'subtitles',
              onPressed: () {},
            ),
            RoundButton(
              key: const Key('next'),
              icon: ScreenOneIcons.next,
              label: 'Épisode suivant',
              size: RoundButtonSize.player,
              overVideo: true,
              selected: button == 'next',
              onPressed: () {},
            ),
          ],
        ),
      );
      // A pill, as drawn on the screen: grown when selected.
      Size drawn(String button) => tester
          .getRect(
            find.descendant(
              of: find.byKey(Key(button)),
              matching: find.byWidgetPredicate(
                (widget) => widget is SizedBox && widget.height == 64,
              ),
            ),
          )
          .size;
      const rest = Size.square(64);
      const grown = 64 * ScreenOneScale.playerButton;

      await select(null);
      expect(drawn('subtitles'), rest);
      expect(drawn('next'), rest);

      // The very first frame shows the button as it stays.
      await select('subtitles');
      final open = drawn('subtitles');
      expect(find.text('Audio et sous-titres'), findsOneWidget);
      expect(open.width, greaterThan(grown));
      expect(open.height, closeTo(grown, 0.001));
      await tester.pumpAndSettle();
      expect(drawn('subtitles'), open);

      await select('next');
      expect(drawn('subtitles'), rest);
      expect(find.text('Audio et sous-titres'), findsNothing);
      expect(drawn('next').width, greaterThan(grown));
      expect(find.text('Épisode suivant'), findsOneWidget);
    });
  });
}

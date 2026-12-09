import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  BoxDecoration circle(WidgetTester tester) =>
      tester
              .widget<Container>(
                find.descendant(
                  of: find.byType(Avatar),
                  matching: find.byWidgetPredicate(
                    (widget) =>
                        widget is Container &&
                        (widget.decoration as BoxDecoration?)?.shape ==
                            BoxShape.circle,
                  ),
                ),
              )
              .decoration!
          as BoxDecoration;

  bool ringed(WidgetTester tester) => circle(tester).boxShadow!.any(
    (shadow) =>
        shadow.color == ScreenOneColors.selection && shadow.spreadRadius == 9,
  );

  group('an avatar', () {
    testWidgets('shows the initial of the name, in its color', (tester) async {
      await show(
        tester,
        Avatar(name: 'camille', color: AvatarColor.gold, onPressed: () {}),
      );

      expect(find.text('C'), findsOneWidget);
      expect(find.text('camille'), findsOneWidget);
      final light = circle(tester).gradient! as RadialGradient;
      expect(light.colors, [AvatarColor.gold.light, AvatarColor.gold.deep]);
      expect(
        tester.widget<Text>(find.text('C')).style?.color,
        AvatarColor.gold.initial,
      );
    });

    testWidgets('grows, and a white ring surrounds it, when selected', (
      tester,
    ) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await show(
        tester,
        Avatar(
          name: 'Sam',
          color: AvatarColor.blue,
          focusNode: node,
          onPressed: () {},
        ),
      );
      expect(ringed(tester), isFalse);
      expect(
        tester.widget<Text>(find.text('Sam')).style?.fontWeight,
        FontWeight.w500,
      );

      node.requestFocus();
      await tester.pumpAndSettle();

      expect(ringed(tester), isTrue);
      expect(
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
        ScreenOneScale.avatar,
      );
      expect(
        tester.widget<Text>(find.text('Sam')).style?.fontWeight,
        FontWeight.w600,
      );
    });

    testWidgets('keeps its ring, but no shadow, with light effects', (
      tester,
    ) async {
      await show(
        tester,
        SelectedPreview(
          selected: true,
          child: Avatar(name: 'Sam', color: AvatarColor.blue, onPressed: () {}),
        ),
        level: EffectsLevel.light,
      );
      await tester.pumpAndSettle();

      expect(ringed(tester), isTrue);
      expect(
        circle(tester).boxShadow!.where((shadow) => shadow.blurRadius > 0),
        isEmpty,
      );
    });

    testWidgets("tells a child's profile", (tester) async {
      final semantics = tester.ensureSemantics();
      await show(
        tester,
        Avatar(
          name: 'Léo',
          color: AvatarColor.teal,
          detail: 'Enfant, jusqu’à 10 ans',
          onPressed: () {},
        ),
      );

      expect(find.text('Enfant, jusqu’à 10 ans'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Léo, Enfant, jusqu’à 10 ans'),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('is pressed with OK', (tester) async {
      var presses = 0;
      await show(
        tester,
        Avatar(
          name: 'Sam',
          color: AvatarColor.blue,
          autofocus: true,
          onPressed: () => presses++,
        ),
      );
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.select);

      expect(presses, 1);
    });

    testWidgets('grows with its diameter', (tester) async {
      await show(
        tester,
        Avatar(
          name: 'Sam',
          color: AvatarColor.blue,
          diameter: 248,
          onPressed: () {},
        ),
      );

      expect(
        tester.widget<Text>(find.text('S')).style?.fontSize,
        ScreenOnePictureText.initial.fontSize! * 2,
      );
    });
  });

  group('the avatar that adds a profile', () {
    testWidgets('shows a sign, and lights up when selected', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await show(
        tester,
        Avatar.add(label: 'Ajouter', focusNode: node, onPressed: () {}),
      );
      expect(find.text('+'), findsOneWidget);
      expect(find.text('Ajouter'), findsOneWidget);
      expect(circle(tester).color, ScreenOneColors.addProfile);

      node.requestFocus();
      await tester.pumpAndSettle();

      expect(circle(tester).color, ScreenOneColors.addProfileSelected);
      expect(ringed(tester), isTrue);
    });
  });

  test('there are eight colors, all different', () {
    expect(AvatarColor.values, hasLength(8));
    expect(
      AvatarColor.values.map((color) => color.light).toSet(),
      hasLength(8),
    );
  });
}

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';
import 'mouse.dart';

void main() {
  testWidgets('the mouse is in use from its first move to the next key', (
    tester,
  ) async {
    late bool inUse;
    await show(
      tester,
      PointerWatch(
        child: Focus(
          autofocus: true,
          child: Builder(
            builder: (context) {
              inUse = PointerWatch.inUse(context);
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    final mouse = await plugMouse(tester);
    expect(inUse, isFalse);

    await mouse.moveTo(const Offset(300, 300));
    await tester.pump();
    expect(inUse, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(inUse, isFalse);
  });

  testWidgets('its Back button goes back', (tester) async {
    var backs = 0;
    await show(
      tester,
      PointerWatch(onBack: () => backs++, child: const SizedBox.expand()),
    );
    await clickAt(tester, const Offset(300, 300), buttons: kBackMouseButton);
    expect(backs, 1);
    await clickAt(tester, const Offset(300, 300));
    expect(backs, 1);
  });

  testWidgets('what it points at is told once it moves, and says where it is '
      'right clicked', (tester) async {
    var pointed = 0;
    Offset? menu;
    await show(
      tester,
      Pointed(
        onPoint: () => pointed++,
        onMenu: (at) => menu = at,
        child: const SizedBox(width: 200, height: 100),
      ),
    );
    final mouse = await plugMouse(tester);
    await mouse.moveTo(const Offset(400, 300));
    await tester.pump();
    expect(pointed, greaterThan(0));

    await clickAt(tester, const Offset(410, 310), buttons: kSecondaryButton);
    expect(menu, const Offset(410, 310));
  });

  testWidgets('the wheel counts in steps, down and along', (tester) async {
    final down = <int>[];
    final along = <int>[];
    await show(
      tester,
      WheelSteps(
        onVertical: down.add,
        onHorizontal: along.add,
        child: const SizedBox.expand(),
      ),
    );
    const place = Offset(300, 300);
    await turnWheel(tester, place, const Offset(0, 100));
    // The rest of the same notch.
    await turnWheel(
      tester,
      place,
      const Offset(0, 100),
      at: const Duration(milliseconds: 20),
    );
    await turnWheel(
      tester,
      place,
      const Offset(0, -100),
      at: const Duration(seconds: 1),
    );
    await turnWheel(
      tester,
      place,
      const Offset(100, 0),
      at: const Duration(seconds: 2),
    );
    expect(down, [1, -1]);
    expect(along, [1]);
  });

  testWidgets('a menu does what is clicked, and closes', (tester) async {
    final done = <String>[];
    late BuildContext page;
    await show(
      tester,
      Overlay(
        initialEntries: [
          OverlayEntry(
            builder: (context) {
              page = context;
              return const SizedBox.expand();
            },
          ),
        ],
      ),
    );
    void open() => showContextMenu(
      page,
      at: const Offset(780, 580),
      items: [
        (label: 'Ouvrir', onPressed: () => done.add('Ouvrir')),
        (label: 'Ma liste', onPressed: () => done.add('Ma liste')),
      ],
    );

    open();
    await tester.pumpAndSettle();
    // Opened at the corner, it stays on the screen.
    final last = tester.getRect(find.text('Ma liste'));
    expect(last.bottom, lessThan(600));
    expect(last.right, lessThan(800));
    await clickAt(tester, last.center);
    await tester.pumpAndSettle();
    expect(done, ['Ma liste']);
    expect(find.text('Ouvrir'), findsNothing);

    open();
    await tester.pumpAndSettle();
    await clickAt(tester, const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.text('Ouvrir'), findsNothing);

    open();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Ouvrir'), findsNothing);
    expect(done, ['Ma liste']);
  });

  testWidgets('the bar of a video tells the time pointed at, and goes there '
      'by a click or a drag', (tester) async {
    final seeks = <double>[];
    await show(
      tester,
      SizedBox(
        width: 700,
        child: PlaybackBar(
          played: 0.1,
          buffered: 0.2,
          elapsed: '0:10',
          remaining: '−1:30',
          onSeek: seeks.add,
          timeAt: (share) => 'à ${(share * 100).round()}',
        ),
      ),
    );
    final bar = tester.getRect(find.byType(PlaybackBar));
    final mouse = await plugMouse(tester);
    await mouse.moveTo(bar.center);
    await tester.pump();
    expect(find.text('à 50'), findsOneWidget);

    await clickAt(tester, bar.center);
    expect(seeks.single, closeTo(0.5, 0.01));

    await tester.dragFrom(
      bar.center,
      Offset(bar.width / 4, 0),
      kind: PointerDeviceKind.mouse,
    );
    expect(seeks.last, closeTo(0.75, 0.02));
  });

  testWidgets('the volume opens under the mouse: its line sets it, its icon '
      'mutes', (tester) async {
    final levels = <double>[];
    var mutes = 0;
    await show(
      tester,
      VolumeControl(
        level: 0.5,
        muted: false,
        label: 'Couper le son',
        onMute: () => mutes++,
        onLevel: levels.add,
      ),
    );
    final mouse = await plugMouse(tester);
    final icon = tester.getCenter(find.byType(RoundButton));
    await mouse.moveTo(icon);
    await tester.pumpAndSettle();
    await clickAt(tester, icon);
    expect(mutes, 1);

    final control = tester.getRect(find.byType(VolumeControl));
    await clickAt(tester, Offset(control.right - 30, control.center.dy));
    expect(levels.single, greaterThan(0.5));
  });

  testWidgets('a text field is typed in, selects, and leaves with Escape', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'camille');
    final node = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(node.dispose);
    var left = 0;
    var submitted = 0;
    await show(
      tester,
      SizedBox(
        width: 400,
        child: ScreenOneTextInput(
          controller: controller,
          focusNode: node,
          style: ScreenOneText.body,
          longest: 10,
          autofocus: true,
          onCancel: () => left++,
          onSubmitted: () => submitted++,
        ),
      ),
    );
    await tester.pump();
    expect(node.hasFocus, isTrue);
    tester.testTextInput.enterText('camille dupont');
    await tester.pump();
    expect(controller.text, 'camille du');

    final word = tester.getTopLeft(find.byType(EditableText));
    await clickAt(tester, word + const Offset(20, 10));
    await clickAt(tester, word + const Offset(20, 10));
    await tester.pump();
    expect(controller.selection.textInside(controller.text), 'camille');

    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(submitted, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(left, 1);
  }, variant: TargetPlatformVariant.desktop());
}

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

/// A mouse at the corner of the screen of [tester].
Future<TestGesture> plugMouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: const Offset(1, 1));
  addTearDown(mouse.removePointer);
  return mouse;
}

/// Clicks at [place], with the left button unless told.
Future<void> clickAt(
  WidgetTester tester,
  Offset place, {
  int buttons = kPrimaryButton,
}) async {
  final press = await tester.startGesture(
    place,
    kind: PointerDeviceKind.mouse,
    buttons: buttons,
  );
  await press.up();
}

/// Turns the wheel over [place], [by] down or to the right, at the time [at].
Future<void> turnWheel(
  WidgetTester tester,
  Offset place,
  Offset by, {
  Duration at = Duration.zero,
}) {
  final wheel = TestPointer(99, PointerDeviceKind.mouse)..hover(place);
  return tester.sendEventToBinding(wheel.scroll(by, timeStamp: at));
}

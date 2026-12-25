import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The computers the app runs on.
const computers = TargetPlatformVariant({
  TargetPlatform.macOS,
  TargetPlatform.windows,
});

/// The window of a computer, as large as the board: a click lands where the
/// mouse is.
void useWindow(WidgetTester tester, [Size size = const Size(1920, 1080)]) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// The mouse of a computer.
final class Mouse {
  new _(this._tester, this._arrow);

  final WidgetTester _tester;
  final TestGesture _arrow;

  /// A mouse at the corner of the window of [tester].
  static Future<Mouse> plug(WidgetTester tester) async {
    final arrow = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await arrow.addPointer(location: const Offset(1, 1));
    addTearDown(arrow.removePointer);
    return Mouse._(tester, arrow);
  }

  /// Goes to [place].
  Future<void> moveTo(Offset place) => _arrow.moveTo(place);

  /// Goes over [finder].
  Future<void> over(Finder finder) => moveTo(_tester.getCenter(finder));

  /// Clicks at [place], with the left button unless told.
  Future<void> clickAt(Offset place, {int buttons = kPrimaryButton}) async {
    await moveTo(place);
    final press = await _tester.startGesture(
      place,
      kind: PointerDeviceKind.mouse,
      buttons: buttons,
    );
    await press.up();
  }

  /// Clicks on [finder], with the left button unless told.
  Future<void> click(Finder finder, {int buttons = kPrimaryButton}) =>
      clickAt(_tester.getCenter(finder), buttons: buttons);

  /// Turns the wheel over [place], [by] down or to the right.
  Future<void> wheel(Offset place, Offset by) async {
    await moveTo(place);
    final wheel = TestPointer(99, PointerDeviceKind.mouse)..hover(place);
    await _tester.sendEventToBinding(wheel.scroll(by));
  }

  /// The arrow shown, none when it is hidden.
  MouseCursor? get cursor =>
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
}

/// The window of the app, as the system tells it: whether it takes the full
/// screen.
final class FakeWindow {
  /// The window of the app under test.
  new(this._tester) {
    _messenger.setMockMethodCallHandler(_channel, (call) async {
      switch (call.method) {
        case 'isFullScreen':
          return fullScreen;
        case 'setFullScreen':
          await change(call.arguments as bool);
      }
      return null;
    });
    addTearDown(() => _messenger.setMockMethodCallHandler(_channel, null));
  }

  static const _channel = MethodChannel('org.screenone.app/window');

  final WidgetTester _tester;

  TestDefaultBinaryMessenger get _messenger =>
      _tester.binding.defaultBinaryMessenger;

  /// Whether it takes the full screen.
  bool fullScreen = false;

  /// The system changes it, and tells the app.
  Future<void> change(bool enabled) async {
    fullScreen = enabled;
    await _messenger.handlePlatformMessage(
      _channel.name,
      _channel.codec.encodeMethodCall(MethodCall('fullScreenChanged', enabled)),
      (_) {},
    );
  }
}

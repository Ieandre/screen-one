import 'dart:async';

import 'package:flutter/services.dart';
import 'package:screen_one/device/computer.dart';

/// The window of the app on a computer: `MainFlutterWindow` on macOS,
/// `FlutterWindow` on Windows. A TV has none: it is always the full screen.
final class AppWindow {
  /// The window of this app.
  const new();

  // Optional: the tests of the pages have no window.
  static const _channel = OptionalMethodChannel('org.screenone.app/window');

  /// Tells [onFullScreen] whether the window takes the full screen, now and
  /// each time it changes: the system has its own ways to change it.
  void follow(ValueChanged<bool> onFullScreen) {
    if (!onComputer) return;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'fullScreenChanged') {
        onFullScreen(call.arguments as bool);
      }
    });
    unawaited(
      _channel.invokeMethod<bool>('isFullScreen').then((enabled) {
        if (enabled ?? false) onFullScreen(true);
      }),
    );
  }

  /// Follows it no more.
  void leave() {
    if (onComputer) _channel.setMethodCallHandler(null);
  }

  /// Takes the full screen, or gives it back.
  Future<void> setFullScreen({required bool enabled}) async {
    if (!onComputer) return;
    await _channel.invokeMethod<void>('setFullScreen', enabled);
  }
}

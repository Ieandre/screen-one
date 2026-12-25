import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/device/data/app_window.dart';

part 'full_screen.g.dart';

/// The window of the app, on a computer.
@Riverpod(keepAlive: true)
AppWindow appWindow(Ref ref) => const AppWindow();

/// Whether the window of the app takes the full screen, on a computer.
@Riverpod(keepAlive: true)
class FullScreen extends _$FullScreen {
  @override
  bool build() {
    final window = ref.watch(appWindowProvider)
      ..follow((enabled) => state = enabled);
    ref.onDispose(window.leave);
    return false;
  }

  /// To the full screen, or back to the window.
  Future<void> toggle() =>
      ref.read(appWindowProvider).setFullScreen(enabled: !state);
}

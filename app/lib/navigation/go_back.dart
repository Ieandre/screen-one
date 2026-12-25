import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/device/computer.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// Back with nothing to go back to: leaves the app on a TV. On a computer,
/// a window closes with its own button, never with Escape.
void leaveApp() {
  if (!onComputer) unawaited(SystemNavigator.pop());
}

/// Goes back from the screen [child] with a mouse: a button at the top left
/// does as [onBack].
class WithBackButton extends StatelessWidget {
  /// Puts the button over [child].
  const new({
    required this.child,
    required this.onBack,
    this.overVideo = false,
    super.key,
  });

  /// The screen.
  final Widget child;

  /// Goes back; without it, there is no button.
  final VoidCallback? onBack;

  /// It shows a video.
  final bool overVideo;

  @override
  Widget build(BuildContext context) {
    final onBack = this.onBack;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (onBack != null)
          MouseBackButton(
            label: AppLocalizations.of(context).goBack,
            overVideo: overVideo,
            onPressed: onBack,
          ),
      ],
    );
  }
}

/// Going back: the remote's Back key, or Escape or Backspace on a keyboard.
///
/// The screens answer it with an action. The closest to the selection
/// answers first: a page may go back within itself (to its first row,
/// closing a panel) before the menu answers.
final class GoBackIntent extends Intent {
  /// Going back.
  const new();
}

/// The keyboard keys that go back. The remote's Back key goes through the
/// system, to a [BackButtonListener].
const goBackKeys = <ShortcutActivator, Intent>{
  SingleActivator(LogicalKeyboardKey.escape): GoBackIntent(),
  SingleActivator(LogicalKeyboardKey.backspace): GoBackIntent(),
};

/// [child], a screen outside the menu, where Escape and Backspace do what
/// the remote's Back key does: back to the screen before, or out of the
/// app from the first one.
///
/// With [to], both go to that screen instead, in place of [child], given
/// [extra].
class GoesBack extends StatelessWidget {
  /// [child], that goes back, or [to] a screen.
  const new({required this.child, this.to, this.extra, super.key});

  /// The screen.
  final Widget child;

  /// The path of the screen to go back to, when it is not the one before.
  final String? to;

  /// What the screen of [to] is given.
  final Object? extra;

  @override
  Widget build(BuildContext context) {
    final screen = Shortcuts(
      shortcuts: goBackKeys,
      child: Actions(
        actions: {
          GoBackIntent: CallbackAction<GoBackIntent>(
            onInvoke: (_) => _back(context),
          ),
        },
        child: WithBackButton(
          onBack: to != null || GoRouter.of(context).canPop()
              ? () => _back(context)
              : null,
          child: child,
        ),
      ),
    );
    if (to == null) return screen;
    // The remote's Back key.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back(context);
      },
      child: screen,
    );
  }

  void _back(BuildContext context) {
    final router = GoRouter.of(context);
    if (to case final to?) {
      unawaited(router.pushReplacement<void>(to, extra: extra));
    } else if (router.canPop()) {
      router.pop();
    } else {
      leaveApp();
    }
  }
}

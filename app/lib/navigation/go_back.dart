import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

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
        child: child,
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
      unawaited(SystemNavigator.pop());
    }
  }
}

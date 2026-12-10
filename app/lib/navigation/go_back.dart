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
class GoesBack extends StatelessWidget {
  /// [child], that goes back.
  const new({required this.child, super.key});

  /// The screen.
  final Widget child;

  @override
  Widget build(BuildContext context) => Shortcuts(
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

  static void _back(BuildContext context) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      unawaited(SystemNavigator.pop());
    }
  }
}

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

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

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The figures a number is typed with, on a remote or a keyboard.
final Map<LogicalKeyboardKey, int> numberFigures = {
  for (final (figure, key) in const [
    LogicalKeyboardKey.digit0,
    LogicalKeyboardKey.digit1,
    LogicalKeyboardKey.digit2,
    LogicalKeyboardKey.digit3,
    LogicalKeyboardKey.digit4,
    LogicalKeyboardKey.digit5,
    LogicalKeyboardKey.digit6,
    LogicalKeyboardKey.digit7,
    LogicalKeyboardKey.digit8,
    LogicalKeyboardKey.digit9,
  ].indexed)
    key: figure,
  for (final (figure, key) in const [
    LogicalKeyboardKey.numpad0,
    LogicalKeyboardKey.numpad1,
    LogicalKeyboardKey.numpad2,
    LogicalKeyboardKey.numpad3,
    LogicalKeyboardKey.numpad4,
    LogicalKeyboardKey.numpad5,
    LogicalKeyboardKey.numpad6,
    LogicalKeyboardKey.numpad7,
    LogicalKeyboardKey.numpad8,
    LogicalKeyboardKey.numpad9,
  ].indexed)
    key: figure,
};

/// A number of « Mes chaînes » being typed, figure by figure: it is gone to
/// once it has all its figures, or after a wait (`Direct.dc.html`).
final class NumberTyping {
  /// Typing, telling [onChanged] of each figure, and [onTyped] of the
  /// number once typed.
  new({required this.onChanged, required this.onTyped});

  /// The figures typed changed.
  final void Function() onChanged;

  /// The number is typed.
  final void Function(int number) onTyped;

  /// The most figures a number of « Mes chaînes » has.
  static const length = 3;

  var _digits = '';
  Timer? _wait;

  /// Whether no figure is typed.
  bool get isEmpty => _digits.isEmpty;

  /// The number typed so far.
  int get number => int.parse(_digits);

  /// The figures typed, then room for the others: « 1 _ _ ».
  String get shown => _digits.padRight(length, '_').split('').join(' ');

  /// Types [figure].
  void type(int figure) {
    if (_digits.length >= length) return;
    _digits += '$figure';
    onChanged();
    _wait?.cancel();
    _wait = Timer(
      _digits.length < length
          ? ScreenOneMotion.numberWait
          : ScreenOneMotion.numberLastWait,
      finish,
    );
  }

  /// Goes to the number typed, at once.
  void finish() {
    _wait?.cancel();
    if (_digits.isEmpty) return;
    final number = this.number;
    _digits = '';
    onChanged();
    onTyped(number);
  }

  /// Forgets the figures typed; false if there were none.
  bool forget() {
    _wait?.cancel();
    if (_digits.isEmpty) return false;
    _digits = '';
    onChanged();
    return true;
  }

  /// Stops waiting.
  void dispose() => _wait?.cancel();

  /// The card of the number typed, naming its channel among [mine].
  Widget card(AppLocalizations text, List<LiveChannel> mine) {
    final number = this.number;
    final found = mine.where((c) => c.number == number).firstOrNull;
    return LiveNumberCard(
      label: text.liveNumberCard,
      number: shown,
      name: found?.channel.name ?? text.liveNumberNone,
      found: found != null,
    );
  }
}

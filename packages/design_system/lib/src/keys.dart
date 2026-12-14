import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/selectable.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// A key of the on-screen keyboard (`CompBoutons.dc.html`): a letter or a
/// digit, in capitals, or a wider key that says what it does (« Espace »).
class OnScreenKey extends StatelessWidget {
  /// The key of [character], shown in capitals.
  const new character(
    String character, {
    required this.onPressed,
    this.focusNode,
    this.selected,
    super.key,
  }) : label = character,
       width = _characterWidth,
       icon = null,
       _character = true;

  /// A key [width] units wide that says [label], after [icon] if given
  /// (« ⌫ Effacer »).
  const new wide(
    this.label, {
    required this.width,
    required this.onPressed,
    this.icon,
    this.focusNode,
    this.selected,
    super.key,
  }) : _character = false;

  /// What it shows.
  final String label;

  /// Its width.
  final double width;

  /// What pressing it does.
  final VoidCallback? onPressed;

  /// Its focus.
  final FocusNode? focusNode;

  /// What a wide key draws before its [label].
  final IconShape? icon;

  /// Selected or not whatever the focus, on a screen that moves the
  /// selection itself (see [Selectable.selected]).
  final bool? selected;

  final bool _character;

  static const _characterWidth = 88.0;
  static const _height = 74.0;
  static const _icon = 24.0;
  static const _iconGap = 10.0;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    final text = Text(_character ? label.toUpperCase() : label);
    return _Key(
      width: width,
      height: _height,
      radius: ScreenOneRadius.key,
      style: _character ? ScreenOneText.key : ScreenOneText.buttonSmall,
      onPressed: onPressed,
      focusNode: focusNode,
      selected: selected,
      semanticLabel: icon == null ? null : label,
      child: icon == null
          ? text
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: _iconGap,
              children: [
                ScreenOneIcon(icon, size: _icon),
                ExcludeSemantics(child: text),
              ],
            ),
    );
  }
}

/// A key of the keyboard of addresses (`PremierLancement.dc.html`): smaller
/// than [OnScreenKey], to fit eleven in a row beside the fields, and showing
/// its [label] as it is, since capitals matter in a password.
class TypingKey extends StatelessWidget {
  /// The key of [label]: a character, or a few (« .com »).
  const new(
    this.label, {
    required this.onPressed,
    this.width = _width,
    this.focusNode,
    super.key,
  }) : icon = null,
       on = false;

  /// A key that draws [icon], and says [label] to a screen reader; [on]
  /// while what it does holds (capitals).
  const new icon(
    IconShape this.icon, {
    required this.label,
    required this.onPressed,
    this.on = false,
    this.focusNode,
    super.key,
  }) : width = _width;

  /// What it types, or what it does.
  final String label;

  /// What it draws, in place of [label].
  final IconShape? icon;

  /// Whether what it does holds: champagne.
  final bool on;

  /// Its width: wider for a few characters.
  final double width;

  /// What pressing it does.
  final VoidCallback? onPressed;

  /// Its focus.
  final FocusNode? focusNode;

  static const _width = 64.0;
  static const _height = 66.0;
  static const _icon = 28.0;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    return _Key(
      width: width,
      height: _height,
      radius: ScreenOneRadius.thumbnail,
      style: label.characters.length > 1 && icon == null
          ? ScreenOneText.buttonSmall
          : ScreenOneText.typingKey,
      on: on,
      semanticLabel: label,
      onPressed: onPressed,
      focusNode: focusNode,
      child: icon == null ? Text(label) : ScreenOneIcon(icon, size: _icon),
    );
  }
}

/// The rows of the keyboard of addresses, [TypingKey]s set as the mock-up
/// sets them.
class TypingKeyboard extends StatelessWidget {
  /// The keyboard of [rows] of keys.
  const new({required this.rows, super.key});

  /// Each row, from the top.
  final List<List<Widget>> rows;

  /// The width of the keyboard: eleven keys in a row.
  static const width = 800.0;

  /// The width of a key of [count] keys that fill a row.
  static double keyWidth(int count) => (width - _gap * (count - 1)) / count;

  static const _gap = 9.6;
  static const _rowGap = 10.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _rowGap,
      children: [for (final row in rows) Row(spacing: _gap, children: row)],
    ),
  );
}

/// A digit of the parental code, or the key that erases the last one.
class PinKey extends StatelessWidget {
  /// The key of [digit].
  const new(this.digit, {required this.onPressed, this.focusNode, super.key})
    : label = null;

  /// The key that erases the last digit typed; [label] says so to screen
  /// readers.
  const new erase({
    required String this.label,
    required this.onPressed,
    this.focusNode,
    super.key,
  }) : digit = null;

  /// From 0 to 9; null for the key that erases.
  final int? digit;

  /// What the key that erases does, for screen readers.
  final String? label;

  /// What pressing it does.
  final VoidCallback? onPressed;

  /// Its focus.
  final FocusNode? focusNode;

  /// Its width and height.
  static const size = Size(98, 82);

  @override
  Widget build(BuildContext context) {
    final digit = this.digit;
    return _Key(
      width: size.width,
      height: size.height,
      radius: ScreenOneRadius.choice,
      style: ScreenOneText.digit,
      onPressed: onPressed,
      focusNode: focusNode,
      semanticLabel: label,
      child: digit == null
          ? const ScreenOneIcon(ScreenOneIcons.backspace)
          : Text('$digit'),
    );
  }
}

/// The four dots of the parental code, filled as digits are typed.
class PinDots extends StatelessWidget {
  /// [length] dots, the first [filled] of them filled.
  const new({required this.filled, this.length = 4, super.key});

  /// Digits typed.
  final int filled;

  /// Digits of the code.
  final int length;

  static const _size = 26.0;
  static const _gap = 22.0;
  static const _border = 2.0;
  static const _empty = Color(0x66F5F5F7);

  @override
  Widget build(BuildContext context) => Semantics(
    value: '$filled / $length',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < length; index++) ...[
          if (index > 0) const SizedBox(width: _gap),
          AnimatedContainer(
            width: _size,
            height: _size,
            duration: ScreenOneMotion.color,
            curve: ScreenOneMotion.ease,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: index < filled
                  ? ScreenOneColors.text
                  : ScreenOneColors.text.withAlpha(0),
              border: Border.all(
                color: index < filled ? ScreenOneColors.text : _empty,
                width: _border,
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

/// A key: at rest, a light tint; selected, white, stepping forward.
class _Key extends StatelessWidget {
  const new({
    required this.width,
    required this.height,
    required this.radius,
    required this.style,
    required this.onPressed,
    required this.focusNode,
    required this.child,
    this.on = false,
    this.semanticLabel,
    this.selected,
  });

  final bool on;
  final bool? selected;
  final String? semanticLabel;
  final double width;
  final double height;
  final double radius;
  final TextStyle style;
  final VoidCallback? onPressed;
  final FocusNode? focusNode;
  final Widget child;

  @override
  Widget build(BuildContext context) => Selectable(
    onPressed: onPressed,
    focusNode: focusNode,
    label: semanticLabel,
    selected: selected,
    builder: (context, selected) => Grows(
      selected: selected,
      scale: ScreenOneScale.mainButton,
      child: SelectionColors(
        selected: selected,
        builder: (context, t) => Container(
          width: width,
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Color.lerp(
              on ? ScreenOneColors.champagne : ScreenOneColors.keyRest,
              ScreenOneColors.selection,
              t,
            ),
            borderRadius: BorderRadius.circular(radius),
          ),
          child: DefaultTextStyle.merge(
            style: style.copyWith(
              color: Color.lerp(
                on ? ScreenOneColors.onSelection : ScreenOneColors.text,
                ScreenOneColors.onSelection,
                t,
              ),
            ),
            maxLines: 1,
            softWrap: false,
            child: child,
          ),
        ),
      ),
    ),
  );
}

import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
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
    super.key,
  }) : label = character,
       width = _characterWidth,
       _character = true;

  /// A key [width] units wide that says [label].
  const new wide(
    this.label, {
    required this.width,
    required this.onPressed,
    this.focusNode,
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

  final bool _character;

  static const _characterWidth = 88.0;
  static const _height = 74.0;

  @override
  Widget build(BuildContext context) => _Key(
    width: width,
    height: _height,
    radius: ScreenOneRadius.key,
    style: _character ? ScreenOneText.key : ScreenOneText.buttonSmall,
    onPressed: onPressed,
    focusNode: focusNode,
    child: Text(_character ? label.toUpperCase() : label),
  );
}

/// A digit of the parental code.
class PinKey extends StatelessWidget {
  /// The key of [digit].
  const new(this.digit, {required this.onPressed, this.focusNode, super.key});

  /// From 0 to 9.
  final int digit;

  /// What pressing it does.
  final VoidCallback? onPressed;

  /// Its focus.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) => _Key(
    width: 98,
    height: 82,
    radius: ScreenOneRadius.choice,
    style: ScreenOneText.digit,
    onPressed: onPressed,
    focusNode: focusNode,
    child: Text('$digit'),
  );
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
  });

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
              ScreenOneColors.keyRest,
              ScreenOneColors.selection,
              t,
            ),
            borderRadius: BorderRadius.circular(radius),
          ),
          child: DefaultTextStyle.merge(
            style: style.copyWith(
              color: Color.lerp(
                ScreenOneColors.text,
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

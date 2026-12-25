import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/pairing.dart';
import 'package:screen_one_design_system/src/pointer.dart';
import 'package:screen_one_design_system/src/selectable.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text_input.dart';

/// A field of « Saisir à la télécommande » (`PremierLancement.dc.html`):
/// its [label], and what was typed in it with the keyboard on screen.
///
/// The field the keyboard types in is [active]: its line is champagne, and
/// a caret blinks at the end of its [value].
class TypedField extends StatelessWidget {
  /// The field [label], showing [value].
  const new({
    required this.label,
    required this.value,
    required this.onPressed,
    this.placeholder,
    this.active = false,
    this.autofocus = false,
    this.focusNode,
    super.key,
  }) : _large = false,
       input = null;

  /// The field of the name of a profile (`PremierLancement.dc.html`): what
  /// is typed in it shows larger, in the font of the titles.
  const new name({
    required this.label,
    required this.value,
    required this.onPressed,
    this.active = false,
    this.autofocus = false,
    this.focusNode,
    super.key,
  }) : placeholder = null,
       _large = true,
       input = null;

  /// The field [label] that the keyboard of a computer types in: what
  /// [input] makes of the look of its text.
  const new typed({
    required this.label,
    required this.input,
    required this.focusNode,
    this.placeholder,
    super.key,
  }) : value = '',
       active = false,
       autofocus = false,
       onPressed = null,
       _large = false;

  /// The same, for the name of a profile.
  const new typedName({
    required this.label,
    required this.input,
    required this.focusNode,
    super.key,
  }) : value = '',
       placeholder = null,
       active = false,
       autofocus = false,
       onPressed = null,
       _large = true;

  /// What to type: « Adresse du serveur ».
  final String label;

  /// What was typed, as it is shown: a password is hidden by the app.
  final String value;

  /// Said while nothing is typed: « Facultatif ».
  final String? placeholder;

  /// Whether the keyboard types in it.
  final bool active;

  /// Whether it is selected first.
  final bool autofocus;

  /// What pressing it does: to the keyboard.
  final VoidCallback? onPressed;

  /// Its focus.
  final FocusNode? focusNode;

  /// Where a computer types, from the look of the text and the height of
  /// its caret.
  final ScreenOneTextInput Function(TextStyle style, double caret)? input;

  final bool _large;

  static const _height = 112.0;
  static const _padding = EdgeInsets.fromLTRB(18, 14, 18, 0);
  static const _gap = 10.0;
  static const _largeGap = 2.0;
  static const _valueHeight = 40.0;
  static const _largeValueHeight = 56.0;
  static const _lineBottom = 12.0;
  static const _line = 2.0;
  static const _scale = 1.02;
  static const _selectedBackground = Color(0x1FF5F5F7);
  static const _restLine = Color(0x33F5F5F7);
  static const _restLabel = Color(0x8CF5F5F7);

  /// Characters shown at most: the end of a long address.
  static const _shown = 44;

  static const _caret = 32.0;
  static const _largeCaret = 46.0;

  @override
  Widget build(BuildContext context) {
    if (input case final input?) return _typed(input);
    return Selectable(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      label: label,
      builder: (context, selected) => Grows(
        selected: selected,
        scale: _scale,
        child: _frame(
          _value(),
          lit: selected,
          bright: selected || active,
          line: selected
              ? ScreenOneColors.text
              : active
              ? ScreenOneColors.champagne
              : _restLine,
        ),
      ),
    );
  }

  Widget _typed(ScreenOneTextInput Function(TextStyle, double) input) {
    final field = input(
      _large
          ? ScreenOneFirstLaunchText.nameValue
          : ScreenOneFirstLaunchText.fieldValue,
      _large ? _largeCaret : _caret,
    );
    return Hovered(
      builder: (context, hovered) => ListenableBuilder(
        listenable: Listenable.merge([field.focusNode, field.controller]),
        builder: (context, _) {
          final typing = field.focusNode.hasFocus;
          final placeholder = this.placeholder;
          return MouseRegion(
            cursor: SystemMouseCursors.text,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: field.focusNode.requestFocus,
              child: Semantics(
                container: true,
                label: label,
                child: _frame(
                  Stack(
                    alignment: AlignmentDirectional.centerStart,
                    children: [
                      if (field.controller.text.isEmpty && placeholder != null)
                        IgnorePointer(
                          child: Text(
                            placeholder,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ScreenOneFirstLaunchText.fieldPlaceholder,
                          ),
                        ),
                      field,
                    ],
                  ),
                  lit: hovered || typing,
                  bright: hovered || typing,
                  line: typing ? ScreenOneColors.champagne : _restLine,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _frame(
    Widget value, {
    required bool lit,
    required bool bright,
    required Color line,
  }) => AnimatedContainer(
    height: _height,
    padding: _padding,
    duration: ScreenOneMotion.color,
    curve: ScreenOneMotion.ease,
    decoration: BoxDecoration(
      color: lit ? _selectedBackground : _selectedBackground.withAlpha(0),
      borderRadius: BorderRadius.circular(ScreenOneRadius.choice),
    ),
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _large ? _largeGap : _gap,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ScreenOneFirstLaunchText.fieldLabel.copyWith(
                color: bright ? ScreenOneColors.text : _restLabel,
              ),
            ),
            SizedBox(
              height: _large ? _largeValueHeight : _valueHeight,
              child: value,
            ),
          ],
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: _lineBottom - _padding.bottom,
          height: _line,
          child: AnimatedContainer(
            duration: ScreenOneMotion.color,
            curve: ScreenOneMotion.ease,
            decoration: BoxDecoration(
              color: line,
              borderRadius: BorderRadius.circular(_line / 2),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _value() {
    final placeholder = this.placeholder;
    final shown = value.characters.length > _shown
        ? '…${value.characters.skip(value.characters.length - _shown + 1)}'
        : value;
    return Row(
      children: [
        if (shown.isNotEmpty)
          Flexible(
            child: Text(
              shown,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.clip,
              style: _large
                  ? ScreenOneFirstLaunchText.nameValue
                  : ScreenOneFirstLaunchText.fieldValue,
            ),
          ),
        if (active) _Caret(height: _large ? _largeCaret : _caret),
        if (shown.isEmpty && placeholder != null)
          Flexible(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: Text(
                placeholder,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ScreenOneFirstLaunchText.fieldPlaceholder,
              ),
            ),
          ),
      ],
    );
  }
}

/// The caret of the field the keyboard types in: it blinks, or stays with
/// light effects.
class _Caret extends StatefulWidget {
  const new({required this.height});

  final double height;

  @override
  State<_Caret> createState() => _CaretState();
}

class _CaretState extends State<_Caret> with SingleTickerProviderStateMixin {
  late final _blink = AnimationController(
    vsync: this,
    duration: ScreenOneMotion.caret,
  );

  static const _width = 3.0;
  static const _gap = 2.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Effects.of(context) == EffectsLevel.full) {
      if (!_blink.isAnimating) _blink.repeat();
    } else {
      _blink
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: _gap),
    child: FadeTransition(
      // Seen the first half of each blink, gone the second.
      opacity: _blink
          .drive(CurveTween(curve: const Threshold(0.5)))
          .drive(Tween(begin: 1, end: 0)),
      child: SizedBox(
        width: _width,
        height: widget.height,
        child: const DecoratedBox(
          decoration: BoxDecoration(
            color: ScreenOneColors.champagne,
            borderRadius: BorderRadius.all(Radius.circular(2)),
          ),
        ),
      ),
    ),
  );
}

/// « Saisir à la télécommande », laid out on the board: the [title], the
/// [tabs], the [fields] on the left, the [keyboard] on the right, the
/// [actions] at the bottom, and a [notification] at the top.
class EntryLayout extends StatelessWidget {
  /// The screen where a subscription is typed.
  const new({
    required this.title,
    required this.tabs,
    required this.fields,
    required this.actions,
    this.keyboard,
    this.notification,
    super.key,
  });

  /// « Saisir à la télécommande ».
  final String title;

  /// « Identifiants », « Lien de la liste »: `ChoiceTab`s.
  final List<Widget> tabs;

  /// An [TypedField] for each thing to type.
  final List<Widget> fields;

  /// The `TypingKeyboard`.
  final Widget? keyboard;

  /// The buttons: a `ButtonRow`.
  final Widget actions;

  /// A `NotificationToast`, centered at the top.
  final Widget? notification;

  static const _titleTop = 196.0;
  static const _tabsLeft = 104.0;
  static const _tabsTop = 290.0;
  static const _tabsGap = 6.0;
  static const _fieldsLeft = 102.0;
  static const _fieldsTop = 384.0;
  static const _fieldsWidth = 816.0;
  static const _fieldsGap = 12.0;
  static const _keyboardLeft = 1000.0;
  static const _keyboardTop = 300.0;
  static const _actionsTop = 930.0;
  static const _typedTitleGap = 30.0;
  static const _typedActionsGap = 44.0;
  static const _notificationTop = 56.0;

  @override
  Widget build(BuildContext context) {
    const left = ScreenOneSpace.screenMargin;
    final notification = this.notification;
    final keyboard = this.keyboard;
    final heading = Semantics(
      container: true,
      header: true,
      child: Text(title, style: ScreenOneFirstLaunchText.entryTitle),
    );
    final typed = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _fieldsGap,
      children: fields,
    );
    return Stack(
      children: [
        // On a computer, typed with its own keyboard: the entry alone, in
        // the middle.
        if (keyboard == null)
          Positioned.fill(
            child: Center(
              child: SizedBox(
                width: _fieldsWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    heading,
                    const SizedBox(height: _typedTitleGap),
                    if (tabs.isNotEmpty) ...[
                      Row(spacing: _tabsGap, children: tabs),
                      const SizedBox(height: _typedTitleGap),
                    ],
                    typed,
                    const SizedBox(height: _typedActionsGap),
                    actions,
                  ],
                ),
              ),
            ),
          )
        else ...[
          Positioned(left: left, top: _titleTop, right: left, child: heading),
          Positioned(
            left: _tabsLeft,
            top: _tabsTop,
            child: Row(spacing: _tabsGap, children: tabs),
          ),
          Positioned(
            left: _fieldsLeft,
            top: _fieldsTop,
            width: _fieldsWidth,
            child: typed,
          ),
          Positioned(left: _keyboardLeft, top: _keyboardTop, child: keyboard),
          Positioned(left: left, top: _actionsTop, child: actions),
        ],
        if (notification != null)
          Positioned(
            left: 0,
            top: _notificationTop,
            right: 0,
            child: Center(child: notification),
          ),
      ],
    );
  }
}

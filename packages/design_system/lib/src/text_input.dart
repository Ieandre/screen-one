import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/context_menu.dart';

/// A line of text typed with the keyboard of a computer: with its caret, its
/// selection, and what a computer cuts, copies and pastes. A remote types
/// with the keyboards on the screen instead.
class ScreenOneTextInput extends StatefulWidget {
  /// The text of [controller], in the look of [style].
  const new({
    required this.controller,
    required this.focusNode,
    required this.style,
    this.caretHeight,
    this.longest,
    this.hidden = false,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.onCancel,
    this.onKey,
    super.key,
  });

  /// The text.
  final TextEditingController controller;

  /// It types while it has the focus.
  final FocusNode focusNode;

  /// The look of the text.
  final TextStyle style;

  /// The height of the caret; without it, that of a line.
  final double? caretHeight;

  /// The most characters it takes.
  final int? longest;

  /// It shows a dot for each character: a password.
  final bool hidden;

  /// It has the focus as it shows.
  final bool autofocus;

  /// The text changed.
  final ValueChanged<String>? onChanged;

  /// Enter.
  final VoidCallback? onSubmitted;

  /// Escape.
  final VoidCallback? onCancel;

  /// The keys, before the text answers them.
  final KeyEventResult Function(KeyEvent event)? onKey;

  @override
  State<ScreenOneTextInput> createState() => _ScreenOneTextInputState();
}

class _ScreenOneTextInputState extends State<ScreenOneTextInput>
    implements TextSelectionGestureDetectorBuilderDelegate {
  @override
  final GlobalKey<EditableTextState> editableTextKey = GlobalKey();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => true;

  late final _gestures = _Gestures(this, onMenu: _openMenu);

  static const _caretWidth = 3.0;
  static const _caretRadius = Radius.circular(2);
  static const _selection = Color(0x66E3C07E);

  void _openMenu(Offset at) {
    final text = editableTextKey.currentState;
    if (text == null) return;
    final labels = WidgetsLocalizations.of(context);
    const cause = SelectionChangedCause.toolbar;
    final value = widget.controller.value;
    final selected = value.selection.isValid && !value.selection.isCollapsed;
    showContextMenu(
      context,
      at: at,
      items: [
        // What is hidden stays so.
        if (selected && !widget.hidden) ...[
          (
            label: labels.cutButtonLabel,
            onPressed: () => text.cutSelection(cause),
          ),
          (
            label: labels.copyButtonLabel,
            onPressed: () => text.copySelection(cause),
          ),
        ],
        (
          label: labels.pasteButtonLabel,
          onPressed: () => text.pasteText(cause),
        ),
        if (value.text.isNotEmpty)
          (
            label: labels.selectAllButtonLabel,
            onPressed: () => text.selectAll(cause),
          ),
      ],
    );
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final answer = widget.onKey?.call(event) ?? KeyEventResult.ignored;
    if (answer != KeyEventResult.ignored || event is KeyUpEvent) return answer;
    // On macOS, the text would keep Escape for the system.
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      if (event is KeyDownEvent) widget.onCancel?.call();
      return KeyEventResult.handled;
    }
    final direction = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => TraversalDirection.up,
      LogicalKeyboardKey.arrowDown => TraversalDirection.down,
      _ => null,
    };
    if (direction == null) return KeyEventResult.ignored;
    widget.focusNode.focusInDirection(direction);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => DefaultTextEditingShortcuts(
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: _gestures.buildGestureDetector(
        behavior: HitTestBehavior.translucent,
        child: RepaintBoundary(
          child: EditableText(
            key: editableTextKey,
            controller: widget.controller,
            focusNode: widget.focusNode,
            autofocus: widget.autofocus,
            style: widget.style,
            cursorColor: ScreenOneColors.champagne,
            backgroundCursorColor: ScreenOneColors.champagne,
            cursorWidth: _caretWidth,
            cursorHeight: widget.caretHeight,
            cursorRadius: _caretRadius,
            selectionColor: _selection,
            obscureText: widget.hidden,
            autocorrect: false,
            enableSuggestions: false,
            selectAllOnFocus: false,
            rendererIgnoresPointer: true,
            mouseCursor: SystemMouseCursors.text,
            inputFormatters: [
              FilteringTextInputFormatter.singleLineFormatter,
              if (widget.longest case final longest?)
                LengthLimitingTextInputFormatter(longest),
            ],
            onChanged: widget.onChanged,
            onSubmitted: (_) => widget.onSubmitted?.call(),
            // Enter keeps the focus: the screen says where it goes.
            onEditingComplete: () {},
          ),
        ),
      ),
    ),
  );
}

/// The clicks of a computer in a text, with a right click of the app.
class _Gestures extends TextSelectionGestureDetectorBuilder {
  new(_ScreenOneTextInputState state, {required this.onMenu})
    : super(delegate: state);

  final ValueChanged<Offset> onMenu;

  Offset? _at;

  @override
  void onSecondaryTapDown(TapDownDetails details) =>
      _at = details.globalPosition;

  @override
  void onSecondaryTap() {
    if (_at case final at?) onMenu(at);
  }
}

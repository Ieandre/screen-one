import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/pointer.dart';
import 'package:screen_one_design_system/src/shapes.dart';

/// Something the remote can select and press: it is selected while it has
/// the focus, and pressed with the OK button of the remote, Enter, or a
/// click.
///
/// Arrows move the selection: they are the default shortcuts of
/// `WidgetsApp`. Pointing at it with a mouse selects it too; while a text
/// is typed, it only lights up, and the text keeps the keys.
class Selectable extends StatefulWidget {
  /// Builds what [builder] gives, selected or not.
  const new({
    required this.builder,
    required this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.label,
    this.selected,
    super.key,
  });

  /// What is shown, `selected` while it has the focus.
  final Widget Function(BuildContext context, bool selected) builder;

  /// What pressing does. Without it, it cannot be selected.
  final VoidCallback? onPressed;

  /// Its focus, to select it from elsewhere.
  final FocusNode? focusNode;

  /// Selected as soon as it is shown, if nothing else is.
  final bool autofocus;

  /// What a screen reader says, if what is shown has no text.
  final String? label;

  /// Selected or not whatever the focus, when given: on a screen that moves
  /// the selection itself, with the keys it reads. It then never takes the
  /// focus, and only a tap presses it.
  final bool? selected;

  @override
  State<Selectable> createState() => _SelectableState();
}

class _SelectableState extends State<Selectable> {
  var _focused = false;

  /// Under the mouse while a text is typed.
  var _lit = false;

  FocusNode? _own;
  FocusNode get _node =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'Selectable'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  void _point() {
    if (_focused || widget.onPressed == null) return;
    final typing =
        primaryFocus?.context?.findAncestorWidgetOfExactType<EditableText>() !=
        null;
    if (!typing) {
      _node.requestFocus();
    } else if (!_lit) {
      setState(() => _lit = true);
    }
  }

  late final _actions = <Type, Action<Intent>>{
    ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: _press),
    ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
      onInvoke: _press,
    ),
  };

  Object? _press(Intent _) {
    widget.onPressed?.call();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final chosen = widget.selected;
    if (chosen != null) {
      return MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        child: _tapped(context, selected: chosen, enabled: enabled),
      );
    }
    final selected =
        _focused || _lit || (SelectedPreview.maybeOf(context) ?? false);
    return FocusableActionDetector(
      focusNode: _node,
      autofocus: widget.autofocus,
      enabled: enabled,
      actions: _actions,
      mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: MouseRegion(
        opaque: false,
        onExit: (_) {
          if (_lit) setState(() => _lit = false);
        },
        child: Pointed(
          onPoint: _point,
          child: _tapped(context, selected: selected, enabled: enabled),
        ),
      ),
    );
  }

  Widget _tapped(
    BuildContext context, {
    required bool selected,
    required bool enabled,
  }) => Semantics(
    button: true,
    enabled: enabled,
    selected: selected,
    label: widget.label,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onPressed,
      child: widget.builder(context, selected),
    ),
  );
}

/// Shows everything under it as selected, or not, whatever the focus: to
/// show both looks side by side, in the reference images of the tests.
@visibleForTesting
class SelectedPreview extends InheritedWidget {
  /// Shows [child] [selected].
  const new({required this.selected, required super.child, super.key});

  /// Shown selected.
  final bool selected;

  /// What a [SelectedPreview] above [context] asks, if there is one.
  static bool? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SelectedPreview>()?.selected;

  @override
  bool updateShouldNotify(SelectedPreview oldWidget) =>
      selected != oldWidget.selected;
}

/// Follows the selection: 0 at rest, 1 selected, in between while it
/// changes, for the colors.
class SelectionColors extends StatelessWidget {
  /// Builds what [builder] gives for the selection [selected].
  const new({required this.selected, required this.builder, super.key});

  /// Selected now.
  final bool selected;

  /// Builds the look for `t`, from 0 (at rest) to 1 (selected).
  final Widget Function(BuildContext context, double t) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: selected ? 1 : 0),
    duration: ScreenOneMotion.color,
    curve: ScreenOneMotion.ease,
    builder: (context, t, _) => builder(context, t),
  );
}

/// Steps forward when selected.
class Grows extends StatelessWidget {
  /// Grows [child] to [scale] while [selected].
  const new({
    required this.selected,
    required this.scale,
    required this.child,
    super.key,
  });

  /// Selected now.
  final bool selected;

  /// Its size, selected, against its size at rest.
  final double scale;

  /// What grows.
  final Widget child;

  @override
  Widget build(BuildContext context) => SmoothScale(
    scale: selected ? scale : 1,
    duration: ScreenOneMotion.grow,
    curve: ScreenOneMotion.curve,
    child: child,
  );
}

/// Scales [child] to [scale], animated as [AnimatedScale] does, but drawn
/// as a picture while it changes: see [whileGrowing].
class SmoothScale extends StatelessWidget {
  /// Scales [child] to [scale] in [duration], along [curve].
  const new({
    required this.scale,
    required this.duration,
    required this.curve,
    required this.child,
    super.key,
  });

  /// Its scale now: it moves there.
  final double scale;

  /// How long it takes to get there.
  final Duration duration;

  /// How it gets there.
  final Curve curve;

  /// What is scaled.
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: scale),
    duration: duration,
    curve: curve,
    child: child,
    builder: (context, now, child) => Transform.scale(
      scale: now,
      filterQuality: now == scale ? null : FilterQuality.medium,
      child: child,
    ),
  );
}

/// How what grows is drawn at the step [t] of its growth, from 0 to 1.
///
/// While it grows, it is drawn once at its own size, then scaled as a
/// picture: drawn at a new scale on each frame, its text would make the
/// raster thread draw its letters again each time, a frame late on a weak
/// device (CLAUDE.md, « Performance »). At rest, it is drawn as it is.
FilterQuality? whileGrowing(double t) =>
    t > 0 && t < 1 ? FilterQuality.medium : null;

import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/buttons.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/shapes.dart';

/// Whether the viewer uses a mouse, above the screens: from its first move
/// to the next key.
///
/// What only helps a mouse, as the button that goes back, shows meanwhile:
/// a remote never sees it.
class PointerWatch extends StatefulWidget {
  /// Watches the mouse and the keys over [child].
  const new({required this.child, this.onBack, super.key});

  /// The screens.
  final Widget child;

  /// The Back button of the mouse.
  final VoidCallback? onBack;

  /// Whether the mouse is in use around [context]; false without a
  /// [PointerWatch].
  static bool inUse(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_PointerScope>()
          ?.notifier
          ?.value ??
      false;

  @override
  State<PointerWatch> createState() => _PointerWatchState();
}

class _PointerWatchState extends State<PointerWatch> {
  final _inUse = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _inUse.dispose();
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent) _inUse.value = false;
    return false;
  }

  void _onPointer(PointerEvent event) {
    if (_isMouse(event) && _moved(event)) _inUse.value = true;
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerHover: _onPointer,
    onPointerDown: (event) {
      _onPointer(event);
      if (event.buttons & kBackMouseButton != 0) widget.onBack?.call();
    },
    onPointerSignal: _onPointer,
    onPointerPanZoomStart: _onPointer,
    child: _PointerScope(notifier: _inUse, child: widget.child),
  );
}

class _PointerScope extends InheritedNotifier<ValueNotifier<bool>> {
  const new({required super.notifier, required super.child});
}

bool _isMouse(PointerEvent event) =>
    event.kind == PointerDeviceKind.mouse ||
    event.kind == PointerDeviceKind.trackpad;

/// The system may tell again where a still mouse is: only a move points.
bool _moved(PointerEvent event) =>
    event is! PointerHoverEvent || event.delta != Offset.zero;

/// Something a mouse points at, on a screen that moves the selection
/// itself: pointing at it selects it, a click presses it.
///
/// What slides under a still mouse is not selected as the remote moves; it
/// is as the wheel turns ([WheelSteps]).
class Pointed extends StatelessWidget {
  /// Points at [child].
  const new({
    required this.child,
    this.onPoint,
    this.onPressed,
    this.onMenu,
    super.key,
  });

  /// What is pointed at.
  final Widget child;

  /// The mouse moves over it. Called at each move.
  final VoidCallback? onPoint;

  /// A click, or a tap; without it, [child] answers by itself.
  final VoidCallback? onPressed;

  /// A right click, at this place on the screen.
  final ValueChanged<Offset>? onMenu;

  @override
  Widget build(BuildContext context) {
    final onPoint = this.onPoint;
    final onMenu = this.onMenu;
    return MouseRegion(
      opaque: false,
      cursor: onPressed == null ? MouseCursor.defer : SystemMouseCursors.click,
      onEnter: onPoint == null
          ? null
          : (_) {
              if (_WheelStepsState.justTurned) onPoint();
            },
      onHover: onPoint == null
          ? null
          : (event) {
              if (_isMouse(event) && _moved(event)) onPoint();
            },
      child: onPressed == null && onMenu == null
          ? child
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onPressed,
              onSecondaryTapUp: onMenu == null
                  ? null
                  : (details) => onMenu(details.globalPosition),
              child: child,
            ),
    );
  }
}

/// Builds what lights up under the mouse without taking the selection.
class Hovered extends StatefulWidget {
  /// Builds what [builder] gives, under the mouse or not.
  const new({required this.builder, super.key});

  /// What is shown.
  final Widget Function(BuildContext context, bool hovered) builder;

  @override
  State<Hovered> createState() => _HoveredState();
}

class _HoveredState extends State<Hovered> {
  var _hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hovered = true),
    onExit: (_) => setState(() => _hovered = false),
    child: widget.builder(context, _hovered),
  );
}

/// Turns the wheel of a mouse, or two fingers on a trackpad, into steps:
/// the lists of the app move row by row, as with a remote.
///
/// The closest one that moves along the way of the wheel answers.
class WheelSteps extends StatefulWidget {
  /// The steps over [child].
  const new({
    required this.child,
    this.onVertical,
    this.onHorizontal,
    super.key,
  });

  /// What the wheel turns over.
  final Widget child;

  /// A step down (1) or up (−1).
  final ValueChanged<int>? onVertical;

  /// A step right (1) or left (−1); Shift turns the wheel this way.
  final ValueChanged<int>? onHorizontal;

  /// How far the wheel or the fingers go for a step.
  static const notch = 60.0;

  /// The least time between two steps of a wheel: a notch may come as
  /// several events.
  static const rest = Duration(milliseconds: 70);

  @override
  State<WheelSteps> createState() => _WheelStepsState();
}

class _WheelStepsState extends State<WheelSteps> {
  /// The last move of a trackpad answered: an outer one leaves it.
  static PointerEvent? _taken;

  /// The first frame after a wheel last turned.
  static Duration? _turned;

  /// How long what it moved slides, at most.
  static const _slides = Duration(milliseconds: 900);

  /// Whether what comes under the mouse comes from the wheel.
  static bool get justTurned {
    final turned = _turned;
    if (turned == null) return false;
    final now = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    return now >= turned && now - turned < _slides;
  }

  Offset _gone = Offset.zero;
  Duration _last = -WheelSteps.rest;

  ValueChanged<int>? _along(Offset delta) =>
      delta.dx.abs() > delta.dy.abs() ? widget.onHorizontal : widget.onVertical;

  void _onSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final keyboard = HardwareKeyboard.instance;
    final delta = keyboard.isShiftPressed && event.scrollDelta.dx == 0
        ? Offset(event.scrollDelta.dy, 0)
        : event.scrollDelta;
    if (_along(delta) == null) return;
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (_) => _go(delta, event.timeStamp),
    );
  }

  void _onPan(PointerPanZoomUpdateEvent event) {
    final source = event.original ?? event;
    if (identical(_taken, source)) return;
    // The fingers push the page: it goes the other way.
    final delta = -event.panDelta;
    if (_along(delta) == null) return;
    _taken = source;
    _go(delta, event.timeStamp);
  }

  void _go(Offset delta, Duration at) {
    final horizontal = delta.dx.abs() > delta.dy.abs();
    final by = horizontal ? delta.dx : delta.dy;
    final before = horizontal ? _gone.dx : _gone.dy;
    // Turned back: what was gone the other way is forgotten.
    final gone = before.sign == by.sign ? before + by : by;
    _gone = horizontal ? Offset(gone, 0) : Offset(0, gone);
    if (gone.abs() < WheelSteps.notch || at - _last < WheelSteps.rest) return;
    _gone = Offset.zero;
    _last = at;
    _along(delta)?.call(gone.sign.toInt());
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => _turned = SchedulerBinding.instance.currentSystemFrameTimeStamp,
    );
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerSignal: _onSignal,
    onPointerPanZoomStart: (_) => _gone = Offset.zero,
    onPointerPanZoomUpdate: _onPan,
    child: widget.child,
  );
}

/// A list that scrolls by whole items: it follows the selection while keys
/// move it, and only its wheel once a mouse is in use. Pointing at an item
/// then never moves the others under the mouse.
class ItemScroll extends StatefulWidget {
  /// The list that [builder] shows from an item: from [wanted], the first
  /// one in view for the selection, while a remote moves it.
  const new({
    required this.wanted,
    required this.most,
    required this.builder,
    this.onScroll,
    super.key,
  }) : axis = Axis.vertical,
       page = 0,
       arrowsTop = 0,
       arrowsHeight = null,
       arrowsEdge = 0;

  /// The same, for a row: an arrow at each end moves it by [page] items
  /// while the mouse is over it.
  const new row({
    required this.wanted,
    required this.most,
    required this.page,
    required this.builder,
    this.arrowsTop = 0,
    this.arrowsHeight,
    this.arrowsEdge = 32,
    this.onScroll,
    super.key,
  }) : axis = Axis.horizontal;

  /// The first item in view, for the selection.
  final int wanted;

  /// The first item in view at the end of the list.
  final int most;

  /// Builds the list from the first item in view.
  final Widget Function(BuildContext context, int first) builder;

  /// The way it scrolls.
  final Axis axis;

  /// How far an arrow goes.
  final int page;

  /// The top of the items, in the row: the arrows are half way down them.
  final double arrowsTop;

  /// The height of the items; without it, that of the row.
  final double? arrowsHeight;

  /// From the ends of the row to the arrows.
  final double arrowsEdge;

  /// Called with the first item in view, as the mouse scrolls.
  final ValueChanged<int>? onScroll;

  @override
  State<ItemScroll> createState() => _ItemScrollState();
}

class _ItemScrollState extends State<ItemScroll> {
  late int _first = widget.wanted;
  var _over = false;

  void _scroll(int step) {
    final to = (_first + step).clamp(0, max<int>(0, widget.most));
    if (to == _first) return;
    setState(() => _first = to);
    widget.onScroll?.call(to);
  }

  Widget _arrow({required bool back}) => Positioned(
    left: back ? widget.arrowsEdge : null,
    right: back ? null : widget.arrowsEdge,
    top: widget.arrowsTop,
    bottom: widget.arrowsHeight == null ? 0 : null,
    height: widget.arrowsHeight,
    child: Center(
      child: ExcludeSemantics(
        child: Hovered(
          builder: (context, hovered) => RoundButton(
            icon: back ? ScreenOneIcons.chevronBack : ScreenOneIcons.chevron,
            label: '',
            size: RoundButtonSize.back,
            labelShown: false,
            selected: hovered,
            onPressed: () => _scroll(back ? -widget.page : widget.page),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final pointing = PointerWatch.inUse(context);
    if (!pointing) {
      _first = widget.wanted;
    } else {
      _first = min(_first, max(0, max(widget.wanted, widget.most)));
    }
    final list = widget.builder(context, _first);
    if (widget.axis == Axis.vertical) {
      return WheelSteps(onVertical: _scroll, child: list);
    }
    return WheelSteps(
      onHorizontal: _scroll,
      child: MouseRegion(
        opaque: false,
        onEnter: (_) => setState(() => _over = true),
        onExit: (_) => setState(() => _over = false),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            list,
            if (pointing && _over && _first > 0) _arrow(back: true),
            if (pointing && _over && _first < widget.most) _arrow(back: false),
          ],
        ),
      ),
    );
  }
}

/// A strip of pills of any width that a mouse scrolls: with its wheel, or
/// with an arrow at each end while the mouse is over it.
class StripScroll extends StatefulWidget {
  /// Scrolls [child], a scroll view of [controller].
  const new({required this.controller, required this.child, super.key});

  /// Where the strip is.
  final ScrollController controller;

  /// The strip.
  final Widget child;

  @override
  State<StripScroll> createState() => _StripScrollState();
}

class _StripScrollState extends State<StripScroll> {
  var _over = false;

  static const _wheel = 240.0;

  /// How much of the strip an arrow goes through.
  static const _page = 0.7;

  ScrollPosition? get _position {
    final controller = widget.controller;
    return controller.hasClients && controller.position.hasContentDimensions
        ? controller.position
        : null;
  }

  void _by(double delta) {
    final position = _position;
    if (position == null) return;
    final to = (position.pixels + delta).clamp(0.0, position.maxScrollExtent);
    if (to == position.pixels) return;
    widget.controller
        .animateTo(
          to,
          duration: ScreenOneMotion.pillRow,
          curve: ScreenOneMotion.curve,
        )
        .ignore();
  }

  Widget _arrow({required bool back}) => Positioned(
    left: back ? 0 : null,
    right: back ? null : 0,
    top: 0,
    bottom: 0,
    child: Center(
      child: ExcludeSemantics(
        child: Hovered(
          builder: (context, hovered) => RoundButton(
            icon: back ? ScreenOneIcons.chevronBack : ScreenOneIcons.chevron,
            label: '',
            size: RoundButtonSize.back,
            labelShown: false,
            selected: hovered,
            onPressed: () {
              final view = _position?.viewportDimension ?? 0;
              _by((back ? -_page : _page) * view);
            },
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => WheelSteps(
    onVertical: (step) => _by(step * _wheel),
    onHorizontal: (step) => _by(step * _wheel),
    child: MouseRegion(
      opaque: false,
      onEnter: (_) => setState(() => _over = true),
      onExit: (_) => setState(() => _over = false),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          widget.child,
          if (_over && PointerWatch.inUse(context))
            Positioned.fill(
              child: ListenableBuilder(
                listenable: widget.controller,
                builder: (context, _) {
                  final position = _position;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      if (position != null && position.pixels > 0)
                        _arrow(back: true),
                      if (position != null &&
                          position.pixels < position.maxScrollExtent)
                        _arrow(back: false),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    ),
  );
}

/// A column, scrolled by [controller] as the remote moves in it, that the
/// wheel of a mouse scrolls too.
class WheelScroll extends StatelessWidget {
  /// The wheel over [child], a scroll view of [controller].
  const new({required this.controller, required this.child, super.key});

  /// Where the column is.
  final ScrollController controller;

  /// The column.
  final Widget child;

  static const _step = 120.0;

  void _by(int step) {
    if (!controller.hasClients) return;
    final position = controller.position;
    final to = (position.pixels + step * _step).clamp(
      0.0,
      position.maxScrollExtent,
    );
    if (to == position.pixels) return;
    controller
        .animateTo(
          to,
          duration: ScreenOneMotion.pickScroll,
          curve: ScreenOneMotion.curve,
        )
        .ignore();
  }

  @override
  Widget build(BuildContext context) =>
      WheelSteps(onVertical: _by, child: child);
}

/// The button that goes back, at the top left of a screen, while a mouse is
/// in use: a remote and a keyboard have their own key.
class MouseBackButton extends StatelessWidget {
  /// Goes back with [onPressed]; read out as [label].
  const new({
    required this.label,
    required this.onPressed,
    this.overVideo = false,
    super.key,
  });

  /// « Retour ».
  final String label;

  /// Goes back.
  final VoidCallback onPressed;

  /// It lies over a video: its glass is a tint.
  final bool overVideo;

  /// Its place, in the margin of the screens.
  static const place = Offset(32, 40);

  @override
  Widget build(BuildContext context) {
    final shown = PointerWatch.inUse(context);
    return Positioned(
      left: place.dx,
      top: place.dy,
      child: ExcludeSemantics(
        excluding: !shown,
        child: IgnorePointer(
          ignoring: !shown,
          child: AnimatedOpacity(
            opacity: shown ? 1 : 0,
            duration: ScreenOneMotion.fade,
            curve: ScreenOneMotion.ease,
            child: Hovered(
              builder: (context, hovered) => RoundButton(
                icon: ScreenOneIcons.chevronBack,
                label: label,
                size: RoundButtonSize.back,
                labelShown: false,
                overVideo: overVideo,
                selected: hovered,
                onPressed: onPressed,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

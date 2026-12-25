import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/selectable.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// A line of a [showContextMenu]: « Marquer comme vu ».
typedef ContextMenuItem = ({String label, VoidCallback onPressed});

/// Shows what can be done with what was right clicked, at the place [at] of
/// the screen. A click elsewhere, the wheel or Escape closes it.
void showContextMenu(
  BuildContext context, {
  required Offset at,
  required List<ContextMenuItem> items,
}) {
  if (items.isEmpty) return;
  final overlay = Overlay.of(context, rootOverlay: true);
  final box = overlay.context.findRenderObject()! as RenderBox;
  final before = primaryFocus;
  late final OverlayEntry entry;
  var closed = false;
  void close() {
    if (closed) return;
    closed = true;
    entry
      ..remove()
      ..dispose();
    if (before?.context?.mounted ?? false) before!.requestFocus();
  }

  entry = OverlayEntry(
    builder: (context) =>
        _ContextMenu(at: box.globalToLocal(at), items: items, onClose: close),
  );
  overlay.insert(entry);
}

class _ContextMenu extends StatelessWidget {
  const new({required this.at, required this.items, required this.onClose});

  final Offset at;
  final List<ContextMenuItem> items;
  final VoidCallback onClose;

  static const _width = 380.0;
  static const _rowHeight = 60.0;
  static const _padding = 10.0;
  static const _inset = 22.0;
  static const _radius = 20.0;
  static const _rowRadius = 12.0;
  static const _edgeRoom = 16.0;
  static const _tint = Color(0xF51B1B20);
  static const _ring = Color(0x1FFFFFFF);

  static final Set<LogicalKeyboardKey> _closing = {
    LogicalKeyboardKey.escape,
    LogicalKeyboardKey.backspace,
    LogicalKeyboardKey.goBack,
  };

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final height = items.length * _rowHeight + 2 * _padding;
    double within(double place, double size, double room) =>
        min(place, max(_edgeRoom, room - size - _edgeRoom));
    final radius = BorderRadius.circular(_radius);
    return Focus(
      canRequestFocus: false,
      onKeyEvent: (_, event) {
        if (event is! KeyDownEvent || !_closing.contains(event.logicalKey)) {
          return KeyEventResult.ignored;
        }
        onClose();
        return KeyEventResult.handled;
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (_) => onClose(),
              onPointerSignal: (_) => onClose(),
            ),
          ),
          Positioned(
            left: within(at.dx, _width, screen.width),
            top: within(at.dy, height, screen.height),
            width: _width,
            height: height,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: ScreenOneMotion.color,
              curve: ScreenOneMotion.ease,
              builder: (context, shown, menu) =>
                  Opacity(opacity: shown, child: menu),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _tint,
                  borderRadius: radius,
                  border: Border.all(color: _ring),
                  boxShadow: Effects.of(context) == EffectsLevel.full
                      ? ScreenOneShadows.selection
                      : null,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(_padding),
                  child: FocusScope(
                    autofocus: true,
                    child: Column(
                      children: [
                        for (final (index, item) in items.indexed)
                          _line(item, autofocus: index == 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(ContextMenuItem item, {required bool autofocus}) => Expanded(
    child: Selectable(
      autofocus: autofocus,
      onPressed: () {
        onClose();
        item.onPressed();
      },
      builder: (context, selected) => SelectionColors(
        selected: selected,
        builder: (context, t) => Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: _inset),
          decoration: BoxDecoration(
            color: ScreenOneColors.selection.withValues(alpha: t),
            borderRadius: BorderRadius.circular(_rowRadius),
          ),
          child: Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ScreenOneText.buttonSmall.copyWith(
              color: Color.lerp(
                ScreenOneColors.text,
                ScreenOneColors.onSelection,
                t,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

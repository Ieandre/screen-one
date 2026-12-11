import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/glass.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/selectable.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// A switch, on (champagne) or off (`CompBoutons.dc.html`). It is not
/// selected itself: the row of a setting that holds it is.
class ToggleSwitch extends StatelessWidget {
  /// A switch, [on] or off; [onSelection], on a selected row.
  const new({required this.on, this.onSelection = false, super.key});

  /// On.
  final bool on;

  /// On a selected row, white: off, it is darker.
  final bool onSelection;

  static const _width = 64.0;
  static const _height = 36.0;
  static const _knob = 28.0;
  static const _inset = 4.0;
  static const _off = Color(0x2EFFFFFF);
  static const _knobColor = Color(0xFFFFFFFF);

  @override
  Widget build(BuildContext context) {
    final full = Effects.of(context) == EffectsLevel.full;
    return Semantics(
      toggled: on,
      child: AnimatedContainer(
        width: _width,
        height: _height,
        padding: const EdgeInsets.all(_inset),
        duration: ScreenOneMotion.color,
        curve: ScreenOneMotion.ease,
        decoration: BoxDecoration(
          color: on
              ? ScreenOneColors.champagne
              : onSelection
              ? ScreenOneColors.switchOffOnSelection
              : _off,
          borderRadius: BorderRadius.circular(_height / 2),
        ),
        child: AnimatedAlign(
          alignment: on
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          duration: ScreenOneMotion.grow,
          curve: ScreenOneMotion.curve,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _knobColor,
              shape: BoxShape.circle,
              boxShadow: full ? ScreenOneShadows.knob : null,
            ),
            child: const SizedBox.square(dimension: _knob),
          ),
        ),
      ),
    );
  }
}

/// An item of the [TopMenu]: a word, or an icon that [label] names.
@immutable
final class TopMenuItem {
  /// An item that says [label].
  const new text(this.label) : icon = null;

  /// An item that shows [icon]; [label] names it for screen readers.
  const new icon(IconShape this.icon, {required this.label});

  /// What it says, or what it is.
  final String label;

  /// What it shows, in place of [label].
  final IconShape? icon;
}

/// The menu at the top of the main screens, in glass: the current page in
/// champagne, the selection in white. It shows when going up: see
/// `MenuLayout`.
class TopMenu extends StatelessWidget {
  /// A menu of [items], at [current].
  const new({
    required this.items,
    required this.current,
    required this.onPressed,
    this.focusNodes,
    super.key,
  }) : assert(
         focusNodes == null || focusNodes.length == items.length,
         'One focus node per item',
       );

  /// Its items, from the left.
  final List<TopMenuItem> items;

  /// The index of the current page.
  final int current;

  /// Called with the index of the item pressed.
  final ValueChanged<int> onPressed;

  /// The focus of each item, to select one from elsewhere: going up selects
  /// the current page.
  final List<FocusNode>? focusNodes;

  static const _padding = 8.0;
  static const _itemHeight = 54.0;
  static const _gap = 6.0;
  static const _ring = Color(0x0FFFFFFF);

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(_itemHeight / 2 + _padding);
    return CustomPaint(
      foregroundPainter: InsetEdges(borderRadius: radius, ring: _ring),
      child: Glass(
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(_padding),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, item) in items.indexed) ...[
                if (index > 0) const SizedBox(width: _gap),
                _MenuEntry(
                  item: item,
                  current: index == current,
                  focusNode: focusNodes?[index],
                  onPressed: () => onPressed(index),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuEntry extends StatelessWidget {
  const new({
    required this.item,
    required this.current,
    required this.focusNode,
    required this.onPressed,
  });

  final TopMenuItem item;
  final bool current;
  final FocusNode? focusNode;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Selectable(
    onPressed: onPressed,
    focusNode: focusNode,
    label: item.icon == null ? null : item.label,
    builder: (context, selected) => SelectionColors(
      selected: selected,
      builder: (context, t) => _ChoicePill(
        t: t,
        height: TopMenu._itemHeight,
        padding: item.icon == null ? 22 : 14,
        ink: current ? ScreenOneColors.champagne : ScreenOneColors.textMenu,
        child: switch (item.icon) {
          final icon? => ScreenOneIcon(icon, size: 26),
          null => Text(item.label),
        },
      ),
    ),
  );
}

/// A tab, or a way to sort: the choice in use in champagne, underlined; the
/// selection in white.
class ChoiceTab extends StatelessWidget {
  /// A tab that says [label], [current] or not.
  const new({
    required this.label,
    required this.current,
    required this.onPressed,
    this.focusNode,
    this.selected,
    super.key,
  });

  /// What it says.
  final String label;

  /// The choice in use.
  final bool current;

  /// Selected or not whatever the focus (see [Selectable.selected]).
  final bool? selected;

  /// What pressing it does.
  final VoidCallback? onPressed;

  /// Its focus.
  final FocusNode? focusNode;

  static const _height = 48.0;
  static const _padding = 22.0;
  static const _lineBottom = 5.0;
  static const _line = 2.0;

  @override
  Widget build(BuildContext context) => Selectable(
    onPressed: onPressed,
    focusNode: focusNode,
    selected: selected,
    builder: (context, selected) => SelectionColors(
      selected: selected,
      builder: (context, t) => Stack(
        children: [
          _ChoicePill(
            t: t,
            height: _height,
            padding: _padding,
            ink: current
                ? ScreenOneColors.champagne
                : ScreenOneColors.textSecondary,
            child: Text(label),
          ),
          if (current)
            Positioned(
              left: _padding,
              right: _padding,
              bottom: _lineBottom,
              height: _line,
              child: Opacity(
                opacity: 1 - t,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: ScreenOneColors.champagne,
                    borderRadius: BorderRadius.circular(_line / 2),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// A pill without glass, white as [t] goes from 0 to 1: items of the menu,
/// tabs.
class _ChoicePill extends StatelessWidget {
  const new({
    required this.t,
    required this.height,
    required this.padding,
    required this.ink,
    required this.child,
  });

  final double t;
  final double height;
  final double padding;
  final Color ink;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    padding: EdgeInsets.symmetric(horizontal: padding),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: ScreenOneColors.selection.withValues(alpha: t),
      borderRadius: BorderRadius.circular(height / 2),
    ),
    child: DefaultTextStyle.merge(
      style: ScreenOneText.choice.copyWith(
        color: Color.lerp(ink, ScreenOneColors.onSelection, t),
      ),
      maxLines: 1,
      softWrap: false,
      child: child,
    ),
  );
}

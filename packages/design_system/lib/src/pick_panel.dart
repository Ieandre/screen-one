import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/pointer.dart';
import 'package:screen_one_design_system/src/selectable.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// A row of a [PickPanel]: what it names, what it says under it, whether
/// it is ticked, and what can be done with it while the remote is on it.
typedef PickRow = ({
  String label,
  String sub,
  bool ticked,
  List<String> actions,
});

/// A panel of the TV guide to pick from (`GuideTV.dc.html`): « Pays et
/// régions », « Listes du fournisseur ». Its [rows] show seven at a time,
/// the [selected] one fourth when it can; on it, its actions replace its
/// tick, the [action] one lit. It goes in a `SlidingPanel`
/// [PickPanel.width] wide.
class PickPanel extends StatelessWidget {
  /// The panel [title], over [rows], with a [footer].
  const new({
    required this.title,
    required this.rows,
    required this.selected,
    required this.footer,
    this.action = 0,
    this.onRowTap,
    this.onActionTap,
    this.onRowPoint,
    this.onActionPoint,
    super.key,
  });

  /// « Pays et régions ».
  final String title;

  /// Its rows, built only when in sight.
  final List<PickRow> rows;

  /// The row the remote is on.
  final int selected;

  /// The action lit, among those of the [selected] row.
  final int action;

  /// At the bottom: « 112 pays et régions ».
  final String footer;

  /// A tap on a row.
  final ValueChanged<int>? onRowTap;

  /// A tap on an action of the [selected] row.
  final ValueChanged<int>? onActionTap;

  /// The mouse is on a row.
  final ValueChanged<int>? onRowPoint;

  /// The mouse is on an action of the row selected.
  final ValueChanged<int>? onActionPoint;

  /// Its width.
  static const width = 840.0;

  /// The rows in sight.
  static const rowsShown = 7;

  /// How far the [selected] row stays from the first in sight.
  static const _lead = 3;

  static const _padding = EdgeInsets.fromLTRB(72, 110, 72, 64);
  static const _tint = Color(0xE6101014);
  static final List<BoxShadow> _shadow = [
    ScreenOneShadows.css(const Color(0x73000000), x: -40, blur: 80),
  ];
  static const _titleGap = 30.0;
  static const _listWidth = 696.0;
  static const _rowHeight = 80.0;
  static const _step = 88.0;

  /// The first row in sight, with [selected] of [count] rows.
  static int firstShown(int selected, int count) =>
      max(0, min(selected - _lead, count - rowsShown));

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: _tint,
      boxShadow: Effects.of(context) == EffectsLevel.full ? _shadow : null,
    ),
    child: Padding(
      padding: _padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: ScreenOnePickText.title),
          const SizedBox(height: _titleGap),
          SizedBox(
            width: _listWidth,
            height: rowsShown * _step,
            child: ClipRect(
              child: ItemScroll(
                wanted: firstShown(selected, rows.length),
                most: max(0, rows.length - rowsShown),
                builder: (context, top) => TweenAnimationBuilder<double>(
                  tween: Tween(end: top * _step),
                  duration: ScreenOneMotion.pickScroll,
                  curve: ScreenOneMotion.curve,
                  builder: (context, offset, _) {
                    final first = max(0, (offset / _step).floor());
                    final last = min(
                      rows.length - 1,
                      ((offset + rowsShown * _step) / _step).ceil() - 1,
                    );
                    return Stack(
                      children: [
                        for (var index = first; index <= last; index++)
                          Positioned(
                            key: ValueKey(index),
                            top: index * _step - offset,
                            left: 0,
                            right: 0,
                            height: _rowHeight,
                            child: _PickLine(
                              rows[index],
                              selected: index == selected,
                              action: action,
                              onTap: switch (onRowTap) {
                                null => null,
                                final onTap => () => onTap(index),
                              },
                              onActionTap: onActionTap,
                              onPoint: switch (onRowPoint) {
                                null => null,
                                final onPoint => () => onPoint(index),
                              },
                              onActionPoint: onActionPoint,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          const Spacer(),
          Text(footer, style: ScreenOnePickText.footer),
        ],
      ),
    ),
  );
}

/// A row of a [PickPanel].
class _PickLine extends StatelessWidget {
  const new(
    this.row, {
    required this.selected,
    required this.action,
    required this.onTap,
    required this.onActionTap,
    required this.onPoint,
    required this.onActionPoint,
  });

  final PickRow row;
  final bool selected;
  final int action;
  final VoidCallback? onTap;
  final ValueChanged<int>? onActionTap;
  final VoidCallback? onPoint;
  final ValueChanged<int>? onActionPoint;

  static const _radius = 16.0;
  static const _rest = Color(0x0DFFFFFF);
  static const _gap = 10.0;
  static const _end = 12.0;
  static const _textPadding = EdgeInsets.fromLTRB(24, 0, 12, 0);
  static const _lineGap = 2.0;
  static const _tickBox = 32.0;
  static const _tick = 20.0;
  static const _tickOnSelection = Color(0xFF8A6A32);
  static const _subOnSelection = Color(0xFF52525B);

  @override
  Widget build(BuildContext context) {
    final (:label, :sub, :ticked, :actions) = row;
    final color = selected ? ScreenOneColors.onSelection : ScreenOneColors.text;
    final acting = selected && actions.isNotEmpty;
    return Pointed(
      onPoint: onPoint,
      onPressed: onTap,
      child: AnimatedContainer(
        duration: ScreenOneMotion.color,
        curve: ScreenOneMotion.ease,
        padding: const EdgeInsets.only(right: _end),
        decoration: BoxDecoration(
          color: selected ? ScreenOneColors.selection : _rest,
          borderRadius: BorderRadius.circular(_radius),
        ),
        child: Row(
          spacing: _gap,
          children: [
            Expanded(
              child: Padding(
                padding: _textPadding,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: _lineGap,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ScreenOnePickText.label.copyWith(color: color),
                    ),
                    if (sub.isNotEmpty)
                      Text(
                        sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ScreenOnePickText.sub.copyWith(
                          color: selected ? _subOnSelection : null,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (acting)
              for (final (index, label) in actions.indexed)
                _PickAction(
                  label,
                  lit: index == action,
                  onTap: switch (onActionTap) {
                    null => null,
                    final onTap => () => onTap(index),
                  },
                  onPoint: switch (onActionPoint) {
                    null => null,
                    final onPoint => () => onPoint(index),
                  },
                )
            else if (ticked)
              SizedBox.square(
                dimension: _tickBox,
                child: Center(
                  child: ScreenOneIcon(
                    ScreenOneIcons.tick,
                    size: _tick,
                    color: selected
                        ? _tickOnSelection
                        : ScreenOneColors.champagne,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// An action of the row selected in a [PickPanel]: « Parcourir ».
class _PickAction extends StatelessWidget {
  const new(
    this.label, {
    required this.lit,
    required this.onTap,
    required this.onPoint,
  });

  final String label;
  final bool lit;
  final VoidCallback? onTap;
  final VoidCallback? onPoint;

  static const _height = 48.0;
  static const _padding = EdgeInsets.symmetric(horizontal: 18);
  static const _rest = Color(0x12000000);

  @override
  Widget build(BuildContext context) => Pointed(
    onPoint: onPoint,
    onPressed: onTap,
    child: SmoothScale(
      scale: lit ? ScreenOneScale.pickAction : 1,
      duration: ScreenOneMotion.pickAction,
      curve: ScreenOneMotion.curve,
      child: AnimatedContainer(
        duration: ScreenOneMotion.pickActionColor,
        curve: ScreenOneMotion.ease,
        height: _height,
        padding: _padding,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: lit ? ScreenOneColors.onSelection : _rest,
          borderRadius: BorderRadius.circular(_height / 2),
        ),
        child: Text(
          label,
          style: ScreenOnePickText.action.copyWith(
            color: lit ? ScreenOneColors.text : ScreenOneColors.onSelection,
          ),
        ),
      ),
    ),
  );
}

/// The type of a [PickPanel] (`GuideTV.dc.html`).
abstract final class ScreenOnePickText {
  static const _package = 'screen_one_design_system';
  static const _figures = [FontFeature.tabularFigures()];

  /// « Pays et régions ».
  static const title = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 42,
    height: 50 / 42,
    letterSpacing: 42 * -0.02,
    color: ScreenOneColors.text,
  );

  /// The name of a row: « Brésil ».
  static const label = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 24,
    height: 30 / 24,
    color: ScreenOneColors.text,
  );

  /// Under the name: « Amériques · 229 chaînes ».
  static const sub = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 17,
    height: 22 / 17,
    color: ScreenOneColors.textHint,
    fontFeatures: _figures,
  );

  /// An action of the row selected: « Parcourir ».
  static const action = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w700,
    fontSize: 18,
    height: 24 / 18,
    color: ScreenOneColors.onSelection,
  );

  /// At the bottom: « 112 pays et régions ».
  static const footer = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 19,
    height: 28 / 19,
    color: ScreenOneColors.textHint,
    fontFeatures: _figures,
  );
}

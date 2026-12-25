import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/guide.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/pictures.dart';
import 'package:screen_one_design_system/src/pointer.dart';
import 'package:screen_one_design_system/src/selectable.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// The rows and the lists of the mini-guide (`Direct.dc.html`).
abstract final class MiniGuideMetrics {
  /// From a row of channel to the next.
  static const rowExtent = 112.0;

  /// The rows of channels in sight.
  static const rowsShown = 7;

  /// From a list of the left column to the next.
  static const itemExtent = 72.0;

  /// The lists in sight in the left column.
  static const itemsShown = 11;

  /// The first row in sight, with [row] selected among [rows]: the
  /// selection stays near the middle.
  static int topRow(int row, int rows) =>
      max(0, min(row - rowsShown ~/ 2, rows - rowsShown));

  /// The first list in sight, with [item] selected among [items].
  static int topItem(int item, int items) =>
      max(0, min(item - itemsShown ~/ 2, items - itemsShown));
}

/// The mini-guide over the live channel: it slides in from the left over a
/// veil while [child] is given, and out when it is not, then is no longer
/// built.
class MiniGuidePanel extends StatefulWidget {
  /// The panel, open while [child] is given.
  const new({this.child, super.key});

  /// A [MiniGuideLayout]; none to close the panel.
  final Widget? child;

  @override
  State<MiniGuidePanel> createState() => _MiniGuidePanelState();
}

class _MiniGuidePanelState extends State<MiniGuidePanel>
    with SingleTickerProviderStateMixin {
  late final _shown = AnimationController(
    vsync: this,
    duration: ScreenOneMotion.livePanelSlide,
    value: widget.child == null ? 0 : 1,
  );
  late Widget? _last = widget.child;

  static const _from = -60.0;
  static const _veil = LinearGradient(
    colors: [
      Color(0xF7050507),
      Color(0xED050507),
      Color(0xA8050507),
      Color(0x66050507),
    ],
    stops: [0, 0.5, 0.74, 1],
  );

  /// The fade lasts [ScreenOneMotion.livePanelFade] of the slide.
  static final _fade = Interval(
    0,
    ScreenOneMotion.livePanelFade.inMilliseconds /
        ScreenOneMotion.livePanelSlide.inMilliseconds,
    curve: ScreenOneMotion.ease,
  );

  @override
  void didUpdateWidget(MiniGuidePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final child = widget.child;
    if (child != null) {
      _last = child;
      _shown.forward();
    } else {
      _shown.reverse();
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _shown,
    builder: (context, _) {
      final last = _last;
      if (_shown.isDismissed || last == null) return const SizedBox.shrink();
      final opacity = _fade.transform(_shown.value);
      final slide = ScreenOneMotion.curve.transform(_shown.value);
      return IgnorePointer(
        ignoring: widget.child == null,
        child: Stack(
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: opacity,
                child: const DecoratedBox(
                  decoration: BoxDecoration(gradient: _veil),
                ),
              ),
            ),
            Positioned.fill(
              child: Opacity(
                opacity: opacity,
                child: Transform.translate(
                  offset: Offset(_from * (1 - slide), 0),
                  child: last,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// The mini-guide (`Direct.dc.html`), laid out on the board: the [title]
/// of the list shown and its [count], the [hint] of what ← opens, the
/// rows of its channels, and the [detail] of the one selected; while
/// [listsOpen], the left column of the lists, [items], pushes the rows to
/// the right.
class MiniGuideLayout extends StatelessWidget {
  /// The mini-guide, on [row] of [rowCount] rows.
  const new({
    required this.title,
    required this.count,
    required this.hint,
    required this.rowCount,
    required this.row,
    required this.rowBuilder,
    this.listsOpen = false,
    this.items = const [],
    this.item = 0,
    this.empty = '',
    this.detail,
    this.onHint,
    super.key,
  });

  /// « Mes chaînes ».
  final String title;

  /// « 12 chaînes · 3 / 12 ».
  final String count;

  /// What ← opens: « Catégories ».
  final String hint;

  /// The channels of the list.
  final int rowCount;

  /// The channel selected.
  final int row;

  /// Builds a [MiniGuideRow], as it comes into sight.
  final Widget Function(BuildContext context, int index) rowBuilder;

  /// Whether the left column of the lists is open.
  final bool listsOpen;

  /// The [MiniGuideItem]s of the left column.
  final List<Widget> items;

  /// The list selected in the left column.
  final int item;

  /// What the mini-guide says when the list is empty.
  final String empty;

  /// A [MiniGuideDetail] of the channel selected.
  final Widget? detail;

  /// A click on [hint].
  final VoidCallback? onHint;

  static const _left = 96.0;
  static const _titleTop = 64.0;
  static const _titleWidth = 900.0;
  static const _titleMaxWidth = 640.0;
  static const _titleGap = 18.0;
  static const _hintTop = 118.0;
  static const _hintGap = 8.0;
  static const _hintIcon = 18.0;
  static const _hint = Color(0x73F5F5F7);
  static const _top = 168.0;
  static const _height = 808.0;
  static const _itemsWidth = 420.0;
  static const _itemsFrom = -40.0;
  static const _rowsWidth = 880.0;
  static const _shift = 440.0;
  static const _spare = 2;
  static const _barLeft = 990.0;
  static const _barTop = 176.0;
  static const _barWidth = 4.0;
  static const _barHeight = 790.0;
  static const _barMin = 40.0;
  static const _barTrack = Color(0x1AFFFFFF);
  static const _barThumb = Color(0x99F5F5F7);
  static const _emptyLeft = 110.0;
  static const _emptyTop = 190.0;
  static const _emptyWidth = 760.0;
  static const _detailLeft = 1040.0;

  Widget _bar(int top) {
    const shown = MiniGuideMetrics.rowsShown;
    final scrolls = rowCount > shown;
    final thumb = scrolls
        ? max(_barMin, (_barHeight * shown / rowCount).roundToDouble())
        : _barHeight;
    final thumbTop = scrolls
        ? ((_barHeight - thumb) * top / max(1, rowCount - shown))
              .roundToDouble()
        : 0.0;
    return AnimatedOpacity(
      opacity: scrolls ? 1 : 0,
      duration: ScreenOneMotion.fade,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _barTrack,
          borderRadius: BorderRadius.circular(_barWidth / 2),
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: ScreenOneMotion.menuSlide,
              curve: ScreenOneMotion.curve,
              left: 0,
              right: 0,
              top: thumbTop,
              height: thumb,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _barThumb,
                  borderRadius: BorderRadius.circular(_barWidth / 2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rows(BuildContext context, int top) {
    const shown = MiniGuideMetrics.rowsShown;
    final first = max(0, top - _spare);
    final last = min(rowCount, top + shown + _spare);
    return _Scrolled(
      by: top * MiniGuideMetrics.rowExtent,
      height: rowCount * MiniGuideMetrics.rowExtent,
      children: [
        for (var index = first; index < last; index++)
          Positioned(
            key: ValueKey(index),
            left: 0,
            top: index * MiniGuideMetrics.rowExtent,
            child: rowBuilder(context, index),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    const shown = MiniGuideMetrics.rowsShown;
    final shift = listsOpen ? _shift : 0.0;
    final detail = this.detail;
    Widget pushed(Widget child) => TweenAnimationBuilder<double>(
      tween: Tween(end: shift),
      duration: ScreenOneMotion.livePanelSlide,
      curve: ScreenOneMotion.curve,
      builder: (context, shift, child) =>
          Transform.translate(offset: Offset(shift, 0), child: child),
      child: child,
    );
    return Stack(
      children: [
        Positioned(
          left: _left,
          top: _titleTop,
          width: _titleWidth,
          child: pushed(
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: _titleGap,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _titleMaxWidth),
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ScreenOneMiniGuideText.title,
                  ),
                ),
                Text(count, style: ScreenOneMiniGuideText.count),
              ],
            ),
          ),
        ),
        Positioned(
          left: _left,
          top: _hintTop,
          child: AnimatedOpacity(
            opacity: listsOpen ? 0 : 1,
            duration: ScreenOneMotion.fade,
            curve: ScreenOneMotion.ease,
            child: Pointed(
              onPressed: listsOpen ? null : onHint,
              child: Row(
                spacing: _hintGap,
                children: [
                  const ScreenOneIcon(
                    ScreenOneIcons.chevronBack,
                    size: _hintIcon,
                    color: _hint,
                  ),
                  Text(hint, style: ScreenOneMiniGuideText.hint),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: _left,
          top: _top,
          width: _itemsWidth,
          height: _height,
          child: IgnorePointer(
            ignoring: !listsOpen,
            child: AnimatedOpacity(
              opacity: listsOpen ? 1 : 0,
              duration: ScreenOneMotion.menuFade,
              curve: ScreenOneMotion.ease,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: listsOpen ? 0 : _itemsFrom),
                duration: ScreenOneMotion.liveBannerSlide,
                curve: ScreenOneMotion.curve,
                builder: (context, from, child) =>
                    Transform.translate(offset: Offset(from, 0), child: child),
                child: ItemScroll(
                  key: ValueKey(items.length),
                  wanted: MiniGuideMetrics.topItem(item, items.length),
                  most: max(0, items.length - MiniGuideMetrics.itemsShown),
                  builder: (context, top) => _Scrolled(
                    by: top * MiniGuideMetrics.itemExtent,
                    height: items.length * MiniGuideMetrics.itemExtent,
                    children: [
                      for (final (index, item) in items.indexed)
                        Positioned(
                          left: 0,
                          top: index * MiniGuideMetrics.itemExtent,
                          child: item,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: _left,
          top: _top,
          // Wide enough for the rows once pushed: a click reaches them.
          width: _barLeft - _left + _barWidth + _shift,
          height: _height,
          child: pushed(
            ItemScroll(
              key: ValueKey(title),
              wanted: MiniGuideMetrics.topRow(row, rowCount),
              most: max(0, rowCount - shown),
              builder: (context, top) => Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    width: _rowsWidth,
                    height: _height,
                    child: _rows(context, top),
                  ),
                  Positioned(
                    left: _barLeft - _left,
                    top: _barTop - _top,
                    width: _barWidth,
                    height: _barHeight,
                    child: _bar(top),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (rowCount == 0)
          Positioned(
            left: _emptyLeft,
            top: _emptyTop,
            width: _emptyWidth,
            child: pushed(Text(empty, style: ScreenOneMiniGuideText.empty)),
          ),
        if (detail != null)
          Positioned(
            left: _detailLeft,
            top: _top,
            width: MiniGuideDetail.width,
            child: AnimatedOpacity(
              opacity: !listsOpen && rowCount > 0 ? 1 : 0,
              duration: ScreenOneMotion.fade,
              curve: ScreenOneMotion.ease,
              child: detail,
            ),
          ),
      ],
    );
  }
}

/// A list slid by [by], in what it is given. As tall as its items: a click
/// reaches those scrolled into view.
class _Scrolled extends StatelessWidget {
  const new({required this.by, required this.height, required this.children});

  final double by;
  final double height;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: height,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: by),
            duration: ScreenOneMotion.menuSlide,
            curve: ScreenOneMotion.curve,
            builder: (context, by, child) =>
                Transform.translate(offset: Offset(0, -by), child: child),
            child: Stack(clipBehavior: Clip.none, children: children),
          ),
        ),
      ],
    ),
  );
}

/// A list of the left column of the mini-guide: « Mes chaînes »,
/// « Récentes », a genre and its [count] of channels, with a chevron when
/// it has subgroups to [drill] into; or, [back], the genre whose subgroups
/// are shown. A dot marks the list [current]ly shown.
class MiniGuideItem extends StatelessWidget {
  /// The list [name].
  const new(
    this.name, {
    this.count = '',
    this.back = false,
    this.current = false,
    this.selected = false,
    this.drill = false,
    super.key,
  });

  /// « Sport ».
  final String name;

  /// « 40 ».
  final String count;

  /// Whether it leads back to the genres.
  final bool back;

  /// Whether it is the list shown.
  final bool current;

  /// Whether the remote is on it.
  final bool selected;

  /// Whether OK opens its subgroups.
  final bool drill;

  /// Its size on the board.
  static const size = Size(420, 66);

  static const _radius = 16.0;
  static const _padding = 22.0;
  static const _gap = 14.0;
  static const _back = Color(0x14E3C07E);
  static const _backIcon = 22.0;
  static const _dot = 8.0;
  static const _drillIcon = 18.0;
  static const _drillOpacity = 0.6;

  @override
  Widget build(BuildContext context) {
    final color = selected ? ScreenOneColors.onSelection : ScreenOneColors.text;
    return AnimatedContainer(
      duration: ScreenOneMotion.color,
      curve: ScreenOneMotion.ease,
      width: size.width,
      height: size.height,
      padding: const EdgeInsets.symmetric(horizontal: _padding),
      decoration: BoxDecoration(
        color: selected
            ? ScreenOneColors.selection
            : back
            ? _back
            : ScreenOneColors.clear,
        borderRadius: BorderRadius.circular(_radius),
      ),
      child: Row(
        spacing: _gap,
        children: [
          if (back)
            ScreenOneIcon(
              ScreenOneIcons.chevronBack,
              size: _backIcon,
              color: color,
            )
          else
            Opacity(
              opacity: current ? 1 : 0,
              child: const SizedBox.square(
                dimension: _dot,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: ScreenOneColors.champagne,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ScreenOneMiniGuideText.itemName.copyWith(
                color: selected
                    ? ScreenOneColors.onSelection
                    : back
                    ? ScreenOneColors.champagne
                    : ScreenOneColors.text,
              ),
            ),
          ),
          if (count.isNotEmpty)
            Text(
              count,
              style: ScreenOneMiniGuideText.itemCount.copyWith(
                color: selected
                    ? ScreenOneColors.settingValueOnSelection
                    : ScreenOneColors.textHint,
              ),
            ),
          if (drill)
            Opacity(
              opacity: _drillOpacity,
              child: ScreenOneIcon(
                ScreenOneIcons.chevron,
                size: _drillIcon,
                color: color,
              ),
            ),
        ],
      ),
    );
  }
}

/// A channel of the mini-guide: its [number] in « Mes chaînes », its
/// logo, the programme on air and its [progress]; the star, at the end,
/// adds it to « Mes chaînes » or takes it out.
class MiniGuideRow extends StatelessWidget {
  /// The row of the channel [name].
  const new({
    required this.name,
    required this.title,
    required this.time,
    this.number = '',
    this.logo,
    this.country,
    this.titleMuted = false,
    this.progress,
    this.current = '',
    this.mine = false,
    this.selected = false,
    this.onStar = false,
    this.onPoint,
    this.onPressed,
    this.onPointStar,
    this.onPressStar,
    super.key,
  });

  /// The name of the channel.
  final String name;

  /// The programme on air, or what the channel announces.
  final String title;

  /// « 21:10 – 22:45 ».
  final String time;

  /// « 2 », or nothing.
  final String number;

  /// Its logo.
  final ImageProvider? logo;

  /// The code of its country, when foreign: « BE ».
  final String? country;

  /// Whether [title] says there is no programme to tell.
  final bool titleMuted;

  /// How far the programme is, from 0 to 1; none when it has no end.
  final double? progress;

  /// « En cours », on the channel being watched; nothing on the others.
  final String current;

  /// Whether the channel is in « Mes chaînes »: its star is full.
  final bool mine;

  /// Whether the remote is on the row.
  final bool selected;

  /// Whether the remote is on its star.
  final bool onStar;

  /// The mouse is on the channel.
  final VoidCallback? onPoint;

  /// A click on the channel.
  final VoidCallback? onPressed;

  /// The mouse is on the star.
  final VoidCallback? onPointStar;

  /// A click on the star.
  final VoidCallback? onPressStar;

  /// Its size on the board.
  static const size = Size(880, 104);

  static const _radius = 18.0;
  static const _padding = EdgeInsets.fromLTRB(14, 0, 96, 0);
  static const _gap = 20.0;
  static const _numberWidth = 40.0;
  static const _logoBox = Size(150, 84);
  static const _logoRadius = 12.0;
  static const _logoBounds = Size(118, 52);
  static const _logoArea = 3600.0;
  static const _namePadding = 10.0;
  static const _longName = 18;
  static const _codeCorner = -8.0;
  static const _codePadding = EdgeInsets.symmetric(horizontal: 7, vertical: 1);
  static const _codeRadius = 7.0;
  static const _codeCard = Color(0xFF1C1C22);
  static const _codeEdge = Color(0x47FFFFFF);
  static const _lines = 10.0;
  static const _lineGap = 14.0;
  static const _barWidth = 120.0;
  static const _barHeight = 4.0;
  static const _onStarRow = Color(0x1FFFFFFF);
  static const _goldOnSelection = Color(0xFF9A7130);
  static const _starOnSelection = Color(0xFFB8893A);
  static const _greyOnSelection = Color(0xFF71717A);
  static const _muted = Color(0x8CF5F5F7);
  static const _secondary = Color(0x99F5F5F7);
  static const _starRest = Color(0xB3F5F5F7);
  static const _trackOnSelection = Color(0x24000000);
  static const _track = Color(0x33FFFFFF);
  static const _starRight = 22.0;
  static const _starTop = 24.0;
  static const _starSize = 56.0;
  static const _starIcon = 28.0;
  static const _starScale = 1.12;

  @override
  Widget build(BuildContext context) {
    final lit = selected && !onStar;
    final country = this.country;
    final progress = this.progress;
    final secondary = lit
        ? ScreenOneColors.settingValueOnSelection
        : _secondary;
    final gold = lit ? _goldOnSelection : ScreenOneColors.champagne;
    return SizedBox.fromSize(
      size: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: Pointed(
              onPoint: onPoint,
              onPressed: onPressed,
              child: AnimatedContainer(
                duration: ScreenOneMotion.color,
                curve: ScreenOneMotion.ease,
                padding: _padding,
                decoration: BoxDecoration(
                  color: lit
                      ? ScreenOneColors.selection
                      : selected
                      ? _onStarRow
                      : ScreenOneColors.clear,
                  borderRadius: BorderRadius.circular(_radius),
                ),
                child: Row(
                  spacing: _gap,
                  children: [
                    SizedBox(
                      width: _numberWidth,
                      child: Text(
                        number,
                        textAlign: TextAlign.right,
                        style: ScreenOneMiniGuideText.number.copyWith(
                          color: current.isNotEmpty
                              ? gold
                              : lit
                              ? ScreenOneColors.settingValueOnSelection
                              : ScreenOneColors.textHint,
                        ),
                      ),
                    ),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: _logoBox.width,
                          height: _logoBox.height,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: ScreenOneColors.missingImage,
                            borderRadius: BorderRadius.circular(_logoRadius),
                          ),
                          child: EvenLogo(
                            logo: logo,
                            bounds: _logoBounds,
                            area: _logoArea,
                            fallback: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: _namePadding,
                              ),
                              child: Text(
                                name,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: name.length > _longName
                                    ? ScreenOneMiniGuideText.longName
                                    : ScreenOneMiniGuideText.name,
                              ),
                            ),
                          ),
                        ),
                        if (country != null)
                          Positioned(
                            left: _codeCorner,
                            top: _codeCorner,
                            child: Container(
                              padding: _codePadding,
                              decoration: BoxDecoration(
                                color: _codeCard,
                                borderRadius: BorderRadius.circular(
                                  _codeRadius,
                                ),
                                border: Border.all(color: _codeEdge),
                              ),
                              child: Text(
                                country,
                                style: ScreenOneGuideText.countryCode,
                              ),
                            ),
                          ),
                      ],
                    ),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: _lines,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ScreenOneMiniGuideText.rowTitle.copyWith(
                              fontStyle: titleMuted
                                  ? FontStyle.italic
                                  : FontStyle.normal,
                              color: titleMuted
                                  ? (lit
                                        ? ScreenOneColors
                                              .settingValueOnSelection
                                        : _muted)
                                  : lit
                                  ? ScreenOneColors.onSelection
                                  : ScreenOneColors.text,
                            ),
                          ),
                          Row(
                            spacing: _lineGap,
                            children: [
                              Flexible(
                                child: Text(
                                  time,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: ScreenOneMiniGuideText.rowTime
                                      .copyWith(color: secondary),
                                ),
                              ),
                              Opacity(
                                opacity: progress == null ? 0 : 1,
                                child: Container(
                                  width: _barWidth,
                                  height: _barHeight,
                                  alignment: AlignmentDirectional.centerStart,
                                  decoration: BoxDecoration(
                                    color: lit ? _trackOnSelection : _track,
                                    borderRadius: BorderRadius.circular(
                                      _barHeight / 2,
                                    ),
                                  ),
                                  child: FractionallySizedBox(
                                    widthFactor: (progress ?? 0).clamp(0, 1),
                                    heightFactor: 1,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: lit
                                            ? _starOnSelection
                                            : ScreenOneColors.champagne,
                                        borderRadius: BorderRadius.circular(
                                          _barHeight / 2,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (current.isNotEmpty)
                                Text(
                                  current,
                                  style: ScreenOneMiniGuideText.current
                                      .copyWith(color: gold),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: _starRight,
            top: _starTop,
            child: Pointed(
              onPoint: onPointStar,
              onPressed: onPressStar,
              child: AnimatedOpacity(
                opacity: mine || selected ? 1 : 0,
                duration: ScreenOneMotion.color,
                curve: ScreenOneMotion.ease,
                child: SmoothScale(
                  scale: onStar ? _starScale : 1,
                  duration: ScreenOneMotion.bar,
                  curve: ScreenOneMotion.curve,
                  child: AnimatedContainer(
                    duration: ScreenOneMotion.color,
                    curve: ScreenOneMotion.ease,
                    width: _starSize,
                    height: _starSize,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: onStar
                          ? ScreenOneColors.selection
                          : ScreenOneColors.clear,
                      shape: BoxShape.circle,
                    ),
                    child: ScreenOneIcon(
                      mine ? ScreenOneIcons.mine : ScreenOneIcons.notMine,
                      size: _starIcon,
                      color: onStar
                          ? _goldOnSelection
                          : mine
                          ? (lit ? _starOnSelection : ScreenOneColors.champagne)
                          : (lit ? _greyOnSelection : _starRest),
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
}

/// A programme to come, in the detail of the mini-guide.
typedef MiniGuideNext = ({String time, String title});

/// The channel selected in the mini-guide: the [picture] of its programme,
/// or its logo; when it runs, what it is, and the programmes [next].
class MiniGuideDetail extends StatelessWidget {
  /// The detail of the channel [name].
  const new({
    required this.name,
    required this.liveLabel,
    required this.time,
    required this.title,
    this.picture,
    this.logo,
    this.meta = '',
    this.overview = '',
    this.nextLabel = '',
    this.next = const [],
    super.key,
  });

  /// The name of the channel.
  final String name;

  /// « En direct ».
  final String liveLabel;

  /// « 21:10 – 22:45 · Il reste 58 min ».
  final String time;

  /// The programme on air, or the channel.
  final String title;

  /// The picture of the programme.
  final ImageProvider? picture;

  /// The logo of the channel, without a [picture].
  final ImageProvider? logo;

  /// « Top 14 · -10 ».
  final String meta;

  /// What the programme is about.
  final String overview;

  /// « À suivre ».
  final String nextLabel;

  /// The programmes to come.
  final List<MiniGuideNext> next;

  /// Its width on the board.
  static const width = 784.0;

  static const _picture = Size(480, 270);
  static const _radius = 16.0;
  static const _shadow = [
    BoxShadow(color: Color(0x80000000), offset: Offset(0, 24), blurRadius: 60),
  ];
  static const _glow = RadialGradient(
    center: Alignment(0, -0.2),
    radius: 0.7,
    colors: [Color(0x0FF5F5F7), Color(0x00141418)],
  );
  static const _logoBounds = Size(380, 140);
  static const _logoArea = 25900.0;
  static const _nameWidth = 440.0;
  static const _longName = 16;
  static const _liveCorner = 16.0;
  static const _livePadding = EdgeInsets.symmetric(horizontal: 14, vertical: 6);
  static const _liveRadius = 20.0;
  static const _liveCard = Color(0x990A0A0C);
  static const _liveGap = 8.0;
  static const _dot = 8.0;
  static const _red = Color(0xFFFF453A);
  static const _timeTop = 28.0;
  static const _titleTop = 8.0;
  static const _metaTop = 6.0;
  static const _overviewTop = 14.0;
  static const _overviewLines = 4;
  static const _overviewHeight = 132.0;
  static const _nextLabelTop = 26.0;
  static const _nextTop = 12.0;
  static const _nextGap = 18.0;
  static const _nextTime = 64.0;

  @override
  Widget build(BuildContext context) {
    final full = Effects.of(context) == EffectsLevel.full;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final picture = this.picture;
    final noPicture = DecoratedBox(
      decoration: const BoxDecoration(gradient: _glow),
      child: Center(
        child: EvenLogo(
          logo: logo,
          bounds: _logoBounds,
          area: _logoArea,
          fallback: SizedBox(
            width: _nameWidth,
            child: Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: name.length > _longName
                  ? ScreenOneMiniGuideText.detailLongName
                  : ScreenOneMiniGuideText.detailName,
            ),
          ),
        ),
      ),
    );
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: _picture.width,
            height: _picture.height,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: ScreenOneColors.missingImage,
              borderRadius: BorderRadius.circular(_radius),
              boxShadow: full ? _shadow : null,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (picture == null)
                  noPicture
                else
                  LoadedPicture(
                    key: ValueKey(picture),
                    image: ResizeImage.resizeIfNeeded(
                      (_picture.width * ratio).ceil(),
                      null,
                      picture,
                    ),
                    builder: (context, loaded, {required failed}) {
                      if (failed) return noPicture;
                      if (loaded == null) return const SizedBox.shrink();
                      return RawImage(
                        image: loaded.image,
                        scale: loaded.scale,
                        fit: BoxFit.cover,
                      );
                    },
                  ),
                Positioned(
                  left: _liveCorner,
                  top: _liveCorner,
                  child: Container(
                    padding: _livePadding,
                    decoration: BoxDecoration(
                      color: _liveCard,
                      borderRadius: BorderRadius.circular(_liveRadius),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: _liveGap,
                      children: [
                        const SizedBox.square(
                          dimension: _dot,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: _red,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Text(liveLabel, style: ScreenOneMiniGuideText.live),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: _timeTop),
          Text(
            time,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ScreenOneMiniGuideText.time,
          ),
          const SizedBox(height: _titleTop),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ScreenOneMiniGuideText.title,
          ),
          const SizedBox(height: _metaTop),
          Text(
            meta,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ScreenOneMiniGuideText.meta,
          ),
          const SizedBox(height: _overviewTop),
          SizedBox(
            height: _overviewHeight,
            child: Text(
              overview,
              maxLines: _overviewLines,
              overflow: TextOverflow.ellipsis,
              style: ScreenOneMiniGuideText.overview,
            ),
          ),
          if (next.isNotEmpty) ...[
            const SizedBox(height: _nextLabelTop),
            Text(nextLabel, style: ScreenOneMiniGuideText.nextLabel),
            for (final (:time, :title) in next) ...[
              const SizedBox(height: _nextTop),
              Row(
                spacing: _nextGap,
                children: [
                  SizedBox(
                    width: _nextTime,
                    child: Text(time, style: ScreenOneMiniGuideText.nextTime),
                  ),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ScreenOneMiniGuideText.nextTitle,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// The type of the mini-guide.
abstract final class ScreenOneMiniGuideText {
  static const _package = 'screen_one_design_system';
  static const _figures = [FontFeature.tabularFigures()];

  /// The list shown: « Mes chaînes »; the programme in the detail.
  static const title = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 40,
    height: 48 / 40,
    letterSpacing: 40 * -0.02,
    color: ScreenOneColors.text,
  );

  /// « 12 chaînes · 3 / 12 ».
  static const count = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 21,
    color: Color(0x8CF5F5F7),
    fontFeatures: _figures,
  );

  /// « Catégories ».
  static const hint = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 18,
    color: Color(0x73F5F5F7),
  );

  /// A list of the left column.
  static const itemName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 23,
  );

  /// The channels of a list of the left column.
  static const itemCount = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 19,
    fontFeatures: _figures,
  );

  /// The number of a channel.
  static const number = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 22,
    fontFeatures: _figures,
  );

  /// The name of a channel without a logo.
  static const name = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 20,
    height: 1.15,
    color: ScreenOneColors.text,
  );

  /// A long [name].
  static const longName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 16,
    height: 1.15,
    color: ScreenOneColors.text,
  );

  /// The programme on air of a row.
  static const rowTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 25,
    height: 30 / 25,
  );

  /// When the programme of a row runs.
  static const rowTime = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 18,
    height: 22 / 18,
    fontFeatures: _figures,
  );

  /// « En cours ».
  static const current = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 17,
  );

  /// « En direct », on the picture of the detail.
  static const live = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 17,
    color: ScreenOneColors.text,
  );

  /// The name of a channel without a logo, in the detail.
  static const detailName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 44,
    height: 1.1,
    letterSpacing: 44 * -0.02,
    color: ScreenOneColors.text,
  );

  /// A long [detailName].
  static const detailLongName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 34,
    height: 1.1,
    letterSpacing: 34 * -0.02,
    color: ScreenOneColors.text,
  );

  /// When the programme of the detail runs.
  static const time = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    height: 26 / 20,
    color: Color(0xB3F5F5F7),
    fontFeatures: _figures,
  );

  /// « Top 14 · -10 ».
  static const meta = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 21,
    height: 30 / 21,
    color: Color(0xFFE4E4E7),
  );

  /// What the programme is about.
  static const overview = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 21,
    height: 33 / 21,
    color: Color(0xB8F5F5F7),
  );

  /// « À suivre ».
  static const nextLabel = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 17,
    color: ScreenOneColors.textHint,
  );

  /// When a programme to come starts.
  static const nextTime = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 21,
    height: 28 / 21,
    color: Color(0x8CF5F5F7),
    fontFeatures: _figures,
  );

  /// A programme to come.
  static const nextTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 21,
    height: 28 / 21,
    color: Color(0xFFE4E4E7),
  );

  /// What the mini-guide says when the list is empty.
  static const empty = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 24,
    height: 36 / 24,
    color: Color(0x99F5F5F7),
  );
}

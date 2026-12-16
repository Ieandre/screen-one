import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/menu_layout.dart';
import 'package:screen_one_design_system/src/pictures.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/skeleton.dart';
import 'package:screen_one_design_system/src/text.dart';

/// The places of a grid of posters (`Catalogue.dc.html`), on the canvas of
/// 1920 × 1080.
abstract final class PosterGridMetrics {
  /// The posters on a line.
  static const columns = 8;

  /// From the left of a poster to the left of the next.
  static const columnStep = 213.0;

  /// From the top of a line of posters to the top of the next: room for
  /// the title under the poster selected.
  static const rowStep = 384.0;

  /// The top of the first line.
  static const top = 250.0;

  /// The top of the title of the grid.
  static const titleTop = 108.0;

  /// The top of the tabs, on the right.
  static const tabsTop = 122.0;

  /// Between two tabs.
  static const tabGap = 6.0;

  /// The top of what a grid with nothing in it says.
  static const emptyTop = 360.0;

  /// The line at the top of the screen once the poster at [selected] is:
  /// the line above the selected one, so that one shows whole with its
  /// title.
  static int firstLine(int? selected) =>
      selected == null ? 0 : max(0, selected ~/ columns - 1);
}

/// A grid of posters, eight to a line, under its [title] and its [tabs]
/// (`Catalogue.dc.html`): « Action » sorted « Populaires », « Ma liste ».
///
/// The grid scrolls to keep the poster [selected] in view, with the line
/// above it; only the lines in view and around them are built, so a grid
/// of thousands of posters costs what a screen of them costs. When the
/// order changes, the posters still in view slide to their new places:
/// [keyOf] tells them apart.
///
/// Behind it, the color of the poster selected, given as [ambient].
class PosterGrid extends StatelessWidget {
  /// The grid of [count] posters, each built by [poster].
  const new({
    required this.title,
    required this.tabs,
    required this.count,
    required this.selected,
    required this.poster,
    required this.keyOf,
    this.ambient,
    this.empty,
    this.waiting = false,
    super.key,
  });

  /// Its title: « Action ».
  final String title;

  /// The tabs on the right: the orders, or the kinds of « Ma liste ».
  final List<Widget> tabs;

  /// How many posters it holds, as far as they are known.
  final int count;

  /// The poster selected; none while the tabs or the menu are, and the
  /// grid is back at its top.
  final int? selected;

  /// Builds the poster at an index, selected or not.
  final Widget Function(BuildContext context, int index, bool selected) poster;

  /// What tells the poster at an index from the others, whatever its
  /// place.
  final Object Function(int index) keyOf;

  /// The picture of the poster whose color fills the screen behind the
  /// grid.
  final ImageProvider? ambient;

  /// What shows when the grid holds nothing: « Ma liste est vide ».
  final Widget? empty;

  /// Its first posters are still on their way: while it holds none, a
  /// skeleton stands in for them.
  final bool waiting;

  /// The lines built above and below those in view: those the grid
  /// scrolls out of view, and into view.
  static const _linesAround = 2;

  /// The lines in view, at most.
  static const _linesInView = 3;

  @override
  Widget build(BuildContext context) {
    const columns = PosterGridMetrics.columns;
    final selected = this.selected;
    final first = PosterGridMetrics.firstLine(selected);
    final from = max(0, (first - _linesAround) * columns);
    final to = min(count, (first + _linesInView + _linesAround) * columns);
    final lines = (count / columns).ceil();
    Widget placed(int index) => AnimatedPositioned(
      key: ValueKey(keyOf(index)),
      left: (index % columns) * PosterGridMetrics.columnStep,
      top: (index ~/ columns) * PosterGridMetrics.rowStep,
      duration: ScreenOneMotion.gridMove,
      curve: ScreenOneMotion.curve,
      child: poster(context, index, index == selected),
    );
    final grid = Stack(
      fit: StackFit.expand,
      children: [
        // Each layer repaints alone: the color changing does not draw the
        // posters again, nor the grid scrolling the color.
        RepaintBoundary(child: AmbientBackground(image: ambient)),
        // Under the posters, which cover it as it fades away.
        Positioned(
          left: ScreenOneSpace.screenMargin,
          top: PosterGridMetrics.top,
          child: SkeletonSwitch(
            skeleton: const _GridSkeleton(),
            child: count == 0 && waiting ? null : const SizedBox.shrink(),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          // As tall as its posters: a tap reaches those scrolled into view.
          height:
              PosterGridMetrics.top +
              max(lines, _linesInView) * PosterGridMetrics.rowStep,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: -first * PosterGridMetrics.rowStep),
            duration: ScreenOneMotion.gridMove,
            curve: ScreenOneMotion.curve,
            builder: (context, shift, child) =>
                Transform.translate(offset: Offset(0, shift), child: child),
            child: RepaintBoundary(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: ScreenOneSpace.screenMargin,
                    top: PosterGridMetrics.titleTop,
                    child: Text(title, style: ScreenOneText.screenTitle),
                  ),
                  Positioned(
                    right: ScreenOneSpace.screenMargin,
                    top: PosterGridMetrics.tabsTop,
                    child: Row(
                      spacing: PosterGridMetrics.tabGap,
                      children: tabs,
                    ),
                  ),
                  Positioned.fill(
                    top: PosterGridMetrics.top,
                    left: ScreenOneSpace.screenMargin,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (var index = from; index < to; index++)
                          if (index != selected) placed(index),
                        // In front of the others, as it grows.
                        if (selected != null &&
                            selected >= from &&
                            selected < to)
                          placed(selected),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (count == 0 && empty != null)
          Positioned(
            left: 0,
            right: 0,
            top: PosterGridMetrics.emptyTop,
            child: empty!,
          ),
      ],
    );
    // Scrolled down, its posters pass under the hint of the menu.
    return PageTop(atTop: first == 0, child: grid);
  }
}

/// The first lines of a grid, while its posters are on their way.
class _GridSkeleton extends StatelessWidget {
  const new();

  /// The lines that fill the height of the screen.
  static const _lines = 3;

  @override
  Widget build(BuildContext context) => Skeleton(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: PosterGridMetrics.rowStep - Poster.height,
      children: [
        for (var line = 0; line < _lines; line++)
          const SkeletonRow(
            count: PosterGridMetrics.columns,
            step: PosterGridMetrics.columnStep,
            itemSize: Size(Poster.width, Poster.height),
            item: SkeletonBox(
              width: Poster.width,
              height: Poster.height,
              radius: ScreenOneRadius.poster,
            ),
          ),
      ],
    ),
  );
}

/// What a grid with nothing in it says, under a round mark +: « Ma liste
/// est vide », « Ajoutez un film ou une série avec + sur sa fiche. ».
class EmptyGrid extends StatelessWidget {
  /// [title], then [text] under it.
  const new({required this.title, required this.text, super.key});

  /// What it says first.
  final String title;

  /// How to fill the grid.
  final String text;

  static const _mark = 92.0;
  static const _sign = 40.0;
  static const _gap = 18.0;
  static const _titleGap = 10.0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: _gap,
    children: [
      const SizedBox.square(
        dimension: _mark,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: ScreenOneColors.emptyMark,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: ScreenOneIcon(
              ScreenOneIcons.add,
              size: _sign,
              color: ScreenOneColors.text,
            ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(top: _titleGap),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: ScreenOneShowcaseText.emptyTitle,
        ),
      ),
      Text(
        text,
        textAlign: TextAlign.center,
        style: ScreenOneShowcaseText.emptyText,
      ),
    ],
  );
}

/// The color behind a grid of posters: the hue of [image], dark, under a
/// veil that clears toward the top left (`Catalogue.dc.html`).
///
/// It follows the poster selected once the remote stops (CLAUDE.md, « Fond
/// préparé »), from a tiny copy of its picture: the color of each picture
/// is worked out once.
class AmbientBackground extends StatefulWidget {
  /// The color of [image]; the color at rest without one.
  const new({required this.image, this.clearRight = false, super.key});

  /// The picture that gives its color.
  final ImageProvider? image;

  /// The veil clears toward the top right, as in the search
  /// (`Recherche.dc.html`), rather than toward the top left.
  final bool clearRight;

  /// The color for a picture whose colors average to [average]: its hue,
  /// at most fairly saturated, and dark.
  static Color colorOf(Color average) {
    final hsl = HSLColor.fromColor(average);
    return hsl
        .withSaturation(min(hsl.saturation, _saturation))
        .withLightness(_lightness)
        .toColor();
  }

  static const _saturation = 0.55;
  static const _lightness = 0.26;

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground> {
  /// The tiny copy a color is read from.
  static const _copy = Size(6, 9);

  /// The colors already worked out, the last used last.
  static final Map<ImageProvider, Color> _known = {};
  static const _knownMost = 256;

  Color _color = ScreenOneColors.ambientRest;
  Timer? _wait;
  ImageStream? _stream;
  ImageStreamListener? _listener;

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(AmbientBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.image != oldWidget.image) _follow();
  }

  @override
  void dispose() {
    _wait?.cancel();
    _stopListening();
    super.dispose();
  }

  void _follow() {
    _wait?.cancel();
    _stopListening();
    final image = widget.image;
    if (image == null) {
      _set(ScreenOneColors.ambientRest);
      return;
    }
    if (_known.remove(image) case final known?) {
      _known[image] = known;
      _set(known);
      return;
    }
    _wait = Timer(ScreenOneMotion.backdropWait, () => _read(image));
  }

  void _read(ImageProvider image) {
    if (!mounted) return;
    final stream = ResizeImage(
      image,
      width: _copy.width.toInt(),
      height: _copy.height.toInt(),
      policy: ResizeImagePolicy.fit,
    ).resolve(createLocalImageConfiguration(context));
    final listener = ImageStreamListener(
      (info, _) {
        _stopListening();
        unawaited(_average(image, info));
      },
      onError: (_, _) {
        // Without its picture, the poster stays dark, and so does this.
        _stopListening();
        _set(ScreenOneColors.ambientRest);
      },
    );
    _stream = stream..addListener(listener);
    _listener = listener;
  }

  Future<void> _average(ImageProvider image, ImageInfo info) async {
    final bytes = await info.image.toByteData();
    info.dispose();
    if (bytes == null) return;
    var red = 0;
    var green = 0;
    var blue = 0;
    final pixels = bytes.lengthInBytes ~/ 4;
    for (var pixel = 0; pixel < pixels; pixel++) {
      red += bytes.getUint8(pixel * 4);
      green += bytes.getUint8(pixel * 4 + 1);
      blue += bytes.getUint8(pixel * 4 + 2);
    }
    if (pixels == 0) return;
    final color = AmbientBackground.colorOf(
      Color.fromARGB(255, red ~/ pixels, green ~/ pixels, blue ~/ pixels),
    );
    _known[image] = color;
    if (_known.length > _knownMost) {
      _known.remove(_known.keys.first);
    }
    if (mounted && widget.image == image) _set(color);
  }

  void _set(Color color) {
    if (mounted && color != _color) setState(() => _color = color);
  }

  void _stopListening() {
    final listener = _listener;
    if (listener != null) _stream?.removeListener(listener);
    _stream = null;
    _listener = null;
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<Color?>(
    tween: ColorTween(end: _color),
    duration: ScreenOneMotion.ambient,
    curve: ScreenOneMotion.ease,
    builder: (context, color, child) =>
        ColoredBox(color: color ?? _color, child: child),
    child: RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: widget.clearRight ? _veilRight : _veil,
        ),
        child: const SizedBox.expand(),
      ),
    ),
  );

  /// The veil: an ellipse from above the top left corner, clear at its
  /// heart, dark at its edge.
  static const _veil = RadialGradient(
    center: Alignment(-0.8, -1.24),
    radius: 0.9,
    colors: [
      ScreenOneColors.ambientVeilClear,
      ScreenOneColors.ambientVeilMiddle,
      ScreenOneColors.ambientVeilDark,
    ],
    stops: [0, 0.46, 0.76],
    transform: _Widened(),
  );

  /// The veil of the search: from above the top right corner, a little
  /// narrower.
  static const _veilRight = RadialGradient(
    center: Alignment(0.76, -1.24),
    radius: 0.9,
    colors: [
      ScreenOneColors.ambientVeilClear,
      ScreenOneColors.ambientVeilMiddle,
      ScreenOneColors.ambientVeilDark,
    ],
    stops: [0, 0.46, 0.76],
    transform: _Widened(left: 0.88, across: 1.1),
  );
}

/// Widens a round gradient into the ellipse of the mockup: 115 % of the
/// width across, 90 % of the height down.
class _Widened extends GradientTransform {
  const new({this.left = 0.1, this.across = 1.15});

  /// Where its heart is, across the width.
  final double left;

  /// How wide it is, against the width.
  final double across;

  static const _down = 0.9;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final center = Offset(
      bounds.left + bounds.width * left,
      bounds.top - bounds.height * 0.12,
    );
    final widen = (bounds.width * across) / (bounds.height * _down);
    return Matrix4.identity()
      ..translateByDouble(center.dx, center.dy, 0, 1)
      ..scaleByDouble(widen, 1, 1, 1)
      ..translateByDouble(-center.dx, -center.dy, 0, 1);
  }
}

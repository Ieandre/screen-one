import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/breathing.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/launch_curtain.dart';
import 'package:screen_one_design_system/src/shapes.dart';

/// The shapes of a skeleton, against what they stand for.
abstract final class SkeletonMetrics {
  /// The thickness of a line of text, against the size of its letters:
  /// about as tall as its small letters.
  static const lineShare = 0.56;

  /// The last line of a paragraph, against the others: it ends sooner.
  static const lastLine = 0.6;

  /// How faint a skeleton gets as it breathes out.
  static const faintest = 0.55;

  /// How many times a skeleton breathes before it rests, still: a wait
  /// that lasts does not keep the screen drawing.
  static const breaths = 3;
}

/// What stands in for something still on its way (DECISIONS.md, « Boussole
/// produit », 4: skeletons rather than spinning wheels): dark shapes in its
/// place, so that nothing moves when it comes.
///
/// It shows only after [wait]: what comes sooner never shows one. Then it
/// fades in and, with full effects, breathes slowly a few times
/// ([SkeletonMetrics.breaths]), then rests. It stays still with light
/// effects, when the device asks for less motion, and while the opening of
/// the app is not over: under the curtain, it would move for nothing. Its
/// shapes are drawn once, on their own layer: breathing does not draw them
/// again.
class Skeleton extends StatefulWidget {
  /// The skeleton made of [child]: [SkeletonBox]es and [SkeletonText]s.
  const new({
    required this.child,
    this.wait = ScreenOneMotion.skeletonWait,
    super.key,
  });

  /// Its shapes.
  final Widget child;

  /// How long it waits before showing; at once, if zero.
  final Duration wait;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> {
  late bool _shown = widget.wait <= Duration.zero;
  Timer? _wait;

  @override
  void initState() {
    super.initState();
    if (_shown) return;
    _wait = Timer(widget.wait, () {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still =
        Effects.of(context) == EffectsLevel.light ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
        LaunchCurtain.isOpening(context);
    // Nothing breathes before it shows: no frame is drawn for nothing.
    final breathes = _shown && !still;
    return ExcludeSemantics(
      child: AnimatedOpacity(
        opacity: _shown ? 1 : 0,
        duration: ScreenOneMotion.fade,
        curve: ScreenOneMotion.ease,
        child: breathes
            ? Breathing(
                breath: ScreenOneMotion.skeletonBreathe,
                faintest: SkeletonMetrics.faintest,
                breaths: SkeletonMetrics.breaths,
                child: widget.child,
              )
            : RepaintBoundary(child: widget.child),
      ),
    );
  }
}

/// A shape of a skeleton: a picture, a button, a tab still on its way.
class SkeletonBox extends StatelessWidget {
  /// A box [width] × [height], its corners [radius] round; [shown] from 0
  /// to 1, as dimmed as what it stands for.
  const new({
    required this.width,
    required this.height,
    this.radius = 0,
    this.shown = 1,
    super.key,
  });

  /// A disc [diameter] wide: a photo of the cast.
  const new round({required double diameter, this.shown = 1, super.key})
    : width = diameter,
      height = diameter,
      radius = diameter / 2;

  /// Its width.
  final double width;

  /// Its height.
  final double height;

  /// Its corners.
  final double radius;

  /// How much it shows, from 0 to 1: dimmed without a layer of its own.
  final double shown;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: ScreenOneColors.skeleton.withValues(
          alpha: ScreenOneColors.skeleton.a * shown,
        ),
        borderRadius: BorderRadius.circular(radius),
      ),
    ),
  );
}

/// Lines of text still on its way, in [style]: each a bar as thick as its
/// small letters, in the middle of its line, the last one shorter. They take
/// the room the text will.
class SkeletonText extends StatelessWidget {
  /// [lines] lines of [style], [width] wide.
  const new({
    required this.style,
    required this.width,
    this.lines = 1,
    this.alignment = CrossAxisAlignment.start,
    this.shown = 1,
    super.key,
  });

  /// The style of the text it stands for: its size and its line height.
  final TextStyle style;

  /// The width of a line.
  final double width;

  /// How many lines.
  final int lines;

  /// Where the lines lie, across: at the start, or in the middle.
  final CrossAxisAlignment alignment;

  /// How much it shows, from 0 to 1.
  final double shown;

  @override
  Widget build(BuildContext context) {
    final size = style.fontSize ?? 0;
    final line = size * (style.height ?? 1);
    final bar = size * SkeletonMetrics.lineShare;
    return Column(
      crossAxisAlignment: alignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < lines; index++)
          Padding(
            padding: EdgeInsets.symmetric(vertical: (line - bar) / 2),
            child: SkeletonBox(
              width: lines > 1 && index == lines - 1
                  ? width * SkeletonMetrics.lastLine
                  : width,
              height: bar,
              radius: bar / 2,
              shown: shown,
            ),
          ),
      ],
    );
  }
}

/// [count] times [item] in a row, [step] apart, each [itemSize] large: the
/// cards of a row still on its way. Those past the edge of the screen are
/// drawn past it, as the cards of the row will be.
class SkeletonRow extends StatelessWidget {
  /// The row of [count] [item]s.
  const new({
    required this.count,
    required this.step,
    required this.itemSize,
    required this.item,
    super.key,
  });

  /// How many items.
  final int count;

  /// From the left of an item to the left of the next.
  final double step;

  /// The size of an item.
  final Size itemSize;

  /// An item.
  final Widget item;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: (count - 1) * step + itemSize.width,
    height: itemSize.height,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        for (var index = 0; index < count; index++)
          Positioned(
            left: index * step,
            top: 0,
            width: itemSize.width,
            height: itemSize.height,
            child: item,
          ),
      ],
    ),
  );
}

/// [child] once it has come; until then, [skeleton] in its place. When it
/// comes, the one fades into the other, at the same place.
///
/// Only its coming fades: once there, [child] changes as it would without
/// it.
class SkeletonSwitch extends StatelessWidget {
  /// [child], or [skeleton] while it is null.
  const new({required this.skeleton, this.child, super.key});

  /// What stands in for [child]: a [Skeleton].
  final Widget skeleton;

  /// What is on its way; null until it comes.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final child = this.child;
    return AnimatedSwitcher(
      duration: ScreenOneMotion.fade,
      switchInCurve: ScreenOneMotion.ease,
      switchOutCurve: ScreenOneMotion.ease,
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [...previous, ?current],
      ),
      child: KeyedSubtree(
        key: ValueKey(child != null),
        child: child ?? skeleton,
      ),
    );
  }
}

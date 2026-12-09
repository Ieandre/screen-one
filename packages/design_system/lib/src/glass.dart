import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/effects.dart';

/// Frosted glass, behind panels, menus and secondary buttons: what lies
/// behind is blurred (28 units) and its colors strengthened (150 %), under a
/// tint.
///
/// With light effects, the blur, which costs the most, gives way to the
/// glass color, 92 % opaque, under the tint. Over the video, which nothing
/// can blur on Android (it has its own plane, under the app), the tint is
/// alone.
class Glass extends StatelessWidget {
  /// Glass of [tint], within [borderRadius].
  const new({
    required this.borderRadius,
    this.tint = ScreenOneColors.glass,
    this.overVideo = false,
    this.child,
    super.key,
  });

  /// Its corners.
  final BorderRadius borderRadius;

  /// The color over the blur: the glass of panels, or the white of buttons.
  final Color tint;

  /// Laid over the video: a tint, never a blur.
  final bool overVideo;

  /// What lies on the glass.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    if (overVideo) return _tinted(tint);
    if (Effects.of(context) == EffectsLevel.light) {
      return _tinted(
        tint == ScreenOneColors.glass
            ? ScreenOneColors.glassOpaque
            : Color.alphaBlend(tint, ScreenOneColors.glassOpaque),
      );
    }
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(filter: _frost, child: _tinted(tint)),
    );
  }

  Widget _tinted(Color color) => DecoratedBox(
    decoration: BoxDecoration(color: color, borderRadius: borderRadius),
    child: child,
  );

  /// CSS `blur(28px) saturate(150%)`: the blur first.
  static final _frost = ImageFilter.compose(
    outer: const ColorFilter.matrix(_saturate150),
    inner: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
  );

  /// The matrix of CSS `saturate(1.5)` (Filter Effects, `feColorMatrix`).
  static const _saturate150 = <double>[
    1.3935, -0.3575, -0.0360, 0, 0, //
    -0.1065, 1.1425, -0.0360, 0, 0, //
    -0.1065, -0.3575, 1.4640, 0, 0, //
    0, 0, 0, 1, 0,
  ];
}

/// Light and shade on the inner edge of a shape, as CSS draws them with
/// inset shadows: a thin [ring] all around, a [top] light, a [bottom] shade,
/// each one board unit wide.
class InsetEdges extends CustomPainter {
  /// The edges of a shape with [borderRadius].
  const new({required this.borderRadius, this.ring, this.top, this.bottom});

  /// The corners of the shape.
  final BorderRadius borderRadius;

  /// All around the inner edge.
  final Color? ring;

  /// Along the top edge.
  final Color? top;

  /// Along the bottom edge.
  final Color? bottom;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = borderRadius.toRRect(Offset.zero & size);
    if (ring case final ring?) {
      canvas.drawDRRect(outer, outer.deflate(1), Paint()..color = ring);
    }
    for (final (color, shift) in [(top, 1.0), (bottom, -1.0)]) {
      if (color == null) continue;
      // The shape, less itself moved by one unit: a crescent on one edge.
      canvas
        ..save()
        ..clipRRect(outer)
        ..drawPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRRect(outer)
            ..addRRect(outer.shift(Offset(0, shift))),
          Paint()..color = color,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(InsetEdges oldDelegate) =>
      borderRadius != oldDelegate.borderRadius ||
      ring != oldDelegate.ring ||
      top != oldDelegate.top ||
      bottom != oldDelegate.bottom;
}

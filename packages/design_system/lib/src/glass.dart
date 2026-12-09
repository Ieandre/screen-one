import 'dart:ui' hide Image;
import 'dart:ui' as ui show Image;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/effects.dart';

/// Frosted glass, behind panels, menus and secondary buttons: what lies
/// behind is blurred (28 units) and its colors strengthened (150 %), under a
/// tint.
///
/// The blur is prepared once, by the [GlassBackdrop] the glass lies over,
/// each time its background changes: the glass shows its part of it. A blur
/// of what lies behind, at every frame, costs a late frame at each press of
/// the remote on modest devices, whatever its strength.
///
/// With light effects, or without a [GlassBackdrop], the glass color, 92 %
/// opaque, takes the place of the blur, under the tint. Over the video,
/// which nothing can blur on Android (it has its own plane, under the app),
/// the tint is alone.
class Glass extends StatelessWidget {
  /// Glass of [tint], within [borderRadius].
  const new({
    required this.borderRadius,
    this.tint = ScreenOneColors.glass,
    this.overVideo = false,
    this.veil,
    this.child,
    super.key,
  });

  /// Its corners.
  final BorderRadius borderRadius;

  /// The color over the blur: the glass of panels, or the white of buttons.
  final Color tint;

  /// Laid over the video: a tint, never a blur.
  final bool overVideo;

  /// What lies over the whole screen, between the background and the glass:
  /// the scrim under a side panel. The frost holds the background only; the
  /// veil darkens it as it darkens the screen.
  final Color? veil;

  /// What lies on the glass.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    if (overVideo) return _tinted(tint);
    final frost = Effects.of(context) == EffectsLevel.full
        ? _FrostScope.maybeOf(context)
        : null;
    if (frost == null) {
      return _tinted(
        tint == ScreenOneColors.glass
            ? ScreenOneColors.glassOpaque
            : Color.alphaBlend(tint, ScreenOneColors.glassOpaque),
      );
    }
    final veil = this.veil;
    return _FrostedGlass(
      frost: frost,
      borderRadius: borderRadius,
      child: _tinted(veil == null ? tint : Color.alphaBlend(tint, veil)),
    );
  }

  Widget _tinted(Color color) => DecoratedBox(
    decoration: BoxDecoration(color: color, borderRadius: borderRadius),
    child: child,
  );
}

/// The background of the screens, under [child], and the frost of the
/// [Glass] above it: the background blurred once, each time it changes, at a
/// quarter of its size, which the blur leaves unseen.
///
/// The frost holds the background only: what lies between it and the glass
/// (rows, text) stays out of it, but for a veil over the whole screen, which
/// the glass is given ([Glass.veil]). Glass moved by a repaint boundary
/// that does not repaint it (a scrolled list) would show the frost of its old
/// place.
class GlassBackdrop extends StatefulWidget {
  /// [child], over [background].
  const new({required this.background, required this.child, super.key});

  /// What lies behind everything: a color, a picture.
  final Widget background;

  /// What lies over the background, glass included.
  final Widget child;

  /// How much smaller than the background the frost is prepared.
  static const frostScale = 0.25;

  @override
  State<GlassBackdrop> createState() => _GlassBackdropState();
}

class _GlassBackdropState extends State<GlassBackdrop> {
  final _frost = ValueNotifier<_Frost?>(null);
  _RenderBackdrop? _backdrop;
  var _scheduled = false;
  var _frosted = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final frosted = Effects.of(context) == EffectsLevel.full;
    if (frosted == _frosted) return;
    _frosted = frosted;
    if (frosted) {
      _schedule();
    } else {
      _replace(null);
    }
  }

  @override
  void dispose() {
    _replace(null);
    _frost.dispose();
    super.dispose();
  }

  void _painted(_RenderBackdrop backdrop) {
    _backdrop = backdrop;
    _schedule();
  }

  /// Prepares the frost once the frame is drawn: the background is then
  /// painted, and its picture can be taken.
  void _schedule() {
    if (_scheduled || !_frosted) return;
    _scheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      _prepare();
    });
  }

  void _prepare() {
    final backdrop = _backdrop;
    // Painted again later: the frost waits for it.
    if (!mounted || !_frosted || backdrop == null) return;
    if (!backdrop.attached || backdrop.dirty || backdrop.size.isEmpty) return;
    final picture = backdrop.toImageSync(pixelRatio: GlassBackdrop.frostScale);
    final recorder = PictureRecorder();
    Canvas(recorder)
        .drawImage(picture, Offset.zero, Paint()..imageFilter = _blur);
    final drawing = recorder.endRecording();
    final frost = drawing.toImageSync(picture.width, picture.height);
    drawing.dispose();
    picture.dispose();
    _replace(_Frost(frost, backdrop));
  }

  void _replace(_Frost? frost) {
    final old = _frost.value;
    _frost.value = frost;
    old?.image.dispose();
  }

  @override
  Widget build(BuildContext context) => _FrostScope(
    frost: _frost,
    child: Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: _Backdrop(onPainted: _painted, child: widget.background),
        ),
        widget.child,
      ],
    ),
  );

  /// CSS `blur(28px) saturate(150%)`, the blur first, at the frost's size.
  static final _blur = ImageFilter.compose(
    outer: const ColorFilter.matrix(_saturate150),
    inner: ImageFilter.blur(
      sigmaX: 28 * GlassBackdrop.frostScale,
      sigmaY: 28 * GlassBackdrop.frostScale,
      tileMode: TileMode.clamp,
    ),
  );

  /// The matrix of CSS `saturate(1.5)` (Filter Effects, `feColorMatrix`).
  static const _saturate150 = <double>[
    1.3935, -0.3575, -0.0360, 0, 0, //
    -0.1065, 1.1425, -0.0360, 0, 0, //
    -0.1065, -0.3575, 1.4640, 0, 0, //
    0, 0, 0, 1, 0,
  ];
}

/// The background blurred, and the background it comes from.
@immutable
final class _Frost {
  const new(this.image, this.backdrop);

  final ui.Image image;
  final RenderBox backdrop;
}

class _FrostScope extends InheritedWidget {
  const new({required this.frost, required super.child});

  final ValueNotifier<_Frost?> frost;

  static ValueNotifier<_Frost?>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_FrostScope>()?.frost;

  @override
  bool updateShouldNotify(_FrostScope oldWidget) => frost != oldWidget.frost;
}

/// The background, on its own layer: it tells when it is painted.
class _Backdrop extends SingleChildRenderObjectWidget {
  const new({required this.onPainted, super.child});

  final ValueChanged<_RenderBackdrop> onPainted;

  @override
  _RenderBackdrop createRenderObject(BuildContext context) =>
      _RenderBackdrop(onPainted);

  @override
  void updateRenderObject(BuildContext context, _RenderBackdrop renderObject) {
    renderObject.onPainted = onPainted;
  }
}

class _RenderBackdrop extends RenderRepaintBoundary {
  new(this.onPainted);

  ValueChanged<_RenderBackdrop> onPainted;

  /// To be painted again: its picture would be the old one.
  bool dirty = true;

  @override
  void markNeedsPaint() {
    dirty = true;
    super.markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    dirty = false;
    onPainted(this);
  }
}

/// The frost under the tint, at the place of the glass.
class _FrostedGlass extends SingleChildRenderObjectWidget {
  const new({required this.frost, required this.borderRadius, super.child});

  final ValueNotifier<_Frost?> frost;
  final BorderRadius borderRadius;

  @override
  _RenderFrostedGlass createRenderObject(BuildContext context) =>
      _RenderFrostedGlass(frost, borderRadius);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFrostedGlass renderObject,
  ) {
    renderObject
      ..frost = frost
      ..borderRadius = borderRadius;
  }
}

class _RenderFrostedGlass extends RenderProxyBox {
  new(this._frost, this._borderRadius);

  ValueNotifier<_Frost?> _frost;
  ValueNotifier<_Frost?> get frost => _frost;
  set frost(ValueNotifier<_Frost?> value) {
    if (value == _frost) return;
    if (attached) _frost.removeListener(markNeedsPaint);
    _frost = value;
    if (attached) _frost.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  BorderRadius _borderRadius;
  BorderRadius get borderRadius => _borderRadius;
  set borderRadius(BorderRadius value) {
    if (value == _borderRadius) return;
    _borderRadius = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _frost.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _frost.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas;
    final shape = _borderRadius.toRRect(offset & size);
    final frost = _frost.value;
    // From the backdrop to the glass: through the screen, as neither holds
    // the other.
    final toGlass = frost == null || !frost.backdrop.attached
        ? null
        : Matrix4.tryInvert(getTransformTo(null));
    if (frost == null || toGlass == null) {
      // The frost is on its way: the glass color for a frame.
      canvas.drawRRect(shape, Paint()..color = ScreenOneColors.glassOpaque);
    } else {
      toGlass.multiply(frost.backdrop.getTransformTo(null));
      final image = frost.image;
      canvas
        ..save()
        ..clipRRect(shape)
        ..translate(offset.dx, offset.dy)
        ..transform(toGlass.storage)
        ..drawImageRect(
          image,
          Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
          Offset.zero & frost.backdrop.size,
          Paint()..filterQuality = FilterQuality.low,
        )
        ..restore();
    }
    super.paint(context, offset);
  }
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

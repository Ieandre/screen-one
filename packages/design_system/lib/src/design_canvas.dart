import 'package:flutter/widgets.dart';

/// Lays its child out on the canvas of the component board, 1920 units wide,
/// and scales it to the screen.
///
/// Every size of the design system is in board units, the pixels of the
/// mock-ups: the screens look the same on a TV box (960 × 540 logical
/// pixels), on a 4K screen or in a window of any size. The height is what
/// the screen's shape gives: 1080 units at 16:9.
///
/// Under it, [MediaQueryData.size] is the size of the canvas, and
/// [MediaQueryData.devicePixelRatio] the number of physical pixels in a
/// board unit: a picture shown 300 units wide is decoded `300 ×
/// devicePixelRatio` pixels wide.
class DesignCanvas extends StatelessWidget {
  /// Puts [child] on the canvas.
  const new({required this.child, super.key});

  /// Width of the canvas, in board units.
  static const width = 1920.0;

  /// What is laid out on the canvas.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final screen = media.size;
    // A window can be shrunk to nothing.
    if (screen.width <= 0 || screen.height <= 0) return const SizedBox.shrink();
    final scale = screen.width / width;
    final canvas = Size(width, screen.height / scale);
    return FittedBox(
      fit: BoxFit.fill,
      alignment: Alignment.topLeft,
      child: SizedBox.fromSize(
        size: canvas,
        child: MediaQuery(
          data: media.copyWith(
            size: canvas,
            devicePixelRatio: media.devicePixelRatio * scale,
            padding: media.padding / scale,
            viewPadding: media.viewPadding / scale,
            viewInsets: media.viewInsets / scale,
            systemGestureInsets: media.systemGestureInsets / scale,
          ),
          child: child,
        ),
      ),
    );
  }
}

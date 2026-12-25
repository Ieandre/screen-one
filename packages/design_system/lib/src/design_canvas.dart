import 'dart:math';

import 'package:flutter/widgets.dart';

/// Lays its child out on the canvas of the component board, 1920 units wide,
/// and scales it to the screen.
///
/// Every size of the design system is in board units, the pixels of the
/// mock-ups: the screens look the same on a TV box (960 × 540 logical
/// pixels), on a 4K screen or in a window of any size.
///
/// The canvas is never smaller than 1920 × 1080: a screen taller than 16:9
/// makes it taller, a wider one makes it wider, and nothing is cut.
///
/// Under it, [MediaQueryData.size] is the size of the canvas, and
/// [MediaQueryData.devicePixelRatio] the number of physical pixels in a
/// board unit: a picture shown 300 units wide is decoded `300 ×
/// devicePixelRatio` pixels wide.
class DesignCanvas extends StatelessWidget {
  /// Puts [child] on the canvas.
  const new({required this.child, super.key});

  /// Width of the canvas at 16:9, in board units: the least it has.
  static const width = 1920.0;

  /// Height of the canvas at 16:9, in board units: the least it has.
  static const height = 1080.0;

  /// What is laid out on the canvas.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final screen = media.size;
    // A window can be shrunk to nothing.
    if (screen.width <= 0 || screen.height <= 0) return const SizedBox.shrink();
    final scale = min(screen.width / width, screen.height / height);
    final canvas = screen / scale;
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

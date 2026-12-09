import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// Shows [child] as the app does: with the shortcuts of the remote, at the
/// effects [level], over the background its glass is frosted with.
Future<void> show(
  WidgetTester tester,
  Widget child, {
  EffectsLevel level = EffectsLevel.full,
}) => tester.pumpWidget(
  WidgetsApp(
    color: ScreenOneColors.background,
    builder: (context, _) => Effects(
      level: level,
      child: GlassBackdrop(
        background: const ColoredBox(color: ScreenOneColors.background),
        child: Center(child: child),
      ),
    ),
  ),
);

/// The node that has the focus.
FocusNode? get focused => FocusManager.instance.primaryFocus;

/// The color of the text [text] is drawn in.
Color? textColor(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style?.color;

/// A picture made on the spot, [width] × [height]: bands of color, as a
/// poster's. If it [fails], it cannot be loaded.
@immutable
class TestPicture extends ImageProvider<TestPicture> {
  /// A picture, or one that [fails].
  const new({this.width = 372, this.height = 558, this.fails = false});

  /// Its size, in pixels.
  final int width;

  /// Its height, in pixels.
  final int height;

  /// It cannot be loaded.
  final bool fails;

  static const _bands = [
    Color(0xFF1F3B5C),
    Color(0xFFD9822B),
    Color(0xFFF2E1C2),
    Color(0xFF2E1A12),
  ];

  @override
  Future<TestPicture> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(TestPicture key, ImageDecoderCallback decode) {
    if (fails) {
      return OneFrameImageStreamCompleter(
        Future.error(StateError('no picture')),
      );
    }
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final band = height / _bands.length;
    for (final (index, color) in _bands.indexed) {
      canvas.drawRect(
        Rect.fromLTWH(0, band * index, width.toDouble(), band),
        Paint()..color = color,
      );
    }
    final image = recorder.endRecording().toImageSync(width, height);
    return OneFrameImageStreamCompleter(
      SynchronousFuture(ImageInfo(image: image)),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TestPicture &&
      other.width == width &&
      other.height == height &&
      other.fails == fails;

  @override
  int get hashCode => Object.hash(width, height, fails);
}

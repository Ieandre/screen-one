import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  final radius = BorderRadius.circular(20);

  Color? tintOf(WidgetTester tester) =>
      (tester.widget<DecoratedBox>(find.byType(DecoratedBox)).decoration
              as BoxDecoration)
          .color;

  /// The color of the pixel at [at], in what [key] shows.
  Future<Color> pixelAt(WidgetTester tester, GlobalKey key, Offset at) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(key),
    );
    final image = boundary.toImageSync();
    final width = image.width;
    final bytes = await tester.runAsync<ByteData?>(image.toByteData);
    image.dispose();
    final index = (at.dy.round() * width + at.dx.round()) * 4;
    return Color.fromARGB(
      bytes!.getUint8(index + 3),
      bytes.getUint8(index),
      bytes.getUint8(index + 1),
      bytes.getUint8(index + 2),
    );
  }

  /// [glass], at [left], over [background], seen through [key].
  Widget frosted(
    GlobalKey key, {
    required Widget background,
    double left = 100,
    Color tint = const Color(0x00000000),
  }) => RepaintBoundary(
    key: key,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: GlassBackdrop(
        background: background,
        child: Stack(
          children: [
            Positioned(
              left: left,
              top: 100,
              width: 80,
              height: 80,
              child: Glass(borderRadius: BorderRadius.zero, tint: tint),
            ),
          ],
        ),
      ),
    ),
  );

  Matcher near(Color color) => isA<Color>()
      .having((it) => (it.r - color.r).abs() * 255, 'red', lessThan(3))
      .having((it) => (it.g - color.g).abs() * 255, 'green', lessThan(3))
      .having((it) => (it.b - color.b).abs() * 255, 'blue', lessThan(3));

  testWidgets('shows the background blurred, its colors strengthened', (
    tester,
  ) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      frosted(key, background: const ColoredBox(color: Color(0xFF3366CC))),
    );
    await tester.pump();

    expect(find.byType(BackdropFilter), findsNothing);
    // CSS saturate(1.5) of #3366CC.
    expect(
      await pixelAt(tester, key, const Offset(140, 140)),
      near(const Color(0xFF1B68FF)),
    );
  });

  testWidgets('lays its tint over the frost', (tester) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      frosted(
        key,
        background: const ColoredBox(color: Color(0xFF808080)),
        tint: ScreenOneColors.glass,
      ),
    );
    await tester.pump();

    expect(
      await pixelAt(tester, key, const Offset(140, 140)),
      near(Color.alphaBlend(ScreenOneColors.glass, const Color(0xFF808080))),
    );
  });

  testWidgets('darkens the frost with the veil under it', (tester) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: GlassBackdrop(
            background: const ColoredBox(color: Color(0xFF808080)),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: ColoredBox(color: ScreenOneColors.scrim),
                ),
                Positioned(
                  left: 100,
                  top: 100,
                  width: 80,
                  height: 80,
                  child: Glass(
                    borderRadius: radius,
                    tint: const Color(0x00000000),
                    veil: ScreenOneColors.scrim,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final veiled = Color.alphaBlend(
      ScreenOneColors.scrim,
      const Color(0xFF808080),
    );
    // As dark as the screen around it.
    expect(await pixelAt(tester, key, const Offset(140, 140)), near(veiled));
    expect(await pixelAt(tester, key, const Offset(40, 40)), near(veiled));
  });

  testWidgets('prepares the frost again when the background changes', (
    tester,
  ) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      frosted(key, background: const ColoredBox(color: Color(0xFF404040))),
    );
    await tester.pump();
    expect(
      await pixelAt(tester, key, const Offset(140, 140)),
      near(const Color(0xFF404040)),
    );

    await tester.pumpWidget(
      frosted(key, background: const ColoredBox(color: Color(0xFFA0A0A0))),
    );
    await tester.pump();

    expect(
      await pixelAt(tester, key, const Offset(140, 140)),
      near(const Color(0xFFA0A0A0)),
    );
  });

  testWidgets('shows the part of the frost under it, wherever it goes', (
    tester,
  ) async {
    final key = GlobalKey();
    const halves = Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: ColoredBox(color: Color(0xFF404040))),
        Expanded(child: ColoredBox(color: Color(0xFFC0C0C0))),
      ],
    );
    await tester.pumpWidget(frosted(key, background: halves));
    await tester.pump();
    expect(
      await pixelAt(tester, key, const Offset(140, 140)),
      near(const Color(0xFF404040)),
    );

    await tester.pumpWidget(frosted(key, background: halves, left: 600));

    expect(
      await pixelAt(tester, key, const Offset(640, 140)),
      near(const Color(0xFFC0C0C0)),
    );
  });

  testWidgets('frosts again once the effects are full again', (tester) async {
    final key = GlobalKey();
    Widget at(EffectsLevel level) => Effects(
      level: level,
      child: frosted(
        key,
        background: const ColoredBox(color: Color(0xFF3366CC)),
      ),
    );
    await tester.pumpWidget(at(EffectsLevel.light));
    await tester.pump();
    expect(
      await pixelAt(tester, key, const Offset(140, 140)),
      near(
        Color.alphaBlend(ScreenOneColors.glassOpaque, const Color(0xFF3366CC)),
      ),
    );

    await tester.pumpWidget(at(EffectsLevel.full));
    await tester.pump();

    expect(
      await pixelAt(tester, key, const Offset(140, 140)),
      near(const Color(0xFF1B68FF)),
    );
  });

  testWidgets('is the glass color without a backdrop', (tester) async {
    await tester.pumpWidget(Glass(borderRadius: radius));

    expect(tintOf(tester), ScreenOneColors.glassOpaque);
  });

  testWidgets('is an opaque tint with light effects', (tester) async {
    await show(tester, Glass(borderRadius: radius), level: EffectsLevel.light);

    expect(tintOf(tester), ScreenOneColors.glassOpaque);
  });

  testWidgets('keeps the white of a button over the opaque tint', (
    tester,
  ) async {
    await show(
      tester,
      Glass(borderRadius: radius, tint: ScreenOneColors.buttonRest),
      level: EffectsLevel.light,
    );

    expect(
      tintOf(tester),
      Color.alphaBlend(ScreenOneColors.buttonRest, ScreenOneColors.glassOpaque),
    );
  });

  testWidgets('is never blurred over the video', (tester) async {
    await show(tester, Glass(borderRadius: radius, overVideo: true));

    expect(tintOf(tester), ScreenOneColors.glass);
  });

  test('draws light and shade on the inner edges', () {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    InsetEdges(
      borderRadius: radius,
      ring: const Color(0x29FFFFFF),
      top: const Color(0x6BFFFFFF),
      bottom: const Color(0x24000000),
    ).paint(canvas, const Size(200, 80));
    final picture = recorder.endRecording();
    addTearDown(picture.dispose);

    expect(picture.approximateBytesUsed, greaterThan(0));
  });

  test('repaints its edges only when they change', () {
    final edges = InsetEdges(
      borderRadius: radius,
      ring: const Color(0x29FFFFFF),
    );

    expect(
      edges.shouldRepaint(
        InsetEdges(borderRadius: radius, ring: const Color(0x29FFFFFF)),
      ),
      isFalse,
    );
    expect(
      edges.shouldRepaint(
        InsetEdges(borderRadius: radius, top: const Color(0x29FFFFFF)),
      ),
      isTrue,
    );
  });

  test('converts CSS shadows to Flutter blurs', () {
    // A CSS blur of 28 is a gaussian of 14: Flutter's radius of 23.4.
    final shadow = ScreenOneShadows.css(
      const Color(0x66000000),
      y: 10,
      blur: 28,
    );
    expect(Shadow.convertRadiusToSigma(shadow.blurRadius), closeTo(14, 0.01));
    expect(shadow.offset, const Offset(0, 10));
    expect(
      ScreenOneShadows.css(const Color(0x66000000), y: 0, blur: 0).blurRadius,
      0,
    );
  });

  test('eases a shadow in from nothing', () {
    final shadows = ScreenOneShadows.selection;
    expect(ScreenOneShadows.fadeIn(shadows, 0), isNull);
    expect(ScreenOneShadows.fadeIn(shadows, 1), same(shadows));
    final half = ScreenOneShadows.fadeIn(shadows, 0.5)!.single;
    expect(half.color.a, closeTo(shadows.single.color.a / 2, 0.01));
    expect(half.offset.dy, closeTo(shadows.single.offset.dy / 2, 0.01));
  });

  testWidgets('gives the effects level to what lies under it', (tester) async {
    late EffectsLevel level;
    final probe = Builder(
      builder: (context) {
        level = Effects.of(context);
        return const SizedBox();
      },
    );
    await tester.pumpWidget(probe);
    expect(level, EffectsLevel.full);

    await tester.pumpWidget(Effects(level: EffectsLevel.light, child: probe));
    expect(level, EffectsLevel.light);
    expect(
      const Effects(
        level: EffectsLevel.light,
        child: SizedBox(),
      ).updateShouldNotify(
        const Effects(level: EffectsLevel.full, child: SizedBox()),
      ),
      isTrue,
    );
  });
}

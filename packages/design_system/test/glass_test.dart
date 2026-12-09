import 'dart:ui';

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

  testWidgets('blurs what lies behind, with full effects', (tester) async {
    await show(tester, Glass(borderRadius: radius));

    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(tintOf(tester), ScreenOneColors.glass);
  });

  testWidgets('is an opaque tint with light effects', (tester) async {
    await show(tester, Glass(borderRadius: radius), level: EffectsLevel.light);

    expect(find.byType(BackdropFilter), findsNothing);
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

    expect(find.byType(BackdropFilter), findsNothing);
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

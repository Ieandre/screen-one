import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

void main() {
  late MediaQueryData canvas;
  late Size laidOut;

  Future<void> showOn(
    WidgetTester tester, {
    required Size physical,
    required double ratio,
    Widget? child,
  }) async {
    tester.view
      ..physicalSize = physical
      ..devicePixelRatio = ratio;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData.fromView(tester.view),
          child: DesignCanvas(
            child: Builder(
              builder: (context) {
                canvas = MediaQuery.of(context);
                return LayoutBuilder(
                  builder: (context, constraints) {
                    laidOut = constraints.biggest;
                    return child ?? const SizedBox.expand();
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('lays a TV box out on the board, 1920 × 1080', (tester) async {
    // 960 × 540 logical pixels, at density 2.
    await showOn(tester, physical: const Size(1920, 1080), ratio: 2);

    expect(laidOut, const Size(1920, 1080));
    expect(canvas.size, const Size(1920, 1080));
    // One board unit, one pixel of the screen.
    expect(canvas.devicePixelRatio, 1);
  });

  testWidgets('scales the board to a 4K screen', (tester) async {
    await showOn(tester, physical: const Size(3840, 2160), ratio: 1.5);

    expect(laidOut, const Size(1920, 1080));
    expect(canvas.devicePixelRatio, 2);
  });

  testWidgets('is taller in a window taller than 16:9', (tester) async {
    await showOn(tester, physical: const Size(1024, 768), ratio: 1);

    expect(laidOut, const Size(1920, 1440));
  });

  testWidgets('is wider, never lower, on a screen wider than 16:9', (
    tester,
  ) async {
    await showOn(tester, physical: const Size(3440, 1440), ratio: 1);

    expect(laidOut, const Size(2580, 1080));
  });

  testWidgets('shows nothing in a window shrunk to nothing', (tester) async {
    await showOn(tester, physical: Size.zero, ratio: 1);

    expect(find.byType(FittedBox), findsNothing);
  });

  testWidgets('places a click where the board shows it', (tester) async {
    var pressed = false;
    await showOn(
      tester,
      physical: const Size(1920, 1080),
      ratio: 2,
      child: Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.only(left: 1000, top: 500),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => pressed = true,
            child: const SizedBox(width: 200, height: 100),
          ),
        ),
      ),
    );

    // At 960 × 540, the box at (1000, 500) on the board is at (500, 250).
    await tester.tapAt(const Offset(510, 260));
    expect(pressed, isTrue);
  });
}

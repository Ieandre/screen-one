import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';
import 'package:screen_one_design_system/src/icons/svg_path.dart';

import 'helpers.dart';

/// The length of [path], all its pieces together.
double _length(Path path) =>
    path.computeMetrics().fold(0, (sum, metric) => sum + metric.length);

void main() {
  group('the reader of SVG paths', () {
    test('reads lines, absolute and relative, and closes', () {
      final absolute = parseSvgPath('M2 2H12V12H2Z');
      final relative = parseSvgPath('m2 2h10v10h-10z');
      final lines = parseSvgPath('M2 2L12 2 12 12 2 12z');
      final repeated = parseSvgPath('m2 2 10 0 0 10-10 0z');

      for (final path in [absolute, relative, lines, repeated]) {
        expect(path.getBounds(), const Rect.fromLTRB(2, 2, 12, 12));
        expect(path.contains(const Offset(7, 7)), isTrue);
        expect(_length(path), closeTo(40, 0.01));
      }
    });

    test('starts again where a closed shape began', () {
      final path = parseSvgPath('M2 2h4v4h-4zl10 10');

      expect(path.getBounds().bottomRight, const Offset(12, 12));
    });

    test('reads numbers written tightly', () {
      final tight = parseSvgPath('M1.5.5l-.5-.5L1e1,10');
      final loose = parseSvgPath('M 1.5 0.5 L 1 0 L 10 10');

      expect(_length(tight), closeTo(_length(loose), 0.001));
      expect(tight.getBounds(), loose.getBounds());
    });

    test('mirrors the last control point of smooth curves', () {
      final smooth = parseSvgPath('M0 0C0 10 10 10 10 0S20-10 20 0');
      final explicit = parseSvgPath('M0 0C0 10 10 10 10 0C10-10 20-10 20 0');
      expect(_length(smooth), closeTo(_length(explicit), 0.001));

      final quadratic = parseSvgPath('M0 0Q10 10 20 0T40 0');
      final quadraticExplicit = parseSvgPath('M0 0Q10 10 20 0Q30-10 40 0');
      expect(_length(quadratic), closeTo(_length(quadraticExplicit), 0.001));

      final relative = parseSvgPath('m0 0c0 10 10 10 10 0s10-10 10 0');
      expect(_length(relative), closeTo(_length(explicit), 0.001));
      final relativeQuadratic = parseSvgPath('m0 0q10 10 20 0t20 0');
      expect(
        _length(relativeQuadratic),
        closeTo(_length(quadraticExplicit), 0.001),
      );
    });

    test('starts a smooth curve on the point, after another kind', () {
      final smooth = parseSvgPath('M0 0L10 0S20 10 20 0');
      final explicit = parseSvgPath('M0 0L10 0C10 0 20 10 20 0');

      expect(_length(smooth), closeTo(_length(explicit), 0.001));
      expect(_length(parseSvgPath('M0 0L10 0T20 0')), closeTo(20, 0.001));
    });

    test('draws arcs on the side their flags ask for', () {
      // Clockwise on the screen goes over the top, from left to right.
      final over = parseSvgPath('M0 10A10 10 0 0 1 20 10z');
      final under = parseSvgPath('M0 10a10 10 0 0020 0z');

      expect(over.contains(const Offset(10, 4)), isTrue);
      expect(over.contains(const Offset(10, 16)), isFalse);
      expect(under.contains(const Offset(10, 16)), isTrue);
      expect(_length(over), closeTo(10 * 3.14159 + 20, 0.5));
    });

    test('refuses what it cannot read', () {
      for (final data in [
        'X0 0',
        '10 10',
        'M',
        'M0 0z5 5',
        'M0 0A1 1 0 2 0 1 1',
        'M0 0A1 1 0',
      ]) {
        expect(() => parseSvgPath(data), throwsFormatException, reason: data);
      }
    });

    test('reads an empty path as nothing', () {
      expect(parseSvgPath(' ').getBounds(), Rect.zero);
    });
  });

  group('the icons', () {
    test('read every drawing of the board', () {
      for (final icon in [
        ScreenOneIcons.play,
        ScreenOneIcons.add,
        ScreenOneIcons.subtitles,
        ScreenOneIcons.search,
        ScreenOneIcons.microphone,
        ScreenOneIcons.settings,
        ScreenOneIcons.globe,
        ScreenOneIcons.cross,
        ScreenOneIcons.backspace,
        ScreenOneIcons.shift,
      ]) {
        final bounds = icon.path.getBounds();
        expect(bounds.isEmpty, isFalse);
        expect(
          const Rect.fromLTRB(0, 0, 24, 24).contains(bounds.center),
          isTrue,
        );
        expect(icon.path, same(icon.path));
      }
    });

    testWidgets('take the color of the text around them', (tester) async {
      Future<CustomPainter> drawn(IconShape shape, Color color) async {
        await show(
          tester,
          DefaultTextStyle(
            style: TextStyle(color: color),
            child: ScreenOneIcon(shape, size: 48),
          ),
        );
        final paint = find.descendant(
          of: find.byType(ScreenOneIcon),
          matching: find.byType(CustomPaint),
        );
        expect(tester.renderObject(paint), paints..path(color: color));
        return tester.widget<CustomPaint>(paint).painter!;
      }

      final play = await drawn(ScreenOneIcons.play, ScreenOneColors.champagne);
      expect(tester.getSize(find.byType(ScreenOneIcon)), const Size(48, 48));
      final add = await drawn(ScreenOneIcons.add, ScreenOneColors.champagne);
      final white = await drawn(ScreenOneIcons.add, ScreenOneColors.text);

      expect(add.shouldRepaint(play), isTrue);
      expect(white.shouldRepaint(add), isTrue);
      expect(white.shouldRepaint(white), isFalse);
    });
  });
}

import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/src/svg_path.dart';

void main() {
  group('a path from SVG data', () {
    test('draws lines, across and down', () {
      final path = svgPath('M10 20L30 20H50V60L10 60Z');

      expect(path.getBounds(), const Rect.fromLTRB(10, 20, 50, 60));
      expect(path.contains(const Offset(40, 40)), isTrue);
      expect(path.contains(const Offset(5, 40)), isFalse);
    });

    test('takes the numbers after a move as lines', () {
      final path = svgPath('M0 0 10 0 10 10 0 10Z');

      expect(path.getBounds(), const Rect.fromLTRB(0, 0, 10, 10));
      expect(path.contains(const Offset(5, 5)), isTrue);
    });

    test('draws curves, with negative and decimal numbers', () {
      final path = svgPath('M-1.5 0C-1.5 8 9.5 8 9.5 0Z');

      final bounds = path.getBounds();
      expect(bounds.left, -1.5);
      expect(bounds.right, 9.5);
      expect(path.contains(const Offset(4, 3)), isTrue);
    });

    test('holds several shapes, each closed', () {
      final path = svgPath('M0 0H4V4H0ZM10 10H14V14H10Z');

      expect(path.contains(const Offset(2, 2)), isTrue);
      expect(path.contains(const Offset(12, 12)), isTrue);
      expect(path.contains(const Offset(7, 7)), isFalse);
    });

    test('refuses what the kit does not write', () {
      // A relative command, a command it has no use for.
      expect(() => svgPath('m0 0h4'), throwsFormatException);
      expect(() => svgPath('M0 0Q4 4 8 0'), throwsFormatException);
      // A number missing, a number with no command.
      expect(() => svgPath('M0 0C1 1 2 2 3'), throwsFormatException);
      expect(() => svgPath('0 0L4 4'), throwsFormatException);
      expect(() => svgPath('M0 0H4Z 5'), throwsFormatException);
    });
  });
}

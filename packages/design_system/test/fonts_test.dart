import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

double _width(String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

void main() {
  // The font of the tests draws every letter as a square: a real font draws
  // « Films » much narrower than five squares.
  test('draws with the fonts of the app', () {
    for (final style in [
      ScreenOneText.screenTitle,
      ScreenOneText.body,
      ScreenOneText.address,
    ]) {
      expect(_width('Films', style), lessThan(style.fontSize! * 5 * 0.7));
    }
  });

  test('draws each weight of a variable font', () {
    const text = 'Lecture Reprendre';
    expect(
      _width(text, ScreenOneText.buttonLarge),
      greaterThan(
        _width(
          text,
          ScreenOneText.buttonLarge.copyWith(fontWeight: FontWeight.w400),
        ),
      ),
    );
  });

  test('sets addresses in a font of fixed width', () {
    expect(
      _width('iiii', ScreenOneText.address),
      closeTo(_width('MMMM', ScreenOneText.address), 0.01),
    );
  });
}

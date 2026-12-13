import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/logo_art.dart';

/// The logo of the app: S¹, then « Screen One » (`design/logo/`).
///
/// A white S with a champagne 1 above it, and the name. It is drawn from the
/// brand kit rather than typed, so that it is the same on every screen. As
/// the brand guide asks, the 1 takes the champagne material of the main
/// button, plain champagne under 48 px, and the logo never glows nor casts a
/// shadow.
class ScreenOneLogo extends StatelessWidget {
  /// The large logo of « Bienvenue ».
  const new large(this.name, {super.key}) : _height = largeHeight;

  /// The small logo at the top of the next screens.
  const new small(this.name, {super.key}) : _height = smallHeight;

  /// The name of the app, read out in place of the drawing.
  final String name;

  final double _height;

  /// The height of the large logo: the capitals of the name are as tall as
  /// those of Inter Tight at 108 px.
  static const largeHeight = 121.0;

  /// The height of the small logo: the capitals of the name are as tall as
  /// those of Inter Tight at 26 px.
  static const smallHeight = 29.0;

  /// Under this height, the 1 is plain champagne.
  static const materialMinHeight = 48.0;

  @override
  Widget build(BuildContext context) => Semantics(
    label: name,
    child: SizedBox(
      width: _height * LogoArt.width / LogoArt.height,
      height: _height,
      child: const CustomPaint(painter: _LogoPainter()),
    ),
  );
}

class _LogoPainter extends CustomPainter {
  const new();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.height / LogoArt.height)
      ..drawPath(LogoArt.letters, Paint()..color = ScreenOneColors.text);
    final one = LogoArt.one.getBounds();
    final material = size.height >= ScreenOneLogo.materialMinHeight;
    canvas
      ..drawPath(
        LogoArt.one,
        Paint()
          ..color = ScreenOneColors.champagne
          ..shader = material
              ? ui.Gradient.linear(one.topCenter, one.bottomCenter, const [
                  ScreenOneColors.champagneTop,
                  ScreenOneColors.champagneBottom,
                ])
              : null,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => false;
}

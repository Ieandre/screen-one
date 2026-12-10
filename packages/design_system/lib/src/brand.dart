import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/glass.dart';
import 'package:screen_one_design_system/src/pairing.dart';
import 'package:screen_one_design_system/src/shapes.dart';

/// The mark of the app as the mock-ups draw it (`PremierLancement.dc.html`),
/// until the logo is chosen: a bar of champagne, then the [name].
class ScreenOneLogo extends StatelessWidget {
  /// The large mark of « Bienvenue ».
  const new large(this.name, {super.key}) : _large = true;

  /// The small mark at the top of the next screens.
  const new small(this.name, {super.key}) : _large = false;

  /// The name of the app.
  final String name;

  final bool _large;

  static const _top = Color(0xFFF3DCAA);
  static const _bottom = Color(0xFFD6B06C);

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(_large ? 7 : 4);
    final glows = _large && Effects.of(context) == EffectsLevel.full;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: _large ? 30 : 14,
      children: [
        SizedBox(
          width: _large ? 112 : 46,
          height: _large ? 47 : 19,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [_top, _bottom],
              ),
              boxShadow: glows ? ScreenOneShadows.logoGlow : null,
            ),
            child: CustomPaint(
              foregroundPainter: InsetEdges(
                borderRadius: radius,
                top: Color(_large ? 0x99FFFFFF : 0x8CFFFFFF),
              ),
            ),
          ),
        ),
        Text(
          name,
          maxLines: 1,
          softWrap: false,
          style: _large
              ? ScreenOneFirstLaunchText.logoLarge
              : ScreenOneFirstLaunchText.logoSmall,
        ),
      ],
    );
  }
}

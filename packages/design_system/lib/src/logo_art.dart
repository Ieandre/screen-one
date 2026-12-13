import 'dart:ui';

import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/svg_path.dart';

/// The drawing of the logo, S¹ then « Screen One », from the brand kit
/// (`design/logo/02-logo/horizontal-fond-sombre.svg`): moved into the box of
/// its ink and rounded to 0.01, so that the logo lines up with what is
/// around it.
abstract final class LogoArt {
  /// The width of the drawing.
  static const width = 916.82;

  /// The height of the drawing: the S, from the top of its curve to the
  /// bottom.
  static const height = 154.33;

  /// The width of the symbol, S¹, alone: to the right of the 1.
  static const symbolWidth = 153.07;

  /// From the left of the drawing to the name.
  static const nameLeft = 214.45;

  /// The S.
  static const sData =
      'M58.19 154.33C94.03 154.33 114.97 136.31 114.97 109.93 '
      'C114.97 83.76 93.12 72.18 70.87 66.85L56.88 63.22 '
      'C44.7 60.2 31.31 55.17 31.31 42.58C31.31 31.21 41.58 22.85 58.49 22.85 '
      'C74.7 22.85 85.57 30.3 86.88 43.09H112.95C112.25 18.02 90.91 0 58.89 0 '
      'C27.48 0 4.13 17.72 4.13 44.19C4.13 65.34 18.93 78.02 43.99 84.46 '
      'L61.01 88.89C77.21 93.12 88.09 98.05 88.09 109.73 '
      'C88.09 122.62 75.7 131.38 57.99 131.38 '
      'C41.07 131.38 27.68 123.72 26.48 107.92H0 '
      'C1.21 137.52 23.26 154.33 58.19 154.33Z';

  /// The name: « Screen One ».
  static const nameData =
      'M253.24 153.56 '
      'C277.13 153.56 291.09 141.55 291.09 123.96 '
      'C291.09 106.51 276.53 98.8 261.7 95.24L252.37 92.82 '
      'C244.25 90.81 235.32 87.45 235.32 79.06 '
      'C235.32 71.48 242.17 65.91 253.44 65.91 '
      'C264.25 65.91 271.49 70.88 272.37 79.4H289.75 '
      'C289.28 62.69 275.05 50.67 253.71 50.67 '
      'C232.77 50.67 217.2 62.49 217.2 80.14 '
      'C217.2 94.23 227.07 102.69 243.78 106.98L255.12 109.94 '
      'C265.92 112.76 273.17 116.04 273.17 123.83 '
      'C273.17 132.42 264.92 138.26 253.11 138.26 '
      'C241.83 138.26 232.9 133.16 232.1 122.62H214.45 '
      'C215.25 142.35 229.95 153.56 253.24 153.56ZM332.41 153.56 '
      'C349.25 153.56 361.74 144.43 364.96 129.47L348.65 126.04 '
      'C346.84 134.16 341.13 139.4 332.54 139.4 '
      'C320.39 139.4 314.35 128.73 314.35 114.84 '
      'C314.35 100.81 320.39 90.2 332.54 90.2 '
      'C341 90.2 346.57 95.24 348.45 103.02L364.76 99.6 '
      'C361.53 84.97 349.12 76.04 332.41 76.04 '
      'C310.53 76.04 296.57 91.55 296.57 114.9 '
      'C296.57 137.99 310.53 153.56 332.41 153.56ZM373.05 152.02H390.5V107.86 '
      'C390.5 98.33 397.68 91.61 407.41 91.61 '
      'C410.5 91.61 414.19 92.08 415.67 92.49V76.45 '
      'C413.99 76.18 411.24 75.98 409.29 75.98 '
      'C400.7 75.98 393.45 80.88 390.77 89.53H389.96V76.98H373.05Z '
      'M453.9 153.56C470.61 153.56 482.29 145.57 485.91 133.43L469.87 130.14 '
      'C467.52 136.51 461.75 139.87 454.1 139.87 '
      'C442.89 139.87 435.31 132.76 434.84 119.4H487.05V113.9 '
      'C487.05 87.59 471.08 76.04 452.76 76.04 '
      'C431.28 76.04 417.45 91.88 417.45 114.97 '
      'C417.45 138.46 431.28 153.56 453.9 153.56ZM434.9 107.52 '
      'C435.71 97.52 442.15 89.73 452.82 89.73 '
      'C463.23 89.73 469.07 96.78 470.07 107.52ZM528.3 153.56 '
      'C545.01 153.56 556.69 145.57 560.31 133.43L544.27 130.14 '
      'C541.92 136.51 536.15 139.87 528.5 139.87 '
      'C517.29 139.87 509.71 132.76 509.24 119.4H561.45V113.9 '
      'C561.45 87.59 545.48 76.04 527.16 76.04 '
      'C505.68 76.04 491.86 91.88 491.86 114.97 '
      'C491.86 138.46 505.68 153.56 528.3 153.56ZM509.31 107.52 '
      'C510.11 97.52 516.55 89.73 527.23 89.73 '
      'C537.63 89.73 543.47 96.78 544.47 107.52ZM587 108.06 '
      'C587 97.18 593.71 90.88 603.04 90.88 '
      'C612.17 90.88 617.67 96.92 617.67 106.98V152.02H635.12V104.3 '
      'C635.12 86.25 624.92 76.04 609.48 76.04 '
      'C598.47 76.04 590.69 81.41 586.26 91.95L586.06 76.98H569.55V152.02H587 '
      'ZM718.15 153.36C744.33 153.36 763.99 134.37 763.99 102.08 '
      'C763.99 69.73 744.33 50.67 718.15 50.67 '
      'C691.91 50.67 672.18 69.73 672.18 102.08 '
      'C672.18 134.3 691.91 153.36 718.15 153.36ZM718.15 137.32 '
      'C701.78 137.32 690.17 124.84 690.17 102.08 '
      'C690.17 79.2 701.78 66.71 718.15 66.71 '
      'C734.39 66.71 745.94 79.13 745.94 102.08 '
      'C745.94 124.9 734.39 137.32 718.15 137.32ZM790.74 108.06 '
      'C790.74 97.18 797.45 90.88 806.78 90.88 '
      'C815.91 90.88 821.41 96.92 821.41 106.98V152.02H838.86V104.3 '
      'C838.86 86.25 828.66 76.04 813.23 76.04 '
      'C802.22 76.04 794.43 81.41 790 91.95L789.8 76.98H773.29V152.02H790.74Z '
      'M883.67 153.56C900.38 153.56 912.06 145.57 915.68 133.43L899.64 130.14 '
      'C897.29 136.51 891.52 139.87 883.87 139.87 '
      'C872.66 139.87 865.08 132.76 864.61 119.4H916.82V113.9 '
      'C916.82 87.59 900.85 76.04 882.53 76.04 '
      'C861.05 76.04 847.23 91.88 847.23 114.97 '
      'C847.23 138.46 861.05 153.56 883.67 153.56ZM864.68 107.52 '
      'C865.48 97.52 871.92 89.73 882.6 89.73 '
      'C893 89.73 898.84 96.78 899.84 107.52Z';

  /// The S and the name.
  static const String lettersData = sData + nameData;

  /// The 1.
  static const oneData =
      'M153.07 0H138.17L121.71 11.78V24.57L139.22 11.98H139.73V75H153.07Z';

  /// [lettersData], as a path.
  static final Path letters = svgPath(lettersData);

  /// [oneData], as a path.
  static final Path one = svgPath(oneData);

  /// [sData], as a path.
  static final Path s = svgPath(sData);

  /// [nameData], as a path.
  static final Path name = svgPath(nameData);
}

/// Paints the logo [height] tall, its top left at the origin of [canvas]:
/// the S and the name in white, the 1 in champagne, in the material of the
/// main button if [material] (the brand guide: from 48 px up).
///
/// At the opening of the app (`LaunchCurtain`), the name comes out from
/// behind the 1: [nameOut] says how far, from 0 to 1, and [nameOpacity] how
/// much it shows. The whole logo shows as much as [opacity] says.
void paintLogo(
  Canvas canvas,
  double height, {
  required bool material,
  double nameOut = 1,
  double nameOpacity = 1,
  double opacity = 1,
}) {
  canvas
    ..save()
    ..scale(height / LogoArt.height);
  final letters = Paint()
    ..color = ScreenOneColors.text.withValues(alpha: opacity);
  if (nameOut >= 1 && nameOpacity >= 1) {
    canvas.drawPath(LogoArt.letters, letters);
  } else {
    canvas.drawPath(LogoArt.s, letters);
    if (nameOut > 0 && nameOpacity > 0) {
      // The name is hidden behind the 1, then slides out from under it.
      canvas
        ..save()
        ..clipRect(
          Rect.fromLTRB(
            _nameHidden,
            -_nameMargin,
            lerpDouble(_nameHidden, LogoArt.width + _nameMargin, nameOut)!,
            LogoArt.height + _nameMargin,
          ),
        )
        ..translate(-_nameShift * (1 - nameOut), 0)
        ..drawPath(
          LogoArt.name,
          Paint()
            ..color = ScreenOneColors.text.withValues(
              alpha: opacity * nameOpacity,
            ),
        )
        ..restore();
    }
  }
  final one = LogoArt.one.getBounds();
  canvas
    ..drawPath(
      LogoArt.one,
      Paint()
        ..color = ScreenOneColors.champagne.withValues(alpha: opacity)
        ..shader = material
            ? Gradient.linear(one.topCenter, one.bottomCenter, const [
                ScreenOneColors.champagneTop,
                ScreenOneColors.champagneBottom,
              ])
            : null,
    )
    ..restore();
}

/// Where the name is hidden, between the 1 and the name, in the units of
/// the drawing.
const double _nameHidden = 170;

/// How far behind its place the name starts, as it comes out.
const double _nameShift = 48;

/// Room left around the name, for its curves.
const double _nameMargin = 10;

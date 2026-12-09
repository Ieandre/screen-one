import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/icons/svg_path.dart';

/// The drawing of an icon of the component board, on a 24 × 24 grid: the
/// path data of its SVG, filled or stroked.
@immutable
final class IconShape {
  /// An icon stroked with lines [stroke] wide, with round ends.
  const new stroked(this._data, {required this.stroke, this.roundJoins = false})
    : filled = false;

  /// An icon filled with its color.
  const new filled(this._data) : filled = true, stroke = 0, roundJoins = false;

  final String _data;

  /// Filled, or drawn with lines.
  final bool filled;

  /// The width of the lines, on the 24 × 24 grid.
  final double stroke;

  /// Lines meet with round corners, rather than sharp ones.
  final bool roundJoins;

  /// The outline, read once.
  Path get path => _paths[this] ??= parseSvgPath(_data);

  static final _paths = Expando<Path>('icon paths');
}

/// The icons of the component board, drawn as on the board.
abstract final class ScreenOneIcons {
  /// Play: « Lecture », « Reprendre ».
  static const play = IconShape.filled(
    'M7 4.5v15a1 1 0 0 0 1.5.86l12.5-7.5a1 1 0 0 0 0-1.72L8.5 3.64 '
    'A1 1 0 0 0 7 4.5z',
  );

  /// Add, to « Ma liste ».
  static const add = IconShape.stroked('M12 5v14M5 12h14', stroke: 2);

  /// Audio and subtitles.
  static const subtitles = IconShape.stroked(
    'M4 5.5h16a1 1 0 0 1 1 1v9.5a1 1 0 0 1-1 1h-9l-4.5 3.5V17H4 '
    'a1 1 0 0 1-1-1V6.5a1 1 0 0 1 1-1z '
    'M7 10h4M13.5 10H17M7 13.5h7',
    stroke: 1.8,
    roundJoins: true,
  );

  /// Search.
  static const search = IconShape.stroked(
    'M10.5 18a7.5 7.5 0 1 0 0-15 7.5 7.5 0 0 0 0 15zM20.5 20.5l-4.6-4.6',
    stroke: 1.9,
  );

  /// Settings.
  static const settings = IconShape.stroked(
    'M12 15.2a3.2 3.2 0 1 0 0-6.4 3.2 3.2 0 0 0 0 6.4z '
    'M19.4 13.5a7.6 7.6 0 0 0 0-3l2-1.6-2-3.4-2.4 1a7.4 7.4 0 0 0-2.6-1.5 '
    'L14 2.5h-4l-.4 2.5A7.4 7.4 0 0 0 7 6.5l-2.4-1-2 3.4 2 1.6a7.6 7.6 0 0 0 '
    '0 3l-2 1.6 2 3.4 2.4-1a7.4 7.4 0 0 0 2.6 1.5l.4 2.5h4l.4-2.5a7.4 7.4 0 '
    '0 0 2.6-1.5l2.4 1 2-3.4z',
    stroke: 1.8,
    roundJoins: true,
  );
}

/// An icon, in the color of the text around it, as SVG's `currentColor`.
class ScreenOneIcon extends StatelessWidget {
  /// Draws [shape], [size] board units wide and high.
  const new(this.shape, {this.size = 30, super.key});

  /// What is drawn.
  final IconShape shape;

  /// Width and height.
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = DefaultTextStyle.of(context).style.color;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _IconPainter(shape, color ?? const Color(0xFF000000)),
      ),
    );
  }
}

class _IconPainter extends CustomPainter {
  new(this.shape, this.color);

  final IconShape shape;
  final Color color;

  static const _grid = 24.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..isAntiAlias = true;
    if (!shape.filled) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = shape.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = shape.roundJoins ? StrokeJoin.round : StrokeJoin.miter;
    }
    canvas
      ..save()
      ..scale(size.width / _grid, size.height / _grid)
      ..drawPath(shape.path, paint)
      ..restore();
  }

  @override
  bool shouldRepaint(_IconPainter oldDelegate) =>
      shape != oldDelegate.shape || color != oldDelegate.color;
}

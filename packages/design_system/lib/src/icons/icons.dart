import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/icons/svg_path.dart';

/// The drawing of an icon of the component board, on a 24 × 24 grid: the
/// path data of its SVG, filled or stroked.
@immutable
final class IconShape {
  /// An icon stroked with lines [stroke] wide, with round ends, and
  /// [marks] over them, in thinner lines: the figures of « 10 » in a circle,
  /// drawn as lines, as the board's bold text.
  const new stroked(
    this._data, {
    required this.stroke,
    this.roundJoins = false,
    this._marks,
  }) : filled = false;

  /// An icon filled with its color.
  const new filled(this._data)
    : filled = true,
      stroke = 0,
      roundJoins = false,
      _marks = null;

  final String _data;
  final String? _marks;

  /// Filled, or drawn with lines.
  final bool filled;

  /// The width of the lines, on the 24 × 24 grid.
  final double stroke;

  /// Lines meet with round corners, rather than sharp ones.
  final bool roundJoins;

  /// The outline, read once.
  Path get path => _paths[this] ??= parseSvgPath(_data);

  /// The width of the lines of the [marks], on the 24 × 24 grid.
  static const markStroke = 1.3;

  /// What is drawn over the lines of a stroked icon, read once; null when
  /// there is nothing.
  Path? get marks => switch (_marks) {
    null => null,
    final marks => _markPaths[this] ??= parseSvgPath(marks),
  };

  static final _paths = Expando<Path>('icon paths');
  static final _markPaths = Expando<Path>('icon marks');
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

  /// A globe: the language of the app.
  static const globe = IconShape.stroked(
    'M21 12a9 9 0 1 1-18 0a9 9 0 1 1 18 0z '
    'M3 12h18M12 3c2.6 2.6 3.8 5.6 3.8 9s-1.2 6.4-3.8 9 '
    'c-2.6-2.6-3.8-5.6-3.8-9S9.4 5.6 12 3z',
    stroke: 1.8,
    roundJoins: true,
  );

  /// Audio and subtitles.
  static const subtitles = IconShape.stroked(
    'M4 5.5h16a1 1 0 0 1 1 1v9.5a1 1 0 0 1-1 1h-9l-4.5 3.5V17H4 '
    'a1 1 0 0 1-1-1V6.5a1 1 0 0 1 1-1z '
    'M7 10h4M13.5 10H17M7 13.5h7',
    stroke: 1.8,
    roundJoins: true,
  );

  /// Further: a setting that opens a panel.
  static const chevron = IconShape.stroked(
    'M9 5l7 7-7 7',
    stroke: 2.2,
    roundJoins: true,
  );

  /// Back: out of the subgroups of a genre.
  static const chevronBack = IconShape.stroked(
    'M15 18l-6-6 6-6',
    stroke: 2.4,
    roundJoins: true,
  );

  /// Above: what lies over the screen, the menu.
  static const chevronUp = IconShape.stroked(
    'M6 15l6-6 6 6',
    stroke: 2,
    roundJoins: true,
  );

  /// Locked: a setting behind the parental code.
  static const lock = IconShape.stroked(
    'M6 11h12v9H6zM8.5 11V8a3.5 3.5 0 0 1 7 0v3',
    stroke: 2,
    roundJoins: true,
  );

  /// The choice made, in a panel.
  static const check = IconShape.stroked(
    'M5 12.5l4.5 4.5L19 7.5',
    stroke: 2.6,
    roundJoins: true,
  );

  /// Erases the last character, on the keyboard of addresses.
  static const backspace = IconShape.stroked(
    'M9 6h11v12H9l-6-6z M12.5 9.5l5 5M17.5 9.5l-5 5',
    stroke: 1.8,
    roundJoins: true,
  );

  /// Capitals, on the keyboard of addresses.
  static const shift = IconShape.stroked(
    'M12 4l7.5 8H15v7H9v-7H4.5z',
    stroke: 1.8,
    roundJoins: true,
  );

  /// A tick: a country shown, the list shown, in a panel of the guide.
  static const tick = IconShape.stroked(
    'M5 12.5l4.5 4.5L19 7.5',
    stroke: 3,
    roundJoins: true,
  );

  /// Ends what is going on: the visit of a country, in the guide.
  static const close = IconShape.stroked('M6 6l12 12M18 6L6 18', stroke: 2.8);

  /// A cross: what failed, in « Vérification ».
  static const cross = IconShape.stroked(
    'M6.5 6.5l11 11M17.5 6.5l-11 11',
    stroke: 2.6,
  );

  /// A channel of « Mes chaînes ».
  static const mine = IconShape.filled(
    'M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1-4.5-4.2 '
    '6.1-.8z',
  );

  /// A channel out of « Mes chaînes »: OK adds it.
  static const notMine = IconShape.stroked(
    'M12 3.2l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17l-5.4 2.9 1.1-6.1-4.5-4.2 '
    '6.1-.8z',
    stroke: 1.8,
    roundJoins: true,
  );

  /// The star of a rating.
  static const star = IconShape.filled(
    'M12 2.6l2.83 5.94 6.52.78-4.81 4.47 1.25 6.45L12 17.07l-5.79 3.17 '
    '1.25-6.45-4.81-4.47 6.52-.78z',
  );

  /// Layers: the versions of a title, on its page.
  static const layers = IconShape.stroked(
    'M12 3.2 2.8 7.8 12 12.4l9.2-4.6L12 3.2z '
    'M2.8 12.1 12 16.7l9.2-4.6 M2.8 16.4 12 21l9.2-4.6',
    stroke: 1.9,
    roundJoins: true,
  );

  /// Three dots: more options, on the page of a title and in the player.
  static const more = IconShape.filled(
    'M7.3 12a1.8 1.8 0 1 1-3.6 0a1.8 1.8 0 1 1 3.6 0z '
    'M13.8 12a1.8 1.8 0 1 1-3.6 0a1.8 1.8 0 1 1 3.6 0z '
    'M20.3 12a1.8 1.8 0 1 1-3.6 0a1.8 1.8 0 1 1 3.6 0z',
  );

  /// Search.
  static const search = IconShape.stroked(
    'M10.5 18a7.5 7.5 0 1 0 0-15 7.5 7.5 0 0 0 0 15zM20.5 20.5l-4.6-4.6',
    stroke: 1.9,
  );

  /// The microphone: the search by voice.
  static const microphone = IconShape.stroked(
    'M12 3a3 3 0 0 0-3 3v5.5a3 3 0 0 0 6 0V6a3 3 0 0 0-3-3z '
    'M5.5 11.5a6.5 6.5 0 0 0 13 0M12 18v3',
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

  /// Pause, in the player.
  static const pause = IconShape.filled(
    'M7.2 4.5h1.6a1.2 1.2 0 0 1 1.2 1.2v12.6a1.2 1.2 0 0 1-1.2 1.2h-1.6 '
    'a1.2 1.2 0 0 1-1.2-1.2V5.7a1.2 1.2 0 0 1 1.2-1.2z '
    'M15.2 4.5h1.6a1.2 1.2 0 0 1 1.2 1.2v12.6a1.2 1.2 0 0 1-1.2 1.2h-1.6 '
    'a1.2 1.2 0 0 1-1.2-1.2V5.7a1.2 1.2 0 0 1 1.2-1.2z',
  );

  /// Back 10 seconds, in the player: « 10 » in an arrow turning back.
  static const back10 = IconShape.stroked(
    'M4.5 12a7.5 7.5 0 1 0 2.2-5.3M4.2 3.8v3.6h3.6',
    stroke: 1.8,
    roundJoins: true,
    marks: 'M9 11.6l1.3-.8v4M13.6 10.8a1.55 2 0 1 1 0 4a1.55 2 0 1 1 0-4z',
  );

  /// Forward 10 seconds, in the player: « 10 » in an arrow turning on.
  static const forward10 = IconShape.stroked(
    'M19.5 12a7.5 7.5 0 1 1-2.2-5.3M19.8 3.8v3.6h-3.6',
    stroke: 1.8,
    roundJoins: true,
    marks: 'M8.6 11.6l1.3-.8v4M13.2 10.8a1.55 2 0 1 1 0 4a1.55 2 0 1 1 0-4z',
  );

  /// Back 5 seconds, to hear again a line: « 5 » in an arrow turning back.
  static const back5 = IconShape.stroked(
    'M4.5 12a7.5 7.5 0 1 0 2.2-5.3M4.2 3.8v3.6h3.6',
    stroke: 1.8,
    roundJoins: true,
    marks:
        'M13.8 10.6h-2.7l-.3 2a2.6 2.6 0 0 1 1.3-.3c1.1 0 1.8.7 1.8 1.4 '
        's-.7 1.5-1.8 1.5c-.7 0-1.3-.3-1.6-.8',
  );

  /// The episodes of the series, stacked.
  static const episodes = IconShape.stroked(
    'M5 8h14a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-8 '
    'a2 2 0 0 1 2-2z M6 5h12M8.5 2.5h7',
    stroke: 1.8,
    roundJoins: true,
  );

  /// The next episode: play, then a bar.
  static const next = IconShape.filled(
    'M5 5.6v12.8a.9.9 0 0 0 1.4.75l9.3-6.4a.9.9 0 0 0 0-1.5L6.4 4.85 '
    'A.9.9 0 0 0 5 5.6z '
    'M18 4.5h.6a1 1 0 0 1 1 1v13a1 1 0 0 1-1 1H18a1 1 0 0 1-1-1v-13 '
    'a1 1 0 0 1 1-1z',
  );

  /// An arrow to the left: the subtitles shown earlier.
  static const arrowBack = IconShape.stroked(
    'M19 12H5M11 6l-6 6 6 6',
    stroke: 2.4,
    roundJoins: true,
  );

  /// An arrow to the right: the subtitles shown later.
  static const arrowForward = IconShape.stroked(
    'M5 12h14M13 6l6 6-6 6',
    stroke: 2.4,
    roundJoins: true,
  );

  /// The sound, on a computer: a speaker and its waves.
  static const volume = IconShape.stroked(
    'M4 9.5v5h3.5L12 18.5v-13L7.5 9.5H4z '
    'M15.5 9a4.2 4.2 0 0 1 0 6M18 6.5a7.8 7.8 0 0 1 0 11',
    stroke: 1.8,
    roundJoins: true,
  );

  /// No sound: a speaker and a cross.
  static const muted = IconShape.stroked(
    'M4 9.5v5h3.5L12 18.5v-13L7.5 9.5H4z M15.5 9.5l5 5M20.5 9.5l-5 5',
    stroke: 1.8,
    roundJoins: true,
  );

  /// To the full screen: four corners, outwards.
  static const fullScreen = IconShape.stroked(
    'M4 9V4h5M15 4h5v5M20 15v5h-5M9 20H4v-5',
    stroke: 1.8,
    roundJoins: true,
  );

  /// Out of the full screen: four corners, inwards.
  static const windowed = IconShape.stroked(
    'M9 4v5H4M20 9h-5V4M15 20v-5h5M4 15h5v5',
    stroke: 1.8,
    roundJoins: true,
  );

  /// The channels, in the mini-guide: a list.
  static const channels = IconShape.stroked(
    'M4 6.5h2M4 12h2M4 17.5h2M9.5 6.5H20M9.5 12H20M9.5 17.5H20',
    stroke: 2,
    roundJoins: true,
  );
}

/// An icon, in the color of the text around it, as SVG's `currentColor`.
class ScreenOneIcon extends StatelessWidget {
  /// Draws [shape], [size] board units wide and high, in [color] if given.
  const new(this.shape, {this.size = 30, this.color, super.key});

  /// What is drawn.
  final IconShape shape;

  /// Width and height.
  final double size;

  /// Its color, if not that of the text around it.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? DefaultTextStyle.of(context).style.color;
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
      ..drawPath(shape.path, paint);
    if (shape.marks case final marks?) {
      canvas.drawPath(
        marks,
        Paint()
          ..color = color
          ..isAntiAlias = true
          ..style = PaintingStyle.stroke
          ..strokeWidth = IconShape.markStroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_IconPainter oldDelegate) =>
      shape != oldDelegate.shape || color != oldDelegate.color;
}

import 'dart:ui';

/// Reads the path data of an SVG `<path d="…">`, as the icons of the
/// component board are written, into a [Path].
///
/// Every command of SVG 1.1 is read, in absolute and relative form: moves,
/// lines, cubic and quadratic curves (with their smooth forms) and arcs.
/// Throws a [FormatException] on anything else.
Path parseSvgPath(String data) => _SvgPathReader(data).read();

class _SvgPathReader {
  new(this._data);

  final String _data;
  var _at = 0;
  final _path = Path();
  Offset _current = Offset.zero;
  Offset _start = Offset.zero;

  /// The second control point of the last cubic curve, or the control point
  /// of the last quadratic curve: smooth curves mirror it.
  Offset? _lastCubic;
  Offset? _lastQuadratic;

  Path read() {
    String? command;
    while (true) {
      _skipSeparators();
      if (_at >= _data.length) break;
      final char = _data[_at];
      if (_commands.contains(char)) {
        command = char;
        _at++;
      } else if (command == null || command == 'z' || command == 'Z') {
        throw FormatException('Expected a command', _data, _at);
      }
      command = _apply(command);
    }
    return _path;
  }

  /// Applies [command] once, and gives the command that numbers following
  /// it, without a letter, repeat.
  String _apply(String command) {
    final relative = command == command.toLowerCase();
    final origin = relative ? _current : Offset.zero;
    var cubic = false;
    var quadratic = false;
    var next = command;
    switch (command.toLowerCase()) {
      case 'm':
        _current = origin + _point();
        _start = _current;
        _path.moveTo(_current.dx, _current.dy);
        // Pairs after a move are lines.
        next = relative ? 'l' : 'L';
      case 'l':
        _lineTo(origin + _point());
      case 'h':
        final x = _number() + (relative ? _current.dx : 0);
        _lineTo(Offset(x, _current.dy));
      case 'v':
        final y = _number() + (relative ? _current.dy : 0);
        _lineTo(Offset(_current.dx, y));
      case 'c':
        final first = origin + _point();
        final second = origin + _point();
        _cubicTo(first, second, origin + _point());
        cubic = true;
      case 's':
        final first = _mirror(_lastCubic);
        final second = origin + _point();
        _cubicTo(first, second, origin + _point());
        cubic = true;
      case 'q':
        final control = origin + _point();
        _quadraticTo(control, origin + _point());
        quadratic = true;
      case 't':
        _quadraticTo(_mirror(_lastQuadratic), origin + _point());
        quadratic = true;
      case 'a':
        final radius = Radius.elliptical(_number().abs(), _number().abs());
        final rotation = _number();
        final largeArc = _flag();
        final clockwise = _flag();
        final end = origin + _point();
        _path.arcToPoint(
          end,
          radius: radius,
          rotation: rotation,
          largeArc: largeArc,
          clockwise: clockwise,
        );
        _current = end;
      default: // z
        _path.close();
        _current = _start;
    }
    if (!cubic) _lastCubic = null;
    if (!quadratic) _lastQuadratic = null;
    return next;
  }

  void _lineTo(Offset point) {
    _path.lineTo(point.dx, point.dy);
    _current = point;
  }

  void _cubicTo(Offset first, Offset second, Offset end) {
    _path.cubicTo(first.dx, first.dy, second.dx, second.dy, end.dx, end.dy);
    _lastCubic = second;
    _current = end;
  }

  void _quadraticTo(Offset control, Offset end) {
    _path.quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
    _lastQuadratic = control;
    _current = end;
  }

  /// The reflection of [control] about the current point, or the current
  /// point if the last segment was not a curve of the same kind.
  Offset _mirror(Offset? control) =>
      control == null ? _current : _current * 2 - control;

  Offset _point() => Offset(_number(), _number());

  double _number() {
    _skipSeparators();
    final match = _numberPattern.matchAsPrefix(_data, _at);
    if (match == null) throw FormatException('Expected a number', _data, _at);
    _at = match.end;
    return double.parse(match[0]!);
  }

  /// A flag of an arc: one digit, which may touch the next number.
  bool _flag() {
    _skipSeparators();
    if (_at < _data.length) {
      final char = _data[_at];
      if (char == '0' || char == '1') {
        _at++;
        return char == '1';
      }
    }
    throw FormatException('Expected a flag', _data, _at);
  }

  void _skipSeparators() {
    while (_at < _data.length && _separators.contains(_data[_at])) {
      _at++;
    }
  }

  static const _commands = 'MmLlHhVvCcSsQqTtAaZz';
  static const _separators = ' \t\n\r,';
  static final _numberPattern = RegExp(
    r'[+-]?(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?',
  );
}

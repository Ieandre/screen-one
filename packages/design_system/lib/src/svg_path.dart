import 'dart:ui';

/// Builds a [Path] from SVG path data, as the brand kit (`design/logo/`)
/// writes it: absolute commands only, `M`, `L`, `H`, `V`, `C` and `Z`.
///
/// Anything else throws a [FormatException]: a drawing exported with other
/// commands fails the tests instead of being drawn wrong.
Path svgPath(String data) {
  final tokens = _token.allMatches(data).map((m) => m[0]!).toList();
  final path = Path();
  var index = 0;
  var command = '';
  var x = 0.0;
  var y = 0.0;

  double number() {
    if (index >= tokens.length) {
      throw FormatException('A number is missing', data);
    }
    return double.parse(tokens[index++]);
  }

  while (index < tokens.length) {
    final token = tokens[index];
    if (_letter.hasMatch(token)) {
      if (!_commands.contains(token)) {
        throw FormatException('Unsupported path command', token);
      }
      command = token;
      index++;
      if (command == 'Z') path.close();
      continue;
    }
    switch (command) {
      case 'M':
        x = number();
        y = number();
        path.moveTo(x, y);
        // Numbers after a move are lines, as in SVG.
        command = 'L';
      case 'L':
        x = number();
        y = number();
        path.lineTo(x, y);
      case 'H':
        x = number();
        path.lineTo(x, y);
      case 'V':
        y = number();
        path.lineTo(x, y);
      case 'C':
        final x1 = number();
        final y1 = number();
        final x2 = number();
        final y2 = number();
        x = number();
        y = number();
        path.cubicTo(x1, y1, x2, y2, x, y);
      default:
        // A number before any command, or after Z.
        throw FormatException('A number has no command', token);
    }
  }
  return path;
}

final _token = RegExp(r'[A-Za-z]|-?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?');
final _letter = RegExp('^[A-Za-z]');
const _commands = {'M', 'L', 'H', 'V', 'C', 'Z'};

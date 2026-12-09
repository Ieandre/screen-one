/// Fails when the line coverage of an LCOV report is below a minimum.
///
/// Usage: `dart run tool/check_coverage.dart <lcov.info> <minimum percent>`
library;

import 'dart:io';

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln(
      'Usage: dart run tool/check_coverage.dart <lcov.info> <minimum percent>',
    );
    exitCode = 64;
    return;
  }
  final minimum = double.parse(args[1]);
  var found = 0;
  var hit = 0;
  for (final line in File(args[0]).readAsLinesSync()) {
    if (line.startsWith('LF:')) {
      found += int.parse(line.substring(3));
    } else if (line.startsWith('LH:')) {
      hit += int.parse(line.substring(3));
    }
  }
  final percent = found == 0 ? 100.0 : hit * 100 / found;
  stdout.writeln(
    'Line coverage: ${percent.toStringAsFixed(1)} % '
    '($hit of $found lines), minimum ${minimum.toStringAsFixed(0)} %',
  );
  if (percent < minimum) exitCode = 1;
}

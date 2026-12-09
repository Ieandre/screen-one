/// Fails when the line coverage of an LCOV report is below a minimum.
///
/// Only the files of the package are counted, read from the `lib` folder next
/// to the report's `coverage` folder: the report of a workspace package also
/// lists the other packages it uses. Generated files (`*.freezed.dart`,
/// `*.g.dart`) are not counted either: a tool writes them, not us.
///
/// Usage, from the repository root:
/// `dart run tool/check_coverage.dart <package>/coverage/lcov.info <min %>`
library;

import 'dart:io';

const _generated = ['.freezed.dart', '.g.dart'];

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln(
      'Usage: dart run tool/check_coverage.dart '
      '<package>/coverage/lcov.info <minimum percent>',
    );
    exitCode = 64;
    return;
  }
  final minimum = double.parse(args[1]);
  final report = File(args[0]).absolute;
  final lib = _comparable(report.uri.resolve('../lib/').toFilePath());
  var found = 0;
  var hit = 0;
  var counted = false;
  for (final line in report.readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      final file = _comparable(line.substring(3));
      counted = file.startsWith(lib) && !_generated.any(file.endsWith);
    } else if (!counted) {
      continue;
    } else if (line.startsWith('LF:')) {
      found += int.parse(line.substring(3));
    } else if (line.startsWith('LH:')) {
      hit += int.parse(line.substring(3));
    }
  }
  if (found == 0) {
    // A report that counts nothing proves nothing: the path is likely wrong.
    stderr.writeln('No line of $lib in ${report.path}.');
    exitCode = 1;
    return;
  }
  final percent = hit * 100 / found;
  stdout.writeln(
    'Line coverage: ${percent.toStringAsFixed(1)} % '
    '($hit of $found lines), minimum ${minimum.toStringAsFixed(0)} %',
  );
  if (percent < minimum) exitCode = 1;
}

/// One separator between folders, as `packages/core/` + `/coverage` gives
/// two; and on Windows, case and the kind of separator do not matter.
String _comparable(String path) {
  final single = path.replaceAll(
    RegExp(Platform.isWindows ? r'[\\/]+' : '/+'),
    '/',
  );
  return Platform.isWindows ? single.toLowerCase() : single;
}

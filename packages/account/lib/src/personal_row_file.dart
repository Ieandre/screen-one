import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:cryptography/cryptography.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// The version of what [encodeRows] writes: to raise when a part gains a
/// value, so that an older app does not write over it.
const _format = 1;

/// [rows] as the account holds them: compressed. Away from the interface: a
/// profile may have watched thousands of episodes.
Future<List<int>> encodeRows(List<PersonalRow> rows) =>
    Isolate.run(() => gzip.encode(utf8.encode(_textOf(rows))));

/// The rows of [part] that [encodeRows] wrote.
///
/// Throws a [FormatException] when they cannot be read, or come from a later
/// version of the app: writing over them would lose what it added.
Future<List<PersonalRow>> decodeRows(PersonalPart part, List<int> file) =>
    Isolate.run(() => _decode(part, file));

/// What tells the rows of each part from others, whatever their order.
Future<Map<PersonalPart, String>> digestsOf(
  Map<PersonalPart, List<PersonalRow>> parts,
) => Isolate.run(
  () async => {
    for (final MapEntry(key: part, value: rows) in parts.entries)
      part: base64.encode(
        (await Sha256().hash(utf8.encode(_textOf(rows)))).bytes,
      ),
  },
);

String _textOf(List<PersonalRow> rows) {
  final lines = [
    for (final row in rows)
      (
        jsonEncode(row.key),
        jsonEncode({'k': row.key, 'v': row.values, 'm': row.modifiedAt}),
      ),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  final all = lines.map((line) => line.$2).join(',');
  return '{"format":$_format,"rows":[$all]}';
}

List<PersonalRow> _decode(PersonalPart part, List<int> file) {
  final json = jsonDecode(utf8.decode(gzip.decode(file))) as Object?;
  if (json case {'format': _format, 'rows': final List<Object?> rows}) {
    return [
      for (final row in rows)
        if (row case {
          'k': final List<Object?> key,
          'v': final Map<String, Object?> values,
          'm': final int modifiedAt,
        })
          PersonalRow(
            part: part,
            key: [for (final it in key) ?it],
            values: values,
            modifiedAt: modifiedAt,
          )
        else
          throw const FormatException('Not a row'),
    ];
  }
  throw const FormatException('Not rows of this version');
}

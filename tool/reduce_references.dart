// Reduces the iptv-org database of channels (public domain, Unlicense) to
// what the sorting reads, compressed, for the app to carry (DECISIONS.md,
// point 9).
//
// Usage, from the root of the repository:
//   dart run tool/reduce_references.dart <channels.json> <channels.json.gz>
//
// <channels.json> is https://iptv-org.github.io/api/channels.json, saved.
import 'dart:convert';
import 'dart:io';

/// The fields the sorting reads (`ReferenceChannel.fromJson`).
const _fields = ['id', 'name', 'alt_names', 'country', 'categories'];

void main(List<String> arguments) {
  if (arguments.length != 2) {
    stderr.writeln(
      'Usage: dart run tool/reduce_references.dart '
      '<channels.json> <channels.json.gz>',
    );
    exitCode = 64;
    return;
  }
  final all = jsonDecode(File(arguments[0]).readAsStringSync());
  if (all is! List<Object?>) {
    stderr.writeln('Not a list of channels.');
    exitCode = 65;
    return;
  }
  final kept = [
    for (final channel in all)
      if (channel case {'id': String _, 'name': String _})
        {
          for (final field in _fields)
            if (channel[field] case final value?
                when value is! List || value.isNotEmpty)
              field: value,
        },
  ];
  final json = utf8.encode(jsonEncode(kept));
  final compressed = GZipCodec(level: ZLibOption.maxLevel).encode(json);
  File(arguments[1])
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(compressed);
  stdout.writeln(
    '${kept.length} channels: ${json.length ~/ 1024} KB, '
    '${compressed.length ~/ 1024} KB compressed.',
  );
}

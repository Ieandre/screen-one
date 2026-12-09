import 'dart:convert';
import 'dart:typed_data';

import 'package:screen_one_sources/screen_one_sources.dart';
import 'package:test/test.dart';

/// Splits [text] sent in chunks of [chunkSize] bytes.
List<Map<String, Object?>> split(String text, {int? chunkSize}) {
  final bytes = utf8.encode(text);
  final size = chunkSize ?? bytes.length;
  final splitter = JsonObjectSplitter();
  final items = <Map<String, Object?>>[];
  for (var i = 0; i < bytes.length; i += size) {
    final end = i + size < bytes.length ? i + size : bytes.length;
    items.addAll(splitter.add(Uint8List.sublistView(bytes, i, end)));
  }
  splitter.close();
  return items;
}

void main() {
  const list =
      '[{"id":1,"name":"TF1 {HD}"},'
      r' {"id":2,"name":"Say \"hi\" ]}","tags":["a",{"b":[1]}]},'
      r' {"id":3,"name":"Arte \\"}]';
  final expected = [
    {'id': 1, 'name': 'TF1 {HD}'},
    {
      'id': 2,
      'name': 'Say "hi" ]}',
      'tags': [
        'a',
        {
          'b': [1],
        },
      ],
    },
    {'id': 3, 'name': r'Arte \'},
  ];

  test('splits an array into its objects', () {
    expect(split(list), expected);
  });

  test('gives the same objects whatever the chunk size', () {
    for (var size = 1; size <= 12; size++) {
      expect(split(list, chunkSize: size), expected, reason: 'size $size');
    }
  });

  test('copes with a caller that reuses the memory of its chunks', () {
    final bytes = utf8.encode(list);
    final buffer = Uint8List(5);
    final splitter = JsonObjectSplitter();
    final items = <Map<String, Object?>>[];
    for (var i = 0; i < bytes.length; i += buffer.length) {
      final end = i + buffer.length < bytes.length
          ? i + buffer.length
          : bytes.length;
      buffer.setRange(0, end - i, bytes, i);
      items.addAll(splitter.add(Uint8List.sublistView(buffer, 0, end - i)));
    }
    splitter.close();

    expect(items, expected);
    expect(splitter.skipped, 0);
  });

  test('keeps accents split across two chunks', () {
    expect(split('[{"name":"Télé Évasion"}]', chunkSize: 1), [
      {'name': 'Télé Évasion'},
    ]);
  });

  test('splits an object whose values are objects', () {
    expect(split('{"10":{"id":10},"11":{"id":11}}'), [
      {'id': 10},
      {'id': 11},
    ]);
  });

  test('accepts a byte order mark and whitespace before the data', () {
    final bytes = [0xEF, 0xBB, 0xBF, ...utf8.encode('\n [{"id":1}]')];
    final splitter = JsonObjectSplitter();

    expect(splitter.add(Uint8List.fromList(bytes)), [
      {'id': 1},
    ]);
  });

  test('ignores items that are not objects', () {
    expect(split('[1,"two",[3],null,{"id":4}]'), [
      {'id': 4},
    ]);
  });

  test('skips and counts an object that is not valid JSON', () {
    final splitter = JsonObjectSplitter();
    final items = splitter.add(
      Uint8List.fromList(utf8.encode('[{"id":1},{"id":tru},{"id":3}]')),
    );

    expect(items, [
      {'id': 1},
      {'id': 3},
    ]);
    expect(splitter.skipped, 1);
  });

  test('reads empty data and an empty array as no objects', () {
    expect(split(''), isEmpty);
    expect(split('[]'), isEmpty);
  });

  test('refuses data that is not JSON', () {
    expect(
      () => split('<html>Forbidden</html>'),
      throwsA(isA<FormatException>()),
    );
  });

  test('refuses truncated data', () {
    expect(() => split('[{"id":1},{"id":'), throwsA(isA<FormatException>()));
  });

  test('refuses unbalanced data', () {
    expect(() => split('[{"id":1}]]'), throwsA(isA<FormatException>()));
  });
}

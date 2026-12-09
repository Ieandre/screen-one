import 'dart:convert';
import 'dart:typed_data';

const _quote = 0x22;
const _backslash = 0x5C;
const _openBrace = 0x7B;
const _closeBrace = 0x7D;
const _openBracket = 0x5B;
const _closeBracket = 0x5D;

/// Bytes that may come before the JSON value: whitespace and the UTF-8 BOM.
const _leading = {0x20, 0x09, 0x0A, 0x0D, 0xEF, 0xBB, 0xBF};

/// Splits a JSON array of objects, received in chunks, into its objects, one
/// at a time.
///
/// The whole array is never held in memory: a provider's movie list can
/// weigh 70 MB (DECISIONS.md, point 9, memory budget). Only the object being
/// received is kept, then decoded alone.
///
/// A top-level object whose values are objects (`{"1": {…}, "2": {…}}`, sent
/// by some servers instead of an array) is split the same way. Items that are
/// not objects are ignored; objects that are not valid JSON are counted in
/// [skipped].
final class JsonObjectSplitter {
  final Converter<List<int>, Object?> _decoder = const Utf8Decoder(
    allowMalformed: true,
  ).fuse(const JsonDecoder());

  /// The start of the object being received, copied: the caller may reuse
  /// the memory of a chunk once [add] returns.
  final _pending = BytesBuilder();

  var _started = false;
  var _depth = 0;
  var _inString = false;
  var _escaped = false;
  var _inItem = false;

  /// Number of objects that could not be decoded.
  int get skipped => _skipped;
  var _skipped = 0;

  /// Returns the objects completed by [chunk], in order.
  ///
  /// Throws a [FormatException] when the data is not a JSON array or object.
  List<Map<String, Object?>> add(Uint8List chunk) {
    final items = <Map<String, Object?>>[];
    var start = 0;
    for (var i = 0; i < chunk.length; i++) {
      final byte = chunk[i];
      if (_inString) {
        if (_escaped) {
          _escaped = false;
        } else if (byte == _backslash) {
          _escaped = true;
        } else if (byte == _quote) {
          _inString = false;
        }
        continue;
      }
      if (!_started) {
        if (_leading.contains(byte)) continue;
        if (byte != _openBracket && byte != _openBrace) {
          throw const FormatException('Not a JSON array or object.');
        }
        _started = true;
      }
      switch (byte) {
        case _quote:
          _inString = true;
        case _openBrace || _openBracket:
          _depth++;
          if (_depth == 2 && byte == _openBrace) {
            _inItem = true;
            start = i;
          }
        case _closeBrace || _closeBracket:
          if (_depth == 2 && _inItem) {
            _inItem = false;
            final item = _decode(_itemBytes(chunk, start, i + 1));
            if (item != null) items.add(item);
          }
          _depth--;
          if (_depth < 0) throw const FormatException('Unbalanced JSON.');
      }
    }
    if (_inItem) _pending.add(Uint8List.sublistView(chunk, start));
    return items;
  }

  /// Checks that the data ended with a complete JSON value. Empty data counts
  /// as an empty list.
  void close() {
    if (_started && (_depth != 0 || _inString)) {
      throw const FormatException('Truncated JSON.');
    }
  }

  Uint8List _itemBytes(Uint8List chunk, int start, int end) {
    final tail = Uint8List.sublistView(chunk, start, end);
    if (_pending.isEmpty) return tail;
    _pending.add(tail);
    return _pending.takeBytes();
  }

  Map<String, Object?>? _decode(Uint8List bytes) {
    try {
      final value = _decoder.convert(bytes);
      if (value is Map<String, Object?>) return value;
    } on FormatException {
      // Counted below: one broken entry must not stop a 160,000-entry list.
    }
    _skipped++;
    return null;
  }
}

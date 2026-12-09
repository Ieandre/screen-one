// Tolerant readers for Xtream Codes JSON: the same field comes as a number on
// one server and as a string on another, sometimes empty or "null".

/// Reads an integer written as a number or as a string.
int? readInt(Object? value) => switch (value) {
  int() => value,
  double() when value.isFinite => value.toInt(),
  String() => int.tryParse(value.trim()),
  _ => null,
};

/// Reads a decimal number written as a number or as a string, with a point
/// or a comma.
double? readDouble(Object? value) {
  final number = switch (value) {
    num() => value.toDouble(),
    String() => double.tryParse(value.trim().replaceAll(',', '.')),
    _ => null,
  };
  return number != null && number.isFinite ? number : null;
}

/// Reads a non-empty text, trimmed. Numbers are read as text.
String? readString(Object? value) {
  final text = switch (value) {
    String() => value.trim(),
    num() => '$value',
    _ => null,
  };
  return text == null || text.isEmpty || text == 'null' ? null : text;
}

/// Reads a time written as seconds since 1970, in UTC.
DateTime? readEpochSeconds(Object? value) {
  final seconds = readInt(value);
  if (seconds == null || seconds <= 0) return null;
  return DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
}

final _datePattern = RegExp(r'^(\d{4})(?:-(\d{1,2})(?:-(\d{1,2}))?)?');

/// Reads a date written `2024-05-17`, `2024-05` or `2024`, in UTC.
DateTime? readDate(Object? value) {
  final match = _datePattern.firstMatch(readString(value) ?? '');
  if (match == null) return null;
  final year = int.parse(match[1]!);
  final month = int.tryParse(match[2] ?? '') ?? 1;
  final day = int.tryParse(match[3] ?? '') ?? 1;
  if (year < 1800 || month < 1 || month > 12 || day < 1 || day > 31) {
    return null;
  }
  return DateTime.utc(year, month, day);
}

/// Reads an `http` or `https` address, such as a logo or a poster.
Uri? readWebUri(Object? value) {
  final text = readString(value);
  if (text == null) return null;
  final uri = Uri.tryParse(text);
  if (uri == null ||
      !(uri.isScheme('http') || uri.isScheme('https')) ||
      uri.host.isEmpty) {
    return null;
  }
  return uri;
}

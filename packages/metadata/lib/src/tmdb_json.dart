// Readers for the JSON of TMDB. Its fields are well typed, but any of them
// may be missing or null: each reader gives null (or nothing) rather than
// failing, and the callers decide which fields are required.

/// Reads a whole number.
int? readInt(Object? value) => switch (value) {
  int() => value,
  double() when value.isFinite && value == value.truncateToDouble() =>
    value.toInt(),
  _ => null,
};

/// Reads a decimal number.
double? readDouble(Object? value) =>
    value is num && value.isFinite ? value.toDouble() : null;

/// Reads a non-empty text, trimmed.
String? readText(Object? value) {
  if (value is! String) return null;
  final text = value.trim();
  return text.isEmpty ? null : text;
}

final _date = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// Reads a date written `2026-07-15`, in UTC.
DateTime? readDate(Object? value) {
  final match = _date.firstMatch(readText(value) ?? '');
  if (match == null) return null;
  final [year, month, day] = [
    for (var group = 1; group <= 3; group++) int.parse(match[group]!),
  ];
  final date = DateTime.utc(year, month, day);
  // DateTime.utc moves 2026-02-30 to March: such a date is not one.
  return date.month == month && date.day == day ? date : null;
}

/// Reads a length written in minutes. Zero means "unknown" at TMDB.
Duration? readMinutes(Object? value) {
  final minutes = readInt(value);
  return minutes != null && minutes > 0 ? Duration(minutes: minutes) : null;
}

/// Reads a JSON object; an empty one when [value] is not an object.
Map<String, Object?> readObject(Object? value) =>
    value is Map<String, Object?> ? value : const {};

/// Reads the JSON objects of a list, leaving out what is not an object; an
/// empty list when [value] is not a list.
List<Map<String, Object?>> readObjects(Object? value) =>
    value is List ? value.whereType<Map<String, Object?>>().toList() : const [];

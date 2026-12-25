// Reading a playlist character by character: once compiled, Dart interprets
// regular expressions, too slow for the 400,000 entries of a big playlist.

/// The code unit of a double quote.
const doubleQuote = 0x22;

/// The code unit of a single quote.
const singleQuote = 0x27;

/// The code unit of a comma.
const comma = 0x2c;

/// The code unit of an equals sign.
const equalsSign = 0x3d;

/// Whether [unit] is a space, a tab or a line end.
bool isSpace(int unit) =>
    unit == 0x20 || (unit >= 0x09 && unit <= 0x0d) || unit == 0xa0;

/// Whether [unit] is a digit.
bool isDigit(int unit) => unit >= 0x30 && unit <= 0x39;

/// Whether [unit] is a letter without an accent.
bool isLetter(int unit) =>
    (unit >= 0x41 && unit <= 0x5a) || (unit >= 0x61 && unit <= 0x7a);

/// Whether [unit] can be in the name of an attribute.
bool isNameUnit(int unit) =>
    isLetter(unit) || isDigit(unit) || unit == 0x5f || unit == 0x2d;

/// [text] without the characters of [first] at its start, nor those of [last]
/// at its end.
String stripUnits(
  String text, {
  required Set<int> first,
  required Set<int> last,
}) {
  var start = 0;
  var end = text.length;
  while (start < end && first.contains(text.codeUnitAt(start))) {
    start++;
  }
  while (end > start && last.contains(text.codeUnitAt(end - 1))) {
    end--;
  }
  return text.substring(start, end);
}

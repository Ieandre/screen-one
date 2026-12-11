import 'package:screen_one_metadata/src/tmdb_json.dart';
import 'package:test/test.dart';

void main() {
  test('whole numbers', () {
    expect(readInt(42), 42);
    expect(readInt(42.0), 42);
    expect(readInt(4.5), isNull);
    expect(readInt(double.infinity), isNull);
    expect(readInt('42'), isNull);
    expect(readInt(null), isNull);
  });

  test('decimal numbers', () {
    expect(readDouble(7.4), 7.4);
    expect(readDouble(7), 7.0);
    expect(readDouble(double.nan), isNull);
    expect(readDouble('7.4'), isNull);
  });

  test('texts, trimmed, never empty', () {
    expect(readText(' Brume '), 'Brume');
    expect(readText('  '), isNull);
    expect(readText(3), isNull);
  });

  test('dates, in UTC', () {
    expect(readDate('2026-07-15'), DateTime.utc(2026, 7, 15));
    expect(readDate(' 2024-02-29 '), DateTime.utc(2024, 2, 29));
    for (final value in ['', '2026', '2026-07', '15/07/2026', '2026-02-30']) {
      expect(readDate(value), isNull, reason: value);
    }
    expect(readDate(null), isNull);
  });

  test('lengths in minutes, zero meaning unknown', () {
    expect(readMinutes(52), const Duration(minutes: 52));
    expect(readMinutes(0), isNull);
    expect(readMinutes(-3), isNull);
    expect(readMinutes(null), isNull);
  });

  test('objects and lists of objects', () {
    expect(readObject({'a': 1}), {'a': 1});
    expect(readObject([1]), isEmpty);
    expect(
      readObjects([
        {'a': 1},
        'b',
        null,
      ]),
      [
        {'a': 1},
      ],
    );
    expect(readObjects({'a': 1}), isEmpty);
  });
}

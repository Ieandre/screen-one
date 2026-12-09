import 'package:screen_one_sources/src/xtream/xtream_values.dart';
import 'package:test/test.dart';

void main() {
  test('readInt reads numbers and numeric texts', () {
    expect(readInt(42), 42);
    expect(readInt(42.9), 42);
    expect(readInt(' 42 '), 42);
    expect(readInt('4.2'), isNull);
    expect(readInt(double.nan), isNull);
    expect(readInt(null), isNull);
    expect(readInt(true), isNull);
  });

  test('readDouble reads points, commas and numbers', () {
    expect(readDouble(7), 7.0);
    expect(readDouble('7.5'), 7.5);
    expect(readDouble('7,5'), 7.5);
    expect(readDouble('N/A'), isNull);
    expect(readDouble(double.infinity), isNull);
    expect(readDouble(<int>[]), isNull);
  });

  test('readString trims and refuses empty values', () {
    expect(readString(' TF1 '), 'TF1');
    expect(readString(12), '12');
    expect(readString(''), isNull);
    expect(readString('null'), isNull);
    expect(readString(null), isNull);
    expect(readString(<String, Object?>{}), isNull);
  });

  test('readEpochSeconds reads seconds since 1970 in UTC', () {
    expect(readEpochSeconds('1767225600'), DateTime.utc(2026));
    expect(readEpochSeconds(1767225600), DateTime.utc(2026));
    expect(readEpochSeconds('0'), isNull);
    expect(readEpochSeconds(''), isNull);
  });

  test('readDate reads full and partial dates', () {
    expect(readDate('2024-05-17'), DateTime.utc(2024, 5, 17));
    expect(readDate('2024-05'), DateTime.utc(2024, 5));
    expect(readDate('2024'), DateTime.utc(2024));
    expect(readDate('2024-13-01'), isNull);
    expect(readDate('1200-01-01'), isNull);
    expect(readDate('May 2024'), isNull);
    expect(readDate(null), isNull);
  });

  test('readWebUri keeps http and https addresses only', () {
    expect(
      readWebUri('https://img.example.net/a.png'),
      Uri.parse('https://img.example.net/a.png'),
    );
    expect(readWebUri('/a.png'), isNull);
    expect(readWebUri('data:image/png;base64,AAAA'), isNull);
    expect(readWebUri('http://'), isNull);
    expect(readWebUri('http://[broken'), isNull);
    expect(readWebUri(''), isNull);
  });
}

import 'package:screen_one_database/src/catalog/search_text.dart';
import 'package:test/test.dart';

void main() {
  test('every word must appear; the last one may be incomplete', () {
    expect(searchQuery('spider man'), (match: '"spider" "man"*', ranked: true));
  });

  test('keeps only letters and digits, whatever the script', () {
    expect(searchQuery('  Élève, modèle!  '), (
      match: '"Élève" "modèle"*',
      ranked: true,
    ));
    expect(searchQuery('24h-chrono'), (match: '"24h" "chrono"*', ranked: true));
    expect(searchQuery('東京'), (match: '"東京"*', ranked: false));
  });

  test('leaves no way to write FTS5 syntax', () {
    final query = searchQuery('"a" OR b* NOT (c) ^d:e')!;

    expect(query.match, '"a" "OR" "b" "NOT" "c" "d" "e"*');
  });

  test('ranks only when the words tell enough', () {
    expect(searchQuery('t')!.ranked, isFalse);
    expect(searchQuery('th')!.ranked, isFalse);
    expect(searchQuery('the')!.ranked, isTrue);
    expect(searchQuery('t f')!.ranked, isTrue);
  });

  test('gives nothing for a text without words', () {
    for (final text in ['', '   ', '-+*"', '()']) {
      expect(searchQuery(text), isNull, reason: text);
    }
  });
}

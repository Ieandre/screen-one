import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/live/state/guide_panels.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';

/// Names as the panel shows them.
const _names = {
  'FR': 'France',
  'INT': 'International',
  'BE': 'Belgique',
  'BR': 'Brésil',
  'US': 'États-Unis',
  'ES': 'Espagne',
  'ZZ': 'Brésil',
};

String _nameOf(String code) => _names[code] ?? code;

void main() {
  const counts = {
    'US': 6110,
    'BR': 229,
    'FR': 919,
    'ES': 300,
    'INT': 40,
    'BE': 244,
    'ZZ': 1,
  };

  List<String> codes(List<CountryRow> rows) => [
    for (final row in rows) row.code,
  ];

  test('lists the countries shown first, in their order, then the others by '
      'name, accents ignored', () {
    final rows = countryRowsOf(
      counts,
      shown: ['FR', 'INT'],
      visit: 'BR',
      nameOf: _nameOf,
    );

    expect(codes(rows), ['FR', 'INT', 'BE', 'BR', 'ZZ', 'ES', 'US']);
    expect(rows.first, (
      code: 'FR',
      continent: Continent.europe,
      channels: 919,
      shown: true,
      visited: false,
    ));
    expect(rows[3], (
      code: 'BR',
      continent: Continent.americas,
      channels: 229,
      shown: false,
      visited: true,
    ));
    expect(rows[4].continent, isNull);
    expect(codes(countryRowsOf(const {}, shown: ['FR'], nameOf: _nameOf)), [
      'FR',
    ]);
  });

  test('offers to stop showing a country shown, else to visit it, or end '
      'its visit, and to show it', () {
    final rows = countryRowsOf(
      counts,
      shown: ['FR'],
      visit: 'BR',
      nameOf: _nameOf,
    );

    expect(actionsOf(rows[0]), [CountryAction.hide]);
    expect(actionsOf(rows.firstWhere((row) => row.code == 'BR')), [
      CountryAction.endVisit,
      CountryAction.show,
    ]);
    expect(actionsOf(rows.firstWhere((row) => row.code == 'US')), [
      CountryAction.browse,
      CountryAction.show,
    ]);
  });

  test('a letter goes to the next country not shown that starts with it, '
      'going round', () {
    final rows = countryRowsOf(counts, shown: ['FR', 'BE'], nameOf: _nameOf);
    // France, Belgique, then Brésil, Brésil, Espagne, États-Unis,
    // International.
    int? jump(String letter, int from) =>
        countryStartingWith(rows, letter, from: from, nameOf: _nameOf);

    expect(jump('b', 0), 2);
    expect(jump('B', 2), 3);
    expect(jump('b', 3), 2);
    expect(jump('é', 0), 4);
    expect(jump('e', 4), 5);
    expect(jump('f', 0), isNull);
    expect(jump('x', 0), isNull);
    expect(jump(' ', 0), isNull);
  });
}

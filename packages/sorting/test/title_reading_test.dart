import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';
import 'package:test/test.dart';

List<Work> _movies(Map<String, List<String>> list) {
  var id = 0;
  return groupMovies(
    [
      for (final MapEntry(key: category, value: names) in list.entries)
        for (final name in names)
          MovieEntry(streamId: id++, name: name, categoryId: category),
    ],
    {for (final category in list.keys) category: category},
  );
}

/// The title, the year and the languages of each movie.
List<(String, int?, String)> _read(Map<String, List<String>> list) => [
  for (final work in _movies(list))
    (work.title, work.year, work.languages.join(' ')),
];

const _french = ['Le Dîner', 'La Piste', 'Minuit', 'X-Men - Origines'];
const _german = ['Der Zug', 'Die Brücke', 'Nachtfahrt'];

/// The same movies, as providers write them.
final Map<String, Map<String, List<String>>> _formats = {
  'dashes': {
    'VOD - ACTION [FR]': [for (final it in _french) 'FR - $it (2013)'],
    'VOD - DRAMA [DE]': [for (final it in _german) 'DE - $it  (2013)'],
  },
  'colons': {
    'FR: ACTION': [for (final it in _french) 'FR: $it (2013)'],
    'DE: DRAMA': [for (final it in _german) 'DE: $it (2013)'],
  },
  'block bars': {
    'FR ▎ACTION': [for (final it in _french) 'FR ▎$it (2013)'],
    'DE ▎DRAMA': [for (final it in _german) 'DE ▎$it (2013)'],
  },
  'brackets': {
    'ACTION | FR': [for (final it in _french) '[FR] $it (2013)'],
    'DRAMA | DE': [for (final it in _german) '[DE] $it (2013)'],
  },
  'no code in the categories': {
    'Nouveautés': [for (final it in _french) 'FR - $it (2013)'],
    'Kino': [for (final it in _german) 'DE - $it (2013)'],
  },
  'no code in the titles': {
    'FRENCH MOVIES': [for (final it in _french) '$it (2013)'],
    'GERMANY': [for (final it in _german) '$it (2013)'],
  },
};

void main() {
  final known = _read({
    '[FR] ACTION': [for (final it in _french) 'FR| $it - 2013'],
    '[DE] DRAMA': [for (final it in _german) 'DE| $it - 2013'],
  });

  test('reads the list in the form it knows best', () {
    expect(known.first, ('Le Dîner', 2013, 'fr'));
    expect(known.last, ('Nachtfahrt', 2013, 'de'));
  });

  for (final MapEntry(key: name, value: list) in _formats.entries) {
    test('reads the same movies alike when written with $name', () {
      expect(_read(list), known);
    });
  }

  test('a title that looks like a prefix stays whole', () {
    expect(
      _read({
        'Films': [
          'IT - Chapter Two (2019)',
          'Mission: Impossible (1996)',
          'FR: Le Dîner',
          for (final it in _french) it,
        ],
      }).take(3),
      [
        ('IT - Chapter Two', 2019, ''),
        ('Mission: Impossible', 1996, ''),
        ('FR: Le Dîner', null, ''),
      ],
    );
  });

  test('reads the quality and the labels in the prefix', () {
    final works = _movies({
      'VOD - 4K [FR]': [
        for (final it in _french) 'FR-[4K] - $it (2013)',
        '4K - Seul (2014)',
      ],
      'VOD - NETFLIX [MULTISUB]': [for (final it in _german) 'NF - $it (2015)'],
      'VOD - DRAME [FR]': [for (final it in _german) 'FR - $it (2001)'],
      'VOD - ACTION [FR]': ['FR - Dune ⁴ᴷ (2021)', 'FR - [REC]⁴ (2014)'],
    });
    Work titled(String title, int year) =>
        works.singleWhere((it) => it.title == title && it.year == year);

    expect(titled('Le Dîner', 2013).versions.single.tags.uhd, isTrue);
    expect(titled('Seul', 2014).languages, {'fr'});
    expect(titled('Der Zug', 2015).languages, isEmpty);
    expect(titled('Dune', 2021).versions.single.tags.uhd, isTrue);
    expect(titled('[REC]⁴', 2014).languages, {'fr'});
  });

  test('reads the languages of India in one category', () {
    expect(
      _read({
        'VOD - INDIA': [
          for (final it in ['Kara', 'Jailer', 'Leo']) 'TM - $it (2023)',
          for (final it in ['Salaar', 'Devara', 'Hit']) 'IN - $it (2023)',
        ],
        'VOD - PUNJABI': ['Warning (2021)'],
        for (final it in ['ACTION', 'DRAME', 'COMEDIE'])
          'VOD - $it [FR]': [for (final film in _french) 'FR - $film $it'],
      }).where((work) => work.$2 != null).map((work) => work.$3),
      ['ta', 'ta', 'ta', 'hi', 'hi', 'hi', 'pa'],
    );
  });

  test('takes the country of origin out when the whole list gives it', () {
    List<Work> series(List<String> names) => groupSeries(
      [
        for (final (index, name) in names.indexed)
          SeriesEntry(seriesId: index, name: name, categoryId: '1'),
      ],
      {'1': 'SRS - SERIES [EN]'},
    );

    expect(
      series([
        'The Office (2005) (US)',
        'Luther (GB) (2010)',
        'Lupin (2021) (FR)',
        'Dark (2017) (DE)',
        'Alice (2020) (JP)',
      ]).map((work) => work.title),
      ['The Office', 'Luther', 'Lupin', 'Dark', 'Alice'],
    );
    expect(
      series(['The Office (US)', 'Luther', 'Lupin']).first.title,
      'The Office (US)',
    );
  });
}

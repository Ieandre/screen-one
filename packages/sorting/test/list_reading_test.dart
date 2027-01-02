import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';
import 'package:test/test.dart';

/// An invented list: each category by its country and theme, as
/// `readCategory` knows it, with the code and the channels of its entries.
const _list = [
  ('FRANCE', '', 'FR', ['TF1 FHD', 'TF1 HD', 'FRANCE 2 HD', 'M6 FHD']),
  ('FRANCE', 'SPORTS', 'FR', ['EUROSPORT 1 HD', 'RMC SPORT 1 FHD']),
  ('FRANCE', 'KIDS', 'FR', ['GULLI HD', 'TIJI HD', 'PIWI HD']),
  ('GERMANY', '', 'DE', ['DAS ERSTE HD', 'ZDF HD', 'RTL FHD']),
  ('GERMANY', 'NEWS', 'DE', ['WELT HD', 'NTV HD', 'PHOENIX HD']),
  ('SPAIN', 'SPORTS', 'ES', ['GOL PLAY HD', 'TELEDEPORTE HD', 'REAL TV']),
  ('ITALY', 'CINEMA', 'IT', ['IRIS HD', 'CINE SONY HD', 'RAI MOVIE HD']),
];

typedef _Format = ({
  String Function(String country, String theme, String code) category,
  String Function(String code, String name) entry,
});

/// How other providers would write it.
final Map<String, _Format> _formats = {
  'brackets': (
    category: (country, theme, code) =>
        '[$code] ${theme.isEmpty ? country : theme}',
    entry: (code, name) => '[$code] $name',
  ),
  'dashes': (
    category: (country, theme, code) =>
        '$code - ${theme.isEmpty ? country : theme}',
    entry: (code, name) => '$code - $name',
  ),
  'colons': (
    category: (country, theme, code) => '$code: $theme',
    entry: (code, name) => '$code: $name',
  ),
  'bars': (
    category: (country, theme, code) => '|$code| $theme',
    entry: (code, name) => '|$code| $name',
  ),
  'block bars': (
    category: (country, theme, code) => '$code ▎$theme',
    entry: (code, name) => '$code ▎$name',
  ),
  'flags': (
    category: (country, theme, code) => '${_flag(code)} $country $theme',
    entry: (code, name) => '${_flag(code)} $name',
  ),
  'country first': (
    category: (country, theme, code) => '$country | $theme',
    entry: (code, name) => name,
  ),
  'own language': (
    category: (country, theme, code) => '${_own[country]} $theme',
    entry: (code, name) => name.replaceFirst('FHD', 'ᶠᴴᴰ'),
  ),
  'code last': (
    category: (country, theme, code) => '$theme ($code)',
    entry: (code, name) => '$code| $name',
  ),
};

const _own = {
  'FRANCE': 'Français',
  'GERMANY': 'Deutschland',
  'SPAIN': 'España',
  'ITALY': 'Italia',
};

String _flag(String code) => String.fromCharCodes([
  for (final letter in code.codeUnits) 0x1f1e6 + letter - 0x41,
]);

List<SortedChannel> _sort(
  List<(String category, List<(String name, String? guideId)>)> list,
) {
  var id = 0;
  return sortChannels(
    categories: [
      for (final (index, (category, _)) in list.indexed)
        CatalogCategory(kind: CatalogKind.live, id: '$index', name: category),
    ],
    entries: [
      for (final (index, (_, entries)) in list.indexed)
        for (final (name, guideId) in entries)
          LiveEntry(
            streamId: id++,
            name: name,
            categoryId: '$index',
            guideId: guideId,
          ),
    ],
    clocks: MatchClocks(now: DateTime.utc(2027, 1, 2)),
  ).channels;
}

List<(String, String, ChannelGenre, int)> _sorted(_Format format) => [
  for (final channel in _sort([
    for (final (country, theme, code, names) in _list)
      (
        format.category(country, theme, code),
        [for (final name in names) (format.entry(code, name), null)],
      ),
  ]))
    (channel.name, channel.country, channel.genre, channel.versions.length),
];

/// The countries of the categories of [list], as its channels have them.
List<String> _countries(List<(String, List<String>)> list) => [
  for (final channel in _sort([
    for (final (category, names) in list)
      (category, [for (final name in names) (name, null)]),
  ]))
    channel.country,
];

void main() {
  final known = _sorted((
    category: (country, theme, code) => 'EU | $country $theme',
    entry: (code, name) => '$code| $name',
  ));

  test('sorts the list in the form it knows best', () {
    expect(known.first, ('TF1', 'FR', ChannelGenre.general, 2));
    expect(known.map((channel) => channel.$2).toSet(), {
      'FR',
      'DE',
      'ES',
      'IT',
    });
  });

  for (final MapEntry(key: name, value: format) in _formats.entries) {
    test('sorts the same list alike when it is written with $name', () {
      expect(_sorted(format), known);
    });
  }

  test('the words of a category come before its code', () {
    expect(
      _countries([
        ('[SE] SERBIA', ['[RS] PRVA', '[RS] PINK']),
        ('[AU] AUSTRIA HD', ['[AU] ORF 1']),
        ('[IS] ISRAEL', ['[IS] KAN 11']),
        ('[SW] SWISS FHD', ['[SW] RTS UN']),
        ('[SW] SWEDEN FHD', ['[SE] SVT 1']),
        ('[CA] FRANÇAIS', ['[CA] TVA']),
      ]),
      ['YU', 'YU', 'AT', 'IL', 'CH', 'SE', 'QC'],
    );
  });

  test('a code the list uses in its own sense tells nothing else', () {
    expect(
      _countries([
        ('[CR] CROATIA', ['[CR] DOMA TV', '[CR] CMC']),
        ('[CR] CRICKET', ['[CR] WILLOW', '[CR] CRICKET PLUS']),
      ]),
      ['YU', 'YU', 'INT', 'INT'],
    );
  });

  test('an exception does not change what a code means', () {
    expect(
      _countries([
        ('[UK] IRELAND', ['[UK] RTE ONE']),
        ('[UK] SPORTS', ['[UK] SKY SPORTS NEWS']),
        ('[UK] KIDS', ['[UK] CBBC']),
        ('[UK] MUSIC', ['[UK] KERRANG']),
      ]),
      ['IE', 'GB', 'GB', 'GB'],
    );
  });

  test('a code of a region keeps the region', () {
    expect(
      _countries([
        ('[AR] EGYPT', ['[EG] ON E']),
        ('[AR] MOROCCO', ['[MA] MEDI 1']),
        ('[AR] SPORT', ['[AR] ALWAN 1']),
      ]),
      ['EG', 'MA', 'ARB'],
    );
  });

  test('the channels tell the country of a category that does not', () {
    final channels = _sort([
      (
        'PREMIUM',
        [
          ('TF1', 'TF1.fr'),
          ('M6', 'M6.fr'),
          ('ARTE', 'Arte.fr'),
          ('CHAINE LOCALE', null),
        ],
      ),
      ('DIVERS', [('SOMETHING', null), ('ELSE', null)]),
    ]);

    expect(channels.map((channel) => channel.country), [
      for (var i = 0; i < 4; i++) 'FR',
      for (var i = 0; i < 2; i++) 'INT',
    ]);
  });

  test('reads what other lists add to names', () {
    final channels = _sort([
      (
        '[FR] GENERAL',
        [
          ('[FR] TF1 HDR/UHD/4K', null),
          ('[FR] TF1 UHD+', null),
          ('4K - TF1', null),
          ('[FR] FRANCE 2 HD (BK-1)', null),
          ('CA[FR] TVA', null),
          ('CA[FR] RDI', null),
          ('CA[FR] NOOVO', null),
          ('[FR] PPV 1 [EVENT-ONLY]', null),
        ],
      ),
    ]);

    expect(channels.map((channel) => channel.name), [
      'TF1',
      'France 2',
      'TVA',
      'RDI',
      'Noovo',
      'PPV 1',
    ]);
    expect(channels.first.qualities, [ChannelQuality.uhd]);
    expect(channels[1].hasBackup, isTrue);
  });

  test('reads the match after a bar, and skips what every name repeats', () {
    final channels = _sort([
      (
        'FR FOOT PPV',
        [
          ('US (ESPN+ 1) | Lens vs Lille (2027-01-02 20:00:00)', null),
          ('(FLSP 2) |  (2098-12-31 08:06:30)', null),
          for (var i = 1; i <= 10; i++)
            ('NO EVENT STREAMING NOW - | 8K EXCLUSIVE | FR: FOOT PPV $i', null),
        ],
      ),
    ]);

    expect(channels.first.event?.title, contains('Lens'));
    expect(channels[1].name.toUpperCase(), 'FLSP 2');
    expect(channels[1].event, isNull);
    expect(channels.last.name, 'Foot PPV 10');
  });

  test('a name that starts like a prefix keeps its words', () {
    final channels = _sort([
      ('SPORTS', [for (var i = 1; i <= 5; i++) ('NHL - $i', null)]),
      ('NO SIGNAL', [('IT - THE SHOW', null)]),
    ]);

    expect(channels.first.name, startsWith('NHL'));
    expect(channels.map((channel) => channel.country).toSet(), {'INT'});
  });
}

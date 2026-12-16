import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';
import 'package:test/test.dart';

const _categories = [
  CatalogCategory(
    id: '1',
    name: 'EU | FRANCE GENERALE',
    kind: CatalogKind.live,
  ),
  CatalogCategory(id: '2', name: 'EU | FRANCE SPORTS', kind: CatalogKind.live),
  CatalogCategory(id: '3', name: 'VIP | UEFA PPV', kind: CatalogKind.live),
  CatalogCategory(id: '4', name: 'UK | GENERAL', kind: CatalogKind.live),
];

final _now = DateTime.utc(2026, 12, 7, 18);

const _summary = SortingSummary(
  entries: 0,
  categories: 0,
  separators: 0,
  junk: 0,
  typos: 0,
  missingNumbered: [],
);

/// An entry of category [category].
LiveEntry _entry(int id, String name, String category) =>
    LiveEntry(streamId: id, name: name, categoryId: category);

/// A channel of the [ids] entries, of category [category].
SortedChannel _channel(
  String name,
  List<int> ids, {
  String category = '1',
  String country = 'FR',
  ChannelGenre genre = ChannelGenre.general,
  int? number,
  Set<int> backups = const {},
  ChannelEvent? event,
}) => SortedChannel(
  name: name,
  country: country,
  genre: genre,
  versions: [
    for (final id in ids)
      ChannelVersion(
        streamId: id,
        quality: ChannelQuality.hd,
        backup: backups.contains(id),
      ),
  ],
  categoryIds: [category],
  countryNumber: number,
  event: event,
);

List<SortingExample> _pick(
  List<LiveEntry> entries,
  List<SortedChannel> channels, {
  String home = 'FR',
}) => pickExamples(
  categories: _categories,
  entries: entries,
  result: SortingResult(channels: channels, summary: _summary),
  now: _now,
  home: home,
);

ExampleEntry _line(String category, String name, {bool dropped = false}) =>
    (category: category, name: name, dropped: dropped);

void main() {
  test('shows each kind of work, on the provider own entries', () {
    final entries = [
      _entry(1, '✦●✦| GENERAL FHD |✦●✦', '1'),
      _entry(2, 'FR| TF1 FHD', '1'),
      _entry(3, 'FR| TF1 HD', '1'),
      _entry(4, 'FR| CANAL+ FOOT FHD', '2'),
      _entry(5, 'FR| CANAL+ FOOT FHD [BK]', '2'),
      _entry(6, 'PPV| UEFA 01 [Lens vs Lille 21:00]', '3'),
    ];
    final examples = pickExamples(
      categories: _categories,
      entries: entries,
      result: sortChannels(
        categories: _categories,
        entries: entries,
        clocks: MatchClocks(now: _now),
      ),
      now: _now,
      home: 'FR',
    );

    expect([for (final e in examples) e.kind], SortingExampleKind.values);
    final [versions, backups, matches, decorations] = examples;
    expect(versions.entries, [
      _line('EU | FRANCE GENERALE', 'FR| TF1 FHD'),
      _line('EU | FRANCE GENERALE', 'FR| TF1 HD'),
    ]);
    expect([for (final c in versions.channels) c.name], ['TF1']);
    expect([for (final c in backups.channels) c.name], ['Canal+ Foot']);
    expect(matches.entries, [
      _line('VIP | UEFA PPV', 'PPV| UEFA 01 [Lens vs Lille 21:00]'),
    ]);
    expect(matches.channels.single.event?.title, isNotNull);
    // Left out first, then a channel of their category.
    expect(decorations.entries, [
      _line('EU | FRANCE GENERALE', '✦●✦| GENERAL FHD |✦●✦', dropped: true),
    ]);
    expect(decorations.channels, isEmpty);
  });

  group('versions', () {
    test('shows the channel n° 1 of the TNT', () {
      final [example, ...] = _pick(
        [for (var id = 1; id <= 5; id++) _entry(id, 'entry $id', '1')],
        [
          _channel('France 2', [1, 2, 3], number: 2),
          _channel('TF1', [5, 4], number: 1),
        ],
      );

      expect(example.kind, SortingExampleKind.versions);
      expect(example.channels.single.name, 'TF1');
      // In the provider's order.
      expect([for (final e in example.entries) e.name], ['entry 4', 'entry 5']);
    });

    test('else the French channel with the most versions', () {
      final [example, ...] = _pick(
        [for (var id = 1; id <= 9; id++) _entry(id, 'entry $id', '1')],
        [
          _channel('BBC One', [1, 2, 3, 4], country: 'UK', category: '4'),
          _channel('France 3', [5, 6]),
          _channel('France 5', [7, 8, 9]),
          _channel('Hidden', [10, 11, 12, 13], genre: ChannelGenre.adult),
        ],
      );

      expect(example.channels.single.name, 'France 5');
    });

    test('shows the channels of the country of the device first', () {
      final [example, ...] = _pick(
        [for (var id = 1; id <= 6; id++) _entry(id, 'entry $id', '1')],
        [
          _channel('TF1', [1, 2, 3], number: 1),
          _channel('BBC Two', [4, 5], country: 'GB', number: 2),
          _channel('BBC One', [6, 7], country: 'GB', number: 1),
        ],
        home: 'GB',
      );

      expect(example.channels.single.name, 'BBC One');
    });
  });

  test('shows the channel with a backup and the most versions', () {
    final examples = _pick(
      [for (var id = 1; id <= 7; id++) _entry(id, 'entry $id', '2')],
      [
        _channel('Canal+', [1, 2], backups: {2}),
        _channel('Canal+ Sport', [3, 4, 5], backups: {5}),
        _channel('Eurosport 1', [6, 7]),
      ],
    );

    expect(examples.map((e) => e.kind), [
      SortingExampleKind.versions,
      SortingExampleKind.backups,
    ]);
    // The one with the most versions shows them; the next, the backups.
    expect(examples.first.channels.single.name, 'Canal+ Sport');
    expect(examples.last.channels.single.name, 'Canal+');
  });

  test('shows two matches of two categories, the soonest first', () {
    ChannelEvent match(String title, [int? hour]) => ChannelEvent(
      title: title,
      start: hour == null ? null : DateTime.utc(2026, 12, 7, hour),
    );
    final example = _pick(
      [for (var id = 1; id <= 4; id++) _entry(id, 'event $id', '3')],
      [
        _channel('UEFA 01', [1], category: '3', event: match('Later', 21)),
        _channel('UEFA 02', [2], category: '3', event: match('Soon', 19)),
        _channel('DAZN 1', [3], category: '2', event: match('No time')),
        _channel('DAZN 2', [4], category: '2', event: match('Last', 23)),
      ],
    ).single;

    expect(example.kind, SortingExampleKind.matches);
    expect(
      [for (final c in example.channels) c.event!.title],
      ['Soon', 'Last'],
    );
    expect([for (final e in example.entries) e.name], ['event 2', 'event 4']);
  });

  test('shows the matches past after those without time', () {
    final example = _pick(
      [for (var id = 1; id <= 3; id++) _entry(id, 'event $id', '3')],
      [
        _channel(
          'UFC 01',
          [1],
          category: '3',
          event: ChannelEvent(title: 'Past', start: DateTime.utc(2019, 9, 25)),
        ),
        _channel(
          'DAZN 1',
          [2],
          category: '2',
          // Started, but still on.
          event: ChannelEvent(
            title: 'On',
            start: _now.subtract(const Duration(hours: 1)),
          ),
        ),
        _channel(
          'UEFA 01',
          [3],
          category: '3',
          event: const ChannelEvent(title: 'No time'),
        ),
      ],
    ).single;

    expect(
      [for (final c in example.channels) c.event!.title],
      ['On', 'No time'],
    );
  });

  test('shows French matches, then international ones, first', () {
    ChannelEvent match(String title) =>
        ChannelEvent(title: title, start: _now.add(const Duration(hours: 1)));
    final example = _pick(
      [for (var id = 1; id <= 3; id++) _entry(id, 'event $id', '$id')],
      [
        _channel('CBC 19', [1], country: 'CA', event: match('Skating')),
        _channel(
          'UEFA 01',
          [2],
          category: '2',
          country: 'INT',
          event: match('UEFA'),
        ),
        _channel('DAZN 01', [3], category: '3', event: match('Ligue 1')),
      ],
    ).single;

    expect(
      [for (final c in example.channels) c.event!.title],
      ['Ligue 1', 'UEFA'],
    );
  });

  test('shows a match without time when no match has one', () {
    final example = _pick(
      [_entry(1, 'event 1', '3')],
      [
        _channel(
          'UEFA 01',
          [1],
          category: '3',
          event: const ChannelEvent(title: 'Lens – Lille'),
        ),
      ],
    ).single;

    expect(example.channels.single.name, 'UEFA 01');
  });

  group('decorations', () {
    test('shows entries left out, and a channel of their category', () {
      final example = _pick(
        [
          _entry(1, '✦ GENERAL ✦', '1'),
          _entry(2, '✦ SPORTS ✦', '2'),
          _entry(3, '✦ SPORTS HD ✦', '2'),
          _entry(4, 'beIN SPORTS MAX 4 FHD', '2'),
          _entry(5, 'beIN SPORTS MAX 4 HD', '2'),
          _entry(6, 'TF1 FHD', '1'),
          _entry(7, 'TF1 HD', '1'),
        ],
        [
          _channel('beIN SPORTS MAX 4', [4, 5], category: '2'),
          // Shown first, for its versions.
          _channel('TF1', [6, 7], number: 1),
        ],
      ).last;

      expect(example.kind, SortingExampleKind.decorations);
      expect(example.entries, [
        _line('EU | FRANCE SPORTS', '✦ SPORTS ✦', dropped: true),
        _line('EU | FRANCE SPORTS', '✦ SPORTS HD ✦', dropped: true),
        _line('EU | FRANCE SPORTS', 'beIN SPORTS MAX 4 FHD'),
        _line('EU | FRANCE SPORTS', 'beIN SPORTS MAX 4 HD'),
      ]);
      expect(example.channels.single.name, 'beIN SPORTS MAX 4');
    });

    test('shows those of a category with a French channel first', () {
      final example = _pick(
        [
          _entry(1, '✦ UK 1 ✦', '4'),
          _entry(2, '✦ UK 2 ✦', '4'),
          _entry(3, 'BBC One HD', '4'),
          _entry(4, 'BBC One SD', '4'),
          _entry(5, '✦ SPORTS ✦', '2'),
          _entry(6, 'L’Équipe HD', '2'),
          _entry(7, 'L’Équipe SD', '2'),
          _entry(8, 'TF1 FHD', '1'),
          _entry(9, 'TF1 HD', '1'),
        ],
        [
          _channel('BBC One', [3, 4], category: '4', country: 'UK'),
          _channel('L’Équipe', [6, 7], category: '2'),
          _channel('TF1', [8, 9], number: 1),
        ],
      ).last;

      expect(example.entries.first.name, '✦ SPORTS ✦');
      expect(example.channels.single.name, 'L’Équipe');
    });

    test('else those of a category with any channel', () {
      final example = _pick(
        [
          _entry(1, '✦ GENERAL ✦', '1'),
          _entry(2, '✦ GENERAL 2 ✦', '1'),
          _entry(3, '✦ UK ✦', '4'),
          _entry(4, 'BBC One HD', '4'),
          _entry(5, 'BBC One SD', '4'),
          _entry(6, 'BBC Two HD', '4'),
          _entry(7, 'BBC Two SD', '4'),
        ],
        [
          _channel('BBC One', [4, 5], category: '4', country: 'UK'),
          _channel('BBC Two', [6, 7], category: '4', country: 'UK'),
        ],
      ).last;

      expect(example.entries.first.name, '✦ UK ✦');
      expect(example.channels.single.name, 'BBC Two');
    });

    test('shows as many entries as there is room for', () {
      final example = _pick([
        for (var id = 1; id <= 9; id++) _entry(id, 'separator $id', '9'),
      ], []).single;

      expect(example.kind, SortingExampleKind.decorations);
      expect(example.entries, hasLength(maxExampleEntries));
      // Of a category the list does not name.
      expect(example.entries.first, _line('', 'separator 1', dropped: true));
      expect(example.channels, isEmpty);
    });
  });

  test('shows nothing of an empty list, nor of adult channels', () {
    expect(_pick([], []), isEmpty);
    expect(
      _pick(
        [_entry(1, 'a', '1'), _entry(2, 'b', '1')],
        [
          _channel('Hidden', [1, 2], genre: ChannelGenre.adult, backups: {2}),
        ],
      ),
      isEmpty,
    );
  });
}

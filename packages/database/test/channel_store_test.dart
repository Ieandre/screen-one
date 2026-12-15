import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:test/test.dart';

import 'support/versions.dart';

const _source = SourceId('source');

final _sortedAt = DateTime.utc(2026, 12, 10, 9);

const SortingFigures _figures = (
  entries: 7,
  categories: 3,
  separators: 1,
  junk: 1,
  typos: 1,
);

/// Channels with every field the sorting can give.
final _channels = [
  SortedChannel(
    name: 'TF1',
    country: 'FR',
    genre: ChannelGenre.general,
    versions: const [
      ChannelVersion(streamId: 11, quality: ChannelQuality.fullHd),
      ChannelVersion(streamId: 12, quality: ChannelQuality.sd, backup: true),
    ],
    categoryIds: const ['1', '4'],
    guideIds: const ['TF1.fr', 'tf1'],
    countryNumber: 1,
    providerNumber: 101,
    logo: Uri.parse('http://logos.example.org/tf1.png'),
  ),
  const SortedChannel(
    name: 'beIN SPORTS 1',
    country: 'FR',
    genre: ChannelGenre.sports,
    versions: [ChannelVersion(streamId: 21, quality: ChannelQuality.hd)],
    subgroup: ChannelSubgroup.brand('beIN SPORTS'),
  ),
  SortedChannel(
    name: 'Ligue 1 1',
    country: 'INT',
    genre: ChannelGenre.events,
    versions: const [
      ChannelVersion(streamId: 31, quality: ChannelQuality.unknown),
    ],
    subgroup: const ChannelSubgroup.named(SubgroupName.football),
    event: ChannelEvent(
      title: 'Lens – Lille',
      competition: 'Ligue 1',
      start: DateTime.utc(2026, 12, 12, 20),
      end: DateTime.utc(2026, 12, 12, 22),
    ),
  ),
  const SortedChannel(
    name: 'France 2',
    country: 'FR',
    genre: ChannelGenre.general,
    versions: [ChannelVersion(streamId: 41, quality: ChannelQuality.hd)],
    caribbeanFeed: true,
  ),
  const SortedChannel(
    name: 'Hidden',
    country: 'FR',
    genre: ChannelGenre.adult,
    versions: [ChannelVersion(streamId: 51, quality: ChannelQuality.sd)],
  ),
];

void main() {
  late ScreenOneDatabase database;
  late ChannelStore store;

  setUp(() async {
    database = ScreenOneDatabase.inMemory();
    store = ChannelStore(database);
    await store.replace(_source, _channels, figures: _figures, at: _sortedAt);
  });
  tearDown(() => database.close());

  test("gives back the channels as sorted, in the provider's order", () async {
    expect(await store.channels(_source), _channels);
    expect([
      for (final c in await store.channels(_source, offset: 1, limit: 2)) c,
    ], _channels.sublist(1, 3));
  });

  test('replaces the channels of a source, and only them', () async {
    const other = SourceId('other');
    await store.replace(
      other,
      _channels.take(1).toList(),
      figures: _figures,
      at: _sortedAt,
    );

    await store.replace(
      _source,
      _channels.skip(3).toList(),
      figures: _figures,
      at: _sortedAt,
    );

    expect(await store.channels(_source), _channels.skip(3));
    expect(await store.channels(other), _channels.take(1));
  });

  test('counts the channels of each country, adult ones left out', () async {
    expect(await store.countries(_source), {'FR': 3, 'INT': 1});
  });

  test('counts the channels of each genre', () async {
    expect(await store.genres(_source), {
      ChannelGenre.general: 2,
      ChannelGenre.sports: 1,
      ChannelGenre.events: 1,
      ChannelGenre.adult: 1,
    });
  });

  test('counts the channels of each genre in some countries', () async {
    expect(await store.genres(_source, countries: {'INT'}), {
      ChannelGenre.events: 1,
    });
    expect(await store.genres(_source, countries: const {}), isEmpty);
  });

  test('gives the channels of a genre in some countries, in order', () async {
    final general = await store.channelsOfGenre(
      _source,
      ChannelGenre.general,
      countries: {'FR', 'INT'},
    );
    expect([for (final c in general) c.name], ['TF1', 'France 2']);

    expect(
      await store.channelsOfGenre(
        _source,
        ChannelGenre.events,
        countries: {'FR'},
      ),
      isEmpty,
    );
    expect(
      await store.channelsOfGenre(
        _source,
        ChannelGenre.general,
        countries: const {},
      ),
      isEmpty,
    );
    expect(
      await store.channelsOfGenre(
        const SourceId('unknown'),
        ChannelGenre.general,
        countries: {'FR'},
      ),
      isEmpty,
    );
  });

  test('says what the last sorting did, and when', () async {
    final last = (await store.lastSorting(_source))!;

    expect(last.sortedAt, _sortedAt);
    expect(last.figures, _figures);
  });

  test('knows nothing of an unknown source', () async {
    const unknown = SourceId('unknown');

    expect(await store.channels(unknown), isEmpty);
    expect(await store.countries(unknown), isEmpty);
    expect(await store.genres(unknown), isEmpty);
    expect(await store.lastSorting(unknown), isNull);
  });

  group("the provider's lists", () {
    SortedChannel listed(
      String name,
      String country,
      List<String> categoryIds, {
      ChannelGenre genre = ChannelGenre.general,
    }) => SortedChannel(
      name: name,
      country: country,
      genre: genre,
      versions: const [ChannelVersion(streamId: 1, quality: ChannelQuality.hd)],
      categoryIds: categoryIds,
    );

    setUp(() async {
      await store.replace(
        _source,
        [
          listed('TF1', 'FR', ['1', '4']),
          listed('RTL TVI', 'BE', ['2']),
          listed('M6', 'FR', ['1']),
          listed('Hidden', 'FR', ['1'], genre: ChannelGenre.adult),
          listed('Odd', 'FR', ['5_%']),
          listed('Odder', 'FR', ['5x%', '5_']),
        ],
        figures: _figures,
        at: _sortedAt,
      );
      final key = (await database.sourceKey(_source))!;
      final categories = [
        ('1', 'FR | GENERALE', 105),
        ('2', 'BE | BELGIQUE', 12),
        ('3', 'FR | EMPTY', 4),
        ('4', 'FR | HD', 9),
        ('5_%', 'FR | ODD', 1),
        ('5x%', 'FR | ODDER', 2),
      ];
      await database.batch((batch) {
        batch.insertAll(database.categories, [
          for (final (position, (id, name, entries)) in categories.indexed)
            CategoriesCompanion.insert(
              source: key,
              kind: CatalogKind.live,
              categoryId: id,
              name: name,
              position: position,
              itemCount: Value(entries),
            ),
        ]);
      });
    });

    test('lists those with channels of the countries, in order', () async {
      expect(await store.providerCategories(_source, countries: {'FR'}), [
        (id: '1', name: 'FR | GENERALE', channels: 2, entries: 105),
        (id: '4', name: 'FR | HD', channels: 1, entries: 9),
        (id: '5_%', name: 'FR | ODD', channels: 1, entries: 1),
        (id: '5x%', name: 'FR | ODDER', channels: 1, entries: 2),
      ]);
      expect(await store.providerCategories(_source, countries: {'BE'}), [
        (id: '2', name: 'BE | BELGIQUE', channels: 1, entries: 12),
      ]);
    });

    test('lists the adult channels too once they show', () async {
      expect(
        await store.providerCategories(
          _source,
          countries: {'FR'},
          adults: true,
        ),
        contains((id: '1', name: 'FR | GENERALE', channels: 3, entries: 105)),
      );
      expect(
        [
          for (final channel in await store.channelsOfCategory(
            _source,
            '1',
            countries: {'FR'},
            adults: true,
          ))
            channel.name,
        ],
        ['TF1', 'M6', 'Hidden'],
      );
    });

    test('lists none without countries, or channels', () async {
      expect(
        await store.providerCategories(_source, countries: const {}),
        isEmpty,
      );
      expect(
        await store.providerCategories(_source, countries: {'XX'}),
        isEmpty,
      );
      expect(
        await store.providerCategories(
          const SourceId('unknown'),
          countries: {'FR'},
        ),
        isEmpty,
      );
    });

    test('gives the channels of a list in the countries, in order', () async {
      Future<List<String>> names(String id, Set<String> countries) async => [
        for (final channel in await store.channelsOfCategory(
          _source,
          id,
          countries: countries,
        ))
          channel.name,
      ];

      expect(await names('1', {'FR', 'BE'}), ['TF1', 'M6']);
      expect(await names('4', {'FR'}), ['TF1']);
      expect(await names('1', {'BE'}), isEmpty);
      expect(await names('5_%', {'FR'}), ['Odd']);
      expect(await names('5_', {'FR'}), ['Odder']);
      expect(await names('9', {'FR'}), isEmpty);
      expect(await names('1', const {}), isEmpty);
      expect(
        await store.channelsOfCategory(
          const SourceId('unknown'),
          '1',
          countries: {'FR'},
        ),
        isEmpty,
      );
    });
  });

  group('examples', () {
    final examples = [
      SortingExample(
        kind: SortingExampleKind.versions,
        entries: const [
          (
            category: 'EU | FRANCE GENERALE',
            name: 'FR| TF1 FHD',
            dropped: false,
          ),
          (
            category: 'EU | FRANCE GENERALE',
            name: 'FR| TF1 SD',
            dropped: false,
          ),
        ],
        channels: [_channels[0]],
      ),
      const SortingExample(
        kind: SortingExampleKind.decorations,
        entries: [(category: '', name: '✦ GENERAL ✦', dropped: true)],
        channels: [],
      ),
      SortingExample(
        kind: SortingExampleKind.matches,
        entries: const [
          (category: 'VIP | UEFA PPV', name: 'PPV| LIGUE 1 01', dropped: false),
        ],
        channels: [_channels[2], _channels[1]],
      ),
    ];

    test('gives back the examples of the last sorting', () async {
      await store.replace(
        _source,
        _channels,
        figures: _figures,
        at: _sortedAt,
        examples: examples,
      );

      expect(await store.examples(_source), examples);
    });

    test('has none without a sorting, or before they were kept', () async {
      expect(await store.examples(_source), isEmpty);
      expect(await store.examples(const SourceId('unknown')), isEmpty);
    });

    test('are added to a database made before them', () async {
      final folder = await Directory.systemTemp.createTemp('examples');
      addTearDown(() => folder.delete(recursive: true));
      final file = File('${folder.path}${Platform.pathSeparator}screen_one.db');
      final before = ScreenOneDatabase.openHere(file);
      await ChannelStore(before)
          .replace(_source, _channels, figures: _figures, at: _sortedAt);
      await before.customStatement(
        'ALTER TABLE channel_sortings DROP COLUMN examples',
      );
      await before.customStatement('DROP TABLE shown_countries');
      await before.customStatement('DROP TABLE my_channels');
      await before.customStatement('DROP TABLE recent_channels');
      for (final statement in dropTablesOfVersion10) {
        await before.customStatement(statement);
      }
      await before.customStatement('PRAGMA user_version = 4');
      await before.close();

      final after = ScreenOneDatabase.openHere(file);
      addTearDown(after.close);
      final upgraded = ChannelStore(after);
      // Sorted before: no examples.
      expect(await upgraded.examples(_source), isEmpty);
      await upgraded.replace(
        _source,
        _channels,
        figures: _figures,
        at: _sortedAt,
        examples: examples,
      );

      expect(await upgraded.examples(_source), examples);
    });
  });

  group('finds', () {
    /// France 2 on the TNT, its feed for the West Indies, and TF1 twice.
    final numbered = [
      ..._channels,
      const SortedChannel(
        name: 'France 2',
        country: 'FR',
        genre: ChannelGenre.general,
        versions: [ChannelVersion(streamId: 61, quality: ChannelQuality.hd)],
        countryNumber: 2,
      ),
      const SortedChannel(
        name: 'France 2',
        country: 'FR',
        genre: ChannelGenre.general,
        versions: [ChannelVersion(streamId: 62, quality: ChannelQuality.hd)],
        countryNumber: 2,
        caribbeanFeed: true,
      ),
      const SortedChannel(
        name: 'TF1 bis',
        country: 'FR',
        genre: ChannelGenre.general,
        versions: [ChannelVersion(streamId: 71, quality: ChannelQuality.hd)],
        countryNumber: 1,
      ),
      const SortedChannel(
        name: 'BBC One',
        country: 'GB',
        genre: ChannelGenre.general,
        versions: [ChannelVersion(streamId: 81, quality: ChannelQuality.hd)],
        countryNumber: 1,
      ),
    ];

    test('the numbered channels of a country, by number, once each', () async {
      await store.replace(_source, numbered, figures: _figures, at: _sortedAt);

      final tnt = await store.numberedChannels(_source, 'FR');

      expect(
        [for (final c in tnt) (c.countryNumber, c.name)],
        [(1, 'TF1'), (2, 'France 2')],
      );
      expect(tnt.last.caribbeanFeed, isFalse);
      expect(
        [for (final c in await store.numberedChannels(_source, 'GB')) c.name],
        ['BBC One'],
      );
      expect(await store.numberedChannels(_source, 'BE'), isEmpty);
      expect(
        await store.numberedChannels(const SourceId('unknown'), 'FR'),
        isEmpty,
      );
    });

    test('channels by name, in the order asked', () async {
      await store.replace(_source, numbered, figures: _figures, at: _sortedAt);

      final named = await store.channelsNamed(
        _source,
        country: 'FR',
        names: ['beIN SPORTS 1', 'Absent', 'France 2', 'Ligue 1 1'],
      );

      expect([for (final c in named) c.name], ['beIN SPORTS 1', 'France 2']);
      // Not the feed for the West Indies.
      expect(named.last.countryNumber, 2);
      expect(
        await store.channelsNamed(_source, country: 'FR', names: []),
        isEmpty,
      );
      expect(
        await store.channelsNamed(
          const SourceId('unknown'),
          country: 'FR',
          names: ['TF1'],
        ),
        isEmpty,
      );
    });

    test('channels by key, the feed of the West Indies apart', () async {
      await store.replace(_source, numbered, figures: _figures, at: _sortedAt);

      final found = await store.channelsWithKeys(_source, [
        'FR/France 2/caribbean',
        'FR/TF1 bis',
        'FR/Absent',
        'BE/France 2',
        'no slash',
      ]);

      expect(
        found.keys,
        unorderedEquals(['FR/France 2/caribbean', 'FR/TF1 bis']),
      );
      // The first in the provider's order.
      expect(found['FR/France 2/caribbean']!.versions.single.streamId, 41);
      expect(
        (await store.channelsWithKeys(_source, [
          'FR/France 2',
        ])).values.single.versions.single.streamId,
        61,
      );
      expect(await store.channelsWithKeys(_source, []), isEmpty);
      expect(
        await store.channelsWithKeys(const SourceId('unknown'), ['FR/TF1']),
        isEmpty,
      );
    });

    test('channels by key, many at once', () async {
      final many = [
        for (var n = 0; n < 1200; n++)
          SortedChannel(
            name: 'Channel $n',
            country: 'FR',
            genre: ChannelGenre.general,
            versions: [ChannelVersion(streamId: n, quality: ChannelQuality.hd)],
          ),
      ];
      await store.replace(_source, many, figures: _figures, at: _sortedAt);

      final found = await store.channelsWithKeys(_source, [
        for (final channel in many) channel.key,
      ]);

      expect(found, hasLength(1200));
    });
  });

  test('counts the matches that start between two times', () async {
    final saturday = DateTime.utc(2026, 12, 12);

    expect(
      await store.countMatches(
        _source,
        from: saturday.add(const Duration(hours: 18)),
        to: saturday.add(const Duration(days: 1)),
      ),
      1,
    );
    // The match starts at 20:00: the end is left out.
    expect(
      await store.countMatches(
        _source,
        from: saturday,
        to: saturday.add(const Duration(hours: 20)),
      ),
      0,
    );
    expect(
      await store.countMatches(
        const SourceId('unknown'),
        from: saturday,
        to: saturday.add(const Duration(days: 1)),
      ),
      0,
    );
  });

  test('is added to a database made before it', () async {
    final folder = await Directory.systemTemp.createTemp('channels');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}${Platform.pathSeparator}screen_one.db');
    // A database of the version before: without the sorted channels.
    final before = ScreenOneDatabase.openHere(file);
    await before.customStatement('DROP TABLE sorted_channels');
    await before.customStatement('DROP TABLE channel_sortings');
    await before.customStatement('DROP TABLE picture_files');
    await before.customStatement('DROP TABLE shown_countries');
    await before.customStatement('DROP TABLE my_channels');
    await before.customStatement('DROP TABLE recent_channels');
    for (final statement in dropTablesOfVersion10) {
      await before.customStatement(statement);
    }
    await before.customStatement('PRAGMA user_version = 2');
    await before.close();

    final after = ScreenOneDatabase.openHere(file);
    addTearDown(after.close);
    final upgraded = ChannelStore(after);
    await upgraded.replace(
      _source,
      _channels,
      figures: _figures,
      at: _sortedAt,
    );

    expect(await upgraded.countries(_source), {'FR': 3, 'INT': 1});
  });
}

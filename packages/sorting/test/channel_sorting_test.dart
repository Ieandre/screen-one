import 'dart:isolate';

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';
import 'package:test/test.dart';

const _categories = [
  CatalogCategory(
    id: '1',
    name: 'EU | FRANCE GENERALE',
    kind: CatalogKind.live,
  ),
  CatalogCategory(id: '2', name: 'EU | FRANCE DOM TOM', kind: CatalogKind.live),
  CatalogCategory(id: '3', name: 'VIP | UEFA PPV', kind: CatalogKind.live),
];

final _clocks = MatchClocks(now: DateTime.utc(2026, 12, 7, 18));

SortingResult _sort(List<LiveEntry> entries, {MatchClocks? clocks}) =>
    sortChannels(
      categories: _categories,
      entries: entries,
      clocks: clocks ?? _clocks,
    );

void main() {
  test('gathers the versions of a channel, best first, backups last', () {
    final result = _sort([
      const LiveEntry(
        streamId: 1,
        name: 'FR| TF1 HD [BK]',
        categoryId: '1',
        number: 12,
      ),
      LiveEntry(
        streamId: 2,
        name: 'FR| TF1 HD',
        categoryId: '1',
        logo: Uri.parse('https://example.org/tf1-hd.png'),
        guideId: 'TF1.fr',
      ),
      LiveEntry(
        streamId: 3,
        name: 'FR| TF1 FHD',
        categoryId: '2',
        logo: Uri.parse('https://example.org/tf1-fhd.png'),
        guideId: 'TF1.fr',
      ),
      const LiveEntry(streamId: 4, name: 'FR| TF1 SD', categoryId: '1'),
    ]);

    final [tf1] = result.channels;
    expect(tf1.name, 'TF1');
    expect(tf1.country, 'FR');
    expect(tf1.genre, ChannelGenre.general);
    expect(tf1.countryNumber, 1);
    expect(tf1.providerNumber, 12);
    expect(tf1.versions, const [
      ChannelVersion(streamId: 3, quality: ChannelQuality.fullHd),
      ChannelVersion(streamId: 2, quality: ChannelQuality.hd),
      ChannelVersion(streamId: 1, quality: ChannelQuality.hd, backup: true),
      ChannelVersion(streamId: 4, quality: ChannelQuality.sd),
    ]);
    expect(tf1.logo, Uri.parse('https://example.org/tf1-fhd.png'));
    expect(tf1.categoryIds, ['1', '2']);
    expect(tf1.guideIds, ['TF1.fr']);
  });

  test('keeps a feed of the French West Indies apart', () {
    final result = _sort(const [
      LiveEntry(streamId: 1, name: 'FR| TF1 HD', categoryId: '1'),
      LiveEntry(streamId: 2, name: 'FR-CAR| TF1 HD', categoryId: '2'),
    ]);

    final [mainland, westIndies] = result.channels;
    expect(mainland.caribbeanFeed, isFalse);
    expect(westIndies.name, 'TF1');
    expect(westIndies.caribbeanFeed, isTrue);
    expect(westIndies.genre, ChannelGenre.regional);
    expect(
      westIndies.subgroup,
      const ChannelSubgroup.named(SubgroupName.overseas),
    );
    expect(westIndies.countryNumber, null);
  });

  test('reads the time of a match on the clock of the server', () {
    const entries = [
      LiveEntry(
        streamId: 1,
        name: 'PPV| UEFA 20 [Lens vs Lille (2026-12-07 21:00:00)]',
        categoryId: '3',
      ),
    ];
    final utc = _sort(entries).channels.single.event!;
    final paris = _sort(
      entries,
      clocks: MatchClocks(
        now: DateTime.utc(2026, 12, 7, 18),
        serverOffset: const Duration(hours: 1),
      ),
    ).channels.single.event!;

    expect(utc.title, 'Lens – Lille');
    expect(utc.start, DateTime.utc(2026, 12, 7, 21));
    expect(paris.start, DateTime.utc(2026, 12, 7, 20));
  });

  test('sorts entries of an unknown category as channels of no country', () {
    final result = _sort(const [
      LiveEntry(streamId: 1, name: 'ZOUK TV'),
      LiveEntry(streamId: 2, name: 'TRACE URBAN', categoryId: '99'),
    ]);

    expect(
      [for (final channel in result.channels) channel.country],
      [Regions.international, Regions.international],
    );
    expect(result.summary.categories, 2);
  });

  test('counts what it leaves out', () {
    final summary = _sort(const [
      LiveEntry(streamId: 1, name: '✦●✦ FRANCE ✦●✦', categoryId: '1'),
      LiveEntry(streamId: 2, name: 'Account Information', categoryId: '1'),
      LiveEntry(streamId: 3, name: 'FR| HD', categoryId: '1'),
      LiveEntry(streamId: 4, name: 'FR| TF1', categoryId: '1'),
    ]).summary;

    expect(summary.entries, 4);
    expect(summary.categories, 1);
    expect(summary.separators, 1);
    expect(summary.junk, 2);
    expect(summary.typos, 0);
    expect(summary.missingNumbered, isNot(contains(_named('TF1'))));
    expect(summary.missingNumbered, contains(_named('France 2')));
    // Only in the countries of the list.
    expect(summary.missingNumbered, isNot(contains(_named('BBC One'))));
  });

  test('sorts an empty list', () {
    final result = _sort(const []);
    expect(result.channels, isEmpty);
    expect(result.summary.entries, 0);
  });

  test('runs away from the interface', () async {
    final result = await Isolate.run(
      () => sortChannels(
        categories: _categories,
        entries: const [
          LiveEntry(streamId: 1, name: 'FR| TF1 HD', categoryId: '1'),
        ],
        clocks: MatchClocks(now: DateTime.utc(2026, 12, 7, 18)),
        references: ReferenceChannels(const []),
      ),
    );
    expect(result.channels.single.name, 'TF1');
  });
}

Matcher _named(String name) =>
    isA<HouseChannel>().having((channel) => channel.name, 'name', name);

import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:screen_one/app_services.dart';
import 'package:screen_one/pictures/data/picture_cache.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';

/// TF1, as the sorting makes it out of three entries.
const tf1 = SortedChannel(
  name: 'TF1',
  country: 'FR',
  genre: ChannelGenre.general,
  countryNumber: 1,
  versions: [
    ChannelVersion(streamId: 1, quality: ChannelQuality.fullHd),
    ChannelVersion(streamId: 3, quality: ChannelQuality.hd),
    ChannelVersion(streamId: 4, quality: ChannelQuality.hd, backup: true),
  ],
);

/// A channel of events, that announces a match.
final SortedChannel uefa = SortedChannel(
  name: 'UEFA 01',
  country: 'INT',
  genre: ChannelGenre.events,
  subgroup: const ChannelSubgroup.named(SubgroupName.football),
  versions: const [ChannelVersion(streamId: 9, quality: ChannelQuality.hd)],
  event: ChannelEvent(
    title: 'Lens – Lille',
    competition: 'Ligue 1',
    start: DateTime(2026, 12, 10, 21),
  ),
);

/// A French channel named [name], with one version.
SortedChannel frenchChannel(String name, {int? tnt}) => SortedChannel(
  name: name,
  country: 'FR',
  genre: ChannelGenre.general,
  countryNumber: tnt,
  versions: const [ChannelVersion(streamId: 1, quality: ChannelQuality.hd)],
);

/// The channels of the TNT that a list has: all but Novo19, n° 19.
List<SortedChannel> tntWithout19() => [
  for (final channel in countryNumbering('FR'))
    if (channel.number != 19) frenchChannel(channel.name, tnt: channel.number),
];

/// Examples of a sorting: versions, then matches.
final List<SortingExample> examples = [
  const SortingExample(
    kind: SortingExampleKind.versions,
    entries: [
      (category: 'EU | FRANCE GENERALE', name: 'FR| TF1 FHD', dropped: false),
      (category: 'EU | FRANCE GENERALE', name: 'FR| TF1 HD', dropped: false),
      (category: 'EU | FRANCE GENERALE', name: '✦ GENERAL ✦', dropped: true),
    ],
    channels: [tf1],
  ),
  SortingExample(
    kind: SortingExampleKind.matches,
    entries: const [
      (category: 'EU | UEFA', name: 'UEFA 01 | Lens – Lille', dropped: false),
    ],
    channels: [uefa],
  ),
];

/// The channels of a source, as a sorting left them.
final class SortedSource implements ChannelRepository {
  /// Channels with the [figures] of their last sorting, or not sorted yet.
  new({
    this.figures,
    this.genreCounts = const {},
    this.countryCounts = const {},
    this.sortingExamples = const [],
    this.matches = 0,
    this.sortedChannels = const [],
    this.categoryNames = const {},
  });

  /// What the last sorting found, if there was one.
  final SortingFigures? figures;

  /// The channels of each genre.
  final Map<ChannelGenre, int> genreCounts;

  /// The channels of each country.
  final Map<String, int> countryCounts;

  /// The examples of the last sorting.
  final List<SortingExample> sortingExamples;

  /// The matches that [countMatches] finds.
  final int matches;

  /// The channels, as sorted.
  final List<SortedChannel> sortedChannels;

  /// The names of the provider's lists, by their identifier, in the
  /// provider's order.
  final Map<String, String> categoryNames;

  /// The times [countMatches] was asked about.
  final List<(DateTime, DateTime)> matchWindows = [];

  @override
  Future<List<SortedChannel>> channels(
    SourceId source, {
    int offset = 0,
    int limit = 100,
  }) async => sortedChannels.skip(offset).take(limit).toList();

  @override
  Future<Map<String, int>> countries(SourceId source) async => countryCounts;

  @override
  Future<List<SortedChannel>> numberedChannels(
    SourceId source,
    String country,
  ) async => [
    for (final channel in sortedChannels)
      if (channel.country == country && channel.countryNumber != null) channel,
  ]..sort((a, b) => a.countryNumber!.compareTo(b.countryNumber!));

  @override
  Future<List<SortedChannel>> channelsNamed(
    SourceId source, {
    required String country,
    required List<String> names,
  }) async => [
    for (final name in names)
      ?sortedChannels
          .where((c) => c.country == country && c.name == name)
          .firstOrNull,
  ];

  @override
  Future<Map<String, SortedChannel>> channelsWithKeys(
    SourceId source,
    Iterable<String> keys,
  ) async {
    final wanted = keys.toSet();
    return {
      for (final channel in sortedChannels.reversed)
        if (wanted.contains(channel.key)) channel.key: channel,
    };
  }

  @override
  Future<Map<ChannelGenre, int>> genres(
    SourceId source, {
    Set<String>? countries,
  }) async {
    if (countries == null) return genreCounts;
    final counts = <ChannelGenre, int>{};
    for (final channel in sortedChannels) {
      if (countries.contains(channel.country)) {
        counts.update(channel.genre, (count) => count + 1, ifAbsent: () => 1);
      }
    }
    return counts;
  }

  @override
  Future<List<SortedChannel>> channelsOfGenre(
    SourceId source,
    ChannelGenre genre, {
    required Set<String> countries,
  }) async => [
    for (final channel in sortedChannels)
      if (channel.genre == genre && countries.contains(channel.country))
        channel,
  ];

  @override
  Future<List<ProviderCategory>> providerCategories(
    SourceId source, {
    required Set<String> countries,
    bool adults = false,
  }) async {
    final counts = <String, int>{};
    for (final channel in _shown(countries, adults: adults)) {
      for (final id in channel.categoryIds) {
        counts.update(id, (count) => count + 1, ifAbsent: () => 1);
      }
    }
    return [
      for (final MapEntry(key: id, value: name) in categoryNames.entries)
        if (counts[id] case final count?)
          (id: id, name: name, channels: count, entries: count * 2),
    ];
  }

  @override
  Future<List<SortedChannel>> channelsOfCategory(
    SourceId source,
    String categoryId, {
    required Set<String> countries,
    bool adults = false,
  }) async => [
    for (final channel in _shown(countries, adults: adults))
      if (channel.categoryIds.contains(categoryId)) channel,
  ];

  Iterable<SortedChannel> _shown(
    Set<String> countries, {
    required bool adults,
  }) => sortedChannels.where(
    (channel) =>
        countries.contains(channel.country) &&
        (adults || channel.genre != ChannelGenre.adult),
  );

  @override
  Future<({DateTime sortedAt, SortingFigures figures})?> lastSorting(
    SourceId source,
  ) async => switch (figures) {
    null => null,
    final figures => (sortedAt: DateTime.utc(2026, 12, 10), figures: figures),
  };

  @override
  Future<List<SortingExample>> examples(SourceId source) async =>
      sortingExamples;

  @override
  Future<int> countMatches(
    SourceId source, {
    required DateTime from,
    required DateTime to,
  }) async {
    matchWindows.add((from, to));
    return matches;
  }
}

/// A sorting of 12 entries in 3 categories: 2 left out, 3 gathered, and
/// 7 channels, one of them for adults.
SortedSource aSorting({int matches = 394}) => SortedSource(
  figures: (entries: 12, categories: 3, separators: 1, junk: 1, typos: 0),
  genreCounts: {
    ChannelGenre.general: 3,
    ChannelGenre.events: 2,
    ChannelGenre.other: 1,
    ChannelGenre.adult: 1,
  },
  countryCounts: {'FR': 4, 'INT': 2},
  sortingExamples: examples,
  matches: matches,
);

/// The countries shown, kept in memory.
final class MemoryCountryChoices implements CountryChoiceRepository {
  /// The countries shown for each source, by its identifier.
  final Map<SourceId, Set<String>> kept = {};

  /// When each choice was made.
  final List<DateTime> times = [];

  @override
  Future<Set<String>?> shown(SourceId source) async => kept[source];

  @override
  Future<void> choose(
    SourceId source,
    Set<String> countries, {
    required DateTime at,
  }) async {
    kept[source] = {...countries};
    times.add(at);
  }
}

/// The channels of [source] in place of the database, and the countries
/// shown in [countries], with no picture arriving: logos show their
/// channel's name.
List<Override> sorted(
  ChannelRepository source, {
  CountryChoiceRepository? countries,
}) => [
  channelRepositoryProvider.overrideWith((ref) => source),
  countryChoiceRepositoryProvider.overrideWith(
    (ref) => countries ?? MemoryCountryChoices(),
  ),
  pictureCacheProvider.overrideWith((ref) => Completer<PictureCache>().future),
];

/// « Mes chaînes », kept in memory.
final class MemoryMyChannels implements MyChannelsRepository {
  /// The numbers of each source, by its identifier.
  final Map<SourceId, Map<String, int>> kept = {};

  /// When each list was kept.
  final List<DateTime> times = [];

  @override
  Future<Map<String, int>?> numbers(SourceId source) async => kept[source];

  @override
  Future<void> keep(
    SourceId source,
    Map<String, int> numbers, {
    required DateTime at,
  }) async {
    kept[source] = {...numbers};
    times.add(at);
  }
}

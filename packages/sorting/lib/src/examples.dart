import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/src/categories.dart';
import 'package:screen_one_sorting/src/channel_sorting.dart';

/// The most entries an example shows: the room of « Avant, après ».
const maxExampleEntries = 7;

/// Examples of what the sorting did, picked in the provider's own list, for
/// the first sorting (`Organisation.dc.html`, « Avant, après »): at most
/// one of each [SortingExampleKind], those the list has.
///
/// - Versions: the channel n° 1 of the [home] country, or the channel
///   with the most versions.
/// - Backups: the channel with a backup and the most versions.
/// - Matches: two channels announcing a match, from two categories: the
///   next to start at [now], then those without time, then those past;
///   those of [home], then international ones, first.
/// - Decorations: entries left out, and a channel of their category.
///
/// The channels of [home], the country of the device as the sorting writes
/// it, come first, as in Mes chaînes; without it, none does. Adult channels
/// are never shown.
List<SortingExample> pickExamples({
  required List<CatalogCategory> categories,
  required List<LiveEntry> entries,
  required SortingResult result,
  required DateTime now,
  String? home,
}) {
  final categoryNames = {
    for (final category in categories) category.id: category.name,
  };
  final positions = <int, int>{};
  for (final (position, entry) in entries.indexed) {
    positions.putIfAbsent(entry.streamId, () => position);
  }
  ExampleEntry line(LiveEntry entry, {bool dropped = false}) => (
    category: categoryNames[entry.categoryId] ?? '',
    name: entry.name,
    dropped: dropped,
  );
  // The entries of a channel, in the provider's order.
  List<LiveEntry> entriesOf(SortedChannel channel) {
    final found = [
      for (final version in channel.versions) ?positions[version.streamId],
    ]..sort();
    return [for (final position in found) entries[position]];
  }

  final channels = [
    for (final channel in result.channels)
      if (channel.genre != ChannelGenre.adult) channel,
  ];
  // The channels of home first, then the most versions, then the
  // provider's order: the sort of Dart is not stable.
  final ranked = _sorted(channels, (a, b) {
    final local = (b.country == home ? 1 : 0) - (a.country == home ? 1 : 0);
    if (local != 0) return local;
    return b.versions.length - a.versions.length;
  });
  final examples = <SortingExample>[];
  final shown = <SortedChannel>{};

  SortingExample example(
    SortingExampleKind kind,
    List<ExampleEntry> lines,
    List<SortedChannel> channels,
  ) {
    shown.addAll(channels);
    return SortingExample(
      kind: kind,
      entries: lines.take(maxExampleEntries).toList(),
      channels: channels,
    );
  }

  final versions =
      ranked
          .where(
            (c) =>
                c.country == home &&
                c.countryNumber == 1 &&
                c.versions.length > 1,
          )
          .firstOrNull ??
      ranked.where((c) => c.versions.length > 1).firstOrNull;
  if (versions != null) {
    examples.add(
      example(
        SortingExampleKind.versions,
        [for (final entry in entriesOf(versions)) line(entry)],
        [versions],
      ),
    );
  }

  final backups = ranked
      .where((c) => c.hasBackup && c.versions.length > 1 && !shown.contains(c))
      .firstOrNull;
  if (backups != null) {
    examples.add(
      example(
        SortingExampleKind.backups,
        [for (final entry in entriesOf(backups)) line(entry)],
        [backups],
      ),
    );
  }

  // A match may still be on two hours after it started.
  final over = now.subtract(_matchLength);
  int group(DateTime? start) => switch (start) {
    null => 1,
    _ when start.isBefore(over) => 2,
    _ => 0,
  };
  final matches = _sorted(
    [
      for (final channel in channels)
        if (channel.event != null) channel,
    ],
    (a, b) {
      final (startA, startB) = (a.event!.start, b.event!.start);
      var order = group(startA) - group(startB);
      if (order != 0) return order;
      // The channels of home, then the international ones, then the others.
      order = _countryRank(a.country, home) - _countryRank(b.country, home);
      if (order != 0 || startA == null || startB == null) return order;
      // The next first; the last past first.
      return group(startA) == 2
          ? startB.compareTo(startA)
          : startA.compareTo(startB);
    },
  );
  if (matches.isNotEmpty) {
    final first = matches.first;
    final second = matches
        .skip(1)
        .where(
          (c) => c.categoryIds.firstOrNull != first.categoryIds.firstOrNull,
        )
        .firstOrNull;
    final picked = [first, ?second];
    examples.add(
      example(SortingExampleKind.matches, [
        for (final channel in picked) line(entriesOf(channel).first),
      ], picked),
    );
  }

  final kept = {
    for (final channel in result.channels)
      for (final version in channel.versions) version.streamId,
  };
  final dropped = <String?, List<LiveEntry>>{};
  for (final entry in entries) {
    if (!kept.contains(entry.streamId)) {
      (dropped[entry.categoryId] ??= []).add(entry);
    }
  }
  if (dropped.isNotEmpty) {
    // The category with the most entries left out that has a channel of
    // home with versions, else one with any channel, else the first.
    final byCount = [...dropped.entries.indexed]
      ..sort((a, b) {
        final order = b.$2.value.length - a.$2.value.length;
        return order != 0 ? order : a.$1 - b.$1;
      });
    SortedChannel? channelOf(String? category) => ranked
        .where(
          (c) =>
              c.versions.length > 1 &&
              !shown.contains(c) &&
              c.categoryIds.contains(category),
        )
        .firstOrNull;
    final withChannel = [
      for (final (_, category) in byCount) (category, channelOf(category.key)),
    ];
    final (category, channel) =
        withChannel.where((c) => c.$2?.country == home).firstOrNull ??
        withChannel.where((c) => c.$2 != null).firstOrNull ??
        withChannel.first;
    final left = channel == null ? maxExampleEntries : 3;
    examples.add(
      example(
        SortingExampleKind.decorations,
        [
          for (final entry in category.value.take(left))
            line(entry, dropped: true),
          if (channel != null)
            for (final entry in entriesOf(channel)) line(entry),
        ],
        [?channel],
      ),
    );
  }
  return examples;
}

int _countryRank(String country, String? home) => switch (country) {
  _ when country == home => 0,
  Regions.international => 1,
  _ => 2,
};

/// How long a match lasts, at most: past it, it is over.
const _matchLength = Duration(hours: 2);

/// [channels] in the order of [compare], then in their own order.
List<SortedChannel> _sorted(
  List<SortedChannel> channels,
  int Function(SortedChannel a, SortedChannel b) compare,
) {
  final ranked = [...channels.indexed]
    ..sort((a, b) {
      final order = compare(a.$2, b.$2);
      return order != 0 ? order : a.$1 - b.$1;
    });
  return [for (final (_, channel) in ranked) channel];
}

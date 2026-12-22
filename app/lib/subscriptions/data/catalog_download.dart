import 'dart:async';

import 'package:logging/logging.dart';
import 'package:screen_one/subscriptions/data/guide_gaps.dart';
import 'package:screen_one/subscriptions/data/open_guide.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';
import 'package:screen_one_sources/screen_one_sources.dart';

final _log = Logger('CatalogDownload');

/// The parts of a catalog, imported one after the other, in this order.
enum ImportPart {
  /// Live channels, then their sorting: first, the use of every day.
  channels,

  /// Movies.
  movies,

  /// Series.
  series,

  /// The TV guide of the channels.
  guide,
}

/// What an import tells along the way.
sealed class ImportNews {
  const new();
}

/// The import of [part] has begun.
final class PartBegun extends ImportNews {
  /// [part] has begun.
  const new(this.part);

  /// The part.
  final ImportPart part;
}

/// [part] is in the database, with [count] entries: channels once sorted
/// (adult ones left out), movies, series, or programs of the guide.
final class PartReady extends ImportNews {
  /// [part] is ready, with [count] entries.
  const new(this.part, this.count);

  /// The part.
  final ImportPart part;

  /// How many entries it holds.
  final int count;
}

/// [part] could not be received this time, because of [failure]. What the
/// database held of it stays as it was.
final class PartFailed extends ImportNews {
  /// [part] failed, because of [failure].
  const new(this.part, this.failure);

  /// The part.
  final ImportPart part;

  /// Why.
  final SourceFailure failure;
}

/// Imports [parts] of the catalog of an Xtream Codes subscription into
/// [database], one after the other, and [tell]s how it goes.
///
/// - Each part is put in use as soon as it is received: the channels can
///   be watched while the movies arrive.
/// - The channels are sorted as soon as they are received, with the help
///   of [references]: one channel for all its versions, under a clean
///   name, with its country and genre. Examples of what the sorting did
///   are kept for the first sorting, those of [home], the country of the
///   device, first.
/// - A part that the provider does not give is told failed, and the next
///   one begins. Any other error stops the import, and is thrown.
/// - The guide keeps the programs of the channels received, when they were
///   received now. It is read from [guideLinks], the user's own guide,
///   when there are any, else from the provider. When the provider's guide
///   says nothing of the main channels of a country shown, [openGuide]
///   fills its gaps, if it is a guide of that country.
///
/// Heavy work: it runs away from the interface (see `CatalogImporter`).
Future<void> downloadCatalog(
  ScreenOneDatabase database, {
  required SourceId source,
  required XtreamClient client,
  required XmltvClient guides,
  required Clock clock,
  required void Function(ImportNews news) tell,
  ReferenceChannels? references,
  String? home,
  Set<ImportPart> parts = const {...ImportPart.values},
  List<Uri> guideLinks = const [],
  OpenGuideReader? openGuide,
}) async {
  Future<void> run(ImportPart part, Future<int> Function() import) async {
    if (!parts.contains(part)) return;
    tell(PartBegun(part));
    try {
      tell(PartReady(part, await import()));
    } on SourceFailure catch (failure) {
      tell(PartFailed(part, failure));
    }
  }

  Future<int> catalog(
    CatalogKind kind,
    Future<int> Function(CatalogImport import) receive, {
    List<CatalogCategory>? categories,
  }) async {
    final import = await CatalogImport.begin(
      database,
      source: source,
      clock: clock,
    );
    try {
      import.addCategories(
        kind,
        categories ?? await client.categories(kind).toList(),
      );
      final count = await receive(import);
      await import.commit();
      return count;
    } on Object {
      await import.abandon();
      rethrow;
    }
  }

  // The guide identifiers of the channels, when they are received now.
  final guideIds = <String>{};
  Set<String>? channels;
  var sortedNow = const <SortedChannel>[];
  await run(ImportPart.channels, () async {
    final categories = await client.categories(CatalogKind.live).toList();
    final entries = <LiveEntry>[];
    await catalog(
      CatalogKind.live,
      categories: categories,
      (import) => import.addLiveChannels(
        client.liveEntries().map((channel) {
          entries.add(channel);
          if (channel.guideId case final id?) guideIds.add(id);
          return channel;
        }),
      ),
    );
    channels = guideIds;
    final sorted = sortChannels(
      categories: categories,
      entries: entries,
      clocks: MatchClocks(
        now: clock.now(),
        serverOffset: await _serverOffset(client),
      ),
      references: references,
    );
    sortedNow = sorted.channels;
    final summary = sorted.summary;
    await ChannelStore(database).replace(
      source,
      sorted.channels,
      figures: (
        entries: summary.entries,
        categories: summary.categories,
        separators: summary.separators,
        junk: summary.junk,
        typos: summary.typos,
      ),
      at: clock.now(),
      examples: pickExamples(
        categories: categories,
        entries: entries,
        result: sorted,
        now: clock.now(),
        home: home,
      ),
    );
    return sorted.channels
        .where((channel) => channel.genre != ChannelGenre.adult)
        .length;
  });
  // Movies and series, then their works: one for all the versions of a
  // title (DECISIONS.md, point 4).
  final works = WorkStore(database);
  Map<String, String> namesOf(List<CatalogCategory> categories) => {
    for (final category in categories) category.id: category.name,
  };
  await run(ImportPart.movies, () async {
    final categories = await client.categories(CatalogKind.movie).toList();
    final entries = <MovieEntry>[];
    final count = await catalog(
      CatalogKind.movie,
      categories: categories,
      (import) => import.addMovies(client.movies().map(entries.added)),
    );
    await works.replace(
      source,
      CatalogKind.movie,
      groupMovies(entries, namesOf(categories)),
    );
    return count;
  });
  await run(ImportPart.series, () async {
    final categories = await client.categories(CatalogKind.series).toList();
    final entries = <SeriesEntry>[];
    final count = await catalog(
      CatalogKind.series,
      categories: categories,
      (import) => import.addSeries(client.series().map(entries.added)),
    );
    await works.replace(
      source,
      CatalogKind.series,
      groupSeries(entries, namesOf(categories)),
    );
    return count;
  });
  await run(ImportPart.guide, () async {
    final import = await GuideImport.begin(
      database,
      source: source,
      clock: clock,
    );
    // The user's own guide is a choice: nothing is added to it.
    final filling = openGuide != null && guideLinks.isEmpty
        ? _fillingOf(
            openGuide.guide,
            sortedNow,
            shown: await CountryChoiceStore(database).shown(source),
            home: home,
          )
        : null;
    try {
      var count = await import.add(
        guides
            .read(
              guideLinks.isEmpty ? client.guideUrls : guideLinks,
              keepChannel: channels?.contains,
            )
            .map((item) {
              if (item is GuideProgram) filling?.gaps.note(item);
              return item;
            }),
      );
      if (filling != null && filling.isNeeded(clock.now())) {
        count += await _fill(import, openGuide!, filling.gaps);
      }
      await import.commit();
      return count;
    } on Object {
      await import.abandon();
      rethrow;
    }
  });
}

/// What [guide] would fill in, among the channels just [sorted]: null when
/// its country is not one of those [shown], or [home] before any choice.
GuideFilling? _fillingOf(
  OpenGuide guide,
  List<SortedChannel> sorted, {
  required Set<String>? shown,
  required String? home,
}) => (shown ?? {?home}).contains(guide.country)
    ? GuideFilling([
        for (final channel in sorted)
          if (channel.country == guide.country) channel,
      ])
    : null;

/// Adds to [import] the programs of the open guide that fall in [gaps].
/// Returns how many. Without it, the guide of the provider stays as it is.
Future<int> _fill(
  GuideImport import,
  OpenGuideReader openGuide,
  GuideGaps gaps,
) async {
  final guide = openGuide.guide;
  try {
    final count = await import.add(
      openGuide.client
          .read([
            guide.link,
          ], keepChannel: (id) => gaps.concerns(guide.listed(id)))
          .expand(
            (item) => switch (item) {
              GuideProgram(:final channelId) => [
                ?gaps.fill(item.copyWith(channelId: guide.listed(channelId))),
              ],
              // The names and the logos are those of the provider.
              GuideChannel() => const <GuideItem>[],
            },
          ),
    );
    _log.info('The guide had gaps: $count programs added.');
    return count;
  } on SourceFailure catch (failure) {
    _log.warning('The gaps of the guide could not be filled: $failure');
    return 0;
  }
}

/// How far the clock of the provider's server is ahead of UTC: the times of
/// the matches in the names of the channels are in its time.
Future<Duration> _serverOffset(XtreamClient client) async {
  try {
    return (await client.account()).serverUtcOffset ?? Duration.zero;
  } on SourceFailure catch (failure) {
    // The times are then read as UTC: a match may be an hour off.
    _log.info('The clock of the server is not known: $failure');
    return Duration.zero;
  }
}

extension<T> on List<T> {
  /// Adds [entry] to the list, and gives it back: the list keeps what a
  /// stream passes on.
  T added(T entry) {
    add(entry);
    return entry;
  }
}

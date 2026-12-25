import 'dart:async';

import 'package:logging/logging.dart';
import 'package:screen_one/subscriptions/data/guide_gaps.dart';
import 'package:screen_one/subscriptions/data/open_guide.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';
import 'package:screen_one_sources/screen_one_sources.dart';

// What the imports of every kind of subscription do alike, once its lists
// are received.

final _log = Logger('ImportSteps');

/// Sorts the live channels [entries], stores them for [source], and gives
/// them.
///
/// The categories are the groups of a [playlist], or those of a provider.
/// The channels of [namedIn], a country, that have no identifier in the TV
/// guide get one from their name: an open guide finds them by it.
Future<List<SortedChannel>> storeSortedChannels(
  ScreenOneDatabase database, {
  required SourceId source,
  required List<CatalogCategory> categories,
  required List<LiveEntry> entries,
  required Clock clock,
  Duration serverOffset = Duration.zero,
  ReferenceChannels? references,
  String? home,
  bool playlist = false,
  String? namedIn,
}) async {
  final result = sortChannels(
    categories: categories,
    entries: entries,
    clocks: MatchClocks(now: clock.now(), serverOffset: serverOffset),
    references: references,
    playlist: playlist,
    home: home,
  );
  final sorted = [
    for (final channel in result.channels)
      if (channel.guideIds.isEmpty && channel.country == namedIn)
        channel.copyWith(guideIds: [guideIdOfName(channel.name)])
      else
        channel,
  ];
  final summary = result.summary;
  await ChannelStore(database).replace(
    source,
    sorted,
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
      result: result,
      now: clock.now(),
      home: home,
    ),
  );
  return sorted;
}

/// How many of the channels [sorted] are told: adult ones are left out.
int countShown(List<SortedChannel> sorted) =>
    sorted.where((channel) => channel.genre != ChannelGenre.adult).length;

/// Imports the TV guide of [source] from [links], addresses of the same
/// guide, and gives the number of its programs. Without any, there is only
/// what [openGuide] fills in.
///
/// Only the [channels] received are kept, by their identifiers in the guide,
/// when they were received now. When the guide says nothing of the main
/// channels of a country shown, [openGuide] fills its gaps among the
/// channels [sorted] now, if it is a guide of that country; it finds them
/// by their names too, when [byName].
Future<int> importGuide(
  ScreenOneDatabase database, {
  required SourceId source,
  required XmltvClient guides,
  required Clock clock,
  required List<Uri> links,
  required Set<String>? channels,
  required OpenGuideReader? openGuide,
  required List<SortedChannel> sorted,
  required String? home,
  bool byName = false,
}) async {
  final import = await GuideImport.begin(
    database,
    source: source,
    clock: clock,
  );
  try {
    final filling = openGuide == null
        ? null
        : _fillingOf(
            openGuide.guide,
            sorted,
            shown: await CountryChoiceStore(database).shown(source),
            home: home,
          );
    var count = 0;
    if (links.isNotEmpty) {
      count += await import.add(
        guides.read(links, keepChannel: channels?.contains).map((item) {
          if (item is GuideProgram) filling?.gaps.note(item);
          return item;
        }),
      );
    }
    if (filling != null && filling.isNeeded(clock.now())) {
      count += await _fill(
        import,
        openGuide!,
        filling.gaps,
        byName ? GuideNames(openGuide.guide, sorted) : null,
      );
    }
    await import.commit();
    return count;
  } on Object {
    await import.abandon();
    rethrow;
  }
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

/// Adds to [import] the programs of the open guide that fall in [gaps], for
/// the channels found by their identifiers, or by [names]. Returns how
/// many. Without it, the guide of the provider stays as it is.
Future<int> _fill(
  GuideImport import,
  OpenGuideReader openGuide,
  GuideGaps gaps,
  GuideNames? names,
) async {
  final guide = openGuide.guide;
  try {
    final count = await import.add(
      openGuide.client
          .read(
            [guide.link],
            // The names of a channel come with it: all are read to find one.
            keepChannel: names == null
                ? (id) => gaps.concerns(guide.listed(id))
                : null,
          )
          .expand(
            (item) => switch (item) {
              GuideProgram(:final channelId) => [
                ?gaps.fill(
                  item.copyWith(
                    channelId:
                        names?.listed(channelId) ?? guide.listed(channelId),
                  ),
                ),
              ],
              // The names and the logos are those of the provider.
              GuideChannel() => _noted(names, item),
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

List<GuideItem> _noted(GuideNames? names, GuideChannel channel) {
  names?.note(channel);
  return const [];
}

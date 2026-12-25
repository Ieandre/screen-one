import 'package:intl/intl.dart';
import 'package:screen_one/device/computer.dart';
import 'package:screen_one/first_sorting/ui/channel_text.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/guide_grid.dart';
import 'package:screen_one/live/state/guide_lists.dart';
import 'package:screen_one/live/state/guide_panels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/ui/live_text.dart';
import 'package:screen_one/subscriptions/state/catalog_import.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// What the guide says of the programme selected, at the top
/// (`GuideTV.dc.html`).
typedef GuideHeroText = ({
  String state,
  bool live,
  bool stateMuted,
  String time,
  String title,
  bool titleMuted,
  String meta,
  List<String> badges,
  String overview,
  double? progress,
  String remaining,
});

/// What the TV guide says: the day, its cells, the programme selected.
extension GuideWording on AppLocalizations {
  /// [time] as a day: « Lundi 7 décembre ».
  String dayOf(DateTime time) => toBeginningOfSentenceCase(
    DateFormat.MMMMEEEEd(localeName).format(time.toLocal()),
    localeName,
  );

  /// The name of a [pill], showing [shown]: « Sport », or « Sport ·
  /// beIN SPORTS » for a genre one of whose subgroups is shown.
  String pillName(ListPill pill, LiveList shown) {
    final genre = pill.genre;
    if (genre == null) {
      return switch (pill.list) {
        GenreList(whole: true, genre: ChannelGenre.events) => guideTonight,
        GenreList(whole: true) => guideWholeGenre,
        GenreList(:final subgroup?) => subgroupName(subgroup),
        GenreList(others: true) => genreOther,
        final list => listName(list),
      };
    }
    final name = genreName(genre.genre);
    return switch (shown) {
      GenreList(whole: false, :final subgroup) when pill.holds(shown) =>
        guideGenrePart(
          name,
          subgroup == null ? genreOther : subgroupName(subgroup),
        ),
      _ => name,
    };
  }

  /// The names of [countries], in their order: « France, International ».
  String countryNamesOf(List<String> countries) =>
      [for (final code in countries) countryName(code)].join(', ');

  /// What the pill « Pays et régions » says of the [countries] shown:
  /// « France, International », « France +2 ».
  String countriesValueOf(List<String> countries) => switch (countries) {
    [] => '',
    [final only] => countryName(only),
    [final first, final second] => guideCountriesTwo(
      countryName(first),
      countryName(second),
    ),
    [final first, ...final more] => guideCountriesMore(
      countryName(first),
      more.length,
    ),
  };

  /// [row] in the panel « Pays et régions ».
  PickRow countryRowOf(CountryRow row) => (
    label: countryName(row.code),
    sub: row.shown
        ? guideCountryShown
        : row.visited
        ? guideCountryVisited
        : guideCountryInfo(
            continentName(row.continent?.name ?? ''),
            guideCountryChannels(row.channels),
          ),
    ticked: row.shown,
    actions: [
      for (final action in actionsOf(row))
        switch (action) {
          CountryAction.browse => guideBrowse,
          CountryAction.endVisit => guideEndVisit,
          CountryAction.show => guideAlwaysShow,
          CountryAction.hide => guideStopShowing,
        },
    ],
  );

  /// [category] in the panel « Listes du fournisseur »: ticked when it is
  /// the [current] list.
  PickRow categoryRowOf(ProviderCategory category, {required bool current}) => (
    label: category.name,
    sub: guideCategoryInfo(
      guideCountryChannels(category.channels),
      guideCategoryEntries(category.entries),
    ),
    ticked: current,
    actions: const [],
  );

  /// What the guide says when [list] has no channel.
  String emptyOf(LiveList list) => switch (list) {
    MineList() => onComputer ? guideEmptyMineMouse : guideEmptyMine,
    RecentList() => guideEmptyRecent,
    GenreList(whole: true, genre: ChannelGenre.events) => guideEmptyEvents,
    GenreList() || ProviderList() => guideEmptyGenre,
  };

  /// What the grid says of [list], empty, while [import] is known: the
  /// channels may be on their way, or may not have come.
  String emptyDuring(ImportProgress? import, LiveList list) => switch (import) {
    final it? when it.awaits(ImportPart.channels) => guideEmptyComing,
    final it? when it.lacks(ImportPart.channels) => guideEmptyFailed,
    _ => emptyOf(list),
  };

  /// The cell [slot] of [channel], in a grid from [gridStart], at [now].
  GuideSlot cellOf(
    SortedChannel channel,
    GuideTimeSlot slot, {
    required DateTime gridStart,
    required DateTime now,
  }) {
    final (start, end) = _timesOf(slot);
    final shown =
        slot.kind == GuideSlotKind.program || slot.kind == GuideSlotKind.event;
    final live = shown && !start.isAfter(now) && end.isAfter(now);
    return (
      start: GuideTimes.minutesBetween(gridStart, slot.start),
      end: GuideTimes.minutesBetween(gridStart, slot.end),
      title: _titleOf(channel, slot),
      time: switch ((slot.kind, slot.program)) {
        (GuideSlotKind.program, final program?) => timesOf(program),
        (GuideSlotKind.event, _) => liveTimes(clockOf(start), clockOf(end)),
        _ => '',
      },
      missing: !shown,
      live: live,
      past: shown && !end.isAfter(now),
      progress: live && end.difference(start) <= LiveWording.allDay
          ? _elapsed(start, end, now)
          : 0,
    );
  }

  /// What the guide says of [slot], the cell selected of [live], at [now],
  /// [home] being the first of the countries shown.
  GuideHeroText heroOf(
    LiveChannel live,
    GuideTimeSlot slot, {
    required DateTime now,
    required String home,
  }) {
    final channel = live.channel;
    final event = channel.event;
    switch (slot.kind) {
      case GuideSlotKind.noGuide ||
          GuideSlotKind.noEvent ||
          GuideSlotKind.notStarted:
        final start = event?.start;
        return (
          state: switch (slot.kind) {
            GuideSlotKind.noEvent => guideStateNoEvent,
            GuideSlotKind.notStarted => liveNotStarted,
            _ => guideStateNoGuide,
          },
          live: false,
          stateMuted: true,
          time: '',
          title: channel.name,
          titleMuted: true,
          meta: liveWithCountry(
            channelPath(channel),
            countryName(channel.country),
          ),
          badges: const [],
          overview: switch (slot.kind) {
            GuideSlotKind.notStarted when event != null && start != null =>
              guideEventLater(clockOf(start), event.title),
            GuideSlotKind.noEvent => guideNothingTonight,
            _ => '',
          },
          progress: null,
          remaining: '',
        );
      case GuideSlotKind.program || GuideSlotKind.event:
        final (start, end) = _timesOf(slot);
        final onAir = !start.isAfter(now) && end.isAfter(now);
        final allDay = end.difference(start) > LiveWording.allDay;
        final program = slot.program?.program;
        final year = program?.year;
        return (
          state: onAir
              ? liveOnAir
              : !end.isAfter(now)
              ? guideStateOver
              : _startOf(start, now),
          live: onAir,
          stateMuted: !onAir && !end.isAfter(now),
          time: allDay
              ? liveAllDay
              : guideTimeAndLength(
                  liveTimes(clockOf(start), clockOf(end)),
                  durationOf(end.difference(start)),
                ),
          title: program?.title ?? event?.title ?? channel.name,
          titleMuted: false,
          meta: program == null
              ? event?.competition ?? ''
              : program.subtitle ??
                    [
                      ?program.categories.firstOrNull,
                      if (year != null) '$year',
                    ].join(' · '),
          badges: [?program?.rating, if (program?.isNew ?? false) liveNew],
          overview: program?.description ?? '',
          progress: onAir && !allDay ? _elapsed(start, end, now) : null,
          remaining: onAir && !allDay
              ? liveRemaining(durationOf(end.difference(now)))
              : '',
        );
    }
  }

  /// Next to the channel, in the guide: its number in « Mes chaînes », and
  /// its country when it is not [home].
  String channelInfoOf(LiveChannel live, String home) {
    final (:channel, :number) = live;
    return [
      if (number != null) liveNumber(number),
      if (channel.country != home) countryName(channel.country),
    ].join(' · ');
  }

  String _titleOf(SortedChannel channel, GuideTimeSlot slot) =>
      switch (slot.kind) {
        GuideSlotKind.program => slot.program?.program.title ?? liveNoGuide,
        GuideSlotKind.event => channel.event?.title ?? liveNoGuide,
        GuideSlotKind.noGuide => liveNoGuide,
        GuideSlotKind.noEvent || GuideSlotKind.notStarted => guideStateNoEvent,
      };

  /// When [start] is, from [now]: today, after midnight, or tomorrow.
  String _startOf(DateTime start, DateTime now) {
    final local = start.toLocal();
    final today = now.toLocal();
    if (local.year == today.year &&
        local.month == today.month &&
        local.day == today.day) {
      return guideStateAt(clockOf(start));
    }
    return local.hour < _morning ? guideStateNight : guideStateTomorrow;
  }

  /// Programmes before this hour, the next day, are said to be « this
  /// night ».
  static const _morning = 6;

  static (DateTime, DateTime) _timesOf(GuideTimeSlot slot) => switch (slot) {
    (program: final program?, start: _, :final end, kind: _) => (
      program.program.start,
      program.end ?? end,
    ),
    _ => (slot.start, slot.end),
  };

  static double _elapsed(DateTime start, DateTime end, DateTime now) =>
      now.difference(start).inSeconds / end.difference(start).inSeconds;
}

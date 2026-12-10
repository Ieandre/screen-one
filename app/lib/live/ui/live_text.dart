import 'package:intl/intl.dart';
import 'package:screen_one/first_sorting/ui/channel_text.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/live_programs.dart';
import 'package:screen_one/live/state/live_session.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// What the banner says of the programme on air (`Direct.dc.html`).
typedef LiveProgramText = ({
  String time,
  String title,
  bool muted,
  String meta,
  List<String> badges,
});

/// What the live screens say: times, durations, programmes.
extension LiveWording on AppLocalizations {
  /// A programme longer than this runs around the clock.
  static const allDay = Duration(hours: 10);

  /// [time] on the device: « 21:47 ».
  String clockOf(DateTime time) =>
      DateFormat.Hm(localeName).format(time.toLocal());

  /// [duration], to the minute: « 42 min », « 1 h 05 ».
  String durationOf(Duration duration) {
    final minutes = duration.inMinutes;
    if (minutes < Duration.minutesPerHour) return durationMinutes(minutes);
    return durationHours(
      minutes ~/ Duration.minutesPerHour,
      '${minutes % Duration.minutesPerHour}'.padLeft(2, '0'),
    );
  }

  /// The name of [list]: « Mes chaînes ».
  String listName(LiveList list) => switch (list) {
    MineList() => liveListMine,
    RecentList() => liveListRecent,
    GenreList(:final genre, :final subgroup, :final others) => switch ((
      subgroup,
      others,
    )) {
      (final subgroup?, _) => genrePath(
        genreName(genre),
        subgroupName(subgroup),
      ),
      (null, true) => genrePath(genreName(genre), genreOther),
      (null, false) => genreName(genre),
    },
  };

  /// When [program] runs: « 21:10 – 22:45 ».
  String timesOf(TimedProgram program) {
    final start = program.program.start;
    final end = program.end;
    if (end == null) return clockOf(start);
    if (end.difference(start) > allDay) return liveAllDay;
    return liveTimes(clockOf(start), clockOf(end));
  }

  /// How far [program] is at [now], from 0 to 1; null when it has no end,
  /// or runs around the clock.
  double? progressOf(TimedProgram? program, DateTime now) {
    final end = program?.end;
    if (program == null || end == null) return null;
    final start = program.program.start;
    final length = end.difference(start);
    if (length > allDay || length <= Duration.zero) return null;
    return (now.difference(start).inSeconds / length.inSeconds).clamp(0, 1);
  }

  /// What is left of [program] at [now]: « Il reste 58 min »; nothing when
  /// it has no [progressOf].
  String remainingOf(TimedProgram? program, DateTime now) {
    final end = program?.end;
    if (program == null || end == null) return '';
    if (progressOf(program, now) == null) return '';
    final length = end.difference(program.program.start);
    final minutes = (end.difference(now).inSeconds / Duration.secondsPerMinute)
        .ceil();
    return liveRemaining(
      durationOf(Duration(minutes: minutes.clamp(0, length.inMinutes))),
    );
  }

  /// What the banner says of [channel], showing [program], or what it
  /// announces without one.
  LiveProgramText programOf(SortedChannel channel, TimedProgram? program) {
    if (program != null) {
      final guide = program.program;
      final year = guide.year;
      return (
        time: timesOf(program),
        title: guide.title,
        muted: false,
        meta:
            guide.subtitle ??
            [
              ?guide.categories.firstOrNull,
              if (year != null) '$year',
            ].join(' · '),
        badges: [?guide.rating, if (guide.isNew) liveNew],
      );
    }
    final event = channel.event;
    if (channel.genre == ChannelGenre.events) {
      if (event == null) {
        return (
          time: liveEventChannel,
          title: liveNoEvent,
          muted: true,
          meta: '',
          badges: const [],
        );
      }
      final start = event.start;
      final competition = event.competition;
      return (
        time: competition == null
            ? liveNotStarted
            : liveEventNotStarted(competition),
        title: start == null
            ? event.title
            : liveEventSoon(clockOf(start), event.title),
        muted: false,
        meta: '',
        badges: const [],
      );
    }
    return (
      time: liveNoGuideLine,
      title: liveNoGuide,
      muted: true,
      meta: '',
      badges: const [],
    );
  }

  /// Under the logo of the channel of [live]: its number in « Mes
  /// chaînes », or where it is sorted; with its country when it is not one
  /// of [countries].
  String placeOf(LiveChannel live, Set<String> countries) {
    final (:channel, :number) = live;
    final place = number == null ? channelPath(channel) : liveNumber(number);
    return countries.contains(channel.country)
        ? place
        : liveWithCountry(place, channel.country);
  }

  /// What a [notice] tells.
  String noticeOf(LiveNotice notice) => switch (notice) {
    VersionSwitched(:final from, :final to) => liveVersionSwitched(
      versionName(from),
      versionName(to),
    ),
    NumberMissing(:final number) => liveNumberMissing(number),
    ChannelDown(:final name) => liveChannelDown(name),
  };

  /// The name of [version]: « FHD », « Secours ».
  String versionName(ChannelVersion version) =>
      version.backup ? qualityBackup : qualityName(version.quality);
}

import 'package:intl/intl.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/live_session.dart';
import 'package:screen_one/live/state/live_trouble.dart';
import 'package:screen_one/live/ui/live_text.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// What a trouble screen says (`Erreur*.dc.html`): its `title`, its
/// `text`, what comes next (`note`) when the app does not try again by
/// itself, and its `details`.
typedef TroubleText = ({
  String title,
  String text,
  String? note,
  List<TroubleLine> details,
});

/// What the screens « Quand ça ne va pas » of a live channel say.
extension TroubleWording on AppLocalizations {
  /// What the screen of a subscription stopped says
  /// (`ErreurExpire.dc.html`), at the opening or while watching.
  TroubleText accountTextOf(AccountTrouble trouble) {
    final AccountTrouble(:problem, :endedAt, :at) = trouble;
    return (
      title: switch (problem) {
        AccountProblem.expired => troubleExpiredTitle,
        AccountProblem.suspended => troubleSuspendedTitle,
        AccountProblem.refused => troubleRefusedTitle,
      },
      text: switch (problem) {
        AccountProblem.expired when endedAt != null =>
          '${troubleExpiredOn(_dayOf(endedAt, at))} $troubleExpiredRenew',
        AccountProblem.expired => troubleExpiredRenew,
        AccountProblem.suspended => troubleSuspendedText,
        AccountProblem.refused => troubleRefusedText,
      },
      note: troubleAccountNote,
      details: [
        if (endedAt != null)
          (
            label: troubleDetailEnd,
            value: DateFormat.yMMMMEEEEd(localeName).format(endedAt.toLocal()),
          ),
        (
          label: troubleDetailAnswer,
          value: troubleDetailAnswerOf(problem.name),
        ),
        (label: troubleDetailTime, value: clockOf(at)),
      ],
    );
  }

  /// What the screen of [trouble] says, while watching [channel].
  TroubleText troubleOf(LiveTrouble trouble, SortedChannel channel) =>
      switch (trouble) {
        ChannelTrouble(:final tried, :final at) => (
          title: troubleChannelTitle(channel.name),
          text: troubleChannelText(tried.length),
          note: null,
          details: [
            (
              label: troubleDetailChannel,
              value: troubleDetailTried(channel.name, tried.length),
            ),
            ..._triesOf(tried, channel),
            (label: troubleDetailServer, value: troubleDetailServerAnswers),
            (label: troubleDetailTime, value: clockOf(at)),
          ],
        ),
        ConnectionTrouble() ||
        ServerTrouble() ||
        AccountTrouble() ||
        ScreensTrouble() => sourceTroubleOf(trouble),
      };

  /// What the screen of [trouble] says, a trouble of the source rather
  /// than of a channel: the connection, the server, the subscription, the
  /// screens. A [ChannelTrouble] needs its channel: see [troubleOf].
  TroubleText sourceTroubleOf(LiveTrouble trouble) => switch (trouble) {
    ChannelTrouble() => throw ArgumentError.value(
      trouble,
      'trouble',
      'A trouble of a channel needs the channel',
    ),
    ConnectionTrouble(:final at) => (
      title: troubleConnectionTitle,
      text: troubleConnectionText,
      note: null,
      details: [
        (label: troubleDetailInternet, value: troubleDetailInternetLost),
        (label: troubleDetailServer, value: troubleDetailServerOffline),
        (label: troubleDetailStop, value: _secondsOf(at)),
      ],
    ),
    ServerTrouble(:final at) => (
      title: troubleServerTitle,
      text: troubleServerText,
      note: null,
      details: [
        (label: troubleDetailServer, value: troubleDetailServerSilent),
        (label: troubleDetailInternet, value: troubleDetailInternetWorks),
        (label: troubleDetailTime, value: clockOf(at)),
      ],
    ),
    AccountTrouble() => accountTextOf(trouble),
    ScreensTrouble(:final allowed, :final used, :final cut, :final at) => (
      title: troubleScreensTitle,
      text: cut
          ? troubleScreensCutText(allowed)
          : troubleScreensFullText(allowed),
      note: cut ? troubleScreensCutNote : troubleScreensFullNote,
      details: [
        (label: troubleDetailAllowed, value: '$allowed'),
        (label: troubleDetailUsed, value: troubleDetailUsedBy(used)),
        (label: troubleDetailStop, value: _secondsOf(at)),
        (label: troubleDetailAnswer, value: troubleDetailAnswerOf('')),
      ],
    ),
  };

  /// What a notification says of [notice], a trouble that remains or ends;
  /// null when it says nothing.
  String? troubleNoticeOf(LiveNotice notice) => switch (notice) {
    TroubleRemains(trouble: ConnectionTrouble()) => troubleStillConnection,
    TroubleRemains(trouble: ServerTrouble()) => troubleStillServer,
    TroubleRemains(trouble: AccountTrouble(:final problem)) =>
      troubleStillAccount(problem.name),
    TroubleRemains(trouble: ScreensTrouble()) => troubleStillScreens,
    TroubleEnded(trouble: ConnectionTrouble()) => troubleConnectionBack,
    TroubleEnded(trouble: ServerTrouble()) => troubleServerBack,
    TroubleEnded(trouble: ScreensTrouble()) => troubleResumedHere,
    _ => null,
  };

  /// Why a version did not play, in words: « Introuvable ».
  String versionFailureOf(PlaybackFailure failure) =>
      troubleVersionFailure(switch (failure) {
        StreamUnreachable() => 'silent',
        StreamNotFound() => 'missing',
        StreamRefused() => 'refused',
        StreamUnplayable() => 'unplayable',
        StreamInterrupted() => 'stopped',
        PlaybackFailed() => 'other',
      });

  /// What was watched, top left: « 1 · TF1 », or its name alone.
  String watchedOf(SortedChannel channel, int? number) =>
      number == null ? channel.name : troubleWatched(number, channel.name);

  List<TroubleLine> _triesOf(List<VersionTry> tried, SortedChannel channel) {
    final names = versionNames(channel.versions);
    return [
      for (final (:version, :failure) in tried)
        (
          label: switch (channel.versions.indexOf(version)) {
            -1 => versionName(version),
            final index => names[index],
          },
          value: versionFailureOf(failure),
        ),
    ];
  }

  /// [time] to the second: « 21:46:58 ».
  String _secondsOf(DateTime time) =>
      DateFormat.Hms(localeName).format(time.toLocal());

  /// The [day], « 6 décembre », with its year when it is not that of [now].
  String _dayOf(DateTime day, DateTime now) {
    final local = day.toLocal();
    return (local.year == now.toLocal().year
            ? DateFormat.MMMMd(localeName)
            : DateFormat.yMMMMd(localeName))
        .format(local);
  }
}

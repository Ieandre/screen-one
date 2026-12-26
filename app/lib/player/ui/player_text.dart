import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/ui/live_text.dart';
import 'package:screen_one/live/ui/trouble_text.dart';
import 'package:screen_one/player/state/online_subtitles.dart';
import 'package:screen_one/player/state/playback_plan.dart';
import 'package:screen_one/player/state/player_session.dart';
import 'package:screen_one/player/state/subtitle_rows.dart';
import 'package:screen_one/subscriptions/ui/source_text.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';
import 'package:screen_one_player/screen_one_player.dart';

/// What the player says (`Lecteur.dc.html`).
extension PlayerWording on AppLocalizations {
  /// A time in the video: « 28:12 », « 1:12:40 ».
  String timeOf(Duration time) {
    final seconds = time.inSeconds.abs();
    final hours = seconds ~/ Duration.secondsPerHour;
    final minutes = seconds ~/ Duration.secondsPerMinute % 60;
    final rest = '${seconds % Duration.secondsPerMinute}'.padLeft(2, '0');
    return hours > 0
        ? '$hours:${'$minutes'.padLeft(2, '0')}:$rest'
        : '$minutes:$rest';
  }

  /// The episode of [item]: « S3 · É2 · Le Pacte »; null for a movie.
  String? episodeLineOf(PlayItem item) {
    final season = item.season;
    final episode = item.episode;
    if (season == null || episode == null) return null;
    final title = item.episodeTitle;
    return title == null || title.isEmpty
        ? playerEpisodeShort(season, episode)
        : playerEpisodeLine(season, episode, title);
  }

  /// The jump of a press on the bar, [step] [direction] (1 forward, −1
  /// back): « +1 min », « −10 s ».
  String jumpOf(Duration step, int direction) {
    final sign = direction < 0 ? '−' : '+';
    final seconds = step.inSeconds;
    return seconds >= Duration.secondsPerMinute &&
            seconds % Duration.secondsPerMinute == 0
        ? playerJumpMinutes(sign, seconds ~/ Duration.secondsPerMinute)
        : playerJumpSeconds(sign, seconds);
  }

  /// How the subtitles are moved in time: « Affichés 0,4 s plus tard ».
  String syncOf(Duration delay) {
    final seconds = delay.inMilliseconds.abs() / Duration.millisecondsPerSecond;
    if (delay == Duration.zero) return playerSyncNone;
    return delay.isNegative
        ? playerSyncEarlier(seconds)
        : playerSyncLater(seconds);
  }

  /// What a notification says of the delay kept for a title of [kind].
  String syncKeptOf(Duration delay, CatalogKind kind) {
    final seconds = delay.inMilliseconds.abs() / Duration.millisecondsPerSecond;
    if (delay == Duration.zero) return playerSyncKeptNone;
    final of = kind.name;
    return delay.isNegative
        ? playerSyncKeptEarlier(seconds, of)
        : playerSyncKeptLater(seconds, of);
  }

  /// The variant of subtitles: « Complets », « Forcés ».
  String subtitleVariantOf(MediaTrack track) =>
      track.isForced ? playerSubtitlesForced : playerSubtitlesFull;

  /// The subtitles [track], the [number]th, as a notification says it:
  /// « Français (complets) ».
  String subtitlesNamed(MediaTrack track, {required int number}) =>
      playerSubtitlesNamed(
        _languageOrName(track, number),
        track.isForced ? playerSubtitlesForcedShort : playerSubtitlesFullShort,
      );

  /// The name of [track], the [number]th of its kind, without its variant:
  /// « Français ».
  String trackLabelOf(MediaTrack track, {required int number}) {
    final name = _languageOrName(track, number);
    return track.isAudioDescription
        ? trackVariant(name, trackAudioDescription)
        : name;
  }

  String _languageOrName(MediaTrack track, int number) {
    final label = track.label?.trim();
    return languageOf(track.language) ??
        (label == null || label.isEmpty ? null : label) ??
        trackNumbered(number);
  }

  /// The language [code] (ISO 639-1) of subtitles found online.
  String onlineLanguageOf(String code) => languageOf(code) ?? code;

  /// What tells the subtitles of [row] from the others of their language.
  String onlineVariantOf(OnlineSubtitlesRow row) => [
    if (!row.isOnly) playerOnlineVersion(row.number),
    if (row.files.first.isHearingImpaired) playerOnlineHearingImpaired,
    if (row.files.first.isMachineMade) playerOnlineMachineMade,
  ].join(' · ');

  /// What « En ligne » says when it lacks subtitles in the language of the
  /// viewer.
  String? onlineNoteOf(OnlineSubtitles online) => switch (online.search) {
    OnlineSearch.none || OnlineSearch.searching => playerOnlineSearching,
    OnlineSearch.failed => playerOnlineUnreachable,
    OnlineSearch.done when online.found.values.first.isNotEmpty => null,
    OnlineSearch.done => playerOnlineNone,
  };

  /// What the button that skips a segment of [kind] says.
  String skipOf(SkipKind kind) => switch (kind) {
    SkipKind.recap => playerSkipRecap,
    SkipKind.intro => playerSkipIntro,
  };

  /// What [notice] tells; null when it tells nothing.
  String? playerNoticeOf(PlayerNotice notice) => switch (notice) {
    Resumed(:final at) => playerResumed(timeOf(at)),
    EpisodeStarted(:final item, :final automatic) => switch (episodeLineOf(
      item,
    )) {
      null => null,
      final line =>
        automatic ? playerNextAutomatic(line) : playerNextChosen(line),
    },
    OnlineSubtitlesShown(:final language) => playerSubtitlesChosen(
      playerSubtitlesNamed(onlineLanguageOf(language), playerOnlineShort),
    ),
    OnlineSubtitlesFailed(:final none) =>
      none ? playerOnlineNoneInLanguage : playerOnlineFailed,
    SegmentSkipped(:final kind) => switch (kind) {
      SkipKind.recap => playerRecapSkipped,
      SkipKind.intro => playerIntroSkipped,
    },
    LastEpisode() => playerLastEpisode,
    SourceNotice(:final notice) => troubleNoticeOf(notice),
  };

  /// The technical information of the video, as [playback] tells it: the
  /// picture, the sound, the data received ahead, and the kind of [source].
  /// Never its address.
  List<LiveTechLine> playerTechOf(
    PlaybackState playback,
    Subscription? source,
  ) {
    final video = playback.video;
    final audio = playback.audioTracks.indexed
        .where((track) => track.$2.isSelected)
        .firstOrNull;
    final buffered =
        playback.buffered.inMilliseconds / Duration.millisecondsPerSecond;
    return [
      if (video != null) (label: liveTechVideo, value: videoText(video)),
      if (audio case (final index, final track))
        (label: liveTechAudio, value: audioText(track, number: index + 1)),
      (label: liveTechBuffer, value: liveTechSeconds(buffered)),
      (label: liveTechSource, value: sourceKindOf(source)),
    ];
  }

  /// What the screen of [trouble] says, while playing [item] of a title of
  /// [kind].
  TroubleText playerTroubleOf(
    PlayerTrouble trouble,
    PlayItem item,
    CatalogKind kind,
  ) {
    if (trouble.cause case final cause?) return sourceTroubleOf(cause);
    final episode = episodeLineOf(item);
    return (
      title: kind == CatalogKind.series
          ? playerTroubleEpisode
          : playerTroubleMovie,
      text: playerTroubleText,
      note: null,
      details: [
        if (episode == null)
          (label: playerDetailMovie, value: item.title)
        else
          (label: playerDetailEpisode, value: '${item.title} · $episode'),
        (label: troubleDetailAnswer, value: versionFailureOf(trouble.failure)),
        (label: troubleDetailServer, value: troubleDetailServerAnswers),
        (label: troubleDetailTime, value: clockOf(trouble.at)),
      ],
    );
  }
}

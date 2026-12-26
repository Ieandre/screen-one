import 'dart:math';

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';

/// The rules of the player that need no screen: when a video counts as
/// watched, where it resumes, how far the remote moves through it, which
/// tracks play first (`DECISIONS.md`, point 6, « Maquette du lecteur »).
abstract final class PlayerRules {
  /// The controls hide after this long without a key, while the video
  /// plays.
  static const controlsShown = Duration(seconds: 5);

  /// The progress is kept this often while the video plays; and on pause,
  /// on a change of episode, on leaving.
  static const progressEvery = Duration(seconds: 15);

  /// The end of an episode shows this long before its end, when nothing
  /// tells where the credits start (`DECISIONS.md`, point 6).
  static const endingLead = Duration(seconds: 100);

  /// The next episode starts by itself after this countdown.
  static const countdown = 10;

  /// A video is resumed only past this point: before, it starts again.
  static const resumeFrom = Duration(seconds: 10);

  /// A video counts as watched once what is left is at most this share of
  /// its length…
  static const watchedShare = 0.05;

  /// … or at most [endingLead], the credits of most episodes…
  static const Duration watchedLeft = endingLead;

  /// … but never more than this share of it: a short video is watched to
  /// near its end.
  static const watchedMostShare = 0.25;

  /// A seek waits this long after the last press, while the remote moves
  /// through the video: the stream is asked once for the place aimed at.
  static const seekWait = Duration(milliseconds: 500);

  /// The bubble over the bar shows this long after the last press.
  static const bubbleShown = Duration(seconds: 2);

  /// « Réécouter » goes back this far.
  static const replay = Duration(seconds: 5);

  /// The buttons « Reculer » and « Avancer » move this far.
  static const buttonStep = Duration(seconds: 10);

  /// How many files of subtitles found online are tried before giving up:
  /// some cannot be read, or are in another language than they say.
  static const onlineTries = 4;

  /// The speeds of the player, in the order a press goes through them.
  static const speeds = [1.0, 1.25, 1.5, 0.75];

  /// Whether a video [duration] long, at [position], counts as watched;
  /// [ended] when its end was reached.
  static bool isWatched({
    required Duration position,
    required Duration? duration,
    bool ended = false,
  }) {
    if (ended) return true;
    if (duration == null || duration <= Duration.zero) return false;
    final left = duration - position;
    final share = duration * watchedShare;
    final most = duration * watchedMostShare;
    final allowed = Duration(
      microseconds: min(
        max(share.inMicroseconds, watchedLeft.inMicroseconds),
        most.inMicroseconds,
      ),
    );
    return left <= allowed;
  }

  /// Where a video resumes, from its [progress] kept: null to start from
  /// the beginning, [fromStart], watched, or barely started.
  static Duration? resumeAt(WatchProgress? progress, {bool fromStart = false}) {
    if (fromStart || progress == null || progress.finished) return null;
    final duration = progress.duration;
    if (progress.position < resumeFrom) return null;
    if (isWatched(
      position: progress.position,
      duration: duration > Duration.zero ? duration : null,
    )) {
      return null;
    }
    return progress.position;
  }

  /// The segments of an episode hold for a video at most this much longer or
  /// shorter than the one they were timed on: past it, it is another cut.
  static const segmentsTolerance = Duration(seconds: 15);

  /// Credits said to start before this share of the video are a mistake.
  static const creditsFromShare = 0.75;

  /// A segment is no longer offered when less than this is left of it.
  static const skipLeast = Duration(seconds: 1);

  /// Whether [segments] hold for a video [duration] long.
  static bool segmentsHold(EpisodeSegments segments, Duration duration) {
    final timed = segments.duration;
    return timed != null && (timed - duration).abs() <= segmentsTolerance;
  }

  /// Where the end of an episode [duration] long shows: at its [credits],
  /// when they are known, else [lead] before its end. Null when it never
  /// does: the settings say so, or the episode is too short.
  static Duration? endingAt({
    required Duration duration,
    required Duration? lead,
    Duration? credits,
  }) {
    if (lead == null) return null;
    if (credits != null &&
        credits < duration &&
        credits >= duration * creditsFromShare) {
      return credits;
    }
    return duration < lead * 3 ? null : duration - lead;
  }

  /// The segment of [skips] to skip at [position].
  static SkipSegment? skipAt(List<SkipSegment> skips, Duration position) =>
      skips
          .where((it) => position >= it.start && position < it.end - skipLeast)
          .firstOrNull;

  /// The next speed after [speed], round [speeds].
  static double nextSpeed(double speed) {
    final index = speeds.indexWhere((it) => (it - speed).abs() < 0.01);
    return speeds[(index + 1) % speeds.length];
  }

  /// When the video ends, seen from [now], with [left] to play at
  /// [speed].
  static DateTime endsAt(DateTime now, Duration left, double speed) =>
      now.add(left * (1 / (speed <= 0 ? 1 : speed)));
}

/// The steps of the remote on the bar: the same way within [window] of
/// the last press, each press goes further (10 s, then 30 s, 1 min, 2 min,
/// 5 min).
final class SeekSteps {
  /// Steps that grow while the presses go on.
  new({this.window = const Duration(milliseconds: 900)});

  /// The presses this close go on from each other.
  final Duration window;

  /// The steps, in seconds, press after press.
  static const steps = [10, 10, 10, 30, 30, 60, 60, 120, 120, 300];

  int _presses = 0;
  int _direction = 0;
  DateTime? _last;

  /// The step of a press [direction] (1 forward, −1 back) [at] that time.
  Duration press(int direction, DateTime at) {
    final last = _last;
    final goesOn =
        direction == _direction && last != null && at.difference(last) < window;
    _presses = goesOn ? _presses + 1 : 0;
    _direction = direction;
    _last = at;
    return Duration(seconds: steps[min(_presses, steps.length - 1)]);
  }

  /// The next press starts again from the first step.
  void reset() {
    _presses = 0;
    _direction = 0;
    _last = null;
  }
}

/// The steps of the remote on the bar of the subtitles: 0.1 s a press,
/// 0.5 s once held (the presses come quick, within [window] of each other,
/// for [held] of them), up to [most] each way.
final class SyncSteps {
  /// Steps of tenths of a second.
  new({this.window = const Duration(milliseconds: 350), this.held = 12});

  /// The presses this close go on from each other.
  final Duration window;

  /// After this many presses that go on, the step grows.
  final int held;

  /// The most the subtitles move, each way, in tenths of a second.
  static const most = 300;

  /// The small step, and the step once held, in tenths of a second.
  static const (int, int) _steps = (1, 5);

  int _presses = 0;
  int _direction = 0;
  DateTime? _last;

  /// The delay, in tenths of a second, after a press [direction] (1 later,
  /// −1 earlier) [at] that time, from [tenths].
  int press(int tenths, int direction, DateTime at) {
    final last = _last;
    final goesOn =
        direction == _direction && last != null && at.difference(last) < window;
    _presses = goesOn ? _presses + 1 : 0;
    _direction = direction;
    _last = at;
    final step = _presses >= held ? _steps.$2 : _steps.$1;
    return (tenths + direction * step).clamp(-most, most);
  }
}

/// The tracks chosen at the start of a video: `audio`, the id of the sound
/// to play, null to keep the stream's own; `subtitles`, the id of those to
/// show, null for none.
typedef TrackChoice = ({String? audio, String? subtitles});

/// The language of a track: the two letters of its ISO 639 code, as both
/// engines give it (`fr` from `fr-FR`).
String? languageOfTrack(MediaTrack track) =>
    track.language?.split(RegExp('[-_]')).first.toLowerCase();

/// The subtitles of [tracks] that the app shows: in text, which it draws
/// itself.
List<MediaTrack> textSubtitles(List<MediaTrack> tracks) => [
  for (final track in tracks)
    if (track.isSupported && !track.isImage) track,
];

/// Chooses the tracks of a video, in [language] first (`DECISIONS.md`,
/// point 6): the sound in it; when the sound is in another, the subtitles
/// in it; else none but the forced ones, which tell the lines in a foreign
/// language.
///
/// The settings may say otherwise (Paramètres › Lecture): the sound in
/// [soundLanguage], or the stream's own for [originalAudio]; the subtitles
/// in [textLanguage], shown as [subtitlesMode] says. Null for [language].
///
/// [audioLanguage] and [subtitlesLanguage], when given, are what the
/// viewer chose in an episode before: they win. [subtitlesLanguage] `''`
/// means none.
TrackChoice chooseTracks({
  required List<MediaTrack> audio,
  required List<MediaTrack> subtitles,
  required String language,
  String? audioLanguage,
  String? subtitlesLanguage,
  String? soundLanguage,
  String? textLanguage,
  SubtitlesMode subtitlesMode = SubtitlesMode.foreignAudio,
}) {
  bool inLanguage(MediaTrack track, String language) =>
      languageOfTrack(track) == language;
  final playable = [
    for (final track in audio)
      if (track.isSupported) track,
  ];
  MediaTrack? soundIn(String language) =>
      playable
          .where((it) => inLanguage(it, language) && !it.isAudioDescription)
          .firstOrNull ??
      playable.where((it) => inLanguage(it, language)).firstOrNull;
  final wanted = soundLanguage ?? language;
  final sound =
      (audioLanguage == null ? null : soundIn(audioLanguage)) ??
      (wanted == originalAudio ? null : soundIn(wanted));
  final playing =
      sound ??
      playable.where((it) => it.isSelected).firstOrNull ??
      playable.firstOrNull;
  return (
    audio: sound != null && !sound.isSelected ? sound.id : null,
    subtitles: subtitlesFor(
      playing: playing,
      subtitles: subtitles,
      language: language,
      subtitlesLanguage: subtitlesLanguage,
      textLanguage: textLanguage,
      subtitlesMode: subtitlesMode,
    ),
  );
}

/// The id of the subtitles to show while the sound [playing] plays, null
/// for none: see [chooseTracks].
String? subtitlesFor({
  required MediaTrack? playing,
  required List<MediaTrack> subtitles,
  required String language,
  String? subtitlesLanguage,
  String? textLanguage,
  SubtitlesMode subtitlesMode = SubtitlesMode.foreignAudio,
}) {
  bool inLanguage(MediaTrack track, String language) =>
      languageOfTrack(track) == language;
  final shown = textSubtitles(subtitles);
  MediaTrack? full(String language) =>
      shown.where((it) => inLanguage(it, language) && !it.isForced).firstOrNull;
  MediaTrack? forced(String language) =>
      shown.where((it) => inLanguage(it, language) && it.isForced).firstOrNull;
  final read = textLanguage ?? language;
  final heard = playing != null && inLanguage(playing, read);
  final MediaTrack? text;
  if (subtitlesLanguage != null) {
    text = subtitlesLanguage.isEmpty
        ? null
        : full(subtitlesLanguage) ?? forced(subtitlesLanguage);
  } else {
    text = switch (subtitlesMode) {
      SubtitlesMode.always => full(read) ?? forced(read),
      SubtitlesMode.foreignAudio when !heard => full(read) ?? forced(read),
      SubtitlesMode.foreignAudio ||
      SubtitlesMode.never => heard ? forced(read) : null,
    };
  }
  return text?.id;
}

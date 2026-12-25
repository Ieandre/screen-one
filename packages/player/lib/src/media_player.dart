import 'package:flutter/widgets.dart';
import 'package:screen_one_player/src/playback_state.dart';

/// How a stream is packaged, when its address does not tell.
enum StreamFormat {
  /// Found from the address, then from the data: the usual case.
  auto,

  /// An HLS playlist, whatever its address ends with.
  hls,
}

/// How the picture fills the screen, when their shapes differ.
enum PictureFit {
  /// Whole, with its own shape: black bands on the sides, or above and
  /// below.
  original,

  /// The whole screen, with its own shape: what goes past the edges is cut.
  fill,

  /// The whole screen, the picture stretched to its shape.
  stretch,
}

/// What to play, and how.
final class MediaRequest {
  /// Asks for the stream at [address].
  const new(
    this.address, {
    this.live = false,
    this.format = StreamFormat.auto,
    this.userAgent,
    this.headers = const {},
    this.startAt,
    this.audioLanguages = const [],
    this.subtitleLanguages = const [],
  });

  /// The address of the stream. It holds the credentials of the source:
  /// it never goes to a log, an error or a crash report.
  final Uri address;

  /// Whether it is a live channel: it has no end, and it ending means it
  /// was cut.
  final bool live;

  /// How the stream is packaged.
  final StreamFormat format;

  /// The User-Agent of the source: some providers only serve their own.
  final String? userAgent;

  /// Other HTTP headers the playlist asks for, such as a `Referer`.
  final Map<String, String> headers;

  /// Where to start, to resume a film; from the start when null.
  final Duration? startAt;

  /// The languages wanted for the sound, the preferred first, as ISO 639
  /// codes (`fr`, `en`). The stream's default when none matches.
  final List<String> audioLanguages;

  /// The languages wanted for subtitles, the preferred first. Empty: no
  /// subtitles.
  final List<String> subtitleLanguages;

  /// Never shows [address] or [headers], which may hold credentials.
  @override
  String toString() => 'MediaRequest(live: $live, format: ${format.name})';
}

/// Plays one stream at a time, on the whole screen.
///
/// Every platform has its engine behind this interface (DECISIONS.md,
/// point 9): the screens never depend on one of them.
abstract interface class MediaPlayer {
  /// The current state; [states] tells each change.
  PlaybackState get state;

  /// Every change of [state].
  Stream<PlaybackState> get states;

  /// The subtitles to draw, each time they change.
  Stream<Subtitles> get subtitles;

  /// The picture, to put at the bottom of the player's screen: it fills the
  /// place it is given, and leaves transparent what lies around the
  /// picture.
  Widget view();

  /// Stops the current stream, if any, and plays [request].
  ///
  /// The previous stream's connections are closed before the new one opens:
  /// many subscriptions allow a single connection at a time.
  Future<void> open(MediaRequest request);

  /// Plays, or resumes after [pause].
  Future<void> play();

  /// Pauses; the stream stays open.
  Future<void> pause();

  /// Moves to [position] in the stream.
  Future<void> seekTo(Duration position);

  /// Plays the sound of the track named [trackId].
  Future<void> selectAudio(String trackId);

  /// Shows the subtitles of the track named [trackId]; none when null.
  Future<void> selectSubtitles(String? trackId);

  /// Whether the screen switches to the frame rate of the film, 24 Hz for
  /// a film at 24 frames per second: on unless the user turns it off
  /// (DECISIONS.md, point 8).
  Future<void> setFrameRateMatching({required bool enabled});

  /// How the engine plays the streams: [PlaybackSetup]'s defaults until
  /// told otherwise. It holds from one stream to the next, from the next
  /// [open].
  Future<void> setPlaybackSetup(PlaybackSetup setup);

  /// How the picture fills the screen: [PictureFit.original] until told
  /// otherwise. It holds from one stream to the next.
  Future<void> setPictureFit(PictureFit fit);

  /// How fast the stream plays: 1 until told otherwise, 0.75 to 1.5 in the
  /// app. It holds from one stream to the next; [PlaybackState.speed] tells
  /// the speed applied.
  Future<void> setSpeed(double speed);

  /// How loud it plays, from 0 to 1: 1 until told otherwise. It holds from
  /// one stream to the next. A TV has its own volume: its engine ignores it.
  Future<void> setVolume(double volume);

  /// How much later than the stream says the subtitles are shown; earlier
  /// when negative. Zero until told otherwise; it holds from one stream to
  /// the next.
  ///
  /// Subtitles shown earlier must be read ahead: an engine shows them as
  /// early as the data it has already received allows.
  Future<void> setSubtitleDelay(Duration delay);

  /// Stops playing and closes the stream: the player goes back to
  /// [PlaybackPhase.idle], and the screen to its own frame rate.
  Future<void> stop();

  /// Stops playing and frees the player; it cannot be used again.
  Future<void> dispose();
}

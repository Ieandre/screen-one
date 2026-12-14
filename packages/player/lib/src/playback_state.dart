import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'playback_state.freezed.dart';

/// Where the player is with the current stream.
enum PlaybackPhase {
  /// Nothing to play.
  idle,

  /// A stream was asked for and has not started yet.
  opening,

  /// The stream has started, then stopped to wait for data.
  buffering,

  /// Enough data to play: playing, or paused.
  ready,

  /// The end of the stream was reached.
  ended,

  /// Playing stopped on a [PlaybackFailure].
  failed,
}

/// The high dynamic range format of a picture.
enum HdrFormat {
  /// Standard dynamic range.
  none,

  /// HDR10 or HDR10+ (PQ transfer).
  hdr10,

  /// Hybrid log-gamma, used by broadcasters.
  hlg,

  /// Dolby Vision.
  dolbyVision,
}

/// What the picture of the stream is made of.
@freezed
abstract class VideoFormat with _$VideoFormat {
  /// Creates the format of a picture.
  const factory({
    /// Width in pixels, pixel shape included.
    required int width,

    /// Height in pixels.
    required int height,

    /// Frames per second; null when the stream does not tell.
    double? frameRate,
    @Default(HdrFormat.none) HdrFormat hdr,

    /// The codec, as a MIME type (`video/hevc`).
    String? codec,
  }) = _VideoFormat;
}

/// A sound or subtitle track of the stream.
@freezed
abstract class MediaTrack with _$MediaTrack {
  /// Creates a track.
  const factory({
    /// Names the track to choose it, while the stream plays.
    required String id,

    /// ISO 639 code (`fr`, `en`); null when the stream does not tell.
    String? language,

    /// The name the stream gives, such as « Audiodescription ».
    String? label,

    /// The codec, as a MIME type (`audio/ac3`).
    String? codec,

    /// Number of sound channels: 2 for stereo, 6 for 5.1.
    int? channels,
    @Default(false) bool isSelected,

    /// Whether the device can play it.
    @Default(true) bool isSupported,

    /// Subtitles shown even to those who do not want subtitles: the
    /// dialogue in a foreign language within a dubbed film.
    @Default(false) bool isForced,

    /// Sound that describes the picture, for the blind.
    @Default(false) bool isAudioDescription,

    /// Subtitles made of pictures (PGS, DVB) rather than text.
    @Default(false) bool isImage,
  }) = _MediaTrack;
}

/// Everything the screens show about the stream being played.
@freezed
abstract class PlaybackState with _$PlaybackState {
  /// Creates a playback state.
  const factory({
    @Default(PlaybackPhase.idle) PlaybackPhase phase,

    /// Whether the player plays as soon as it can: false when paused.
    @Default(false) bool playWhenReady,

    /// Whether the first picture of the stream is on screen: the loading
    /// ring stays until then.
    @Default(false) bool hasPicture,
    @Default(Duration.zero) Duration position,

    /// How far ahead of [position] the data is already received.
    @Default(Duration.zero) Duration buffered,

    /// Length of the stream; null for a live channel, or when unknown.
    Duration? duration,
    @Default(<MediaTrack>[]) List<MediaTrack> audioTracks,
    @Default(<MediaTrack>[]) List<MediaTrack> subtitleTracks,
    VideoFormat? video,

    /// How fast the stream plays, as the engine applies it: 1 unless told
    /// otherwise (`MediaPlayer.setSpeed`).
    @Default(1.0) double speed,

    /// Why playing stopped, when [phase] is [PlaybackPhase.failed].
    PlaybackFailure? failure,
  }) = _PlaybackState;
}

/// What the screens read from a [PlaybackState].
extension PlaybackStateReading on PlaybackState {
  /// Whether the stream is playing now: not paused, not waiting for data.
  bool get isPlaying => phase == PlaybackPhase.ready && playWhenReady;
}

/// The subtitles to draw over the picture now.
@freezed
abstract class Subtitles with _$Subtitles {
  /// Creates the subtitles on screen; no line clears them.
  const factory(List<String> lines) = _Subtitles;
}

/// How the engine plays the streams (Paramètres › Avancé and Lecture).
@freezed
abstract class PlaybackSetup with _$PlaybackSetup {
  /// Creates a setup, each value the usual one unless given.
  const factory({
    /// Whether the chip of the device decodes the picture. Without it, the
    /// processor does, slower but sometimes surer.
    @Default(true) bool hardwareDecoding,

    /// How much of a stream is received before it plays.
    @Default(PlaybackReserve.normal) PlaybackReserve reserve,

    /// The tallest picture chosen among the renditions of a stream, in
    /// lines (720 for HD); null for the best the device plays.
    int? maxHeight,
  }) = _PlaybackSetup;
}

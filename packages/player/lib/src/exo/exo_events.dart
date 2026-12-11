import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/src/playback_state.dart';

/// The state after [event], a message of the Kotlin player about the
/// current stream. [live] tells whether that stream is a live channel.
///
/// Each message is a map with a `type`, and a `session`: the number of the
/// stream it is about, checked before.
PlaybackState applyEvent(
  PlaybackState state,
  Map<Object?, Object?> event, {
  required bool live,
}) => switch (event['type']) {
  'state' => _withPhase(
    state,
    event['state']! as int,
    playWhenReady: event['playWhenReady']! as bool,
    live: live,
  ),
  'progress' => _withProgress(state, event, live: live),
  'firstFrame' => state.copyWith(hasPicture: true),
  'tracks' => state.copyWith(
    audioTracks: _tracks(event['audio']),
    subtitleTracks: _tracks(event['text']),
  ),
  'video' => state.copyWith(video: _video(event)),
  'speed' => state.copyWith(speed: (event['speed']! as num).toDouble()),
  'error' => state.copyWith(
    phase: PlaybackPhase.failed,
    failure: failureOf(
      code: event['code']! as int,
      name: event['name']! as String,
      status: event['status'] as int?,
      stuck: event['stuck'] as bool? ?? false,
    ),
  ),
  _ => throw FormatException('Unknown message of the player: $event'),
};

/// The phases of ExoPlayer (`Player.STATE_*`).
const _idle = 1;
const _buffering = 2;
const _ready = 3;
const _ended = 4;

PlaybackState _withPhase(
  PlaybackState state,
  int phase, {
  required bool playWhenReady,
  required bool live,
}) {
  final next = state.copyWith(playWhenReady: playWhenReady);
  if (state.phase == PlaybackPhase.failed) return next;
  return switch (phase) {
    // The Kotlin side rests on an error, or for an instant while it starts
    // a stream again without the tunnel mode: the phase stays. Only stop
    // brings the player back to idle, on the Dart side.
    _idle => next,
    _buffering => next.copyWith(
      phase: _hasStarted(state)
          ? PlaybackPhase.buffering
          : PlaybackPhase.opening,
    ),
    _ready => next.copyWith(phase: PlaybackPhase.ready),
    // A live channel has no end: ending means the server cut it.
    _ended when live => next.copyWith(
      phase: PlaybackPhase.failed,
      failure: const PlaybackFailure.interrupted(detail: 'live stream ended'),
    ),
    _ended => next.copyWith(phase: PlaybackPhase.ended),
    _ => throw FormatException('Unknown phase of the player: $phase'),
  };
}

bool _hasStarted(PlaybackState state) =>
    state.hasPicture ||
    state.phase == PlaybackPhase.ready ||
    state.phase == PlaybackPhase.buffering;

PlaybackState _withProgress(
  PlaybackState state,
  Map<Object?, Object?> event, {
  required bool live,
}) {
  final position = event['position']! as int;
  final buffered = event['buffered']! as int;
  final duration = event['duration']! as int;
  return state.copyWith(
    position: Duration(milliseconds: position),
    buffered: Duration(
      milliseconds: buffered > position ? buffered - position : 0,
    ),
    // A live channel shows no length, even when its playlist has one.
    duration: live || duration < 0 ? null : Duration(milliseconds: duration),
  );
}

List<MediaTrack> _tracks(Object? tracks) => [
  for (final track in (tracks! as List<Object?>).cast<Map<Object?, Object?>>())
    MediaTrack(
      id: track['id']! as String,
      language: track['language'] as String?,
      label: track['label'] as String?,
      codec: track['codec'] as String?,
      channels: switch (track['channels']) {
        final int channels when channels > 0 => channels,
        _ => null,
      },
      isSelected: track['selected']! as bool,
      isSupported: track['supported']! as bool,
      isForced: track['forced']! as bool,
      isAudioDescription: track['description']! as bool,
      isImage: track['image']! as bool,
    ),
];

VideoFormat _video(Map<Object?, Object?> event) => VideoFormat(
  width: event['width']! as int,
  height: event['height']! as int,
  frameRate: switch (event['frameRate']) {
    final double rate when rate > 0 => rate,
    _ => null,
  },
  hdr: switch (event['hdr']) {
    1 => HdrFormat.hdr10,
    2 => HdrFormat.hlg,
    3 => HdrFormat.dolbyVision,
    _ => HdrFormat.none,
  },
  codec: event['codec'] as String?,
);

/// The expected failure for an error of ExoPlayer.
///
/// [code] is its `PlaybackException.errorCode`, and [name] the name of the
/// code, kept as the detail; [status] the HTTP status the server answered,
/// if any. [stuck] tells that the player stopped itself, seeing no progress
/// for too long.
PlaybackFailure failureOf({
  required int code,
  required String name,
  int? status,
  bool stuck = false,
}) {
  if (stuck) return PlaybackFailure.interrupted(detail: name);
  return switch (code) {
    // Bad HTTP status.
    2004 => switch (status) {
      404 || 410 => const PlaybackFailure.notFound(),
      final int status when status >= 500 => PlaybackFailure.unreachable(
        detail: 'HTTP $status',
      ),
      _ => PlaybackFailure.refused(status: status),
    },
    // Connection failed or timed out; generic timeout.
    2001 || 2002 || 1003 => PlaybackFailure.unreachable(detail: name),
    // No such file.
    2005 => const PlaybackFailure.notFound(),
    // Not a media (often an error page), container or manifest unreadable,
    // decoders, sound output, protected content.
    2003 ||
    (>= 3000 && < 4000) ||
    (>= 4000 && < 4006) ||
    5001 ||
    5002 ||
    (>= 6000 && < 7000) => PlaybackFailure.unplayable(detail: name),
    _ => PlaybackFailure.other(name),
  };
}

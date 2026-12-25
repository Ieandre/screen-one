import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/src/exo/exo_events.dart';
import 'package:screen_one_player/src/media_player.dart';
import 'package:screen_one_player/src/playback_state.dart';

/// The player of Android: ExoPlayer (Media3), driven by the Kotlin code of
/// this module.
///
/// The picture has its own surface, under the app's screens, at the
/// definition of the stream (4K, HDR): the screens leave its place
/// transparent, and nothing drawn over it can blur it. There is one such
/// surface, hence one player at a time.
final class ExoMediaPlayer implements MediaPlayer {
  /// Creates the player.
  ///
  /// With `tunneling`, the chip of the device keeps picture and sound in
  /// step itself (DECISIONS.md, point 8). The Kotlin side turns it off for
  /// a stream that it cannot play that way.
  new({this._tunneling = true}) {
    if (_alive) {
      throw StateError('A player already exists: dispose of it first.');
    }
    _alive = true;
    _native = _events.receiveBroadcastStream().listen(
      _onEvent,
      onError: _onChannelError,
    );
  }

  static const _methods = MethodChannel('org.screenone.player');
  static const _events = EventChannel('org.screenone.player/events');
  static var _alive = false;

  final bool _tunneling;
  late final StreamSubscription<Object?> _native;
  final _states = StreamController<PlaybackState>.broadcast();
  final _subtitles = StreamController<Subtitles>.broadcast();
  var _state = const PlaybackState();
  var _setup = const PlaybackSetup();
  var _subtitlesShown = false;
  var _disposed = false;

  /// The number of the current stream: messages about an earlier one are
  /// late, and dropped.
  var _session = 0;
  var _live = false;

  @override
  PlaybackState get state => _state;

  @override
  Stream<PlaybackState> get states => _states.stream;

  @override
  Stream<Subtitles> get subtitles => _subtitles.stream;

  /// Leaves the place transparent: the picture is drawn by Android, on its
  /// own surface under the app.
  @override
  Widget view() => const SizedBox.expand();

  @override
  Future<void> open(MediaRequest request) async {
    _checkAlive();
    _session++;
    _live = request.live;
    _clearSubtitles();
    // The speed holds from one stream to the next.
    _setState(
      PlaybackState(
        phase: PlaybackPhase.opening,
        playWhenReady: true,
        speed: _state.speed,
      ),
    );
    await _methods.invokeMethod<void>('open', {
      'session': _session,
      'address': request.address.toString(),
      'live': request.live,
      'hls': request.format == StreamFormat.hls,
      'userAgent': request.userAgent,
      'headers': request.headers,
      'startMs': request.startAt?.inMilliseconds,
      'audioLanguages': request.audioLanguages,
      'subtitleLanguages': request.subtitleLanguages,
      'tunneling': _tunneling,
      'hardwareDecoding': _setup.hardwareDecoding,
      'reserve': _setup.reserve.name,
      'maxHeight': _setup.maxHeight,
    });
  }

  @override
  Future<void> play() => _call('play');

  @override
  Future<void> pause() => _call('pause');

  @override
  Future<void> seekTo(Duration position) {
    _setState(_state.copyWith(position: position));
    return _call('seek', {'ms': position.inMilliseconds});
  }

  @override
  Future<void> selectAudio(String trackId) =>
      _call('selectTrack', {'type': 'audio', 'id': trackId});

  @override
  Future<void> selectSubtitles(String? trackId) {
    if (trackId == null) _clearSubtitles();
    return _call('selectTrack', {'type': 'text', 'id': trackId});
  }

  @override
  Future<void> setFrameRateMatching({required bool enabled}) =>
      _call('frameRateMatching', {'enabled': enabled});

  /// The Kotlin side receives it with each stream: a new decoding or
  /// reserve makes a new ExoPlayer.
  @override
  Future<void> setPlaybackSetup(PlaybackSetup setup) async {
    _checkAlive();
    _setup = setup;
  }

  @override
  Future<void> setPictureFit(PictureFit fit) =>
      _call('pictureFit', {'fit': fit.name});

  /// The Kotlin side tells the speed it applies, in a message.
  @override
  Future<void> setSpeed(double speed) => _call('speed', {'speed': speed});

  /// The remote changes the volume of the TV.
  @override
  Future<void> setVolume(double volume) async => _checkAlive();

  /// The subtitles reach this side already delayed: the Kotlin side reads
  /// them ahead to show them earlier.
  @override
  Future<void> setSubtitleDelay(Duration delay) =>
      _call('subtitleDelay', {'ms': delay.inMilliseconds});

  @override
  Future<void> stop() async {
    _checkAlive();
    _session++;
    _clearSubtitles();
    _setState(PlaybackState(speed: _state.speed));
    await _methods.invokeMethod<void>('stop');
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _alive = false;
    await _native.cancel();
    await _methods.invokeMethod<void>('release');
    await _states.close();
    await _subtitles.close();
  }

  Future<void> _call(String method, [Map<String, Object?>? arguments]) {
    _checkAlive();
    return _methods.invokeMethod<void>(method, arguments);
  }

  void _onEvent(Object? message) {
    final event = message! as Map<Object?, Object?>;
    if (event['session'] != _session) return;
    if (event['type'] == 'cues') {
      final lines = (event['lines']! as List<Object?>).cast<String>();
      _subtitlesShown = lines.isNotEmpty;
      _subtitles.add(Subtitles(lines));
      return;
    }
    _setState(applyEvent(_state, event, live: _live));
  }

  /// The Kotlin side reports failures as messages, never as channel
  /// errors: one is a fault of the module itself.
  void _onChannelError(Object error) {
    _setState(
      _state.copyWith(
        phase: PlaybackPhase.failed,
        failure: PlaybackFailure.other('player channel: ${error.runtimeType}'),
      ),
    );
  }

  void _setState(PlaybackState state) {
    if (state == _state) return;
    _state = state;
    _states.add(state);
  }

  void _clearSubtitles() {
    if (!_subtitlesShown) return;
    _subtitlesShown = false;
    _subtitles.add(const Subtitles([]));
  }

  void _checkAlive() {
    if (_disposed) throw StateError('This player was disposed of.');
  }
}

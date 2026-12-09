import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/src/media_player.dart';
import 'package:screen_one_player/src/mpv/media_kit_engine.dart';
import 'package:screen_one_player/src/mpv/mpv_engine.dart';
import 'package:screen_one_player/src/mpv/mpv_reading.dart';
import 'package:screen_one_player/src/playback_state.dart';

/// The player of Windows: mpv, through media_kit.
///
/// Before it opens a stream, [open] stops the previous one and waits until
/// mpv has let it go: a subscription that allows a single connection never
/// sees two. The picture is drawn in the app's screens, by [view].
///
/// The screen keeps its own frame rate: [setFrameRateMatching] has no
/// effect yet on Windows.
final class MpvMediaPlayer implements MediaPlayer {
  /// Creates the player; mpv through media_kit, unless [engine] is given.
  new({MpvEngine? engine}) : _mpv = engine ?? MediaKitEngine() {
    _messages = _mpv.messages.listen(_onMessage);
    // Every method waits for it, and fails as it failed.
    _setUp = _start()..ignore();
  }

  /// Options for every stream, set once.
  static const _options = {
    // Kept in memory, never written to the disk.
    'cache-on-disk': 'no',
    // 64 MB ahead, as on Android, and 16 MB behind, to go back a little.
    'demuxer-max-bytes': '67108864',
    'demuxer-max-back-bytes': '16777216',
    // As long as ExoPlayer waits for the server, on Android.
    'network-timeout': '15',
    // FFmpeg reads the network, not curl: mpv's curl reader ignores
    // network-timeout, and would wait for ever for a server gone silent.
    'curl-enabled': 'no',
    'ytdl': 'no',
    // Without a sound output, a computer whose speakers are unplugged, the
    // sound plays into nothing, and the picture keeps its pace.
    'audio-fallback-to-null': 'yes',
  };

  /// Longest wait for the message that tells why a stream stopped.
  @visibleForTesting
  static const lastWordsWait = Duration(milliseconds: 500);

  /// Longest wait for mpv to let a stream go, before opening the next.
  static const _unloadChecks = 150;
  static const _unloadCheckEvery = Duration(milliseconds: 20);

  /// Least change of position sent to [states]: mpv tells every frame.
  static const _positionStep = Duration(milliseconds: 500);

  final MpvEngine _mpv;
  late final StreamSubscription<MpvMessage> _messages;
  late final Future<void> _setUp;
  final _states = StreamController<PlaybackState>.broadcast();
  final _subtitles = StreamController<Subtitles>.broadcast();
  var _state = const PlaybackState();
  Duration _shownPosition = Duration.zero;
  var _subtitlesShown = false;
  var _disposed = false;

  /// The number of the current stream: a call of [open] or [stop] that
  /// comes after another wins.
  var _session = 0;
  var _live = false;

  /// What mpv says now is about the current stream: it was stopped before.
  var _current = false;

  /// mpv has taken the current stream: from now on, going idle ends it.
  var _requested = false;

  /// Running while mpv, idle, may still tell why the stream stopped.
  Timer? _lastWords;
  var _loaded = false;
  var _waitingForData = false;
  var _seeking = false;
  var _atEnd = false;
  var _hasVideo = false;
  TrackList? _tracks;
  String? _videoParams;
  double? _frameRate;
  Duration? _bufferedUntil;

  /// What mpv's messages told went wrong, since the stream last played.
  PlaybackFailure? _failure;

  @override
  PlaybackState get state => _state;

  @override
  Stream<PlaybackState> get states => _states.stream;

  @override
  Stream<Subtitles> get subtitles => _subtitles.stream;

  @override
  Widget view() => _mpv.view();

  @override
  Future<void> open(MediaRequest request) async {
    _checkAlive();
    final session = ++_session;
    _letGo();
    _live = request.live;
    _clearSubtitles();
    _setState(
      const PlaybackState(phase: PlaybackPhase.opening, playWhenReady: true),
    );
    await _setUp;
    await _unload();
    if (session != _session) return;
    _forgetStream();
    _current = true;
    await _mpv.setProperty('pause', 'no');
    await _mpv.command([
      'loadfile',
      request.address.toString(),
      'replace',
      '-1',
      loadOptions(request),
    ]);
    if (session == _session) _requested = true;
  }

  @override
  Future<void> play() => _set('pause', 'no');

  @override
  Future<void> pause() => _set('pause', 'yes');

  @override
  Future<void> seekTo(Duration position) async {
    _checkAlive();
    _setState(_state.copyWith(position: position));
    await _setUp;
    await _mpv.command(['seek', secondsOf(position), 'absolute']);
  }

  @override
  Future<void> selectAudio(String trackId) => _set('aid', trackId);

  @override
  Future<void> selectSubtitles(String? trackId) {
    if (trackId == null) _clearSubtitles();
    return _set('sid', trackId ?? 'no');
  }

  @override
  Future<void> setFrameRateMatching({required bool enabled}) async {
    _checkAlive();
  }

  @override
  Future<void> stop() async {
    _checkAlive();
    _session++;
    _letGo();
    _clearSubtitles();
    _setState(const PlaybackState());
    await _setUp;
    await _mpv.command(const ['stop']);
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _session++;
    _letGo();
    await _messages.cancel();
    await _states.close();
    await _subtitles.close();
    try {
      await _setUp;
    } finally {
      await _mpv.dispose();
    }
  }

  Future<void> _start() async {
    for (final MapEntry(:key, :value) in _options.entries) {
      await _mpv.setProperty(key, value);
    }
    final properties = <String, void Function(String value)>{
      'idle-active': _onIdle,
      'pause': (value) =>
          _onStream(() => _state.copyWith(playWhenReady: value == 'no')),
      'paused-for-cache': (value) => _onStream(() {
        _waitingForData = value == 'yes';
        return _state;
      }),
      'seeking': (value) => _onStream(() {
        _seeking = value == 'yes';
        return _state;
      }),
      'eof-reached': _onEnd,
      'time-pos': _onPosition,
      'duration': (value) => _onStream(
        () => _state.copyWith(duration: _live ? null : durationOf(value)),
      ),
      'demuxer-cache-time': (value) => _onStream(() {
        _bufferedUntil = durationOf(value);
        return _withBuffered(_state);
      }, quiet: true),
      'track-list': (value) => _onStream(() {
        final tracks = _tracks = trackListOf(value);
        return _withVideo(
          _state.copyWith(
            audioTracks: tracks.audio,
            subtitleTracks: tracks.subtitles,
          ),
        );
      }),
      'video-params': (value) => _onStream(() {
        _videoParams = value;
        return _withVideo(_state);
      }),
      'container-fps': (value) => _onStream(() {
        _frameRate = double.tryParse(value);
        return _withVideo(_state);
      }),
      'sub-text': _onSubtitle,
    };
    for (final MapEntry(:key, :value) in properties.entries) {
      await _mpv.observe(key, value);
    }
  }

  /// Stops the stream mpv plays, if any, and waits until it is gone, with
  /// its connections; one that does not go keeps the next stream waiting
  /// a few seconds at most.
  Future<void> _unload() async {
    await _mpv.command(const ['stop']);
    for (var check = 0; check < _unloadChecks; check++) {
      if (await _mpv.getProperty('idle-active') == 'yes') return;
      await Future<void>.delayed(_unloadCheckEvery);
    }
  }

  void _forgetStream() {
    _requested = false;
    _loaded = false;
    _waitingForData = false;
    _seeking = false;
    _atEnd = false;
    _hasVideo = false;
    _tracks = null;
    _videoParams = null;
    _frameRate = null;
    _bufferedUntil = null;
    _failure = null;
  }

  /// mpv went idle, or left it: idle after it took the stream, the stream
  /// is over, cut or unplayable.
  /// The current stream is no longer followed: what mpv says is ignored.
  void _letGo() {
    _current = false;
    _lastWords?.cancel();
    _lastWords = null;
  }

  /// mpv let the stream go. It sends its messages after its other news, so
  /// the one that tells why may still come: the player waits for it a little.
  void _onIdle(String value) {
    if (!_current || !_requested || value != 'yes' || _lastWords != null) {
      return;
    }
    if (_state.phase == PlaybackPhase.ended || _failure != null) {
      return _stopped();
    }
    _lastWords = Timer(lastWordsWait, _stopped);
  }

  void _stopped() {
    final ended = _state.phase == PlaybackPhase.ended;
    _letGo();
    if (ended) return;
    _fail(
      _failure ??
          (_loaded
              ? const PlaybackFailure.interrupted()
              : const PlaybackFailure.other('mpv went idle')),
    );
  }

  void _onEnd(String value) => _onStream(() {
    _atEnd = value == 'yes' && _loaded;
    // A live channel has no end: ending means the server cut it.
    if (_atEnd && _live) {
      _letGo();
      return _failed(
        const PlaybackFailure.interrupted(detail: 'live stream ended'),
      );
    }
    return _state;
  });

  void _onPosition(String value) {
    final position = durationOf(value);
    if (position == null) return;
    _onStream(() {
      _loaded = true;
      return _withBuffered(_state.copyWith(position: position));
    }, quiet: (position - _shownPosition).abs() < _positionStep);
  }

  void _onSubtitle(String value) {
    if (!_current) return;
    final lines = linesOf(value);
    if (lines.isEmpty && !_subtitlesShown) return;
    _subtitlesShown = lines.isNotEmpty;
    _subtitles.add(Subtitles(lines));
  }

  void _onMessage(MpvMessage message) {
    if (!_current) return;
    _failure ??= failureOfMessage(message);
    if (_failure != null && _lastWords != null) _stopped();
  }

  /// Applies what mpv says of the current stream, then its phase. A
  /// [quiet] change is sent with the next one, unless the phase changes.
  void _onStream(PlaybackState Function() change, {bool quiet = false}) {
    if (!_current) return;
    final next = _withPhase(change());
    _setState(
      next,
      quiet:
          quiet &&
          next.phase == _state.phase &&
          next.hasPicture == _state.hasPicture,
    );
  }

  PlaybackState _withPhase(PlaybackState state) {
    if (state.phase case PlaybackPhase.failed || PlaybackPhase.idle) {
      return state;
    }
    if (_atEnd) return state.copyWith(phase: PlaybackPhase.ended);
    final waiting = !_loaded || _waitingForData || _seeking;
    final phase = switch (state.phase) {
      _ when !waiting => PlaybackPhase.ready,
      // Until it first plays, the stream is opening.
      PlaybackPhase.opening => PlaybackPhase.opening,
      _ => PlaybackPhase.buffering,
    };
    // Playing again: what went wrong before is over.
    if (phase == PlaybackPhase.ready && state.phase != PlaybackPhase.ready) {
      _failure = null;
    }
    return state.copyWith(
      phase: phase,
      hasPicture:
          state.hasPicture || (phase == PlaybackPhase.ready && _hasVideo),
    );
  }

  PlaybackState _withBuffered(PlaybackState state) {
    final until = _bufferedUntil;
    return state.copyWith(
      buffered: until != null && until > state.position
          ? until - state.position
          : Duration.zero,
    );
  }

  PlaybackState _withVideo(PlaybackState state) {
    final params = _videoParams;
    if (params == null) return state;
    final video = videoOf(
      params,
      codec: _tracks?.videoCodec,
      frameRate: _frameRate ?? _tracks?.frameRate,
    );
    _hasVideo = video != null;
    return state.copyWith(video: video);
  }

  void _fail(PlaybackFailure failure) => _setState(_failed(failure));

  PlaybackState _failed(PlaybackFailure failure) =>
      _state.copyWith(phase: PlaybackPhase.failed, failure: failure);

  Future<void> _set(String property, String value) async {
    _checkAlive();
    await _setUp;
    await _mpv.setProperty(property, value);
  }

  void _setState(PlaybackState state, {bool quiet = false}) {
    if (state == _state) return;
    _state = state;
    if (quiet) return;
    _shownPosition = state.position;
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

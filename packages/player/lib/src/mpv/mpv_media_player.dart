import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/src/media_player.dart';
import 'package:screen_one_player/src/mpv/media_kit_engine.dart';
import 'package:screen_one_player/src/mpv/mpv_engine.dart';
import 'package:screen_one_player/src/mpv/mpv_reading.dart';
import 'package:screen_one_player/src/playback_state.dart';

/// The player of Windows and macOS: mpv, through media_kit.
///
/// Before it opens a stream, [open] stops the previous one and waits until
/// mpv has let it go: a subscription that allows a single connection never
/// sees two. The picture is drawn in the app's screens, by [view].
///
/// The screen keeps its own frame rate: [setFrameRateMatching] has no
/// effect yet on computers.
///
/// Keep one for the whole app. FFmpeg's messages, which tell why a stream
/// failed, reach one mpv of the process at a time, and media_kit frees an
/// mpv 5 s after its player is disposed: a player made within those 5 s
/// would hear nothing more of FFmpeg once the old mpv is freed.
final class MpvMediaPlayer implements MediaPlayer {
  /// Creates the player of [system], by default the one the app runs on;
  /// mpv through media_kit, unless [engine] is given.
  new({
    MpvEngine? engine,
    this.dataWait = const Duration(seconds: 15),
    TargetPlatform? system,
  }) : _mpv = engine ?? MediaKitEngine(),
       _system = system ?? defaultTargetPlatform {
    _messages = _mpv.messages.listen(_onMessage);
    // Every method waits for it, and fails as it failed.
    _setUp = _start()..ignore();
  }

  /// The options of mpv on [system], for every stream, set once.
  ///
  /// The libmpv of each system is built differently (DECISIONS.md, point
  /// 9): on Windows, curl reads HTTP and checks certificates against those
  /// of Windows; on macOS, FFmpeg reads it, with GnuTLS, which finds no
  /// certificates by itself in the sandbox of the app: it is given those of
  /// macOS.
  static Map<String, String> optionsOf(TargetPlatform system) => {
    // Kept in memory, never written to the disk.
    'cache-on-disk': 'no',
    // 64 MB ahead, as on Android, and 16 MB behind, to go back a little.
    'demuxer-max-bytes': '67108864',
    'demuxer-max-back-bytes': '16777216',
    // curl starts HLS streams two to three times faster than FFmpeg. It
    // waits for a connection as long as ExoPlayer, on Android; [dataWait]
    // watches the data, which curl would wait for for ever.
    if (system == TargetPlatform.windows) 'curl-connect-timeout': '10',
    // What FFmpeg reads.
    'network-timeout': '15',
    // Certificates are checked, as Android does.
    'tls-verify': 'yes',
    if (system == TargetPlatform.macOS) 'tls-ca-file': macOSCertificates,
    'ytdl': 'no',
    // Without a sound output, a computer whose speakers are unplugged, the
    // sound plays into nothing, and the picture keeps its pace.
    'audio-fallback-to-null': 'yes',
  };

  /// The certificates macOS trusts, kept up to date with the system, and
  /// readable from the sandbox of an app.
  static const macOSCertificates = '/etc/ssl/cert.pem';

  /// While the stream waits for data, the longest it may get none: then the
  /// player gives up, as ExoPlayer does on Android.
  ///
  /// While the stream opens, each request to the server counts: a slow
  /// server keeps the player waiting as long as it answers, as ExoPlayer
  /// waits, request after request.
  final Duration dataWait;

  /// Longest wait for the message that tells why a stream stopped.
  @visibleForTesting
  static const lastWordsWait = Duration(milliseconds: 500);

  /// Longest wait for mpv to let a stream go, before opening the next.
  static const _unloadChecks = 150;
  static const _unloadCheckEvery = Duration(milliseconds: 20);

  /// Least change of position sent to [states]: mpv tells every frame.
  static const _positionStep = Duration(milliseconds: 500);

  final MpvEngine _mpv;
  final TargetPlatform _system;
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

  /// Running while the stream waits for data.
  Timer? _noData;
  var _loaded = false;
  var _waitingForData = false;
  var _seeking = false;
  var _atEnd = false;
  var _hasVideo = false;
  TrackList? _tracks;
  String? _videoParams;
  double? _frameRate;
  Duration? _bufferedUntil;
  final ValueNotifier<PictureFit> _fit = ValueNotifier(PictureFit.original);

  /// What mpv's messages told went wrong, since the stream last played.
  PlaybackFailure? _failure;

  @override
  PlaybackState get state => _state;

  @override
  Stream<PlaybackState> get states => _states.stream;

  @override
  Stream<Subtitles> get subtitles => _subtitles.stream;

  @override
  Widget view() => ValueListenableBuilder(
    valueListenable: _fit,
    builder: (context, fit, _) => _mpv.view(fit),
  );

  @override
  Future<void> open(MediaRequest request) async {
    _checkAlive();
    final session = ++_session;
    _letGo();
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
    if (session != _session) return;
    _requested = true;
    _watchData();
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

  /// mpv takes the decoding and the reserve at once, for the stream that
  /// plays and the next ones. It chooses the rendition of an HLS stream by
  /// its bitrate only: [PlaybackSetup.maxHeight] is left to the choice of
  /// the version, by the app.
  @override
  Future<void> setPlaybackSetup(PlaybackSetup setup) async {
    for (final MapEntry(:key, :value) in setupOptions(setup).entries) {
      await _set(key, value);
    }
  }

  @override
  Future<void> setPictureFit(PictureFit fit) async {
    _checkAlive();
    _fit.value = fit;
  }

  /// mpv keeps the sound at its pitch.
  @override
  Future<void> setSpeed(double speed) => _set('speed', '$speed');

  @override
  Future<void> setVolume(double volume) =>
      _set('volume', '${(volume.clamp(0.0, 1.0) * 100).round()}');

  /// mpv reads the subtitles ahead itself, both ways.
  @override
  Future<void> setSubtitleDelay(Duration delay) =>
      _set('sub-delay', secondsOf(delay));

  @override
  Future<void> stop() async {
    _checkAlive();
    _session++;
    _letGo();
    _clearSubtitles();
    _setState(PlaybackState(speed: _state.speed));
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
    _fit.dispose();
    try {
      await _setUp;
    } finally {
      await _mpv.dispose();
    }
  }

  Future<void> _start() async {
    for (final MapEntry(:key, :value) in optionsOf(_system).entries) {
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
        _dataCame();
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
      // Whatever the stream: it holds from one to the next.
      'speed': (value) {
        if (double.tryParse(value) case final speed? when speed > 0) {
          _setState(_state.copyWith(speed: speed));
        }
      },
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
    _noData?.cancel();
    _noData = null;
  }

  /// Watches the data while the stream waits for it: to start, after a
  /// seek, or once its cache ran dry.
  void _watchData() {
    final waiting =
        _current && _requested && (!_loaded || _waitingForData || _seeking);
    if (!waiting) {
      _noData?.cancel();
      _noData = null;
    } else {
      _noData ??= Timer(dataWait, () => unawaited(_gaveUp()));
    }
  }

  /// Data came: the wait starts again.
  void _dataCame() {
    if (_noData == null) return;
    _noData!.cancel();
    _noData = Timer(dataWait, () => unawaited(_gaveUp()));
  }

  /// No data for [dataWait]: the player lets the stream go.
  Future<void> _gaveUp() async {
    _noData = null;
    if (!_current) return;
    final failure =
        _failure ??
        (_loaded
            ? const PlaybackFailure.interrupted(detail: 'no data')
            : const PlaybackFailure.unreachable(detail: 'no answer'));
    _letGo();
    _fail(failure);
    await _mpv.command(const ['stop']);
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
    if (!_loaded && isRequest(message)) _dataCame();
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
    _watchData();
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

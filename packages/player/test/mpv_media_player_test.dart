import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';
import 'package:screen_one_player/src/mpv/mpv_engine.dart';

// Every address below is invented for the tests.

/// mpv as the player sees it, driven by the test.
final class _FakeMpv implements MpvEngine {
  final _messages = StreamController<MpvMessage>.broadcast();
  final listeners = <String, void Function(String value)>{};
  final properties = <String, String>{};
  final commands = <List<String>>[];

  /// How the last picture asked for was laid out.
  PictureFit? fit;

  /// What `getProperty('idle-active')` answers, one by one; then `yes`.
  final idleAnswers = <String>[];
  bool disposed = false;

  @override
  Stream<MpvMessage> get messages => _messages.stream;

  @override
  Future<void> observe(
    String property,
    void Function(String value) listener,
  ) async => listeners[property] = listener;

  @override
  Future<String> getProperty(String property) async {
    expect(property, 'idle-active');
    return idleAnswers.isEmpty ? 'yes' : idleAnswers.removeAt(0);
  }

  @override
  Future<void> setProperty(String property, String value) async =>
      properties[property] = value;

  @override
  Future<void> command(List<String> arguments) async => commands.add(arguments);

  @override
  Widget view(PictureFit fit) {
    this.fit = fit;
    return const Placeholder();
  }

  @override
  Future<void> dispose() async => disposed = true;

  /// mpv tells that [property] is now [value].
  Future<void> tell(String property, String value) async {
    listeners[property]!(value);
    await pumpEventQueue();
  }

  /// mpv let the stream go, and said nothing more.
  Future<void> goIdle() async {
    await tell('idle-active', 'yes');
    await Future<void>.delayed(
      MpvMediaPlayer.lastWordsWait + const Duration(milliseconds: 50),
    );
  }

  Future<void> write(
    String text, {
    String level = 'warn',
    String prefix = 'ffmpeg',
  }) async {
    _messages.add((prefix: prefix, level: level, text: text));
    await pumpEventQueue();
  }
}

void main() {
  final film = Uri.parse('http://tv.example.net/film.mkv');
  late _FakeMpv mpv;
  late MpvMediaPlayer player;
  late List<PlaybackState> states;

  /// A player of [mpv] that gives up after [dataWait] without data.
  Future<void> startPlayer({Duration? dataWait}) async {
    player = dataWait == null
        ? MpvMediaPlayer(engine: mpv, system: TargetPlatform.windows)
        : MpvMediaPlayer(
            engine: mpv,
            dataWait: dataWait,
            system: TargetPlatform.windows,
          );
    states = [];
    player.states.listen(states.add);
    await pumpEventQueue();
  }

  setUp(() async {
    mpv = _FakeMpv();
    await startPlayer();
  });
  tearDown(() => player.dispose());

  Future<void> open({bool live = false}) async {
    await player.open(MediaRequest(film, live: live));
    await pumpEventQueue();
  }

  /// The stream starts to play, with a picture.
  Future<void> play({bool live = false}) async {
    await open(live: live);
    await mpv.tell('idle-active', 'no');
    await mpv.tell('video-params', jsonEncode({'w': 1920, 'h': 1080}));
    await mpv.tell('time-pos', '0.000000');
  }

  test('sets mpv up once, and listens to it', () {
    expect(mpv.properties, {
      'cache-on-disk': 'no',
      'demuxer-max-bytes': '67108864',
      'demuxer-max-back-bytes': '16777216',
      'curl-connect-timeout': '10',
      'network-timeout': '15',
      'tls-verify': 'yes',
      'ytdl': 'no',
      'audio-fallback-to-null': 'yes',
    });
    expect(
      mpv.listeners.keys,
      containsAll(['idle-active', 'time-pos', 'track-list', 'sub-text']),
    );
  });

  test('reads HTTP with FFmpeg on macOS, checking certificates', () async {
    final mac = _FakeMpv();
    final player = MpvMediaPlayer(engine: mac, system: TargetPlatform.macOS);
    await pumpEventQueue();

    expect(mac.properties, isNot(contains('curl-connect-timeout')));
    expect(mac.properties['tls-verify'], 'yes');
    expect(mac.properties['tls-ca-file'], MpvMediaPlayer.macOSCertificates);
    await player.dispose();
  });

  test('stops the previous stream, then opens the next', () async {
    await open();

    expect(mpv.commands, [
      ['stop'],
      ['loadfile', film.toString(), 'replace', '-1', 'sid=%2%no'],
    ]);
    expect(mpv.properties['pause'], 'no');
    expect(
      player.state,
      const PlaybackState(phase: PlaybackPhase.opening, playWhenReady: true),
    );
  });

  test('waits until mpv has let the previous stream go', () async {
    mpv.idleAnswers.addAll(['no', 'no']);
    final opening = player.open(MediaRequest(film));
    await pumpEventQueue();

    expect(mpv.commands, [
      ['stop'],
    ]);

    await Future<void>.delayed(const Duration(milliseconds: 60));
    await opening;
    expect(mpv.commands.last.first, 'loadfile');
  });

  test('opens the stream asked for last', () async {
    mpv.idleAnswers.add('no');
    final first = player.open(MediaRequest(film));
    final second = player.open(
      MediaRequest(Uri.parse('http://tv.example.net/news.ts')),
    );
    await Future.wait([first, second]);

    final loaded = mpv.commands.where((command) => command.first == 'loadfile');
    expect(loaded.map((command) => command[1]), [
      'http://tv.example.net/news.ts',
    ]);
  });

  test('plays, with the picture and its tracks', () async {
    await play();
    await mpv.tell(
      'track-list',
      jsonEncode([
        {'id': 1, 'type': 'video', 'selected': true, 'codec': 'h264'},
        {'id': 1, 'type': 'audio', 'selected': true, 'lang': 'fre'},
      ]),
    );
    await mpv.tell('container-fps', '25.000000');
    await mpv.tell('duration', '5400.000000');

    expect(player.state.phase, PlaybackPhase.ready);
    expect(player.state.isPlaying, isTrue);
    expect(player.state.hasPicture, isTrue);
    expect(player.state.duration, const Duration(minutes: 90));
    expect(player.state.audioTracks.single.language, 'fr');
    expect(
      player.state.video,
      const VideoFormat(
        width: 1920,
        height: 1080,
        frameRate: 25,
        codec: 'video/avc',
      ),
    );
    expect(states.map((state) => state.phase).toSet(), {
      PlaybackPhase.opening,
      PlaybackPhase.ready,
    });
  });

  test('tells no picture for sound alone', () async {
    await open();
    await mpv.tell('time-pos', '0.000000');

    expect(player.state.phase, PlaybackPhase.ready);
    expect(player.state.hasPicture, isFalse);
  });

  test('stays opening until the stream first plays', () async {
    await open();
    await mpv.tell('paused-for-cache', 'yes');
    await mpv.tell('time-pos', '0.000000');

    expect(player.state.phase, PlaybackPhase.opening);

    await mpv.tell('paused-for-cache', 'no');
    expect(player.state.phase, PlaybackPhase.ready);
  });

  test('waits for data, and while it moves', () async {
    await play();

    await mpv.tell('paused-for-cache', 'yes');
    expect(player.state.phase, PlaybackPhase.buffering);
    await mpv.tell('paused-for-cache', 'no');
    await mpv.tell('seeking', 'yes');
    expect(player.state.phase, PlaybackPhase.buffering);
    await mpv.tell('seeking', 'no');
    expect(player.state.phase, PlaybackPhase.ready);
  });

  test('tells the position twice a second, and what is loaded', () async {
    await play();
    final sent = states.length;

    await mpv.tell('demuxer-cache-time', '30.000000');
    await mpv.tell('time-pos', '0.200000');

    expect(states, hasLength(sent));
    expect(player.state.position, const Duration(milliseconds: 200));
    expect(player.state.buffered, const Duration(milliseconds: 29800));

    await mpv.tell('time-pos', '0.600000');
    expect(states, hasLength(sent + 1));
    expect(states.last.position, const Duration(milliseconds: 600));
    await mpv.tell('time-pos', 'unknown');
    expect(states, hasLength(sent + 1));
  });

  test('follows pause and play', () async {
    await play();

    await player.pause();
    expect(mpv.properties['pause'], 'yes');
    await mpv.tell('pause', 'yes');
    expect(player.state.playWhenReady, isFalse);

    await player.play();
    expect(mpv.properties['pause'], 'no');
  });

  test('moves in the stream', () async {
    await play();

    await player.seekTo(const Duration(minutes: 40));

    expect(player.state.position, const Duration(minutes: 40));
    expect(mpv.commands.last, ['seek', '2400.000', 'absolute']);
  });

  test('chooses the sound and the subtitles', () async {
    await play();
    final lines = <List<String>>[];
    player.subtitles.listen((subtitles) => lines.add(subtitles.lines));

    await player.selectAudio('2');
    await player.selectSubtitles('3');
    await mpv.tell('sub-text', 'Bonjour.\nÇa va ?');
    await mpv.tell('sub-text', '');
    await mpv.tell('sub-text', '');
    await mpv.tell('sub-text', 'Au revoir.');
    await player.selectSubtitles(null);
    await pumpEventQueue();

    expect(mpv.properties['aid'], '2');
    expect(mpv.properties['sid'], 'no');
    expect(lines, [
      ['Bonjour.', 'Ça va ?'],
      <String>[],
      ['Au revoir.'],
      <String>[],
    ]);
  });

  test('delays the subtitles, both ways', () async {
    await play();

    await player.setSubtitleDelay(const Duration(milliseconds: 400));
    expect(mpv.properties['sub-delay'], '0.400');
    await player.setSubtitleDelay(const Duration(milliseconds: -1500));
    expect(mpv.properties['sub-delay'], '-1.500');
  });

  test('decodes and waits for data as set', () async {
    await play();

    await player.setPlaybackSetup(
      const PlaybackSetup(
        hardwareDecoding: false,
        reserve: PlaybackReserve.long,
      ),
    );
    expect(mpv.properties['hwdec'], 'no');
    expect(mpv.properties['cache-pause-initial'], 'yes');
    expect(mpv.properties['cache-pause-wait'], '5');

    await player.setPlaybackSetup(
      const PlaybackSetup(reserve: PlaybackReserve.short),
    );
    expect(mpv.properties['hwdec'], 'auto');
    expect(mpv.properties['cache-pause-initial'], 'no');
    expect(mpv.properties['cache-pause-wait'], '0.5');

    await player.setPlaybackSetup(const PlaybackSetup());
    expect(mpv.properties['cache-pause-wait'], '1');
  });

  test('plays faster or slower, from one stream to the next', () async {
    await play();

    await player.setVolume(0.6);
    expect(mpv.properties['volume'], '60');
    await player.setVolume(2);
    expect(mpv.properties['volume'], '100');

    await player.setSpeed(1.25);
    expect(mpv.properties['speed'], '1.25');
    await mpv.tell('speed', '1.250000');
    expect(player.state.speed, 1.25);

    await open();
    expect(player.state.speed, 1.25);
    await player.stop();
    expect(player.state.speed, 1.25);
    // What mpv cannot be, it is not.
    await mpv.tell('speed', 'no');
    expect(player.state.speed, 1.25);
  });

  test('ends a film', () async {
    await play();

    await mpv.tell('eof-reached', 'yes');
    expect(player.state.phase, PlaybackPhase.ended);

    await mpv.tell('eof-reached', 'no');
    expect(player.state.phase, PlaybackPhase.ready);
  });

  test('tells a live channel cut', () async {
    await play(live: true);
    await mpv.tell('duration', '120.000000');
    expect(player.state.duration, isNull);

    await mpv.tell('eof-reached', 'yes');

    expect(player.state.phase, PlaybackPhase.failed);
    expect(
      player.state.failure,
      const PlaybackFailure.interrupted(detail: 'live stream ended'),
    );
    await mpv.tell('time-pos', '10.000000');
    expect(player.state.phase, PlaybackPhase.failed);
  });

  group('without data', () {
    const wait = Duration(milliseconds: 100);
    Future<void> waitLonger() => Future<void>.delayed(wait * 2);

    setUp(() async {
      await player.dispose();
      await startPlayer(dataWait: wait);
    });

    test('gives up a server that does not answer', () async {
      await open();
      await waitLonger();

      expect(player.state.phase, PlaybackPhase.failed);
      expect(
        player.state.failure,
        const PlaybackFailure.unreachable(detail: 'no answer'),
      );
      expect(mpv.commands.last, ['stop']);

      await mpv.tell('idle-active', 'yes');
      expect(
        player.state.failure,
        const PlaybackFailure.unreachable(detail: 'no answer'),
      );
    });

    test('waits for a slow server, as long as it answers', () async {
      await open();
      for (var request = 1; request <= 4; request++) {
        await Future<void>.delayed(wait * 0.6);
        await mpv.write(
          'Opening https://tv.example.net/part$request.m4s',
          level: 'v',
          prefix: 'curl',
        );
      }

      expect(player.state.phase, isNot(PlaybackPhase.failed));

      await waitLonger();
      expect(
        player.state.failure,
        const PlaybackFailure.unreachable(detail: 'no answer'),
      );
    });

    test('counts only the data once the stream plays', () async {
      await play();
      await mpv.tell('paused-for-cache', 'yes');
      for (var request = 1; request <= 4; request++) {
        await Future<void>.delayed(wait * 0.6);
        await mpv.write(
          'Opening https://tv.example.net/live.m3u8',
          level: 'v',
          prefix: 'curl',
        );
      }

      expect(
        player.state.failure,
        const PlaybackFailure.interrupted(detail: 'no data'),
      );
    });

    test('gives up a stream whose data stopped', () async {
      await play();
      await mpv.tell('paused-for-cache', 'yes');
      await waitLonger();

      expect(
        player.state.failure,
        const PlaybackFailure.interrupted(detail: 'no data'),
      );
    });

    test('tells what mpv said of it, if anything', () async {
      await open();
      await mpv.write('http: HTTP error 503 Service Unavailable');
      await waitLonger();

      expect(
        player.state.failure,
        const PlaybackFailure.unreachable(detail: 'HTTP 503'),
      );
    });

    test('waits as long as data comes', () async {
      await play();
      await mpv.tell('paused-for-cache', 'yes');
      for (var second = 1; second <= 4; second++) {
        await Future<void>.delayed(wait * 0.6);
        await mpv.tell('demuxer-cache-time', '$second.000000');
      }

      expect(player.state.phase, isNot(PlaybackPhase.failed));
    });

    test('does not watch a stream that plays', () async {
      await play();
      await waitLonger();

      expect(player.state.phase, PlaybackPhase.ready);
      expect(mpv.commands.last, isNot(['stop']));
    });

    test('stops watching a stream once stopped', () async {
      await open();
      await player.stop();
      await waitLonger();

      expect(player.state, const PlaybackState());
    });
  });

  group('failures', () {
    test('tell what the server answered', () async {
      await open();
      await mpv.write('http: HTTP error 404 Not Found');
      await mpv.write('Failed to open http://tv.example.net/film.mkv.');
      await mpv.tell('idle-active', 'yes');

      expect(player.state.phase, PlaybackPhase.failed);
      expect(player.state.failure, const PlaybackFailure.notFound());
    });

    test('read the cause told just after mpv went idle', () async {
      await open();
      await mpv.tell('idle-active', 'yes');
      expect(player.state.phase, PlaybackPhase.opening);

      await mpv.write(
        'tcp: Connection to tcp://tv.example.net:80 failed: Error',
        level: 'error',
      );

      expect(player.state.failure, const PlaybackFailure.unreachable());
    });

    test('forget the wait for a cause when another stream opens', () async {
      await open();
      await mpv.tell('idle-active', 'yes');
      await open();
      await mpv.tell('time-pos', '1');
      await Future<void>.delayed(MpvMediaPlayer.lastWordsWait * 2);

      expect(player.state.phase, isNot(PlaybackPhase.failed));
    });

    test('tell a stream mpv gave up without a word', () async {
      await open();
      await mpv.goIdle();

      expect(
        player.state.failure,
        const PlaybackFailure.other('mpv went idle'),
      );
    });

    test('tell a stream cut while it played', () async {
      await play();
      await mpv.goIdle();

      expect(player.state.failure, const PlaybackFailure.interrupted());
    });

    test('forget what went wrong once the stream plays again', () async {
      await play();
      await mpv.tell('paused-for-cache', 'yes');
      await mpv.write('http: HTTP error 503 Service Unavailable');
      await mpv.tell('paused-for-cache', 'no');
      await mpv.goIdle();

      expect(player.state.failure, const PlaybackFailure.interrupted());
    });

    test('are not told of a stream that was stopped', () async {
      await play();
      await player.stop();
      await mpv.write('http: HTTP error 404 Not Found');
      await mpv.tell('idle-active', 'yes');
      await mpv.tell('time-pos', '3.000000');

      expect(player.state, const PlaybackState());
      expect(mpv.commands.last, ['stop']);
    });
  });

  test('ignores what mpv says before it took the stream', () async {
    await mpv.tell('idle-active', 'yes');
    await mpv.tell('time-pos', '1.000000');

    expect(player.state, const PlaybackState());
  });

  testWidgets('shows the picture of mpv, laid out as asked', (tester) async {
    await tester.pumpWidget(player.view());

    expect(find.byType(Placeholder), findsOneWidget);
    expect(mpv.fit, PictureFit.original);

    await tester.runAsync(() => player.setPictureFit(PictureFit.fill));
    await tester.pump();

    expect(mpv.fit, PictureFit.fill);
  });

  test('keeps the frame rate of the screen', () async {
    await player.setFrameRateMatching(enabled: true);

    expect(mpv.properties.keys, isNot(contains('display-fps-override')));
  });

  test('frees mpv once, and can no longer be used', () async {
    await player.dispose();
    await player.dispose();

    expect(mpv.disposed, isTrue);
    expect(() => player.open(MediaRequest(film)), throwsStateError);
    expect(player.play, throwsStateError);
  });
}

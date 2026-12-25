import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';

// Every address below is invented for the tests.

const _methods = MethodChannel('org.screenone.player');
const _events = EventChannel('org.screenone.player/events');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late List<MethodCall> calls;
  late MockStreamHandlerEventSink native;
  late ExoMediaPlayer player;

  setUp(() {
    calls = [];
    messenger
      ..setMockMethodCallHandler(_methods, (call) async {
        calls.add(call);
        return null;
      })
      ..setMockStreamHandler(
        _events,
        MockStreamHandler.inline(onListen: (_, sink) => native = sink),
      );
    player = ExoMediaPlayer();
  });
  tearDown(() => player.dispose());

  /// Sends [event] about stream [session], as the Kotlin player does.
  Future<void> send(Map<String, Object?> event, {int session = 1}) async {
    native.success({'session': session, ...event});
    await pumpEventQueue();
  }

  Future<void> openFilm({bool live = false}) async {
    await player.open(
      MediaRequest(Uri.parse('http://tv.example.net/film.mkv'), live: live),
    );
    await pumpEventQueue();
  }

  Map<String, Object?> track(String id, {String? language}) => {
    'id': id,
    'language': language,
    'label': null,
    'codec': 'audio/ac3',
    'channels': 6,
    'selected': id == '1:0',
    'supported': true,
    'forced': false,
    'description': false,
    'image': false,
  };

  group('open', () {
    test('asks the Kotlin player for the stream', () async {
      await player.open(
        MediaRequest(
          Uri.parse('http://tv.example.net/live/user/pass/1.m3u8'),
          live: true,
          format: StreamFormat.hls,
          userAgent: 'Screen One',
          headers: const {'Referer': 'http://tv.example.net/'},
          startAt: const Duration(minutes: 5),
          audioLanguages: const ['fr', 'en'],
          subtitleLanguages: const ['fr'],
        ),
      );

      expect(calls.single.method, 'open');
      expect(calls.single.arguments, {
        'session': 1,
        'address': 'http://tv.example.net/live/user/pass/1.m3u8',
        'live': true,
        'hls': true,
        'userAgent': 'Screen One',
        'headers': {'Referer': 'http://tv.example.net/'},
        'startMs': 300000,
        'audioLanguages': ['fr', 'en'],
        'subtitleLanguages': ['fr'],
        'tunneling': true,
        'hardwareDecoding': true,
        'reserve': 'normal',
        'maxHeight': null,
      });
      expect(player.state.phase, PlaybackPhase.opening);
      expect(player.state.playWhenReady, isTrue);
    });

    test('never shows the address of a request', () {
      final request = MediaRequest(
        Uri.parse('http://tv.example.net/live/user/pass/1.ts'),
        headers: const {'Cookie': 'secret'},
      );

      expect(request.toString(), isNot(contains('example')));
      expect(request.toString(), isNot(contains('secret')));
    });

    test('sends the setup of the engine with the next stream', () async {
      await player.setPlaybackSetup(
        const PlaybackSetup(
          hardwareDecoding: false,
          reserve: PlaybackReserve.long,
          maxHeight: 720,
        ),
      );
      expect(calls, isEmpty);

      await openFilm();

      expect(calls.last.arguments, containsPair('hardwareDecoding', false));
      expect(calls.last.arguments, containsPair('reserve', 'long'));
      expect(calls.last.arguments, containsPair('maxHeight', 720));
    });

    test('can leave the tunnel mode out', () async {
      await player.dispose();
      player = ExoMediaPlayer(tunneling: false);

      await openFilm();

      expect((calls.last.arguments as Map)['tunneling'], isFalse);
    });
  });

  group('the state', () {
    test('follows the stream, from opening to playing', () async {
      final phases = <PlaybackPhase>[];
      player.states.listen((state) {
        if (phases.isEmpty || phases.last != state.phase) {
          phases.add(state.phase);
        }
      });
      await openFilm();

      await send({'type': 'state', 'state': 2, 'playWhenReady': true});
      expect(player.state.phase, PlaybackPhase.opening);
      await send({'type': 'firstFrame'});
      await send({'type': 'state', 'state': 3, 'playWhenReady': true});
      expect(player.state.isPlaying, isTrue);
      expect(player.state.hasPicture, isTrue);
      await send({'type': 'state', 'state': 2, 'playWhenReady': true});
      expect(player.state.phase, PlaybackPhase.buffering);
      await send({'type': 'state', 'state': 3, 'playWhenReady': false});
      expect(player.state.isPlaying, isFalse);
      await send({'type': 'state', 'state': 4, 'playWhenReady': false});

      expect(phases, [
        PlaybackPhase.opening,
        PlaybackPhase.ready,
        PlaybackPhase.buffering,
        PlaybackPhase.ready,
        PlaybackPhase.ended,
      ]);
    });

    test('tells where the stream is, and what is received', () async {
      await openFilm();

      await send({
        'type': 'progress',
        'position': 60000,
        'buffered': 75000,
        'duration': 5400000,
      });
      expect(player.state.position, const Duration(minutes: 1));
      expect(player.state.buffered, const Duration(seconds: 15));
      expect(player.state.duration, const Duration(minutes: 90));

      await send({
        'type': 'progress',
        'position': 61000,
        'buffered': 0,
        'duration': -1,
      });
      expect(player.state.buffered, Duration.zero);
      expect(player.state.duration, isNull);
    });

    test('gives no length to a live channel', () async {
      await openFilm(live: true);

      await send({
        'type': 'progress',
        'position': 1000,
        'buffered': 9000,
        'duration': 30000,
      });

      expect(player.state.duration, isNull);
    });

    test('lists the tracks, and describes the picture', () async {
      await openFilm();

      await send({
        'type': 'tracks',
        'audio': [track('1:0', language: 'fr'), track('2:0')],
        'text': [
          {
            ...track('3:0', language: 'fr'),
            'codec': 'application/pgs',
            'channels': -1,
            'forced': true,
            'image': true,
          },
        ],
      });
      await send({
        'type': 'video',
        'width': 3840,
        'height': 2160,
        'frameRate': 23.976,
        'hdr': 1,
        'codec': 'video/hevc',
      });

      expect(player.state.audioTracks, [
        const MediaTrack(
          id: '1:0',
          language: 'fr',
          codec: 'audio/ac3',
          channels: 6,
          isSelected: true,
        ),
        const MediaTrack(id: '2:0', codec: 'audio/ac3', channels: 6),
      ]);
      expect(
        player.state.subtitleTracks.single,
        const MediaTrack(
          id: '3:0',
          language: 'fr',
          codec: 'application/pgs',
          isForced: true,
          isImage: true,
        ),
      );
      expect(
        player.state.video,
        const VideoFormat(
          width: 3840,
          height: 2160,
          frameRate: 23.976,
          hdr: HdrFormat.hdr10,
          codec: 'video/hevc',
        ),
      );
    });

    test('reads every HDR format, and an unknown frame rate', () async {
      await openFilm();
      final formats = <HdrFormat>[];
      for (final hdr in [0, 2, 3]) {
        await send({
          'type': 'video',
          'width': 1920,
          'height': 1080,
          'frameRate': -1.0,
          'hdr': hdr,
          'codec': null,
        });
        formats.add(player.state.video!.hdr);
      }

      expect(formats, [HdrFormat.none, HdrFormat.hlg, HdrFormat.dolbyVision]);
      expect(player.state.video!.frameRate, isNull);
    });

    test('drops the messages about an earlier stream', () async {
      await openFilm();
      await openFilm();

      await send({'type': 'state', 'state': 3, 'playWhenReady': true});
      expect(player.state.phase, PlaybackPhase.opening);
      await send({
        'type': 'state',
        'state': 3,
        'playWhenReady': true,
      }, session: 2);
      expect(player.state.phase, PlaybackPhase.ready);
    });
  });

  group('failures', () {
    test('stop playing, with the reason', () async {
      await openFilm();

      await send({
        'type': 'error',
        'code': 2004,
        'name': 'ERROR_CODE_IO_BAD_HTTP_STATUS',
        'status': 403,
        'stuck': false,
      });
      await send({'type': 'state', 'state': 1, 'playWhenReady': true});

      expect(player.state.phase, PlaybackPhase.failed);
      expect(player.state.failure, const PlaybackFailure.refused(status: 403));
    });

    test('a live channel that ends was cut', () async {
      await openFilm(live: true);

      await send({'type': 'state', 'state': 4, 'playWhenReady': true});

      expect(player.state.phase, PlaybackPhase.failed);
      expect(player.state.failure, isA<StreamInterrupted>());
    });

    test('a fault of the channel itself is a failure too', () async {
      await openFilm();

      native.error(code: 'broken');
      await pumpEventQueue();

      expect(player.state.phase, PlaybackPhase.failed);
      expect(player.state.failure, isA<PlaybackFailed>());
    });
  });

  group('subtitles', () {
    test('come as they change, and go with the stream', () async {
      final shown = <List<String>>[];
      player.subtitles.listen((subtitles) => shown.add(subtitles.lines));
      await openFilm();

      await send({
        'type': 'cues',
        'lines': ['Bonjour.', 'Comment allez-vous ?'],
      });
      await send({'type': 'cues', 'lines': <String>[]});
      await send({
        'type': 'cues',
        'lines': ['Au revoir.'],
      });
      await openFilm();
      await openFilm();

      expect(shown, [
        ['Bonjour.', 'Comment allez-vous ?'],
        <String>[],
        ['Au revoir.'],
        <String>[],
      ]);
    });

    test('are cleared when turned off', () async {
      final shown = <List<String>>[];
      player.subtitles.listen((subtitles) => shown.add(subtitles.lines));
      await openFilm();
      await send({
        'type': 'cues',
        'lines': ['Bonjour.'],
      });

      await player.selectSubtitles(null);
      await pumpEventQueue();

      expect(shown.last, isEmpty);
      expect(calls.last.arguments, {'type': 'text', 'id': null});
    });
  });

  group('commands', () {
    test('go to the Kotlin player', () async {
      await openFilm();
      await player.pause();
      await player.play();
      await player.seekTo(const Duration(seconds: 90));
      await player.selectAudio('2:0');
      await player.selectSubtitles('3:0');
      await player.setFrameRateMatching(enabled: false);
      await player.setPictureFit(PictureFit.fill);
      // The TV has its own volume: nothing is asked.
      await player.setVolume(0.5);
      await player.setSpeed(1.25);
      await player.setSubtitleDelay(const Duration(milliseconds: -400));

      expect(
        [
          for (final call in calls.skip(1)) [call.method, call.arguments],
        ],
        [
          ['pause', null],
          ['play', null],
          [
            'seek',
            {'ms': 90000},
          ],
          [
            'selectTrack',
            {'type': 'audio', 'id': '2:0'},
          ],
          [
            'selectTrack',
            {'type': 'text', 'id': '3:0'},
          ],
          [
            'frameRateMatching',
            {'enabled': false},
          ],
          [
            'pictureFit',
            {'fit': 'fill'},
          ],
          [
            'speed',
            {'speed': 1.25},
          ],
          [
            'subtitleDelay',
            {'ms': -400},
          ],
        ],
      );
      expect(player.state.position, const Duration(seconds: 90));
    });

    test('the speed applied holds from one stream to the next', () async {
      await openFilm();
      await send({'type': 'speed', 'speed': 1.5});
      expect(player.state.speed, 1.5);

      await openFilm();
      expect(player.state.speed, 1.5);
      expect(player.state.phase, PlaybackPhase.opening);
      await player.stop();
      expect(player.state.speed, 1.5);
    });

    test('stop goes back to idle, and drops the late messages', () async {
      await openFilm();
      await send({'type': 'state', 'state': 3, 'playWhenReady': true});

      await player.stop();
      await send({'type': 'state', 'state': 2, 'playWhenReady': true});

      expect(calls.last.method, 'stop');
      expect(player.state, const PlaybackState());
    });
  });

  group('one player at a time', () {
    test('a second one waits for the first to be disposed of', () async {
      expect(ExoMediaPlayer.new, throwsStateError);

      await player.dispose();
      await player.dispose();
      expect(calls.where((call) => call.method == 'release'), hasLength(1));

      player = ExoMediaPlayer();
    });

    test('a disposed player refuses every command', () async {
      await player.dispose();

      expect(() => player.open(MediaRequest(Uri())), throwsStateError);
      expect(player.play, throwsStateError);
      expect(player.stop, throwsStateError);
      player = ExoMediaPlayer();
    });
  });
}

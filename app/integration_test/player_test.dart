// Checks the player of the system, ExoPlayer on Android and mpv on Windows
// and macOS, with public test videos: never with a subscription, which
// allows one connection at a time and is the project owner's to start
// (CLAUDE.md).
//
// From app/, on the box, then on Windows and macOS (the CI runs it there):
//   flutter test integration_test/player_test.dart -d <ip:port>
//   flutter test integration_test/player_test.dart -d windows
//   flutter test integration_test/player_test.dart -d macos
//
// The timings it prints are measured in debug mode, and depend on the test
// servers and the network: they tell whether the player works, not how fast
// it is. Each request to the test servers may take several seconds, hence
// the long waits.

import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';

/// One hour of a frame counter, in a plain MP4 file (ExoPlayer test media).
final Uri _hourLong = Uri.parse(
  'https://storage.googleapis.com/exoplayer-test-media-1/mp4/frame-counter-one-hour.mp4',
);

/// Tears of Steel, in HLS, with English and Italian sound, both in AAC.
final Uri _twoLanguages = Uri.parse(
  'https://demo.unified-streaming.com/k8s/features/stable/video/tears-of-steel/tears-of-steel-multi-lang.ism/.m3u8',
);

/// Apple's HLS example, with English subtitles.
final Uri _subtitled = Uri.parse(
  'https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_fmp4/master.m3u8',
);

/// A live HLS channel (Unified Streaming demo).
final Uri _live = Uri.parse(
  'https://demo.unified-streaming.com/k8s/live/trunk/live.isml/.m3u8',
);

/// Servers whose certificate must be refused: signed by no one, and out of
/// date (badssl.com, made to test this).
final List<Uri> _badCertificates = [
  Uri.parse('https://self-signed.badssl.com/'),
  Uri.parse('https://expired.badssl.com/'),
];

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late MediaPlayer player;
  late Stopwatch clock;
  late StreamSubscription<PlaybackState> steps;

  // One player for every test, as in the app (app_services.dart): with mpv,
  // a player made just after another one was disposed would no longer hear
  // FFmpeg tell why a stream failed (MpvMediaPlayer).
  setUpAll(() async {
    player = platformMediaPlayer();
    // Each switch of the screen's rate blanks some televisions for a second.
    await player.setFrameRateMatching(enabled: false);
  });
  tearDownAll(() => player.dispose());

  setUp(() {
    clock = Stopwatch()..start();
    // Each step of the player, with its time: where a slow start loses it.
    var last = '';
    steps = player.states.listen((state) {
      final step =
          '${state.phase.name}, picture ${state.hasPicture}, '
          'playing ${state.isPlaying}';
      if (step == last) return;
      last = step;
      debugPrint('  ${clock.elapsedMilliseconds} ms: $step');
    });
  });
  tearDown(() async {
    await steps.cancel();
    await player.stop();
  });

  /// The first state that meets [wanted]; fails on a failure, or after
  /// [timeout].
  Future<PlaybackState> until(
    bool Function(PlaybackState state) wanted, {
    Duration timeout = const Duration(seconds: 90),
  }) async {
    final state = wanted(player.state)
        ? player.state
        : await player.states
              .firstWhere(
                (state) => wanted(state) || state.phase == PlaybackPhase.failed,
              )
              .timeout(timeout);
    expect(state.failure, isNull, reason: 'the stream failed');
    return state;
  }

  Future<void> playing() =>
      until((state) => state.isPlaying && state.hasPicture);

  void report(String step) =>
      debugPrint('$step: ${clock.elapsedMilliseconds} ms');

  /// The picture of the player, on the whole screen.
  Future<void> show(WidgetTester tester) => tester.pumpWidget(
    Directionality(textDirection: TextDirection.ltr, child: player.view()),
  );

  testWidgets('plays a film, then moves far into it', (tester) async {
    await show(tester);

    await player.open(MediaRequest(_hourLong));
    await playing();
    report('film started');
    expect(player.state.duration, greaterThan(const Duration(minutes: 59)));

    clock.reset();
    await player.seekTo(const Duration(minutes: 40));
    await until(
      (state) =>
          state.isPlaying && state.position > const Duration(minutes: 40),
    );
    report('40 minutes further');

    await player.pause();
    await until((state) => !state.playWhenReady);
    await player.play();
    await until((state) => state.isPlaying);
  });

  testWidgets('switches the sound between two AAC tracks', (tester) async {
    await show(tester);

    await player.open(
      MediaRequest(
        _twoLanguages,
        format: StreamFormat.hls,
        audioLanguages: const ['en'],
      ),
    );
    await playing();
    final tracks = await until(
      (state) => state.audioTracks.any((track) => track.isSelected),
    );
    final english = tracks.audioTracks.firstWhere((track) => track.isSelected);
    expect(english.language, 'en');
    final italian = tracks.audioTracks.firstWhere(
      (track) => track.language == 'it',
    );

    clock.reset();
    await player.selectAudio(italian.id);
    await until(
      (state) =>
          state.isPlaying &&
          state.audioTracks.any(
            (track) => track.isSelected && track.language == 'it',
          ),
    );
    report('Italian sound');
    // Sound tracks are told apart by language, so that the switch can be
    // seen; the tunnel mode may have been left on the way. The sound plays
    // on, once the new track has come: mpv may buffer a few seconds for it.
    await Future<void>.delayed(const Duration(seconds: 3));
    await until(
      (state) => state.isPlaying,
      timeout: const Duration(seconds: 30),
    );
  });

  testWidgets('shows the subtitles asked for', (tester) async {
    await show(tester);

    await player.open(
      MediaRequest(
        _subtitled,
        format: StreamFormat.hls,
        subtitleLanguages: const ['en'],
      ),
    );
    await playing();

    // Listened to only now: a test that fails earlier leaves no wait behind.
    final first = await player.subtitles
        .firstWhere((subtitles) => subtitles.lines.isNotEmpty)
        .timeout(const Duration(seconds: 90));
    report('subtitles');
    debugPrint('first subtitle: ${first.lines}');
    expect(
      player.state.subtitleTracks.where((track) => track.isSelected),
      isNotEmpty,
    );
  });

  testWidgets('plays a live channel, and zaps', (tester) async {
    await show(tester);

    await player.open(
      MediaRequest(_live, live: true, format: StreamFormat.hls),
    );
    await playing();
    report('live channel started');
    expect(player.state.duration, isNull);

    clock.reset();
    await player.open(MediaRequest(_hourLong));
    await playing();
    report('zapped to the film');
    // The duration may come a moment after the picture.
    final film = await until(
      (state) => state.duration != null,
      timeout: const Duration(seconds: 10),
    );
    expect(film.duration, isNotNull);

    await player.stop();
    expect(player.state, const PlaybackState());
  });

  group('failures', () {
    late HttpServer server;
    setUp(() async {
      server = (await HttpServer.bind(InternetAddress.loopbackIPv4, 0))
        ..listen(_answer);
    });
    tearDown(() => server.close(force: true));

    Uri local(String path) => Uri.parse('http://127.0.0.1:${server.port}$path');

    Future<PlaybackFailure?> failureOf(Uri address) async {
      await player.open(MediaRequest(address, live: true));
      final state = await player.states
          .firstWhere((state) => state.phase == PlaybackPhase.failed)
          .timeout(const Duration(seconds: 90));
      return state.failure;
    }

    testWidgets('refuse a server whose certificate is not valid', (
      tester,
    ) async {
      await show(tester);

      // Were the certificate taken, the page of the server would be read,
      // and found not to be a video.
      for (final address in _badCertificates) {
        expect(
          await failureOf(address),
          isA<StreamUnreachable>(),
          reason: '$address',
        );
      }
    });

    testWidgets('tell a missing stream, a refused one, and no server', (
      tester,
    ) async {
      await show(tester);

      expect(
        await failureOf(local('/missing.ts')),
        const PlaybackFailure.notFound(),
      );
      expect(
        await failureOf(local('/refused.ts')),
        const PlaybackFailure.refused(status: 403),
      );
      final port = server.port;
      await server.close(force: true);
      expect(
        await failureOf(Uri.parse('http://127.0.0.1:$port/gone.ts')),
        isA<StreamUnreachable>(),
      );
    });
  });
}

/// Answers like a provider's server: « not found » for `/missing.ts`,
/// « forbidden » for any other stream.
Future<void> _answer(HttpRequest request) async {
  request.response.statusCode = switch (request.uri.path) {
    '/missing.ts' => HttpStatus.notFound,
    _ => HttpStatus.forbidden,
  };
  await request.response.close();
}

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/home/ui/home_page.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/live_trouble.dart';
import 'package:screen_one/live/ui/live_text.dart';
import 'package:screen_one/live/ui/trouble_text.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/player/state/playback_plan.dart';
import 'package:screen_one/player/state/player_rules.dart';
import 'package:screen_one/player/ui/player_page.dart';
import 'package:screen_one/player/ui/player_text.dart';
import 'package:screen_one/player/ui/video_mouse.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';
import 'package:screen_one_player/screen_one_player.dart';

import '../support/kept.dart';
import '../support/live.dart';
import '../support/mouse.dart';
import '../support/settings.dart';

/// How far movies and episodes were watched, kept in memory.
final class MemoryWatched implements WatchRepository {
  /// The progress kept, by key.
  final Map<WatchKey, WatchProgress> kept = {};

  /// Every progress saved, in order.
  final List<WatchProgress> saved = [];

  @override
  Future<void> save(SourceId source, WatchProgress progress) async {
    saved.add(progress);
    kept[progress.key] = progress;
  }

  @override
  Future<WatchProgress?> progress(SourceId source, WatchKey key) async =>
      kept[key];

  @override
  Future<List<WatchProgress>> ofWork(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
  ) async => [
    for (final progress in kept.values)
      if (progress.key.kind == kind && progress.key.work == work) progress,
  ];

  @override
  Future<List<WatchProgress>> latest(SourceId source, {int limit = 20}) async =>
      kept.values.take(limit).toList();
}

/// The segments of the episodes, as invented for the tests.
final class FakeSegments implements SegmentService {
  /// What it says of every episode.
  EpisodeSegments segments = const EpisodeSegments();

  /// Whether it answers.
  bool answers = true;

  /// The episodes asked for, in order.
  final List<({int series, int season, int episode, Duration duration})> asked =
      [];

  @override
  Future<EpisodeSegments> episode(
    int seriesId, {
    required int season,
    required int episode,
    required Duration duration,
  }) async {
    asked.add((
      series: seriesId,
      season: season,
      episode: episode,
      duration: duration,
    ));
    if (!answers) throw const MetadataFailure.unreachable();
    return segments;
  }
}

/// The choices made for each work, kept in memory.
final class MemoryChoices implements TitleChoiceRepository {
  /// The delay of the subtitles kept, by work.
  final Map<WorkKey, Duration> delays = {};

  /// The subtitles found online kept, by work.
  final Map<WorkKey, OnlineSubtitleChoice> online = {};

  @override
  Future<TitleChoice?> choice(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
  ) async => switch ((delays[work], online[work])) {
    (null, null) => null,
    (final delay, final online) => TitleChoice(
      modifiedAt: DateTime(2026, 12, 2),
      subtitleDelay: delay ?? Duration.zero,
      onlineSubtitles: online,
    ),
  };

  @override
  Future<void> chooseOnlineSubtitles(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    OnlineSubtitleChoice? subtitles, {
    required DateTime at,
  }) async =>
      subtitles == null ? online.remove(work) : online[work] = subtitles;

  @override
  Future<void> chooseVersion(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    int version, {
    required DateTime at,
  }) async {}

  @override
  Future<void> delaySubtitles(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    Duration delay, {
    required DateTime at,
  }) async => delays[work] = delay;
}

/// Subtitles found online, for tests: those of [files], whose lines are in
/// [cues].
final class FakeOnlineSubtitles implements OnlineSubtitleService {
  /// The files it has, by language.
  Map<String, List<OnlineSubtitle>> files = {};

  /// What each file says, by identifier; those without cannot be read.
  Map<int, List<SubtitleCue>> cues = {};

  /// What it throws instead of answering, if anything.
  MetadataFailure? failure;

  /// What it waits for before it gives a file, if anything.
  Completer<void>? wait;

  /// What was searched, in order: the title, the season, the episode and
  /// the language.
  final List<(int, int?, int?, String)> searched = [];

  /// The files asked, in order.
  final List<int> opened = [];

  @override
  Future<FoundSubtitles> find(
    CatalogKind kind,
    int id, {
    required String language,
    int? season,
    int? episode,
  }) async {
    searched.add((id, season, episode, language));
    if (failure case final failure?) throw failure;
    return (files: files[language] ?? const [], languages: files.keys.toSet());
  }

  @override
  Future<List<SubtitleCue>> read(OnlineSubtitle subtitle) async {
    opened.add(subtitle.id);
    await wait?.future;
    if (failure case final failure?) throw failure;
    return cues[subtitle.id] ??
        (throw const MetadataFailure.unreadable('No line'));
  }
}

/// The subtitles [id] in [language], [minutes] long.
OnlineSubtitle _online(int id, String language, {int minutes = 45}) =>
    OnlineSubtitle(
      id: id,
      language: language,
      length: Duration(minutes: minutes),
      lines: 900,
    );

/// Says [text] from the 10th second to the 12th.
List<SubtitleCue> _says(String text) => [
  SubtitleCue(const Duration(seconds: 10), const Duration(seconds: 12), text),
];

const _journey = WorkKey('journey');
const _dark = WorkKey('dark');

/// The address of the stream [id], invented.
MediaRequest _stream(String kind, int id) => MediaRequest(
  Uri.parse('http://tv.example.net:8080/$kind/alice/s3cret/$id.mkv'),
);

const _movieKey = WatchKey(kind: CatalogKind.movie, work: _journey);

final _movie = PlayItem(
  key: _movieKey,
  request: _stream('movie', 7),
  title: 'The Journey',
);

WatchKey _episodeKey(int episode) => WatchKey(
  kind: CatalogKind.series,
  work: _dark,
  season: 3,
  episode: episode,
);

PlayItem _episode(int episode) => PlayItem(
  key: _episodeKey(episode),
  request: _stream('series', 100 + episode),
  title: 'Dark',
  season: 3,
  episode: episode,
  episodeTitle: 'Chapter $episode',
  overview: 'What happens in chapter $episode.',
  duration: const Duration(minutes: 50),
);

PlaybackPlan _moviePlan({bool fromStart = false, int? metadataId}) =>
    PlaybackPlan(
      source: aSubscription.id,
      kind: CatalogKind.movie,
      work: _journey,
      items: [_movie],
      language: 'en',
      fromStart: fromStart,
      metadataId: metadataId,
    );

PlaybackPlan _seriesPlan({
  int episodes = 3,
  int start = 0,
  int? metadataId = 802,
}) => PlaybackPlan(
  source: aSubscription.id,
  kind: CatalogKind.series,
  work: _dark,
  items: [for (var i = 1; i <= episodes; i++) _episode(i)],
  start: start,
  language: 'en',
  metadataId: metadataId,
);

MediaTrack _track(
  String id,
  String language, {
  bool selected = false,
  bool forced = false,
}) => MediaTrack(
  id: id,
  language: language,
  isSelected: selected,
  isForced: forced,
);

void main() {
  // The language of the tests: English.
  final text = lookupAppLocalizations(const Locale('en'));
  final at = DateTime(2026, 12, 11, 21, 30);
  late FakePlayer player;
  late FakeNetwork network;
  late FakeAccount account;
  late MemoryWatched watched;
  late MemoryChoices choices;
  late FakeSegments segments;
  late ManualClock clock;
  late FakeOnlineSubtitles online;

  setUp(() {
    player = FakePlayer();
    network = FakeNetwork();
    account = FakeAccount();
    watched = MemoryWatched();
    choices = MemoryChoices();
    online = FakeOnlineSubtitles();
    segments = FakeSegments();
    clock = ManualClock(at);
  });

  /// Lets the session and the player answer.
  Future<void> answer(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump();
    }
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await answer(tester);
  }

  Future<void> pressAll(
    WidgetTester tester,
    List<LogicalKeyboardKey> keys,
  ) async {
    for (final key in keys) {
      await press(tester, key);
    }
  }

  /// Opens the player on [plan], from an empty page.
  Future<GoRouter> play(
    WidgetTester tester,
    PlaybackPlan? plan, {
    MemorySettings? settings,
  }) async {
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      settings: settings,
      overrides: [
        mediaPlayerProvider.overrideWithValue(player),
        clockProvider.overrideWithValue(clock),
        networkStatusProvider.overrideWithValue(network),
        watchRepositoryProvider.overrideWith((ref) => watched),
        titleChoiceRepositoryProvider.overrideWith((ref) => choices),
        onlineSubtitleServiceProvider.overrideWithValue(online),
        segmentServiceProvider.overrideWithValue(segments),
      ],
      account: account,
    );
    await tester.pumpAndSettle();
    final page = tester.element(find.byType(HomePage));
    if (plan != null) {
      ProviderScope.containerOf(page)
          .read(playerQueueProvider.notifier)
          .play(plan);
    }
    final router = GoRouter.of(page);
    unawaited(router.push(playerPath));
    await answer(tester);
    return router;
  }

  /// What lies under the screens: clear over the video.
  Color background(WidgetTester tester) =>
      (tester.widget<GlassBackdrop>(find.byType(GlassBackdrop)).background
              as ColoredBox)
          .color;

  bool inPlayer(GoRouter router) =>
      router.routerDelegate.currentConfiguration.lastOrNull?.matchedLocation ==
      playerPath;

  String? message(WidgetTester tester) {
    final toast = tester.widget<NotificationToast>(
      find.byType(NotificationToast),
    );
    return toast.visible ? toast.message : null;
  }

  /// The controls show: their veil is opaque.
  bool controlsShown(WidgetTester tester) =>
      tester
          .widget<AnimatedOpacity>(
            find
                .ancestor(
                  of: find.byType(PlaybackBar),
                  matching: find.byType(AnimatedOpacity),
                )
                .first,
          )
          .opacity ==
      1;

  PlaybackBar bar(WidgetTester tester) =>
      tester.widget<PlaybackBar>(find.byType(PlaybackBar));

  RoundButton? selectedButton(WidgetTester tester) => tester
      .widgetList<RoundButton>(find.byType(RoundButton))
      .where((button) => button.selected ?? false)
      .firstOrNull;

  /// From the bar, ↓ then → to the button [label].
  Future<void> toButton(WidgetTester tester, String label) async {
    await press(tester, LogicalKeyboardKey.arrowDown);
    for (var i = 0; i < 8 && selectedButton(tester)?.label != label; i++) {
      await press(tester, LogicalKeyboardKey.arrowRight);
    }
    expect(selectedButton(tester)?.label, label);
  }

  group('at the start', () {
    testWidgets('a movie resumes where it was left, and says so', (
      tester,
    ) async {
      watched.kept[_movieKey] = WatchProgress(
        key: _movieKey,
        position: const Duration(minutes: 28, seconds: 12),
        duration: const Duration(hours: 2),
        finished: false,
        modifiedAt: at,
      );
      final router = await play(tester, _moviePlan());

      expect(inPlayer(router), isTrue);
      final request = player.opened.single;
      expect(FakePlayer.streamOf(request), 7);
      expect(request.startAt, const Duration(minutes: 28, seconds: 12));
      expect(request.audioLanguages, ['en']);
      expect(message(tester), text.playerResumed('28:12'));
      // The title and the clock, at the top.
      expect(find.text('The Journey'), findsOneWidget);
      expect(find.text(text.clockOf(at)), findsOneWidget);
      // The player is shared with the live channels: the title sets its own
      // speed and delay.
      expect(player.speeds, [1.0]);
      expect(player.delays, [Duration.zero]);
    });

    testWidgets('« Revoir depuis le début » starts from the beginning', (
      tester,
    ) async {
      watched.kept[_movieKey] = WatchProgress(
        key: _movieKey,
        position: const Duration(minutes: 28),
        duration: const Duration(hours: 2),
        finished: false,
        modifiedAt: at,
      );
      await play(tester, _moviePlan(fromStart: true));

      expect(player.opened.single.startAt, isNull);
      expect(message(tester), isNull);
    });

    testWidgets('the delay kept for the series is applied', (tester) async {
      choices.delays[_dark] = const Duration(milliseconds: 1500);
      await play(tester, _seriesPlan());

      expect(player.delays, [const Duration(milliseconds: 1500)]);
      expect(find.text('S3 · E1 · Chapter 1'), findsOneWidget);
    });

    testWidgets('nothing to play: back where it was opened', (tester) async {
      final router = await play(tester, null);
      await answer(tester);

      expect(inPlayer(router), isFalse);
      expect(find.byType(PlayerPage), findsNothing);
      expect(player.opened, isEmpty);
    });
  });

  group('the controls', () {
    testWidgets('hide after 5 s; an arrow shows them without acting', (
      tester,
    ) async {
      await play(tester, _moviePlan());
      player.playsVideo(position: const Duration(minutes: 3));
      await answer(tester);
      expect(controlsShown(tester), isTrue);

      await tester.pump(PlayerRules.controlsShown);
      await answer(tester);
      expect(controlsShown(tester), isFalse);

      await press(tester, LogicalKeyboardKey.arrowRight);
      await tester.pump(PlayerRules.seekWait * 2);
      expect(controlsShown(tester), isTrue);
      expect(player.seeks, isEmpty);
      expect(bar(tester).selected, isTrue);
    });

    testWidgets('OK pauses; they stay, and the picture darkens', (
      tester,
    ) async {
      await play(tester, _moviePlan());
      player.playsVideo();
      await answer(tester);
      await tester.pump(PlayerRules.controlsShown);
      await answer(tester);
      expect(controlsShown(tester), isFalse);

      await press(tester, LogicalKeyboardKey.enter);
      expect(player.pauseCount, 1);
      expect(controlsShown(tester), isTrue);
      expect(tester.widget<PlayerShade>(find.byType(PlayerShade)).paused, true);

      await tester.pump(PlayerRules.controlsShown * 2);
      await answer(tester);
      expect(controlsShown(tester), isTrue);

      await press(tester, LogicalKeyboardKey.enter);
      expect(player.playCount, 1);
      expect(
        tester.widget<PlayerShade>(find.byType(PlayerShade)).paused,
        false,
      );
    });

    testWidgets('the bar moves further at each press, and seeks once', (
      tester,
    ) async {
      await play(tester, _moviePlan());
      player.playsVideo(
        duration: const Duration(hours: 2),
        position: const Duration(minutes: 10),
      );
      await answer(tester);

      await pressAll(tester, [
        for (var i = 0; i < 4; i++) LogicalKeyboardKey.arrowRight,
      ]);
      expect(bar(tester).jump, text.jumpOf(const Duration(seconds: 30), 1));
      expect(bar(tester).aim, '11:00');
      expect(player.seeks, isEmpty);

      await tester.pump(PlayerRules.seekWait);
      expect(player.seeks, [const Duration(minutes: 11)]);

      // A while later, it starts again from the first step.
      clock.advance(const Duration(seconds: 3));
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(bar(tester).jump, text.jumpOf(const Duration(seconds: 10), -1));
      expect(bar(tester).aim, '10:50');
      await tester.pump(PlayerRules.bubbleShown);
      expect(bar(tester).aim, isNull);
      expect(player.seeks.last, const Duration(minutes: 10, seconds: 50));
    });

    testWidgets('Back hides them, then leaves; the progress is kept', (
      tester,
    ) async {
      final router = await play(tester, _moviePlan());
      player.playsVideo(
        duration: const Duration(hours: 2),
        position: const Duration(minutes: 5),
      );
      await answer(tester);

      // The video lies under the app.
      expect(background(tester), ScreenOneColors.clear);
      await press(tester, LogicalKeyboardKey.escape);
      expect(controlsShown(tester), isFalse);
      expect(inPlayer(router), isTrue);

      await press(tester, LogicalKeyboardKey.escape);
      expect(inPlayer(router), isFalse);
      expect(background(tester), ScreenOneColors.background);
      expect(player.stops, greaterThanOrEqualTo(1));
      expect(watched.kept[_movieKey]?.position, const Duration(minutes: 5));
      // Back as it was for the live channels.
      expect(player.speeds.last, 1);
      expect(player.delays.last, Duration.zero);
    });

    testWidgets('the progress is kept every 15 s, and on pause', (
      tester,
    ) async {
      await play(tester, _moviePlan());
      player.playsVideo(
        duration: const Duration(hours: 2),
        position: const Duration(minutes: 5),
      );
      await answer(tester);
      player.reaches(const Duration(minutes: 6));
      await answer(tester);

      await tester.pump(PlayerRules.progressEvery);
      await answer(tester);
      expect(watched.saved.last.position, const Duration(minutes: 6));
      expect(watched.saved.last.finished, isFalse);

      final saves = watched.saved.length;
      player.reaches(const Duration(minutes: 7));
      await press(tester, LogicalKeyboardKey.enter);
      expect(watched.saved.length, saves + 1);
      expect(watched.saved.last.position, const Duration(minutes: 7));
    });
  });

  group('the panels', () {
    testWidgets('Back closes the panel, then hides the controls, then leaves', (
      tester,
    ) async {
      final router = await play(tester, _moviePlan());
      player.playsVideo();
      await answer(tester);

      await toButton(tester, text.playerTracks);
      await press(tester, LogicalKeyboardKey.enter);
      await tester.pump(ScreenOneMotion.livePanelSlide);
      expect(find.byType(TrackPanel), findsOneWidget);

      await press(tester, LogicalKeyboardKey.escape);
      await tester.pump(ScreenOneMotion.livePanelSlide * 2);
      expect(find.byType(TrackPanel), findsNothing);
      expect(controlsShown(tester), isTrue);

      await press(tester, LogicalKeyboardKey.escape);
      expect(controlsShown(tester), isFalse);
      expect(inPlayer(router), isTrue);

      await press(tester, LogicalKeyboardKey.escape);
      expect(inPlayer(router), isFalse);
    });

    testWidgets('« Audio et sous-titres » plays what is chosen, and says so', (
      tester,
    ) async {
      await play(tester, _moviePlan());
      player.playsVideo(
        audio: [_track('a-en', 'en', selected: true), _track('a-fr', 'fr')],
        subtitles: [_track('s-en', 'en'), _track('s-fr', 'fr')],
      );
      await answer(tester);

      await toButton(tester, text.playerTracks);
      await press(tester, LogicalKeyboardKey.enter);
      await pressAll(tester, [
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.enter,
      ]);
      expect(player.audioChosen.last, 'a-fr');
      expect(message(tester), text.playerAudioChosen('French'));

      await pressAll(tester, [
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.enter,
      ]);
      expect(player.subtitlesChosen.last, 's-fr');
      expect(
        message(tester),
        text.playerSubtitlesChosen(
          text.playerSubtitlesNamed('French', text.playerSubtitlesFullShort),
        ),
      );
      // The check follows the choice.
      final chosen = tester
          .widgetList<TrackRow>(find.byType(TrackRow))
          .where((row) => row.chosen)
          .map((row) => row.label);
      expect(chosen, ['French', 'French']);

      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.enter);
      expect(player.subtitlesChosen.last, isNull);
      expect(message(tester), text.playerSubtitlesOff);
    });

    testWidgets('another sound brings its subtitles, unless they were chosen', (
      tester,
    ) async {
      await play(tester, _moviePlan());
      player.playsVideo(
        audio: [_track('a-en', 'en', selected: true), _track('a-fr', 'fr')],
        subtitles: [_track('s-en-f', 'en', forced: true), _track('s-en', 'en')],
      );
      await answer(tester);
      expect(player.subtitlesChosen, ['s-en-f']);

      // The sound in French: the full subtitles, no longer the forced ones.
      await toButton(tester, text.playerTracks);
      await pressAll(tester, [
        LogicalKeyboardKey.enter,
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.enter,
      ]);
      expect(player.audioChosen, ['a-fr']);
      expect(player.subtitlesChosen, ['s-en-f', 's-en']);

      // « Désactivés », then the sound in English: still none.
      await pressAll(tester, [
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.enter,
      ]);
      expect(player.subtitlesChosen.last, isNull);
      final chosen = player.subtitlesChosen.length;
      await pressAll(tester, [
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.enter,
      ]);
      expect(player.audioChosen.last, 'a-en');
      expect(player.subtitlesChosen, hasLength(chosen));
    });

    testWidgets('the subtitles sync: Enter keeps the delay, Back cancels', (
      tester,
    ) async {
      await play(tester, _moviePlan());
      player.playsVideo(
        audio: [_track('a-fr', 'fr', selected: true)],
        subtitles: [_track('s-en', 'en', selected: true)],
      );
      await answer(tester);

      Future<void> openSync() async {
        await toButton(tester, text.playerTracks);
        await press(tester, LogicalKeyboardKey.enter);
        // « Synchroniser », under the subtitles.
        await pressAll(tester, [
          LogicalKeyboardKey.arrowRight,
          LogicalKeyboardKey.arrowDown,
          LogicalKeyboardKey.enter,
        ]);
        expect(find.byType(SubtitleSync), findsOneWidget);
      }

      await openSync();
      await pressAll(tester, [
        for (var i = 0; i < 4; i++) LogicalKeyboardKey.arrowRight,
      ]);
      expect(player.delays.last, const Duration(milliseconds: 400));
      expect(
        find.text(text.syncOf(const Duration(milliseconds: 400))),
        findsWidgets,
      );

      await press(tester, LogicalKeyboardKey.enter);
      expect(choices.delays[_journey], const Duration(milliseconds: 400));
      expect(
        message(tester),
        text.syncKeptOf(const Duration(milliseconds: 400), CatalogKind.movie),
      );
      await tester.pump(ScreenOneMotion.livePanelSlide * 2);
      expect(find.byType(SubtitleSync), findsNothing);

      // Back gives the delay before, and the panel again.
      await press(tester, LogicalKeyboardKey.arrowUp);
      await openSync();
      await pressAll(tester, [
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowLeft,
      ]);
      expect(player.delays.last, const Duration(milliseconds: 200));
      await press(tester, LogicalKeyboardKey.escape);
      expect(player.delays.last, const Duration(milliseconds: 400));
      expect(choices.delays[_journey], const Duration(milliseconds: 400));
      await tester.pump(ScreenOneMotion.livePanelSlide);
      expect(find.byType(TrackPanel), findsOneWidget);
    });

    testWidgets('« Réécouter » goes back 5 s; « Remettre à zéro » resets', (
      tester,
    ) async {
      await play(tester, _moviePlan());
      player.playsVideo(
        position: const Duration(minutes: 20),
        audio: [_track('a-fr', 'fr', selected: true)],
        subtitles: [_track('s-en', 'en', selected: true)],
      );
      await answer(tester);
      await toButton(tester, text.playerTracks);
      await pressAll(tester, [
        LogicalKeyboardKey.enter,
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.enter,
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.enter,
      ]);
      expect(player.delays.last, const Duration(milliseconds: -100));
      expect(player.seeks.last, const Duration(minutes: 19, seconds: 55));

      await pressAll(tester, [
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.enter,
      ]);
      expect(player.delays.last, Duration.zero);
    });

    testWidgets('« Options »: the format and the speed go round', (
      tester,
    ) async {
      await play(tester, _moviePlan());
      player.playsVideo();
      await answer(tester);

      await toButton(tester, text.playerOptions);
      await press(tester, LogicalKeyboardKey.enter);
      await press(tester, LogicalKeyboardKey.enter);
      expect(player.fit, PictureFit.values[1]);

      await pressAll(tester, [
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.enter,
      ]);
      expect(player.speeds.last, 1.25);
      expect(find.text(text.playerSpeedValue(1.25)), findsOneWidget);

      // The technical information: never an address.
      await pressAll(tester, [
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.enter,
      ]);
      expect(find.byType(LiveTechCard), findsOneWidget);
      expect(find.text(text.liveTechXtream), findsOneWidget);
      expect(find.textContaining('tv.example.net'), findsNothing);
    });

    testWidgets('the drawer plays the episode chosen', (tester) async {
      watched.kept[_episodeKey(1)] = WatchProgress(
        key: _episodeKey(1),
        position: const Duration(minutes: 50),
        duration: const Duration(minutes: 50),
        finished: true,
        modifiedAt: at,
      );
      await play(tester, _seriesPlan(start: 1));
      player.playsVideo();
      await answer(tester);

      await toButton(tester, text.playerEpisodes);
      await press(tester, LogicalKeyboardKey.enter);
      expect(find.byType(EpisodeDrawer), findsOneWidget);
      expect(
        find.text(text.playerEpisodeLabel(1, text.playerEpisodeWatched)),
        findsOneWidget,
      );
      expect(
        find.text(text.playerEpisodeLabel(2, text.playerEpisodeWatching)),
        findsOneWidget,
      );

      await pressAll(tester, [
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.enter,
      ]);
      expect(player.streamId, 103);
      expect(message(tester), text.playerNextChosen('S3 · E3 · Chapter 3'));
      // The episode left is kept, where it was.
      expect(watched.kept[_episodeKey(2)]?.position, Duration.zero);
    });
  });

  group('the end of an episode', () {
    Future<void> toCredits(WidgetTester tester) async {
      await play(tester, _seriesPlan(episodes: 2));
      player.playsVideo();
      await answer(tester);
      player.reaches(const Duration(minutes: 50) - PlayerRules.endingLead);
      await answer(tester);
    }

    testWidgets('counts down, then plays the next one', (tester) async {
      await toCredits(tester);
      expect(find.byType(NextEpisodeCard), findsOneWidget);
      expect(find.text(text.playerCountdown(10)), findsOneWidget);
      expect(find.text('Chapter 2'), findsOneWidget);
      // Reaching the end counts the episode as watched.
      expect(watched.kept[_episodeKey(1)]?.finished, isTrue);

      for (var i = 0; i < PlayerRules.countdown - 1; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      await answer(tester);
      expect(find.text(text.playerCountdown(1)), findsOneWidget);
      expect(player.opened, hasLength(1));

      await tester.pump(const Duration(seconds: 1));
      await answer(tester);
      expect(player.streamId, 102);
      expect(message(tester), text.playerNextAutomatic('S3 · E2 · Chapter 2'));
      expect(find.byType(NextEpisodeCard), findsNothing);
    });

    testWidgets('Back stays for the credits', (tester) async {
      await toCredits(tester);
      await press(tester, LogicalKeyboardKey.escape);
      await tester.pump(const Duration(seconds: 12));
      await answer(tester);

      expect(find.byType(NextEpisodeCard), findsNothing);
      expect(player.opened, hasLength(1));
    });

    testWidgets('« Lire maintenant » plays the next one at once', (
      tester,
    ) async {
      await toCredits(tester);
      await press(tester, LogicalKeyboardKey.enter);

      expect(player.streamId, 102);
    });

    testWidgets('without the next episode at once, the card waits for OK', (
      tester,
    ) async {
      await play(
        tester,
        _seriesPlan(episodes: 2),
        settings: MemorySettings({SettingKeys.autoNextEpisode: 'false'}),
      );
      player.playsVideo();
      await answer(tester);
      player.reaches(const Duration(minutes: 50) - PlayerRules.endingLead);
      await answer(tester);
      final card = tester.widget<NextEpisodeCard>(find.byType(NextEpisodeCard));
      expect(card.count, isNull);

      await tester.pump(const Duration(seconds: 12));
      await answer(tester);
      expect(player.opened, hasLength(1));
      await press(tester, LogicalKeyboardKey.enter);
      expect(player.streamId, 102);
    });

    testWidgets('the next episode still waits for OK after another one', (
      tester,
    ) async {
      await play(
        tester,
        _seriesPlan(),
        settings: MemorySettings({SettingKeys.autoNextEpisode: 'false'}),
      );
      player.playsVideo();
      await answer(tester);
      await toButton(tester, text.playerNext);
      await press(tester, LogicalKeyboardKey.enter);
      expect(player.streamId, 102);
      player.playsVideo();
      await answer(tester);
      player.reaches(const Duration(minutes: 50) - PlayerRules.endingLead);
      await answer(tester);

      await tester.pump(const Duration(seconds: 12));
      await answer(tester);
      expect(find.byType(NextEpisodeCard), findsOneWidget);
      expect(player.streamId, 102);
    });

    testWidgets('the end screen shows at the credits, when they are known', (
      tester,
    ) async {
      segments.segments = const EpisodeSegments(
        duration: Duration(minutes: 50),
        credits: Duration(minutes: 49, seconds: 10),
      );
      await toCredits(tester);
      expect(find.byType(NextEpisodeCard), findsNothing);

      player.reaches(const Duration(minutes: 49, seconds: 10));
      await answer(tester);
      expect(find.byType(NextEpisodeCard), findsOneWidget);
    });

    testWidgets('the end screen shows when the settings say, or never', (
      tester,
    ) async {
      await play(
        tester,
        _seriesPlan(episodes: 2),
        settings: MemorySettings({SettingKeys.ending: 'off'}),
      );
      player.playsVideo();
      await answer(tester);
      player.reaches(const Duration(minutes: 49, seconds: 50));
      await answer(tester);
      expect(find.byType(NextEpisodeCard), findsNothing);
    });

    testWidgets('the end of the last episode leaves the player', (
      tester,
    ) async {
      final router = await play(tester, _seriesPlan(episodes: 1));
      player.playsVideo();
      await answer(tester);
      player.emit(player.state.copyWith(phase: PlaybackPhase.ended));
      await answer(tester);

      expect(inPlayer(router), isFalse);
      expect(watched.kept[_episodeKey(1)]?.finished, isTrue);
    });
  });

  group('the subtitles found online', () {
    const up = LogicalKeyboardKey.arrowUp;
    const down = LogicalKeyboardKey.arrowDown;
    const enter = LogicalKeyboardKey.enter;

    setUp(() {
      online
        ..files = {
          'en': [_online(1, 'en'), _online(2, 'en', minutes: 40)],
          'fr': [_online(3, 'fr')],
        }
        ..cues = {1: _says('Hello'), 2: _says('Hi'), 3: _says('Bonjour')};
    });

    /// Opens the column « Sous-titres » of the panel.
    Future<void> openSubtitles(WidgetTester tester) async {
      await toButton(tester, text.playerTracks);
      await pressAll(tester, [enter, LogicalKeyboardKey.arrowRight]);
    }

    /// The labels of the column « Sous-titres », a star on the one shown,
    /// brackets around the one selected.
    List<String> rows(WidgetTester tester) => [
      for (final row in tester.widgetList<TrackRow>(find.byType(TrackRow)))
        switch ('${row.label}${row.chosen ? '*' : ''}') {
          final label when row.selected => '[$label]',
          final label => label,
        },
    ];

    List<String> shown(WidgetTester tester) => [
      for (final lines in tester.widgetList<SubtitleLines>(
        find.byType(SubtitleLines),
      ))
        ...lines.lines,
    ];

    /// The video is at [seconds].
    Future<void> at(WidgetTester tester, double seconds) async {
      player.emit(
        player.state.copyWith(
          position: Duration(milliseconds: (seconds * 1000).round()),
        ),
      );
      await answer(tester);
    }

    /// The time goes on for [seconds].
    Future<void> wait(WidgetTester tester, double seconds) async {
      final time = Duration(milliseconds: (seconds * 1000).round());
      clock.advance(time);
      await tester.pump(time);
      await answer(tester);
    }

    testWidgets('one press shows them, in time with the video', (tester) async {
      await play(tester, _moviePlan(metadataId: 501));
      player.playsVideo(
        audio: [_track('a-fr', 'fr', selected: true)],
        subtitles: [_track('s-en', 'en', selected: true)],
      );
      await answer(tester);
      expect(online.searched, isEmpty);

      await openSubtitles(tester);
      expect(online.searched, [(501, null, null, 'en')]);
      expect(find.text(text.playerOnline), findsOneWidget);
      expect(rows(tester), [
        'French*',
        text.playerSubtitlesNone,
        '[English*]',
        'English',
        'English',
        text.playerOnlineOthers,
        text.playerSync,
      ]);
      expect(find.text(text.playerOnlineVersion(2)), findsOneWidget);

      await pressAll(tester, [down, enter]);
      expect(online.opened, [1]);
      expect(player.subtitlesChosen.last, isNull);
      expect(
        message(tester),
        text.playerSubtitlesChosen(
          text.playerSubtitlesNamed('English', text.playerOnlineShort),
        ),
      );
      expect(rows(tester), contains('[English*]'));
      expect(choices.online[_journey], (language: 'en', id: 1));

      await at(tester, 9);
      expect(shown(tester), isEmpty);
      await wait(tester, 1.05);
      expect(shown(tester), ['Hello']);
      await wait(tester, 2);
      expect(shown(tester), isEmpty);

      // « Désactivés » hides them, and forgets them.
      await at(tester, 11);
      expect(shown(tester), ['Hello']);
      await pressAll(tester, [up, up, enter]);
      expect(shown(tester), isEmpty);
      expect(choices.online, isEmpty);
    });

    testWidgets('the delay moves them', (tester) async {
      await play(tester, _moviePlan(metadataId: 501));
      player.playsVideo();
      await answer(tester);
      await openSubtitles(tester);
      await pressAll(tester, [down, enter]);
      await at(tester, 10.1);
      expect(shown(tester), ['Hello']);

      // « Synchroniser », after them.
      await pressAll(tester, [down, down, down, enter]);
      expect(find.byType(SubtitleSync), findsOneWidget);
      await pressAll(tester, [
        for (var i = 0; i < 4; i++) LogicalKeyboardKey.arrowRight,
      ]);
      expect(shown(tester), isEmpty);
      await wait(tester, 0.35);
      expect(shown(tester), ['Hello']);
    });

    testWidgets('another language is searched once chosen', (tester) async {
      await play(tester, _moviePlan(metadataId: 501));
      player.playsVideo();
      await answer(tester);
      await openSubtitles(tester);
      await pressAll(tester, [down, down, down, enter, down]);
      expect(rows(tester).last, '[French]');

      await press(tester, enter);
      expect(online.searched.last, (501, null, null, 'fr'));
      expect(online.opened, [3]);
      // The remote follows the subtitles found.
      expect(rows(tester), [
        text.playerSubtitlesNone,
        'English',
        'English',
        '[French*]',
        text.playerSync,
      ]);
    });

    testWidgets('one that cannot be read gives way to the next', (
      tester,
    ) async {
      online.files = {
        'en': [_online(8, 'en'), _online(1, 'en')],
      };
      await play(tester, _moviePlan(metadataId: 501));
      player.playsVideo();
      await answer(tester);
      await openSubtitles(tester);
      await pressAll(tester, [down, enter]);
      expect(online.opened, [8, 1]);
      expect(rows(tester), contains('[English*]'));

      // None can: what was shown stays, and the app says so.
      online.failure = const MetadataFailure.unreachable();
      await press(tester, enter);
      expect(message(tester), text.playerOnlineFailed);
      expect(rows(tester), contains('[English*]'));
    });

    testWidgets('says when there are none, or when it cannot search', (
      tester,
    ) async {
      online.failure = const MetadataFailure.unreachable();
      await play(tester, _moviePlan(metadataId: 501));
      player.playsVideo();
      await answer(tester);
      await openSubtitles(tester);
      expect(find.text(text.playerOnlineUnreachable), findsOneWidget);

      // Opened again, it tries again.
      online
        ..failure = null
        ..files = {};
      await press(tester, LogicalKeyboardKey.escape);
      await press(tester, enter);
      expect(online.searched, hasLength(2));
      expect(find.text(text.playerOnlineNone), findsOneWidget);
    });

    testWidgets('a title that is not matched has none to offer', (
      tester,
    ) async {
      await play(tester, _moviePlan());
      player.playsVideo();
      await answer(tester);
      await openSubtitles(tester);
      expect(online.searched, isEmpty);
      expect(find.text(text.playerOnline), findsNothing);
    });

    testWidgets('they come back with the movie, the same ones', (tester) async {
      choices.online[_journey] = (language: 'en', id: 2);
      await play(tester, _moviePlan(metadataId: 501));
      player.playsVideo(
        audio: [_track('a-fr', 'fr', selected: true)],
        subtitles: [_track('s-en', 'en')],
      );
      await answer(tester);
      expect(online.opened, [2]);
      expect(player.subtitlesChosen, isEmpty);
      expect(message(tester), isNull);
      await at(tester, 11);
      expect(shown(tester), ['Hi']);
    });

    testWidgets('gone, they give way to those of the video', (tester) async {
      choices.online[_journey] = (language: 'en', id: 2);
      online.failure = const MetadataFailure.unreachable();
      await play(tester, _moviePlan(metadataId: 501));
      player.playsVideo(
        audio: [_track('a-fr', 'fr', selected: true)],
        subtitles: [_track('s-en', 'en')],
      );
      await answer(tester);
      expect(player.subtitlesChosen, ['s-en']);
      expect(choices.online[_journey], (language: 'en', id: 2));
    });

    testWidgets('the next episode looks for its own', (tester) async {
      await play(tester, _seriesPlan());
      player.playsVideo();
      await answer(tester);
      await openSubtitles(tester);
      await pressAll(tester, [down, enter]);
      expect(online.searched, [(802, 3, 1, 'en')]);

      online.files = {
        'en': [_online(4, 'en')],
      };
      online.cues[4] = _says('Next');
      await press(tester, LogicalKeyboardKey.escape);
      await toButton(tester, text.playerNext);
      await press(tester, enter);
      player.playsVideo();
      await answer(tester);
      expect(online.searched.last, (802, 3, 2, 'en'));
      expect(online.opened, [1, 4]);
      expect(choices.online[_dark], (language: 'en', id: 4));
      await at(tester, 11);
      expect(shown(tester), ['Next']);
    });

    testWidgets('an answer that comes after another choice is dropped', (
      tester,
    ) async {
      await play(tester, _moviePlan(metadataId: 501));
      player.playsVideo(subtitles: [_track('s-fr', 'fr')]);
      await answer(tester);
      await openSubtitles(tester);
      final wait = online.wait = Completer<void>();
      await pressAll(tester, [down, down, enter]);
      expect(find.text(text.playerOnlineLoading), findsOneWidget);

      await pressAll(tester, [up, enter]);
      wait.complete();
      await answer(tester);
      expect(player.subtitlesChosen.last, 's-fr');
      expect(find.text(text.playerOnlineLoading), findsNothing);
      expect(choices.online, isEmpty);
      await at(tester, 11);
      expect(shown(tester), isEmpty);
    });
  });

  group('the intro', () {
    const recap = SkipSegment(
      kind: SkipKind.recap,
      start: Duration.zero,
      end: Duration(seconds: 40),
    );
    const intro = SkipSegment(
      kind: SkipKind.intro,
      start: Duration(minutes: 2),
      end: Duration(minutes: 3),
    );
    const inIntro = Duration(minutes: 2, seconds: 5);

    setUp(
      () => segments.segments = const EpisodeSegments(
        duration: Duration(minutes: 50),
        skips: [recap, intro],
      ),
    );

    Finder skipButton(String label) => find.widgetWithText(GlassButton, label);

    bool selected(WidgetTester tester, String label) =>
        tester.widget<GlassButton>(skipButton(label)).selected ?? false;

    /// Plays the first episode, its controls hidden, at [position].
    Future<void> playAt(
      WidgetTester tester,
      Duration position, {
      SkipMode mode = SkipMode.button,
      Duration duration = const Duration(minutes: 50),
    }) async {
      await play(
        tester,
        _seriesPlan(),
        settings: MemorySettings({SettingKeys.skipping: mode.name}),
      );
      player.playsVideo(
        position: const Duration(minutes: 1),
        duration: duration,
      );
      await answer(tester);
      await tester.pump(PlayerRules.controlsShown);
      await answer(tester);
      player.reaches(position);
      await answer(tester);
    }

    testWidgets('is asked once for each episode played', (tester) async {
      await playAt(tester, inIntro);
      player.reaches(const Duration(minutes: 10));
      await answer(tester);
      expect(segments.asked, [
        (
          series: 802,
          season: 3,
          episode: 1,
          duration: const Duration(minutes: 50),
        ),
      ]);

      await press(tester, LogicalKeyboardKey.arrowUp);
      await toButton(tester, text.playerNext);
      await press(tester, LogicalKeyboardKey.enter);
      player.playsVideo();
      await answer(tester);
      expect(segments.asked.map((it) => it.episode), [1, 2]);
    });

    testWidgets('OK skips it, instead of pausing', (tester) async {
      await playAt(tester, inIntro);
      expect(selected(tester, text.playerSkipIntro), isTrue);

      await press(tester, LogicalKeyboardKey.enter);
      expect(player.seeks, [intro.end]);
      expect(player.pauseCount, 0);
      await tester.pump(const Duration(seconds: 1));
      expect(skipButton(text.playerSkipIntro), findsNothing);

      // Once it is over, OK pauses again.
      await press(tester, LogicalKeyboardKey.enter);
      expect(player.pauseCount, 1);
    });

    testWidgets('the button does not come back while the player seeks', (
      tester,
    ) async {
      await playAt(tester, inIntro);
      player.seeksAtOnce = false;
      await press(tester, LogicalKeyboardKey.enter);
      player.reaches(inIntro + const Duration(seconds: 1));
      await answer(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(skipButton(text.playerSkipIntro), findsNothing);

      // Going back to it later does.
      player.reaches(const Duration(minutes: 5));
      await answer(tester);
      player.reaches(inIntro);
      await answer(tester);
      expect(skipButton(text.playerSkipIntro), findsOneWidget);
    });

    testWidgets('with the controls, ↑ from the bar goes to the button', (
      tester,
    ) async {
      await playAt(tester, const Duration(seconds: 10));
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(controlsShown(tester), isTrue);
      expect(bar(tester).selected, isTrue);
      expect(selected(tester, text.playerSkipRecap), isFalse);

      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(selected(tester, text.playerSkipRecap), isTrue);
      expect(bar(tester).selected, isFalse);

      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(bar(tester).selected, isTrue);

      await pressAll(tester, [
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.enter,
      ]);
      expect(player.seeks, [recap.end]);
      expect(bar(tester).selected, isTrue);
    });

    testWidgets('is skipped by itself when the settings say so, once', (
      tester,
    ) async {
      await playAt(tester, inIntro, mode: SkipMode.automatic);
      expect(player.seeks, [intro.end]);
      expect(message(tester), text.playerIntroSkipped);

      // Gone back to, it plays: the button is there.
      player.reaches(const Duration(minutes: 5));
      await answer(tester);
      player.reaches(inIntro);
      await answer(tester);
      expect(player.seeks, [intro.end]);
      expect(skipButton(text.playerSkipIntro), findsOneWidget);
    });

    testWidgets('of another cut of the episode is not offered', (tester) async {
      await playAt(tester, inIntro, duration: const Duration(minutes: 48));
      expect(skipButton(text.playerSkipIntro), findsNothing);
    });

    testWidgets('nothing is asked when the settings turn it off', (
      tester,
    ) async {
      await playAt(tester, inIntro, mode: SkipMode.off);
      expect(segments.asked, isEmpty);
      expect(skipButton(text.playerSkipIntro), findsNothing);
    });

    testWidgets('without an answer, the episode plays as usual', (
      tester,
    ) async {
      segments.answers = false;
      await playAt(tester, inIntro);
      expect(skipButton(text.playerSkipIntro), findsNothing);
      await press(tester, LogicalKeyboardKey.enter);
      expect(player.pauseCount, 1);
    });
  });

  group('the tracks', () {
    testWidgets('the subtitles rise while the controls show', (tester) async {
      await play(tester, _moviePlan());
      player.playsVideo();
      await answer(tester);
      player.says(['Where were you?']);
      await answer(tester);
      double bottom() => tester
          .widget<AnimatedPositioned>(
            find
                .ancestor(
                  of: find.byType(SubtitleLines),
                  matching: find.byType(AnimatedPositioned),
                )
                .first,
          )
          .bottom!;

      expect(find.text('Where were you?'), findsOneWidget);
      expect(bottom(), PlayerLayout.subtitlesAboveControls);

      await tester.pump(PlayerRules.controlsShown);
      await answer(tester);
      expect(bottom(), PlayerLayout.subtitlesBottom);
    });

    testWidgets('the subtitles are drawn at the size chosen', (tester) async {
      await play(
        tester,
        _moviePlan(),
        settings: MemorySettings({SettingKeys.subtitlesSize: 'large'}),
      );
      player.playsVideo();
      await answer(tester);
      player.says(['Where were you?']);
      await answer(tester);
      expect(
        tester.widget<SubtitleLines>(find.byType(SubtitleLines)).size,
        SubtitleSize.large,
      );
    });

    testWidgets('play the sound in the language of the app', (tester) async {
      await play(tester, _moviePlan());
      player.playsVideo(
        audio: [_track('a-fr', 'fr', selected: true), _track('a-en', 'en')],
        subtitles: [_track('s-en', 'en'), _track('s-fr', 'fr')],
      );
      await answer(tester);

      expect(player.audioChosen, ['a-en']);
      expect(player.subtitlesChosen, isEmpty);
    });

    testWidgets('show subtitles in it when the sound is in another', (
      tester,
    ) async {
      await play(tester, _moviePlan());
      player.playsVideo(
        audio: [_track('a-fr', 'fr', selected: true)],
        subtitles: [_track('s-en-f', 'en', forced: true), _track('s-en', 'en')],
      );
      await answer(tester);

      expect(player.audioChosen, isEmpty);
      expect(player.subtitlesChosen, ['s-en']);
    });
  });

  group('when the video does not play', () {
    testWidgets('it leads to « Quand ça ne va pas », without a code', (
      tester,
    ) async {
      final router = await play(tester, _moviePlan());
      player.playsVideo(position: const Duration(minutes: 12));
      await answer(tester);
      player.fails(const PlaybackFailure.unplayable(detail: 'codec 0x1234'));
      await answer(tester);

      expect(find.text(text.playerTroubleMovie), findsOneWidget);
      expect(find.text(text.playerTroubleText), findsOneWidget);
      expect(find.textContaining('0x1234'), findsNothing);
      expect(find.textContaining('tv.example.net'), findsNothing);
      expect(watched.kept[_movieKey]?.position, const Duration(minutes: 12));

      // « Réessayer » opens it again where it stopped.
      await press(tester, LogicalKeyboardKey.enter);
      expect(player.opened, hasLength(2));
      expect(player.opened.last.startAt, const Duration(minutes: 12));
      expect(find.text(text.playerTroubleMovie), findsNothing);

      player.fails(const PlaybackFailure.unplayable());
      await answer(tester);
      // « Retour à la fiche ».
      await pressAll(tester, [
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.enter,
      ]);
      expect(inPlayer(router), isFalse);
    });

    testWidgets('a lost connection says so, and tries again by itself', (
      tester,
    ) async {
      await play(tester, _moviePlan());
      player.playsVideo(position: const Duration(minutes: 12));
      await answer(tester);
      network.internet = false;
      player.fails();
      await answer(tester);

      final trouble = ConnectionTrouble(at: at);
      expect(find.text(text.sourceTroubleOf(trouble).title), findsOneWidget);

      network.internet = true;
      await tester.pump(trouble.retryEvery);
      await answer(tester);
      expect(player.opened, hasLength(2));
      expect(player.opened.last.startAt, const Duration(minutes: 12));
    });
  });

  group('with a mouse, on a computer', () {
    const picture = Offset(960, 480);

    /// Plays the episode, the picture there.
    Future<(GoRouter, Mouse)> playing(WidgetTester tester) async {
      useWindow(tester);
      final router = await play(tester, _seriesPlan());
      player.emit(
        const PlaybackState(
          phase: PlaybackPhase.ready,
          playWhenReady: true,
          hasPicture: true,
          duration: Duration(minutes: 50),
          position: Duration(minutes: 10),
        ),
      );
      await answer(tester);
      return (router, await Mouse.plug(tester));
    }

    testWidgets('the arrow goes with the controls, and moving it brings them '
        'back', (tester) async {
      final (_, mouse) = await playing(tester);
      await tester.pump(PlayerRules.controlsShown);
      await answer(tester);
      expect(controlsShown(tester), isFalse);
      expect(mouse.cursor, SystemMouseCursors.none);

      await mouse.moveTo(picture);
      await answer(tester);
      expect(controlsShown(tester), isTrue);
      expect(mouse.cursor, isNot(SystemMouseCursors.none));
    }, variant: computers);

    testWidgets('a click pauses and plays, a double click takes the full '
        'screen', (tester) async {
      final window = FakeWindow(tester);
      final (_, mouse) = await playing(tester);

      await mouse.clickAt(picture);
      await answer(tester);
      expect(player.state.playWhenReady, isFalse);
      expect(window.fullScreen, isFalse);
      await tester.pump(kDoubleTapTimeout);

      await mouse.clickAt(picture);
      await mouse.clickAt(picture);
      await answer(tester);
      expect(player.state.playWhenReady, isFalse);
      expect(window.fullScreen, isTrue);
      await tester.pump(kDoubleTapTimeout);
    }, variant: computers);

    testWidgets('a click on the bar goes there', (tester) async {
      final (_, mouse) = await playing(tester);
      final bar = tester.getRect(find.byType(PlaybackBar));

      await mouse.clickAt(bar.center);
      await tester.pump(Duration.zero);
      await answer(tester);
      expect(player.seeks.single.inSeconds, closeTo(25 * 60, 5));
    }, variant: computers);

    testWidgets('F takes the full screen, Escape gives it back before leaving '
        'the video', (tester) async {
      final window = FakeWindow(tester);
      final (router, _) = await playing(tester);

      await press(tester, LogicalKeyboardKey.keyF);
      expect(window.fullScreen, isTrue);
      await press(tester, LogicalKeyboardKey.escape);
      expect(window.fullScreen, isFalse);
      expect(inPlayer(router), isTrue);
    }, variant: computers);

    testWidgets('Space pauses; the wheel and M change the volume, and say it', (
      tester,
    ) async {
      final (_, mouse) = await playing(tester);
      await press(tester, LogicalKeyboardKey.space);
      expect(player.state.playWhenReady, isFalse);

      await mouse.wheel(picture, const Offset(0, 100));
      await answer(tester);
      expect(player.volumes.last, closeTo(1 - volumeStep, 0.001));
      expect(message(tester), text.playerVolume(95));

      await press(tester, LogicalKeyboardKey.keyM);
      expect(player.volumes.last, 0);
      expect(message(tester), text.playerVolume(0));
      await press(tester, LogicalKeyboardKey.keyM);
      expect(player.volumes.last, closeTo(1 - volumeStep, 0.001));
    }, variant: computers);

    testWidgets('the button at the top goes back', (tester) async {
      final (router, mouse) = await playing(tester);
      await mouse.moveTo(picture);
      await answer(tester);

      await mouse.click(find.byType(MouseBackButton));
      await tester.pumpAndSettle();
      expect(inPlayer(router), isFalse);
    }, variant: computers);

    testWidgets('it plays on when the window is hidden, its place kept', (
      tester,
    ) async {
      await playing(tester);

      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await answer(tester);
      expect(player.state.phase, PlaybackPhase.ready);
      expect(await watched.latest(aSubscription.id), hasLength(1));
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    }, variant: computers);

    testWidgets('a TV has neither the volume nor the full screen', (
      tester,
    ) async {
      await playing(tester);
      expect(find.byType(VolumeControl), findsNothing);
      expect(find.byType(FullScreenButton), findsNothing);
      await press(tester, LogicalKeyboardKey.keyM);
      expect(player.volumes, isEmpty);
    });
  });
}

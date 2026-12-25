import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_sorting/ui/channel_text.dart';
import 'package:screen_one/home/ui/home_page.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/ui/live_page.dart';
import 'package:screen_one/live/ui/trouble_text.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';
import 'package:screen_one_player/screen_one_player.dart';

import '../support/kept.dart';
import '../support/live.dart';
import '../support/mouse.dart';
import '../support/settings.dart';
import '../support/sorting.dart';

const _france2 = SortedChannel(
  name: 'France 2',
  country: 'FR',
  genre: ChannelGenre.general,
  versions: [ChannelVersion(streamId: 21, quality: ChannelQuality.hd)],
  guideIds: ['France2.fr'],
);

const _m6 = SortedChannel(
  name: 'M6',
  country: 'FR',
  genre: ChannelGenre.general,
  versions: [ChannelVersion(streamId: 61, quality: ChannelQuality.hd)],
);

/// A channel out of « Mes chaînes ».
const _arte = SortedChannel(
  name: 'Arte',
  country: 'FR',
  genre: ChannelGenre.general,
  versions: [ChannelVersion(streamId: 71, quality: ChannelQuality.hd)],
);

void main() {
  // The language of the tests: English.
  final text = lookupAppLocalizations(const Locale('en'));
  final at = DateTime(2026, 12, 10, 21, 30);
  late FakePlayer player;
  late FakeNetwork network;
  late FakeAccount account;
  late MemoryMyChannels mine;
  late MemoryRecentChannels recent;
  late MemoryGuide guide;

  setUp(() {
    player = FakePlayer();
    network = FakeNetwork();
    account = FakeAccount();
    mine = MemoryMyChannels();
    recent = MemoryRecentChannels();
    guide = MemoryGuide();
    mine.kept[aSubscription.id] = {tf1.key: 1, _france2.key: 2, _m6.key: 6};
    guide.kept['France2.fr'] = [
      GuideProgram(
        channelId: 'France2.fr',
        start: DateTime(2026, 12, 10, 21, 10),
        end: DateTime(2026, 12, 10, 22, 45),
        title: 'Rugby',
        subtitle: 'Toulouse – La Rochelle',
      ),
      GuideProgram(
        channelId: 'France2.fr',
        start: DateTime(2026, 12, 10, 22, 45),
        end: DateTime(2026, 12, 10, 23, 10),
        title: 'Le journal de la nuit',
      ),
    ];
  });

  /// Lets the session and the player answer.
  Future<void> answer(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump();
    }
  }

  Future<GoRouter> watch(
    WidgetTester tester, {
    String? channel,
    MemorySettings? settings,
  }) async {
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      settings: settings,
      overrides: <Override>[
        ...sorted(SortedSource(sortedChannels: [tf1, _france2, _m6, _arte])),
        myChannelsRepositoryProvider.overrideWith((ref) => mine),
        recentChannelsRepositoryProvider.overrideWith((ref) => recent),
        guideRepositoryProvider.overrideWith((ref) => guide),
        mediaPlayerProvider.overrideWithValue(player),
        clockProvider.overrideWithValue(ManualClock(at)),
        networkStatusProvider.overrideWithValue(network),
      ],
      account: account,
    );
    await tester.pumpAndSettle();
    final router = GoRouter.of(tester.element(find.byType(HomePage)))
      ..go(watchLocation(list: MineList.key, channel: channel));
    await answer(tester);
    return router;
  }

  String path(GoRouter router) =>
      router.routerDelegate.currentConfiguration.uri.path;

  LiveLayout layout(WidgetTester tester) =>
      tester.widget<LiveLayout>(find.byType(LiveLayout));

  Color background(WidgetTester tester) =>
      (tester.widget<GlassBackdrop>(find.byType(GlassBackdrop)).background
              as ColoredBox)
          .color;

  String? message(WidgetTester tester) {
    final toast = tester.widget<NotificationToast>(
      find.byType(NotificationToast),
    );
    return toast.visible ? toast.message : null;
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await answer(tester);
  }

  MiniGuideLayout? miniGuide(WidgetTester tester) {
    final found = find.byType(MiniGuideLayout);
    return found.evaluate().isEmpty
        ? null
        : tester.widget<MiniGuideLayout>(found);
  }

  MiniGuideRow row(WidgetTester tester, String name) =>
      tester.widget<MiniGuideRow>(
        find.byWidgetPredicate((w) => w is MiniGuideRow && w.name == name),
      );

  LiveOptionRow option(WidgetTester tester, String label) =>
      tester.widget<LiveOptionRow>(
        find.byWidgetPredicate((w) => w is LiveOptionRow && w.label == label),
      );

  bool optionsOpen() => find.byType(LiveOptions).evaluate().isNotEmpty;

  /// The mini-guide gone out of sight: its slide over, and a frame more.
  Future<void> closed(WidgetTester tester) async {
    await tester.pump(ScreenOneMotion.livePanelSlide);
    await tester.pump(const Duration(milliseconds: 16));
  }

  testWidgets('plays the channel, over a clear background, and says what is '
      'on', (tester) async {
    await watch(tester, channel: _france2.key);

    expect(find.byType(LivePage), findsOneWidget);
    expect(player.streamId, 21);
    expect(background(tester), ScreenOneColors.clear);
    expect(find.text(text.liveListMine), findsOneWidget);
    expect(find.text(text.livePosition(2, 3)), findsOneWidget);
    expect(find.text(text.liveNumber(2)), findsOneWidget);
    expect(find.text('Rugby'), findsOneWidget);
    expect(find.text('Toulouse – La Rochelle'), findsOneWidget);
    expect(find.text('21:10 – 22:45'), findsOneWidget);
    expect(find.text(text.liveRemaining('1 h 15')), findsOneWidget);
    expect(find.text('Le journal de la nuit'), findsOneWidget);
    // The name of the channel, until its picture comes.
    expect(find.byType(LiveFallback), findsOneWidget);
    expect(find.byType(LoadingRing), findsOneWidget);

    player.plays();
    await answer(tester);
    // The fade starts at the next frame.
    await tester.pump(ScreenOneMotion.liveBanner);
    await tester.pump(ScreenOneMotion.liveBanner);

    expect(find.byType(LiveFallback), findsNothing);
    expect(find.byType(LoadingRing), findsNothing);
    expect(recent.kept[aSubscription.id]?.single.channel, _france2.key);
  });

  testWidgets('hides the banner after a while, and shows it at a press', (
    tester,
  ) async {
    await watch(tester);
    expect(layout(tester).bannerShown, isTrue);
    // Without a guide.
    expect(find.text(text.liveNoGuide), findsOneWidget);

    await tester.pump(ScreenOneMotion.liveBannerShown);
    expect(layout(tester).bannerShown, isFalse);

    await tester.tapAt(tester.getCenter(find.byType(LiveLayout)));
    await answer(tester);
    expect(layout(tester).bannerShown, isTrue);
  });

  testWidgets('zaps with ↑ and ↓, and goes back with ←', (tester) async {
    await watch(tester, channel: _france2.key);

    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(player.streamId, 61);
    expect(find.text(text.livePosition(3, 3)), findsOneWidget);

    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(player.streamId, tf1.versions.first.streamId);

    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(player.streamId, 61);

    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(player.streamId, tf1.versions.first.streamId);

    // A key held down zaps once.
    final opened = player.opened.length;
    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowUp);
    await answer(tester);
    expect(player.opened, hasLength(opened + 1));
  });

  testWidgets('↑ zaps down when the settings say; the keys of the channels '
      'stay', (tester) async {
    await watch(
      tester,
      channel: _france2.key,
      settings: MemorySettings({SettingKeys.zapping: 'upIsLower'}),
    );

    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(player.streamId, tf1.versions.first.streamId);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(player.streamId, 21);
    await press(tester, LogicalKeyboardKey.channelUp);
    expect(player.streamId, 61);
  });

  testWidgets('the subtitles are drawn at the size chosen', (tester) async {
    await watch(
      tester,
      channel: _france2.key,
      settings: MemorySettings({SettingKeys.subtitlesSize: 'small'}),
    );
    expect(layout(tester).subtitleSize, SubtitleSize.small);
  });

  testWidgets('goes to a number typed', (tester) async {
    await watch(tester, channel: _france2.key);

    await press(tester, LogicalKeyboardKey.digit1);
    final card = tester.widget<LiveNumberCard>(find.byType(LiveNumberCard));
    expect(card.number, '1 _ _');
    expect(card.name, 'TF1');

    await tester.pump(ScreenOneMotion.numberWait);
    await answer(tester);
    expect(player.streamId, tf1.versions.first.streamId);
    expect(find.byType(LiveNumberCard), findsNothing);

    await press(tester, LogicalKeyboardKey.numpad4);
    await press(tester, LogicalKeyboardKey.digit2);
    expect(
      tester.widget<LiveNumberCard>(find.byType(LiveNumberCard)).name,
      text.liveNumberNone,
    );
    await press(tester, LogicalKeyboardKey.enter);
    expect(message(tester), text.liveNumberMissing(42));

    // Three figures go at once.
    for (final key in [
      LogicalKeyboardKey.digit0,
      LogicalKeyboardKey.digit0,
      LogicalKeyboardKey.digit6,
    ]) {
      await press(tester, key);
    }
    await tester.pump(ScreenOneMotion.numberLastWait);
    await answer(tester);
    expect(player.streamId, 61);
  });

  testWidgets('Back forgets the number, hides the banner, then leaves', (
    tester,
  ) async {
    final router = await watch(tester);

    await press(tester, LogicalKeyboardKey.digit6);
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byType(LiveNumberCard), findsNothing);
    await tester.pump(ScreenOneMotion.numberWait);
    expect(player.opened, hasLength(1));

    await press(tester, LogicalKeyboardKey.escape);
    expect(layout(tester).bannerShown, isFalse);

    await tester.binding.handlePopRoute();
    await answer(tester);
    expect(path(router), MenuPage.live.path);
    expect(player.stops, greaterThan(0));
    expect(background(tester), ScreenOneColors.background);
  });

  testWidgets('says when a version fails', (tester) async {
    await watch(tester);

    player.fails();
    await answer(tester);

    expect(player.streamId, tf1.versions[1].streamId);
    expect(message(tester), text.liveVersionSwitched('FHD', 'HD'));
  });

  testWidgets('lets go of the stream out of sight', (tester) async {
    await watch(tester);

    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await answer(tester);
    expect(player.stops, 1);

    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await answer(tester);
    expect(player.opened, hasLength(2));
  });

  testWidgets('leaves for the TV guide with nothing to watch', (tester) async {
    mine.kept.clear();

    final router = await watch(tester);

    expect(path(router), MenuPage.live.path);
    expect(player.opened, isEmpty);
  });

  testWidgets('OK opens the mini-guide on the channel watched, and watches '
      'the one chosen', (tester) async {
    await watch(tester, channel: _france2.key);

    await press(tester, LogicalKeyboardKey.enter);
    final opened = miniGuide(tester)!;
    expect(opened.title, text.liveListMine);
    expect(opened.count, text.miniGuidePosition(text.guideChannels(3), 2, 3));
    expect(opened.hint, text.miniGuideGenres);
    expect(layout(tester).bannerShown, isFalse);
    final france2 = row(tester, 'France 2');
    expect(france2.selected, isTrue);
    expect(france2.current, text.miniGuideWatching);
    expect(france2.number, '2');
    expect(france2.title, 'Rugby');
    expect(france2.progress, closeTo(20 / 95, 0.01));
    expect(row(tester, 'M6').current, '');
    final detail = tester.widget<MiniGuideDetail>(find.byType(MiniGuideDetail));
    expect(detail.title, 'Rugby');
    expect(detail.time, '21:10 – 22:45 · ${text.liveRemaining('1 h 15')}');
    expect(detail.meta, 'Toulouse – La Rochelle');
    expect(detail.next, [(time: '22:45', title: 'Le journal de la nuit')]);

    // Held down, ↓ goes on, and stops at the end.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
    await answer(tester);
    expect(row(tester, 'M6').selected, isTrue);
    // A channel without a guide.
    expect(row(tester, 'M6').title, text.liveNoGuide);
    expect(row(tester, 'M6').titleMuted, isTrue);

    await press(tester, LogicalKeyboardKey.enter);
    expect(player.streamId, 61);
    await closed(tester);
    expect(miniGuide(tester), isNull);
    expect(layout(tester).bannerShown, isTrue);
    expect(find.text(text.livePosition(3, 3)), findsOneWidget);
  });

  testWidgets('the mini-guide shows a genre, and its star adds a channel to '
      '« Mes chaînes »', (tester) async {
    await watch(tester, channel: tf1.key);
    await press(tester, LogicalKeyboardKey.enter);

    // ← opens the genres, on « Mes chaînes ».
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(miniGuide(tester)!.listsOpen, isTrue);
    expect(miniGuide(tester)!.item, 0);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(miniGuide(tester)!.item, 2);
    await press(tester, LogicalKeyboardKey.enter);
    expect(miniGuide(tester)!.listsOpen, isFalse);
    expect(miniGuide(tester)!.title, text.genreName(ChannelGenre.general));
    expect(row(tester, 'TF1').selected, isTrue);

    for (var i = 0; i < 3; i++) {
      await press(tester, LogicalKeyboardKey.arrowDown);
    }
    expect(row(tester, 'Arte').selected, isTrue);
    expect(row(tester, 'Arte').mine, isFalse);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(row(tester, 'Arte').onStar, isTrue);
    await press(tester, LogicalKeyboardKey.enter);
    expect(message(tester), text.guideAdded(7, 'Arte'));
    expect(mine.kept[aSubscription.id]?[_arte.key], 7);
    expect(row(tester, 'Arte').mine, isTrue);
    expect(row(tester, 'Arte').number, '7');

    await press(tester, LogicalKeyboardKey.enter);
    expect(message(tester), text.guideRemoved(7, 'Arte'));
    expect(mine.kept[aSubscription.id]?.containsKey(_arte.key), isFalse);

    // ← leaves the star; OK then watches Arte, and zaps through the genre.
    await press(tester, LogicalKeyboardKey.arrowLeft);
    await press(tester, LogicalKeyboardKey.enter);
    expect(player.streamId, 71);
    await closed(tester);
    expect(
      tester.widget<LiveHeader>(find.byType(LiveHeader)).list,
      text.genreName(ChannelGenre.general),
    );
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(player.streamId, tf1.versions.first.streamId);
  });

  testWidgets('Back closes the left column of the mini-guide, then the '
      'mini-guide', (tester) async {
    final router = await watch(tester, channel: _france2.key);
    await press(tester, LogicalKeyboardKey.enter);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(miniGuide(tester)!.listsOpen, isTrue);

    await press(tester, LogicalKeyboardKey.escape);
    expect(miniGuide(tester)!.listsOpen, isFalse);

    await tester.binding.handlePopRoute();
    await answer(tester);
    await closed(tester);
    expect(miniGuide(tester), isNull);
    expect(path(router), watchPath);
    expect(layout(tester).bannerShown, isTrue);
    expect(player.streamId, 21);
  });

  testWidgets('a number typed in the mini-guide watches its channel', (
    tester,
  ) async {
    await watch(tester, channel: _france2.key);
    await press(tester, LogicalKeyboardKey.enter);

    await press(tester, LogicalKeyboardKey.digit4);
    await press(tester, LogicalKeyboardKey.enter);
    expect(message(tester), text.liveNumberMissing(4));
    expect(miniGuide(tester), isNotNull);

    await press(tester, LogicalKeyboardKey.digit6);
    await tester.pump(ScreenOneMotion.numberWait);
    await answer(tester);
    expect(player.streamId, 61);
    await closed(tester);
    expect(miniGuide(tester), isNull);
  });

  testWidgets('→ opens the options; ↓ and OK change the version, the '
      'picture and the technical information', (tester) async {
    await watch(tester, channel: tf1.key);

    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(optionsOpen(), isTrue);
    expect(layout(tester).bannerShown, isFalse);
    final mine = option(tester, text.liveListMine);
    expect(mine.selected, isTrue);
    expect(mine.value, text.liveOptionMineYes(1));
    expect(option(tester, text.liveOptionVersion).sub, 'FHD · HD · Backup');
    expect(
      option(tester, text.liveOptionVersion).value,
      text.liveOptionVersionAuto('FHD'),
    );

    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    expect(message(tester), text.liveVersionManual('FHD'));
    expect(player.opened, hasLength(1));
    await press(tester, LogicalKeyboardKey.enter);
    expect(player.streamId, 3);
    final version = option(tester, text.liveOptionVersion);
    expect(version.value, 'HD');
    expect(version.on, isTrue);

    for (var i = 0; i < 3; i++) {
      await press(tester, LogicalKeyboardKey.arrowDown);
    }
    await press(tester, LogicalKeyboardKey.enter);
    expect(player.fit, PictureFit.fill);
    expect(option(tester, text.liveOptionPicture).value, text.livePictureFill);

    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(option(tester, text.liveTechTitle).selected, isTrue);
    await press(tester, LogicalKeyboardKey.enter);
    expect(find.byType(LiveTechCard), findsOneWidget);
    expect(find.text('HD · 2 of 3 · manual choice'), findsOneWidget);

    await press(tester, LogicalKeyboardKey.arrowLeft);
    await closed(tester);
    expect(optionsOpen(), isFalse);
    expect(layout(tester).bannerShown, isTrue);
    // The information stays, over the picture; ← goes back to zapping.
    expect(find.byType(LiveTechCard), findsOneWidget);
    expect(player.streamId, 3);
  });

  testWidgets('the options add the channel to « Mes chaînes », and change '
      'the audio and the subtitles', (tester) async {
    await watch(tester, channel: _france2.key);
    const french = MediaTrack(id: 'a1', language: 'fr', isSelected: true);
    const english = MediaTrack(id: 'a2', language: 'en');
    const subtitles = MediaTrack(id: 's1', language: 'fr');
    player.emit(
      const PlaybackState(
        phase: PlaybackPhase.ready,
        playWhenReady: true,
        hasPicture: true,
        audioTracks: [french, english],
        subtitleTracks: [subtitles],
      ),
    );
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(option(tester, text.liveListMine).value, text.liveOptionMineYes(2));
    expect(option(tester, text.liveOptionAudio).value, 'French');
    expect(
      option(tester, text.liveOptionSubtitles).value,
      text.liveOptionSubtitlesOff,
    );

    await press(tester, LogicalKeyboardKey.enter);
    expect(message(tester), text.guideRemoved(2, 'France 2'));
    expect(option(tester, text.liveListMine).value, text.liveOptionNo);
    // Back, after the last number.
    await press(tester, LogicalKeyboardKey.enter);
    expect(message(tester), text.guideAdded(7, 'France 2'));
    expect(mine.kept[aSubscription.id]?[_france2.key], 7);
    expect(option(tester, text.liveListMine).value, text.liveOptionMineYes(7));

    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    expect(player.audioChosen, ['a2']);
    expect(message(tester), text.liveAudioChosen('English'));

    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    expect(player.subtitlesChosen, ['s1']);
    expect(message(tester), text.liveSubtitlesChosen('French'));

    player.says(['Good evening.']);
    await answer(tester);
    expect(layout(tester).subtitles, ['Good evening.']);
    expect(find.text('Good evening.'), findsOneWidget);

    await press(tester, LogicalKeyboardKey.escape);
    await closed(tester);
    expect(optionsOpen(), isFalse);
  });

  testWidgets('a tap selects an option, a second one changes it; a tap '
      'beside closes them', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1920, 1080));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await watch(tester, channel: _france2.key);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await tester.pump(ScreenOneMotion.livePanelSlide);

    final picture = find.byWidgetPredicate(
      (w) => w is LiveOptionRow && w.label == text.liveOptionPicture,
    );
    await tester.tap(picture);
    await answer(tester);
    expect(option(tester, text.liveOptionPicture).selected, isTrue);
    expect(player.fit, PictureFit.original);
    await tester.tap(picture);
    await answer(tester);
    expect(player.fit, PictureFit.fill);

    await tester.tapAt(const Offset(200, 540));
    await answer(tester);
    await closed(tester);
    expect(optionsOpen(), isFalse);
  });

  testWidgets('a tap closes the mini-guide', (tester) async {
    await watch(tester, channel: _france2.key);
    await press(tester, LogicalKeyboardKey.enter);

    await tester.tapAt(tester.getCenter(find.byType(LiveLayout)));
    await answer(tester);
    await closed(tester);
    expect(miniGuide(tester), isNull);
  });

  GlassButton button(WidgetTester tester, String label) =>
      tester.widget<GlassButton>(find.widgetWithText(GlassButton, label));

  bool troubleShown(WidgetTester tester) => layout(tester).trouble != null;

  /// Every version of TF1 fails.
  Future<void> down(WidgetTester tester) async {
    for (final _ in tf1.versions) {
      player.fails();
      await answer(tester);
    }
  }

  testWidgets('a channel down says so, and tries again by itself', (
    tester,
  ) async {
    await watch(tester, channel: tf1.key);

    await down(tester);

    expect(troubleShown(tester), isTrue);
    expect(find.text(text.troubleChannelTitle('TF1')), findsOneWidget);
    expect(find.text(text.watchedOf(tf1, 1)), findsOneWidget);
    expect(find.byType(LoadingRing), findsNothing);
    expect(layout(tester).bannerShown, isFalse);
    // No channel watched before: no way back to it.
    expect(
      [
        for (final b in tester.widgetList<GlassButton>(
          find.byType(GlassButton),
        ))
          b.label,
      ],
      [text.troubleRetry, text.troubleGuide, text.troubleDetails],
    );
    expect(button(tester, text.troubleRetry).selected, isTrue);
    expect(find.text(text.troubleRetryIn(30)), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text(text.troubleRetryIn(29)), findsOneWidget);

    final opened = player.opened.length;
    await tester.pump(const Duration(seconds: 29));
    await answer(tester);
    expect(player.opened, hasLength(opened + 1));
    expect(troubleShown(tester), isFalse);
    expect(find.byType(LoadingRing), findsOneWidget);
  });

  testWidgets('a channel down offers the channel watched before', (
    tester,
  ) async {
    await watch(tester, channel: _france2.key);
    player.plays();
    await answer(tester);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(player.streamId, tf1.versions.first.streamId);

    await down(tester);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(button(tester, text.troubleBackTo('France 2')).selected, isTrue);
    await press(tester, LogicalKeyboardKey.enter);

    expect(player.streamId, 21);
    expect(troubleShown(tester), isFalse);
  });

  testWidgets('← and → move through the buttons, OK presses them; the '
      'details open and close', (tester) async {
    await watch(tester);
    network.internet = false;

    player.fails();
    await answer(tester);
    expect(find.text(text.troubleConnectionTitle), findsOneWidget);
    expect(find.text(text.troubleRetryIn(6)), findsOneWidget);

    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(button(tester, text.troubleRetryNow).selected, isTrue);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(button(tester, text.troubleNetworkSettings).selected, isTrue);
    await press(tester, LogicalKeyboardKey.enter);
    expect(network.settingsOpened, 1);

    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(button(tester, text.troubleDetails).selected, isTrue);
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pump(ScreenOneMotion.livePanelSlide);
    expect(find.byType(TroubleDetails), findsOneWidget);
    expect(find.text(text.troubleDetailInternetLost), findsOneWidget);

    // Open, the details keep the keys: ↑ zaps no more.
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(player.opened, hasLength(1));
    await press(tester, LogicalKeyboardKey.escape);
    await closed(tester);
    expect(find.byType(TroubleDetails), findsNothing);
    expect(troubleShown(tester), isTrue);

    await press(tester, LogicalKeyboardKey.enter);
    await tester.pump(ScreenOneMotion.livePanelSlide);
    await press(tester, LogicalKeyboardKey.enter);
    await closed(tester);
    expect(find.byType(TroubleDetails), findsNothing);

    // Still without internet: said when asked.
    await press(tester, LogicalKeyboardKey.arrowLeft);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    await press(tester, LogicalKeyboardKey.enter);
    expect(player.opened, hasLength(2));
    player.fails();
    await answer(tester);
    expect(message(tester), text.troubleStillConnection);
  });

  testWidgets('Back on a trouble shows the other channels; ↑ zaps to one', (
    tester,
  ) async {
    await watch(tester);
    account.failure = const SourceFailure.serverUnreachable();
    player.fails();
    await answer(tester);
    expect(find.text(text.troubleServerTitle), findsOneWidget);

    await press(tester, LogicalKeyboardKey.escape);
    expect(miniGuide(tester), isNotNull);
    expect(troubleShown(tester), isFalse);
    await press(tester, LogicalKeyboardKey.escape);
    await closed(tester);
    expect(troubleShown(tester), isTrue);

    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(player.streamId, 21);
    expect(troubleShown(tester), isFalse);
  });

  testWidgets('another device took the screen: watching here again says so', (
    tester,
  ) async {
    await watch(tester);
    account.info = const AccountInfo(
      status: AccountStatus.active,
      maxConnections: 1,
      activeConnections: 1,
    );
    player
      ..plays()
      ..fails(const PlaybackFailure.interrupted());
    await answer(tester);

    expect(find.text(text.troubleScreensTitle), findsOneWidget);
    expect(find.text(text.troubleScreensCutNote), findsOneWidget);
    await press(tester, LogicalKeyboardKey.enter);
    player.plays();
    await answer(tester);

    expect(troubleShown(tester), isFalse);
    expect(message(tester), text.troubleResumedHere);
  });

  testWidgets('a subscription stopped leads to the settings', (tester) async {
    final router = await watch(tester);
    account.info = AccountInfo(
      status: AccountStatus.expired,
      expiresAt: DateTime(2026, 12, 6),
    );
    player.fails(const PlaybackFailure.refused(status: 403));
    await answer(tester);

    expect(find.text(text.troubleExpiredTitle), findsOneWidget);
    expect(find.text(text.troubleAccountNote), findsOneWidget);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(path(router), MenuPage.settings.path);
  });

  testWidgets('a tap selects a button, a second one presses it', (
    tester,
  ) async {
    final router = await watch(tester);
    await down(tester);

    await tester.tap(find.widgetWithText(GlassButton, text.troubleGuide));
    await answer(tester);
    expect(button(tester, text.troubleGuide).selected, isTrue);
    expect(path(router), watchPath);

    await tester.tap(find.widgetWithText(GlassButton, text.troubleGuide));
    await tester.pumpAndSettle();
    expect(path(router), MenuPage.live.path);
  });

  group('with a mouse, on a computer', () {
    const picture = Offset(960, 300);

    Future<Mouse> watching(WidgetTester tester) async {
      useWindow(tester);
      await watch(tester, channel: _france2.key);
      final mouse = await Mouse.plug(tester);
      await mouse.moveTo(picture);
      await answer(tester);
      return mouse;
    }

    Finder named(String label) =>
        find.byWidgetPredicate((w) => w is RoundButton && w.label == label);

    testWidgets('its buttons do what the keys of the remote do', (
      tester,
    ) async {
      final mouse = await watching(tester);
      expect(layout(tester).bannerShown, isTrue);

      await mouse.click(named(text.liveChannelAfter));
      await answer(tester);
      expect(find.text(text.liveNumber(6)), findsOneWidget);
      await mouse.click(named(text.liveChannelBefore));
      await answer(tester);
      expect(find.text(text.liveNumber(2)), findsOneWidget);

      await mouse.click(named(text.liveOptionsTitle));
      await answer(tester);
      expect(optionsOpen(), isTrue);
    }, variant: computers);

    testWidgets('a click in the mini-guide watches the channel, one on its '
        'star keeps it, one beside closes it', (tester) async {
      final mouse = await watching(tester);
      await mouse.click(named(text.liveChannelList));
      await answer(tester);
      await tester.pump(ScreenOneMotion.livePanelSlide);
      expect(miniGuide(tester), isNotNull);

      Finder rowOf(String name) =>
          find.byWidgetPredicate((w) => w is MiniGuideRow && w.name == name);
      await mouse.over(rowOf('TF1'));
      await answer(tester);
      expect(row(tester, 'TF1').selected, isTrue);

      final m6 = tester.getRect(rowOf('M6'));
      await mouse.clickAt(Offset(m6.right - 50, m6.center.dy));
      await answer(tester);
      expect(mine.kept[aSubscription.id], isNot(contains(_m6.key)));

      await mouse.click(rowOf('TF1'));
      await answer(tester);
      await closed(tester);
      expect(miniGuide(tester), isNull);
      expect(find.text(text.liveNumber(1)), findsOneWidget);

      await mouse.moveTo(picture);
      await answer(tester);
      await mouse.click(named(text.liveChannelList));
      await answer(tester);
      await tester.pump(ScreenOneMotion.livePanelSlide);
      await mouse.clickAt(const Offset(1700, 1000));
      await answer(tester);
      await closed(tester);
      expect(miniGuide(tester), isNull);
    }, variant: computers);

    testWidgets('one click changes an option', (tester) async {
      final mouse = await watching(tester);
      await press(tester, LogicalKeyboardKey.arrowRight);
      await tester.pump(ScreenOneMotion.livePanelSlide);

      await mouse.click(
        find.byWidgetPredicate(
          (w) => w is LiveOptionRow && w.label == text.liveOptionPicture,
        ),
      );
      await answer(tester);
      expect(player.fit, PictureFit.fill);
    }, variant: computers);

    testWidgets('a TV has no buttons under the banner', (tester) async {
      await watching(tester);
      expect(layout(tester).buttons, isNull);
    });
  });
}

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/ui/live_page.dart';
import 'package:screen_one/navigation/empty_page.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/kept.dart';
import '../support/live.dart';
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

void main() {
  // The language of the tests: English.
  final text = lookupAppLocalizations(const Locale('en'));
  final at = DateTime(2026, 12, 10, 21, 30);
  late FakePlayer player;
  late MemoryMyChannels mine;
  late MemoryRecentChannels recent;
  late MemoryGuide guide;

  setUp(() {
    player = FakePlayer();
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
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
  }

  Future<GoRouter> watch(WidgetTester tester, {String? channel}) async {
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      overrides: <Override>[
        ...sorted(SortedSource(sortedChannels: [tf1, _france2, _m6])),
        myChannelsRepositoryProvider.overrideWith((ref) => mine),
        recentChannelsRepositoryProvider.overrideWith((ref) => recent),
        guideRepositoryProvider.overrideWith((ref) => guide),
        mediaPlayerProvider.overrideWithValue(player),
        clockProvider.overrideWithValue(ManualClock(at)),
      ],
    );
    await tester.pumpAndSettle();
    final router = GoRouter.of(tester.element(find.byType(EmptyPage)))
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

    await press(tester, LogicalKeyboardKey.arrowRight);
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
}

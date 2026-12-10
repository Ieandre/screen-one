import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/ui/guide_page.dart';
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

const _rtl = SortedChannel(
  name: 'RTL-TVI',
  country: 'INT',
  genre: ChannelGenre.news,
  versions: [ChannelVersion(streamId: 71, quality: ChannelQuality.hd)],
);

void main() {
  // The language of the tests: English.
  final text = lookupAppLocalizations(const Locale('en'));
  final at = DateTime(2026, 12, 10, 21, 47);
  late MemoryMyChannels mine;
  late MemoryGuide guide;

  setUp(() {
    mine = MemoryMyChannels();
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

  /// Lets the guide read what it shows. Its dot breathes: no settling.
  Future<void> answer(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump();
    }
  }

  /// Opens the app, then the guide unless [onHome].
  Future<GoRouter> open(WidgetTester tester, {bool onHome = false}) async {
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      overrides: <Override>[
        ...sorted(SortedSource(sortedChannels: [tf1, _france2, _m6, _rtl])),
        myChannelsRepositoryProvider.overrideWith((ref) => mine),
        recentChannelsRepositoryProvider.overrideWith(
          (ref) => MemoryRecentChannels(),
        ),
        guideRepositoryProvider.overrideWith((ref) => guide),
        mediaPlayerProvider.overrideWithValue(FakePlayer()),
        clockProvider.overrideWithValue(ManualClock(at)),
      ],
    );
    await tester.pumpAndSettle();
    final router = GoRouter.of(tester.element(find.byType(EmptyPage)));
    if (!onHome) router.go(MenuPage.live.path);
    await answer(tester);
    return router;
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await answer(tester);
  }

  GuideHero hero(WidgetTester tester) =>
      tester.widget<GuideHero>(find.byType(GuideHero));

  GuideLayout layout(WidgetTester tester) =>
      tester.widget<GuideLayout>(find.byType(GuideLayout));

  String? message(WidgetTester tester) {
    final toast = tester.widget<NotificationToast>(
      find.byType(NotificationToast),
    );
    return toast.visible ? toast.message : null;
  }

  bool menuShown(WidgetTester tester) =>
      tester.widget<MenuLayout>(find.byType(MenuLayout)).menuShown;

  testWidgets('shows « Mes chaînes » and their programmes, at now', (
    tester,
  ) async {
    await open(tester);

    expect(find.byType(GuidePage), findsOneWidget);
    expect(layout(tester).clock, '21:47');
    expect(layout(tester).day, 'Thursday, December 10');
    expect(layout(tester).counter, text.livePosition(1, 3));
    expect(find.text('TF1'), findsWidgets);
    expect(find.text('France 2'), findsWidgets);
    expect(find.text('Rugby'), findsOneWidget);
    // TF1 has no guide.
    expect(hero(tester).state, text.guideStateNoGuide);
    expect(hero(tester).title, 'TF1');

    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(layout(tester).counter, text.livePosition(2, 3));
    expect(hero(tester).state, text.liveOnAir);
    expect(hero(tester).title, 'Rugby');
    expect(hero(tester).meta, 'Toulouse – La Rochelle');
    expect(hero(tester).channelInfo, text.liveNumber(2));
    expect(hero(tester).remaining, text.liveRemaining('58 min'));
  });

  testWidgets('→ goes to the programmes to come, OK watches the channel', (
    tester,
  ) async {
    final router = await open(tester);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowRight);

    expect(hero(tester).title, 'Le journal de la nuit');
    expect(hero(tester).state, text.guideStateAt('22:45'));

    await press(tester, LogicalKeyboardKey.enter);
    final uri = router.routerDelegate.currentConfiguration.uri;
    expect(uri.path, watchPath);
    expect(uri.queryParameters, {
      watchList: 'mine',
      watchChannel: _france2.key,
    });
    expect(find.byType(LivePage), findsOneWidget);
  });

  testWidgets('Back goes back to now, then to the menu', (tester) async {
    await open(tester);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(hero(tester).title, isNot('Rugby'));

    await press(tester, LogicalKeyboardKey.escape);
    expect(hero(tester).title, 'Rugby');
    expect(menuShown(tester), isFalse);

    await press(tester, LogicalKeyboardKey.escape);
    expect(menuShown(tester), isTrue);
  });

  testWidgets('OK on a channel takes it out of « Mes chaînes », or adds it', (
    tester,
  ) async {
    await open(tester);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(
      tester
          .widgetList<GuideChannelCard>(find.byType(GuideChannelCard))
          .where((card) => card.selected)
          .map((card) => card.name),
      ['France 2'],
    );

    await press(tester, LogicalKeyboardKey.enter);
    expect(message(tester), text.guideRemoved(2, 'France 2'));
    expect(mine.kept[aSubscription.id], {tf1.key: 1, _m6.key: 6});
    expect(layout(tester).counter, text.livePosition(2, 2));

    // In a genre: added after the last number.
    await press(tester, LogicalKeyboardKey.arrowUp);
    await press(tester, LogicalKeyboardKey.arrowUp);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(layout(tester).counter, text.guideChannels(3));
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(hero(tester).title, 'Rugby');
    await press(tester, LogicalKeyboardKey.arrowLeft);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    await press(tester, LogicalKeyboardKey.enter);
    expect(message(tester), text.guideAdded(7, 'France 2'));
    expect(mine.kept[aSubscription.id]?[_france2.key], 7);
  });

  testWidgets('the pills change the list at once; ↑ goes on to the menu', (
    tester,
  ) async {
    await open(tester);
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(layout(tester).counter, text.guideChannels(3));

    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(layout(tester).counter, text.guideChannels(0));
    expect(find.text(text.guideEmptyRecent), findsOneWidget);

    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.arrowRight);
    // Généralistes, then the news, from the countries shown.
    expect(layout(tester).counter, text.guideChannels(1));
    expect(find.text('RTL-TVI'), findsWidgets);

    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(layout(tester).counter, text.livePosition(1, 1));

    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(menuShown(tester), isFalse);
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(menuShown(tester), isTrue);
  });

  testWidgets('opened from the menu, takes the remote', (tester) async {
    await open(tester, onHome: true);

    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(menuShown(tester), isTrue);
    for (var i = MenuPage.home.index; i < MenuPage.live.index; i++) {
      await press(tester, LogicalKeyboardKey.arrowRight);
    }
    await press(tester, LogicalKeyboardKey.enter);
    expect(menuShown(tester), isFalse);
    expect(find.byType(GuidePage), findsOneWidget);

    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(layout(tester).counter, text.livePosition(2, 3));
  });

  testWidgets('figures go to a number of « Mes chaînes »', (tester) async {
    await open(tester);

    await press(tester, LogicalKeyboardKey.digit6);
    final card = tester.widget<LiveNumberCard>(find.byType(LiveNumberCard));
    expect(card.number, '6 _ _');
    expect(card.name, 'M6');
    await tester.pump(ScreenOneMotion.numberWait);
    await answer(tester);
    expect(layout(tester).counter, text.livePosition(3, 3));
    expect(hero(tester).title, 'M6');

    await press(tester, LogicalKeyboardKey.digit9);
    await press(tester, LogicalKeyboardKey.enter);
    expect(message(tester), text.liveNumberMissing(9));
    expect(layout(tester).counter, text.livePosition(3, 3));
  });
}

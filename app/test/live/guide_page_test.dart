import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/account_check.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/ui/guide_page.dart';
import 'package:screen_one/live/ui/live_page.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/menu_shell.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/pictures/data/network_picture.dart';
import 'package:screen_one/search/state/search_session.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/kept.dart';
import '../support/live.dart';
import '../support/mouse.dart';
import '../support/search.dart';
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

const _lci = SortedChannel(
  name: 'LCI',
  country: 'FR',
  genre: ChannelGenre.news,
  versions: [ChannelVersion(streamId: 81, quality: ChannelQuality.hd)],
  categoryIds: ['10'],
);

const _laUne = SortedChannel(
  name: 'La Une',
  country: 'BE',
  genre: ChannelGenre.general,
  versions: [ChannelVersion(streamId: 91, quality: ChannelQuality.hd)],
);

const _globo = SortedChannel(
  name: 'Globo',
  country: 'BR',
  genre: ChannelGenre.general,
  versions: [ChannelVersion(streamId: 101, quality: ChannelQuality.hd)],
  categoryIds: ['30'],
);

/// Channels of four countries, and lists of the provider.
SortedSource _world() => SortedSource(
  sortedChannels: [tf1, _france2, _m6, _rtl, _lci, _laUne, _globo],
  countryCounts: {'FR': 4, 'INT': 1, 'BE': 1, 'BR': 1},
  categoryNames: {'10': 'EU | FRANCE', '30': 'AM | BRAZIL'},
);

void main() {
  // The language of the tests: English.
  final text = lookupAppLocalizations(const Locale('en'));
  final at = DateTime(2026, 12, 10, 21, 47);
  late MemoryMyChannels mine;
  late MemoryRecentChannels recent;
  late MemoryGuide guide;
  late MemoryCountryChoices countries;

  setUp(() {
    countries = MemoryCountryChoices();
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

  /// Lets the guide read what it shows. Its dot breathes: no settling.
  Future<void> answer(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump();
    }
  }

  /// Opens the app, then the guide unless [onHome], with the channels of
  /// [source]; the provider says what [account] tells of the subscription.
  /// On a programme on air, its dot breathes: nothing [settles].
  Future<GoRouter> open(
    WidgetTester tester, {
    bool onHome = false,
    bool settles = true,
    SortedSource? source,
    FakeAccount? account,
    MemoryNotices? notices,
  }) async {
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      // As the app does.
      opening: onHome ? MenuPage.home : MenuPage.live,
      account: account,
      notices: notices,
      overrides: <Override>[
        ...sorted(
          source ?? SortedSource(sortedChannels: [tf1, _france2, _m6, _rtl]),
          countries: countries,
        ),
        myChannelsRepositoryProvider.overrideWith((ref) => mine),
        recentChannelsRepositoryProvider.overrideWith((ref) => recent),
        searchBackendProvider.overrideWith((ref) async => ScriptedSearch()),
        recentSearchesRepositoryProvider.overrideWith(
          (ref) async => MemoryRecentSearches(),
        ),
        searchTrendsProvider.overrideWith((ref) async => const []),
        guideRepositoryProvider.overrideWith((ref) => guide),
        mediaPlayerProvider.overrideWithValue(FakePlayer()),
        clockProvider.overrideWithValue(ManualClock(at)),
      ],
    );
    if (settles) {
      await tester.pumpAndSettle();
    } else {
      await answer(tester);
      await tester.pump(const Duration(seconds: 1));
    }
    await answer(tester);
    return GoRouter.of(tester.element(find.byType(MenuShell)));
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await answer(tester);
  }

  GuideHero hero(WidgetTester tester) =>
      tester.widget<GuideHero>(find.byType(GuideHero));

  GuideLayout layout(WidgetTester tester) =>
      tester.widget<GuideLayout>(find.byType(GuideLayout));

  /// What the guide says at the bottom, when in sight: not the menu.
  String? message(WidgetTester tester) {
    final toast = tester.widget<NotificationToast>(
      find.descendant(
        of: find.byType(GuideLayout),
        matching: find.byType(NotificationToast),
      ),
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

  testWidgets('Back goes back to now, to the pills, then to the menu', (
    tester,
  ) async {
    await open(tester);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(hero(tester).title, isNot('Rugby'));

    await press(tester, LogicalKeyboardKey.escape);
    expect(hero(tester).title, 'Rugby');
    expect(menuShown(tester), isFalse);

    await press(tester, LogicalKeyboardKey.escape);
    expect(menuShown(tester), isFalse);
    expect(layout(tester).counter, text.guideChannels(3));

    // Down again: on the same channel.
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(layout(tester).counter, text.livePosition(2, 3));

    await press(tester, LogicalKeyboardKey.escape);
    await press(tester, LogicalKeyboardKey.escape);
    expect(menuShown(tester), isTrue);
  });

  testWidgets('opens on the last channel watched, and comes back on the one '
      'zapped to', (tester) async {
    await recent.watched(
      aSubscription.id,
      _france2.key,
      list: const MineList().id,
      at: at,
    );
    final router = await open(tester, settles: false);
    expect(layout(tester).counter, text.livePosition(2, 3));

    await press(tester, LogicalKeyboardKey.enter);
    expect(find.byType(LivePage), findsOneWidget);
    await press(tester, LogicalKeyboardKey.arrowUp);
    // The banner first, then the guide.
    await press(tester, LogicalKeyboardKey.escape);
    await press(tester, LogicalKeyboardKey.escape);
    await answer(tester);
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      MenuPage.live.path,
    );
    expect(layout(tester).counter, text.livePosition(3, 3));
    expect(hero(tester).title, 'M6');
  });

  testWidgets('the first pill opens the search; Back goes back to the guide', (
    tester,
  ) async {
    final router = await open(tester);
    String path() => router.routerDelegate.currentConfiguration.uri.path;
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GuidePage)),
    );

    await press(tester, LogicalKeyboardKey.arrowUp);
    // Twice: the second time, it starts over.
    for (var i = 0; i < 2; i++) {
      await press(tester, LogicalKeyboardKey.arrowLeft);
      await press(tester, LogicalKeyboardKey.enter);
      expect(path(), MenuPage.search.path);
      expect(menuShown(tester), isFalse);
      expect(container.read(searchSessionProvider).typed, '');
      expect(container.read(searchOpeningProvider).fromGuide, isTrue);

      // The remote is on the first key of its keyboard.
      await press(tester, LogicalKeyboardKey.enter);
      expect(container.read(searchSessionProvider).typed, 'a');

      await press(tester, LogicalKeyboardKey.escape);
      expect(path(), MenuPage.live.path);
      expect(menuShown(tester), isFalse);
      // On the pill of the search, as it was left.
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(layout(tester).counter, text.guideChannels(3));
    }

    // From the menu, the search is as it was left, and Back shows the menu.
    await press(tester, LogicalKeyboardKey.arrowUp);
    for (var i = MenuPage.live.index; i > MenuPage.search.index; i--) {
      await press(tester, LogicalKeyboardKey.arrowLeft);
    }
    await press(tester, LogicalKeyboardKey.enter);
    expect(path(), MenuPage.search.path);
    expect(container.read(searchSessionProvider).typed, 'a');
    expect(container.read(searchOpeningProvider).fromGuide, isFalse);
    await press(tester, LogicalKeyboardKey.escape);
    expect(path(), MenuPage.search.path);
    expect(menuShown(tester), isTrue);
  });

  testWidgets('shows the picture of the programme once the remote stops on '
      'it', (tester) async {
    final picture = Uri.parse('https://pictures.example/rugby.jpg');
    final programs = guide.kept['France2.fr']!;
    programs[0] = programs[0].copyWith(image: picture);
    await open(tester);
    ImageProvider? shown() => (layout(tester).picture! as GuidePicture).image;
    expect(shown(), isNull);

    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(shown(), isNull);
    await tester.pump(ScreenOneMotion.backdropWait);
    expect((shown()! as NetworkPicture).url, picture);

    // The next programme has none: the logo of the channel.
    await press(tester, LogicalKeyboardKey.arrowRight);
    await tester.pump(ScreenOneMotion.backdropWait);
    expect(shown(), isNull);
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

  testWidgets('says at the opening that the subscription ends soon', (
    tester,
  ) async {
    final notices = MemoryNotices();
    final account = FakeAccount()
      ..info = AccountInfo(
        status: AccountStatus.active,
        expiresAt: at.add(const Duration(days: 5)),
      );

    await open(tester, account: account, notices: notices);

    expect(find.text(text.accountEndsSoon(5)), findsOneWidget);
    expect(notices.times[(aSubscription.id, endsSoonNotice)], at);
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

  group('the countries and the provider’s lists', () {
    PickPanel panel(WidgetTester tester) =>
        tester.widget<PickPanel>(find.byType(PickPanel));

    bool panelOpen(WidgetTester tester) =>
        tester.widget<SlidingPanel>(find.byType(SlidingPanel)).child != null;

    List<String> labels(WidgetTester tester) => [
      for (final row in panel(tester).rows) row.label,
    ];

    List<GuidePill> pills(WidgetTester tester) =>
        tester.widgetList<GuidePill>(find.byType(GuidePill)).toList();

    Future<void> type(WidgetTester tester, String letter) async {
      final key = LogicalKeyboardKey(letter.codeUnitAt(0));
      await tester.sendKeyDownEvent(key, character: letter);
      await tester.sendKeyUpEvent(key);
      await answer(tester);
    }

    /// Opens the guide, then the pill [index] of the top row, from « Mes
    /// chaînes », the second one.
    Future<GoRouter> openOn(WidgetTester tester, int index) async {
      final router = await open(tester, source: _world());
      await press(tester, LogicalKeyboardKey.arrowUp);
      for (var i = 1; i < index; i++) {
        await press(tester, LogicalKeyboardKey.arrowRight);
      }
      return router;
    }

    // The pills: the search, « Mes chaînes », « Récentes », Généralistes,
    // Info, then the countries and the provider’s lists.
    const countriesPill = 5;
    const categoriesPill = 6;

    testWidgets('OK on « Pays et régions » opens its panel; a country is '
        'visited, until its pill ends the visit', (tester) async {
      await openOn(tester, countriesPill);
      expect(pills(tester)[countriesPill].name, text.guideCountries);
      expect(
        pills(tester)[countriesPill].value,
        text.guideCountriesTwo('France', 'International'),
      );

      await press(tester, LogicalKeyboardKey.enter);
      expect(panelOpen(tester), isTrue);
      expect(panel(tester).title, text.guideCountries);
      expect(labels(tester), ['France', 'International', 'Belgium', 'Brazil']);
      expect(panel(tester).rows.first.sub, text.guideCountryShown);
      expect(panel(tester).footer, text.guideCountriesCount(4));
      expect(panel(tester).selected, 0);

      await type(tester, 'b');
      expect(panel(tester).selected, 2);
      await type(tester, 'b');
      expect(panel(tester).selected, 3);
      expect(panel(tester).rows[3].actions, [
        text.guideBrowse,
        text.guideAlwaysShow,
      ]);
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(panel(tester).selected, 2);
      await press(tester, LogicalKeyboardKey.arrowDown);

      await press(tester, LogicalKeyboardKey.enter);
      expect(panelOpen(tester), isFalse);
      expect(message(tester), text.guideVisitStarted('Brazil'));
      expect(pills(tester)[1].name, 'Brazil');
      expect(pills(tester)[1].value, text.guideVisit);
      expect(pills(tester)[1].close, isTrue);
      expect(layout(tester).counter, text.guideChannels(1));
      expect(find.text('Globo'), findsWidgets);

      // The pill of the visit, before « Mes chaînes » and « Récentes ».
      for (var i = 0; i < 3; i++) {
        await press(tester, LogicalKeyboardKey.arrowLeft);
      }
      await press(tester, LogicalKeyboardKey.enter);
      expect(message(tester), text.guideVisitEnded('France, International'));
      expect(pills(tester)[1].name, text.liveListMine);
      expect(countries.kept, isEmpty);
    });

    testWidgets('a country is shown for good, or no longer; the last one '
        'stays', (tester) async {
      await openOn(tester, countriesPill);
      await press(tester, LogicalKeyboardKey.enter);

      await type(tester, 'b');
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.enter);
      expect(message(tester), text.guideCountryAdded('Belgium'));
      expect(countries.kept[aSubscription.id], {'FR', 'INT', 'BE'});
      expect(panelOpen(tester), isTrue);
      expect(labels(tester).take(3), ['France', 'International', 'Belgium']);
      expect(panel(tester).selected, 2);
      expect(panel(tester).action, 0);
      expect(panel(tester).rows[2].actions, [text.guideStopShowing]);

      await press(tester, LogicalKeyboardKey.enter);
      expect(message(tester), text.guideCountryRemoved('Belgium'));
      expect(countries.kept[aSubscription.id], {'FR', 'INT'});

      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.enter);
      expect(message(tester), text.guideCountryRemoved('France'));
      expect(countries.kept[aSubscription.id], {'INT'});
      expect(labels(tester).first, 'International');

      for (var i = 0; i < 3; i++) {
        await press(tester, LogicalKeyboardKey.arrowUp);
      }
      await press(tester, LogicalKeyboardKey.enter);
      expect(message(tester), text.guideLastCountry);
      expect(countries.kept[aSubscription.id], {'INT'});

      // ← on the first action closes the panel.
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(panelOpen(tester), isFalse);
      expect(menuShown(tester), isFalse);
    });

    testWidgets('a tap selects a row or an action, a second one does it; a '
        'tap aside, or Back, closes the panel', (tester) async {
      // The board, at its size: taps land where the rows are.
      tester.view
        ..physicalSize = const Size(1920, 1080)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await openOn(tester, countriesPill);
      await press(tester, LogicalKeyboardKey.enter);
      await tester.pump(ScreenOneMotion.livePanelSlide);

      await tester.tap(find.text('Belgium'));
      await answer(tester);
      expect(panel(tester).selected, 2);
      await tester.tap(find.text(text.guideAlwaysShow));
      await answer(tester);
      expect(panel(tester).action, 1);
      await tester.tap(find.text(text.guideAlwaysShow));
      await answer(tester);
      expect(message(tester), text.guideCountryAdded('Belgium'));

      await tester.tap(find.text('Brazil'));
      await answer(tester);
      await tester.tap(find.text('Brazil'));
      await answer(tester);
      expect(message(tester), text.guideVisitStarted('Brazil'));

      // From the genre of the visit to « Pays et régions ».
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.enter);
      expect(panelOpen(tester), isTrue);
      // The country visited, selected.
      expect(labels(tester)[panel(tester).selected], 'Brazil');
      expect(panel(tester).rows[panel(tester).selected].actions, [
        text.guideEndVisit,
        text.guideAlwaysShow,
      ]);
      await press(tester, LogicalKeyboardKey.enter);
      expect(
        message(tester),
        text.guideVisitEnded('France, International, Belgium'),
      );

      // From Généralistes to « Pays et régions ».
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.enter);
      expect(panelOpen(tester), isTrue);
      await tester.tapAt(const Offset(200, 540));
      await answer(tester);
      expect(panelOpen(tester), isFalse);

      await press(tester, LogicalKeyboardKey.enter);
      await press(tester, LogicalKeyboardKey.escape);
      expect(panelOpen(tester), isFalse);
      expect(menuShown(tester), isFalse);
    });

    testWidgets('« Listes du fournisseur » shows one of the provider’s lists', (
      tester,
    ) async {
      final router = await openOn(tester, categoriesPill);
      expect(pills(tester)[categoriesPill].name, text.guideCategories);
      expect(pills(tester)[categoriesPill].count, '1');

      await press(tester, LogicalKeyboardKey.enter);
      expect(panel(tester).title, text.guideCategories);
      expect(labels(tester), ['EU | FRANCE']);
      expect(
        panel(tester).rows.single.sub,
        text.guideCategoryInfo(
          text.guideCountryChannels(1),
          text.guideCategoryEntries(2),
        ),
      );
      expect(
        panel(tester).footer,
        text.guideCategoriesCount(1, 'France, International'),
      );
      // Letters jump among the countries only.
      await type(tester, 'e');
      expect(panel(tester).selected, 0);

      await press(tester, LogicalKeyboardKey.enter);
      expect(panelOpen(tester), isFalse);
      expect(message(tester), text.guideCategoryShown('EU | FRANCE'));
      expect(layout(tester).counter, text.livePosition(1, 1));
      expect(find.text('LCI'), findsWidgets);
      expect(pills(tester)[categoriesPill].name, text.guideCategory);
      expect(pills(tester)[categoriesPill].value, 'EU | FRANCE');

      await press(tester, LogicalKeyboardKey.enter);
      final uri = router.routerDelegate.currentConfiguration.uri;
      expect(
        uri.queryParameters[watchList],
        const ProviderList('10', 'EU | FRANCE').id,
      );
    });
  });

  group('with a mouse, on a computer', () {
    testWidgets('it points at the channels and the programmes, and a click '
        'watches', (tester) async {
      useWindow(tester);
      final router = await open(tester, settles: false);
      final mouse = await Mouse.plug(tester);

      await mouse.over(find.text('Rugby'));
      await answer(tester);
      expect(layout(tester).counter, text.livePosition(2, 3));

      await mouse.clickAt(tester.getCenter(find.text('Rugby').last));
      await answer(tester);
      final uri = router.routerDelegate.currentConfiguration.uri;
      expect(uri.path, watchPath);
      expect(uri.queryParameters[watchChannel], _france2.key);
    }, variant: computers);

    testWidgets('a click on a genre shows its channels', (tester) async {
      useWindow(tester);
      await open(tester, settles: false);
      final mouse = await Mouse.plug(tester);
      expect(layout(tester).counter, text.livePosition(1, 3));

      await mouse.click(find.widgetWithText(GuidePill, 'News'));
      await answer(tester);
      expect(layout(tester).counter, text.livePosition(1, 1));
    }, variant: computers);

    testWidgets('a right click on a channel offers to watch it, and to take '
        'it out of « My channels »', (tester) async {
      useWindow(tester);
      await open(tester, settles: false);
      final mouse = await Mouse.plug(tester);

      await mouse.click(
        find.byType(GuideChannelCard).at(1),
        buttons: kSecondaryButton,
      );
      await answer(tester);
      expect(find.text(text.guideWatch), findsOneWidget);
      await mouse.click(find.text(text.guideRemoveMine));
      await answer(tester);
      expect(mine.kept[aSubscription.id], isNot(contains(_france2.key)));
    }, variant: computers);

    testWidgets('the wheel over the hours goes along the day', (tester) async {
      useWindow(tester);
      await open(tester, settles: false);
      final mouse = await Mouse.plug(tester);
      double night() => tester
          .getTopLeft(find.textContaining('Le journal de la nuit').last)
          .dx;
      final before = night();

      await mouse.wheel(const Offset(1000, 700), const Offset(200, 0));
      await answer(tester);
      await tester.pump(ScreenOneMotion.menuSlide);
      await answer(tester);
      expect(night(), lessThan(before));
    }, variant: computers);
  });
}

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/app.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/ui/live_page.dart';
import 'package:screen_one/navigation/opening.dart';
import 'package:screen_one/profiles/ui/who_is_watching_page.dart';
import 'package:screen_one/titles/state/title_upkeep.dart';
import 'package:screen_one/titles/ui/title_showcase.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'support/kept.dart';
import 'support/live.dart';
import 'support/opening.dart';
import 'support/profiles.dart';
import 'support/settings.dart';
import 'support/sorting.dart';

void main() {
  final curtain = find.byKey(LaunchCurtain.logoKey);

  /// The logo of the screen under the curtain is drawn.
  bool screenLogoDrawn(WidgetTester tester) => find
      .descendant(
        of: find.byType(ScreenOneLogo),
        matching: find.byType(CustomPaint),
      )
      .evaluate()
      .isNotEmpty;

  /// Lets the opening go on for [time], a frame at a time.
  Future<void> wait(WidgetTester tester, Duration time) async {
    const frame = Duration(milliseconds: 16);
    for (var waited = Duration.zero; waited < time; waited += frame) {
      await tester.pump(frame);
    }
  }

  /// On a screen of the size of the TV, as the box shows it.
  void onTv(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(ScreenOneApp)));

  testWidgets('opens on the logo alone, then on the home', (tester) async {
    onTv(tester);
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      curtain: true,
      overrides: [titleUpkeepProvider.overrideWith(_GroupedUpkeep.new)],
    );
    expect(curtain, findsOneWidget);
    expect(screenLogoDrawn(tester), isFalse);

    // The rows of the home are never read here: they are waited for a
    // moment only.
    await wait(tester, rowsPatience - const Duration(milliseconds: 100));
    expect(curtain, findsOneWidget);
    await wait(tester, const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(curtain, findsNothing);
    expect(find.byType(ShowcaseLayout), findsOneWidget);
    expect(screenLogoDrawn(tester), isTrue);
    expect(
      tester.getTopLeft(find.byType(ScreenOneLogo)),
      CurtainLanding.top.rect!.topLeft,
    );
  });

  testWidgets('is heard: the breath, then the hit', (tester) async {
    final sound = FakeOpeningSound();
    await openApp(tester, MemoryVault(), curtain: true, sound: sound);
    await tester.pumpAndSettle();
    expect(sound.asked, ['prepare', 'breath', 'hit']);
    await tester.pump(const Duration(seconds: 5));
    expect(sound.asked.last, 'release');
  });

  testWidgets('is silent when the settings say so', (tester) async {
    final sound = FakeOpeningSound();
    await openApp(
      tester,
      MemoryVault(),
      curtain: true,
      sound: sound,
      settings: MemorySettings({SettingKeys.openingSound: 'false'}),
    );
    await tester.pumpAndSettle();
    expect(sound.asked, isEmpty);
  });

  testWidgets('opens on « Bienvenue » the first time', (tester) async {
    onTv(tester);
    await openApp(tester, MemoryVault(), curtain: true);
    expect(curtain, findsOneWidget);

    await tester.pumpAndSettle();
    expect(curtain, findsNothing);
    expect(find.byType(WelcomeLayout), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(ScreenOneLogo)),
      CurtainLanding.welcome.rect!.topLeft,
    );
  });

  testWidgets('opens on the last channel watched, when the settings say', (
    tester,
  ) async {
    onTv(tester);
    final recent = MemoryRecentChannels();
    await recent.watched(
      aSubscription.id,
      tf1.key,
      list: MineList.key,
      at: DateTime.utc(2026, 12, 13),
    );
    final player = FakePlayer();
    final sound = FakeOpeningSound();
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      curtain: true,
      sound: sound,
      settings: MemorySettings({SettingKeys.openOn: 'lastChannel'}),
      overrides: [
        ...sorted(SortedSource(sortedChannels: const [tf1])),
        myChannelsRepositoryProvider.overrideWith(
          (ref) => MemoryMyChannels()..kept[aSubscription.id] = {tf1.key: 1},
        ),
        recentChannelsRepositoryProvider.overrideWith((ref) => recent),
        guideRepositoryProvider.overrideWith((ref) => MemoryGuide()),
        mediaPlayerProvider.overrideWithValue(player),
        networkStatusProvider.overrideWithValue(FakeNetwork()),
      ],
    );
    await wait(tester, const Duration(seconds: 3));

    expect(curtain, findsNothing);
    expect(find.byType(LivePage), findsOneWidget);
    expect(find.byType(ShowcaseLayout), findsNothing);
    expect(player.streamId, tf1.versions.first.streamId);
    // The channel has its own sound.
    expect(sound.asked, ['prepare', 'release']);
  });

  testWidgets('opens on « Qui regarde ? », then on the last channel the '
      'profile chosen watched, when the settings say', (tester) async {
    onTv(tester);
    final recent = MemoryRecentChannels();
    await recent.watched(
      aSubscription.id,
      tf1.key,
      list: MineList.key,
      at: DateTime.utc(2026, 12, 13),
    );
    final player = FakePlayer();
    final profiles = MemoryProfiles([camille, sam]);
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      profiles: profiles,
      settings: MemorySettings({SettingKeys.openOn: 'lastChannel'}),
      overrides: [
        ...sorted(SortedSource(sortedChannels: const [tf1])),
        myChannelsRepositoryProvider.overrideWith(
          (ref) => MemoryMyChannels()..kept[aSubscription.id] = {tf1.key: 1},
        ),
        recentChannelsRepositoryProvider.overrideWith((ref) => recent),
        guideRepositoryProvider.overrideWith((ref) => MemoryGuide()),
        mediaPlayerProvider.overrideWithValue(player),
        networkStatusProvider.overrideWithValue(FakeNetwork()),
      ],
    );
    await wait(tester, const Duration(seconds: 1));
    expect(find.byType(WhoIsWatchingPage), findsOneWidget);
    expect(player.opened, isEmpty);

    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await wait(tester, const Duration(seconds: 3));

    expect(profiles.kept.first.chosenAt, isNotNull);
    expect(find.byType(LivePage), findsOneWidget);
    expect(player.streamId, tf1.versions.first.streamId);
  });

  testWidgets('waits for the movies and series grouped after an update, and '
      'says so', (tester) async {
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      curtain: true,
      overrides: [titleUpkeepProvider.overrideWith(_IdleUpkeep.new)],
    );
    final grouping = container(tester).read(worksGroupingProvider.notifier)
      ..progress(0);
    await wait(tester, const Duration(seconds: 3));
    final label = AppLocalizations.of(
      tester.element(find.byType(ShowcaseLayout)),
    ).openingUpdate;
    expect(curtain, findsOneWidget);
    expect(find.text(label), findsOneWidget);

    grouping.progress(0.5);
    await wait(tester, const Duration(seconds: 3));
    expect(curtain, findsOneWidget);

    grouping.over();
    await tester.pumpAndSettle();
    expect(curtain, findsNothing);
    expect(find.text(label), findsNothing);
  });

  testWidgets('waits, silent, until it knows whether the movies and series '
      'are grouped', (tester) async {
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      curtain: true,
      overrides: [titleUpkeepProvider.overrideWith(_IdleUpkeep.new)],
    );
    await wait(tester, groupingCheckPatience - const Duration(seconds: 1));
    final label = AppLocalizations.of(tester.element(curtain)).openingUpdate;
    expect(curtain, findsOneWidget);
    expect(find.text(label), findsNothing);

    container(tester).read(worksGroupingProvider.notifier).over();
    await tester.pumpAndSettle();
    expect(curtain, findsNothing);
  });

  testWidgets('opens anyway when it cannot tell whether they are', (
    tester,
  ) async {
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      curtain: true,
      overrides: [titleUpkeepProvider.overrideWith(_IdleUpkeep.new)],
    );
    await tester.pumpAndSettle();
    expect(curtain, findsOneWidget);
    await tester.pump(groupingCheckPatience);
    await tester.pumpAndSettle();
    expect(curtain, findsNothing);
  });
}

/// Keeps nothing ready: the tests tell how the grouping goes.
class _IdleUpkeep extends TitleUpkeep {
  @override
  Future<void> start() async {}
}

/// Finds the movies and series grouped already, as after a usual opening.
class _GroupedUpkeep extends TitleUpkeep {
  @override
  Future<void> start() async => ref.read(worksGroupingProvider.notifier).over();
}

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_sorting/ui/good_show_page.dart';
import 'package:screen_one/first_sorting/ui/my_channels_page.dart';
import 'package:screen_one/first_sorting/ui/sorted_page.dart';
import 'package:screen_one/home/ui/home_page.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/ui/guide_page.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/kept.dart';
import '../support/live.dart';
import '../support/settings.dart';
import '../support/sorting.dart';

void main() {
  // The language of the tests: English.
  final text = lookupAppLocalizations(const Locale('en'));
  late MemoryMyChannels mine;
  late FakePlayer player;

  setUp(() {
    mine = MemoryMyChannels();
    player = FakePlayer();
  });

  /// A list with the TNT but Novo19.
  SortedSource aList() => SortedSource(
    figures: (entries: 1, categories: 1, separators: 0, junk: 0, typos: 0),
    countryCounts: const {'FR': 24},
    sortedChannels: tntWithout19(),
  );

  Future<GoRouter> openOn(WidgetTester tester, String path) async {
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      // The account comes in between, once.
      settings: MemorySettings({SettingKeys.accountOffered: 'true'}),
      overrides: <Override>[
        ...sorted(aList()),
        myChannelsRepositoryProvider.overrideWith((ref) => mine),
        recentChannelsRepositoryProvider.overrideWith(
          (ref) => MemoryRecentChannels(),
        ),
        mediaPlayerProvider.overrideWithValue(player),
      ],
    );
    await tester.pumpAndSettle();
    final router = GoRouter.of(tester.element(find.byType(HomePage)))..go(path);
    await tester.pumpAndSettle();
    return router;
  }

  String tipText(WidgetTester tester, String keys) => tester
      .widget<GoodShowTip>(
        find.byWidgetPredicate((w) => w is GoodShowTip && w.keys == keys),
      )
      .text;

  testWidgets('comes after « Mes chaînes », with its three tips', (
    tester,
  ) async {
    await openOn(tester, myChannelsPath);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.byType(GoodShowPage), findsOneWidget);
    expect(find.text(text.goodShowTitle), findsOneWidget);
    expect(find.byType(GoodShowTip), findsNWidgets(3));
    expect(tipText(tester, text.goodShowZapKeys), text.goodShowZapText);
    // « Mes chaînes », as kept by « Terminer ».
    expect(
      tipText(tester, text.goodShowNumberKeys),
      text.goodShowNumberTwo(13, 'BFMTV', 21, 'L’Équipe'),
    );
    expect(tipText(tester, text.goodShowSearchKeys), text.goodShowSearchText);
  });

  testWidgets('gives the numbers « Mes chaînes » keeps', (tester) async {
    mine.kept[aSubscription.id] = {'FR/TF1': 1, 'FR/Canal+': 26};
    await openOn(tester, goodShowPath);

    expect(
      tipText(tester, text.goodShowNumberKeys),
      text.goodShowNumberOne(1, 'TF1'),
    );
  });

  test('says how to type a number without « Mes chaînes »', () {
    expect(GoodShowPage.numberText(text, const []), text.goodShowNumberNone);
  });

  testWidgets('opens the TV guide, selected first', (tester) async {
    mine.kept[aSubscription.id] = {'FR/TF1': 1};
    final router = await openOn(tester, goodShowPath);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }

    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      MenuPage.live.path,
    );
    expect(find.byType(GuidePage), findsOneWidget);
    expect(player.opened, isEmpty);
  });

  testWidgets('opens the TV guide without « Mes chaînes »', (tester) async {
    final router = await openOn(tester, goodShowPath);

    await tester.tap(find.text(text.goodShowGuide));
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }

    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      MenuPage.live.path,
    );
  });

  testWidgets('goes back over the steps from the first', (tester) async {
    await openOn(tester, goodShowPath);

    await tester.tap(find.text(text.goodShowReview));
    await tester.pumpAndSettle();

    expect(find.byType(SortedPage), findsOneWidget);
  });

  testWidgets('goes back to « Mes chaînes »', (tester) async {
    await openOn(tester, goodShowPath);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.byType(MyChannelsPage), findsOneWidget);
  });
}

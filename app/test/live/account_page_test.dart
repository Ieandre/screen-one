import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/live_trouble.dart';
import 'package:screen_one/live/ui/account_page.dart';
import 'package:screen_one/navigation/empty_page.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/menu_shell.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/kept.dart';
import '../support/live.dart';

void main() {
  final text = lookupAppLocalizations(const Locale('en'));
  late FakeAccount account;

  setUp(() {
    account = FakeAccount()
      ..info = AccountInfo(
        status: AccountStatus.active,
        expiresAt: DateTime(2026, 12, 6),
      );
  });

  Future<void> open(WidgetTester tester) async {
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      account: account,
      overrides: [
        clockProvider.overrideWithValue(
          ManualClock(DateTime(2026, 12, 10, 21, 47)),
        ),
      ],
    );
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  String path(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Navigator).first))
          .routerDelegate
          .currentConfiguration
          .uri
          .path;

  bool selected(WidgetTester tester, String label) =>
      tester
          .widget<GlassButton>(find.widgetWithText(GlassButton, label))
          .selected ??
      false;

  testWidgets('a subscription stopped at the opening shows its screen', (
    tester,
  ) async {
    await open(tester);

    expect(find.byType(AccountPage), findsOneWidget);
    expect(find.text(text.troubleExpiredTitle), findsOneWidget);
    expect(find.text(text.accountWatched), findsOneWidget);
    expect(find.text(text.troubleAccountNote), findsOneWidget);
    expect(selected(tester, text.troubleCheckAgain), isTrue);
  });

  testWidgets('a subscription that works opens the app as usual', (
    tester,
  ) async {
    account.info = const AccountInfo(status: AccountStatus.active);
    await open(tester);

    expect(find.byType(AccountPage), findsNothing);
    expect(find.byType(EmptyPage), findsOneWidget);
    expect(account.asked, 1);
  });

  testWidgets('Back goes on to the app, to browse it', (tester) async {
    await open(tester);

    await press(tester, LogicalKeyboardKey.escape);

    expect(find.byType(AccountPage), findsNothing);
    expect(find.byType(MenuShell), findsOneWidget);
    expect(path(tester), MenuPage.home.path);
  });

  testWidgets('checks again when asked, and goes on once renewed', (
    tester,
  ) async {
    await open(tester);

    await press(tester, LogicalKeyboardKey.select);
    expect(find.text(text.troubleStillAccount('expired')), findsOneWidget);
    expect(account.asked, 2);

    account.info = AccountInfo(
      status: AccountStatus.active,
      expiresAt: DateTime(2027, 12, 6),
    );
    await press(tester, LogicalKeyboardKey.select);
    expect(find.byType(AccountPage), findsNothing);
    expect(path(tester), MenuPage.home.path);
  });

  testWidgets('goes from button to button, and opens the details', (
    tester,
  ) async {
    await open(tester);

    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(selected(tester, text.troubleChangeSubscription), isTrue);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(selected(tester, text.troubleDetails), isTrue);

    await press(tester, LogicalKeyboardKey.enter);
    expect(find.byType(TroubleDetails), findsOneWidget);
    expect(find.text(text.troubleDetailEnd), findsOneWidget);

    // Back closes them first.
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byType(TroubleDetails), findsNothing);
    expect(find.byType(AccountPage), findsOneWidget);

    await press(tester, LogicalKeyboardKey.enter);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(find.byType(TroubleDetails), findsNothing);

    await press(tester, LogicalKeyboardKey.arrowLeft);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(selected(tester, text.troubleCheckAgain), isTrue);
  });

  testWidgets('a click selects a button, a second one presses it', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester);

    await tester.tap(find.text(text.troubleChangeSubscription));
    await tester.pumpAndSettle();
    expect(selected(tester, text.troubleChangeSubscription), isTrue);
    expect(find.byType(AccountPage), findsOneWidget);

    await tester.tap(find.text(text.troubleChangeSubscription));
    await tester.pumpAndSettle();
    expect(path(tester), MenuPage.settings.path);
  });

  testWidgets('says why for each problem', (tester) async {
    account
      ..info = const AccountInfo(status: AccountStatus.active)
      ..failure = const SourceFailure.invalidCredentials();
    await open(tester);

    expect(find.text(text.troubleRefusedTitle), findsOneWidget);
    expect(path(tester), accountPath);
  });

  test('a trouble of the account waits an hour before checking again', () {
    expect(AccountTrouble.checkEvery, const Duration(hours: 1));
  });
}

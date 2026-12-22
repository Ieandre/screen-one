import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/first_launch/data/subscription_entry.dart';
import 'package:screen_one/first_launch/state/phone_pairing.dart';
import 'package:screen_one/first_launch/ui/add_subscription_page.dart';
import 'package:screen_one/first_launch/ui/check_page.dart';
import 'package:screen_one/first_launch/ui/import_page.dart';
import 'package:screen_one/first_launch/ui/remote_entry_page.dart';
import 'package:screen_one/first_launch/ui/welcome_page.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/checking.dart';
import '../support/importing.dart';
import '../support/kept.dart';

const _credentials = EnteredCredentials(
  server: 'tv.example.net:8080',
  username: 'alice',
  password: 's3cret',
);

void main() {
  // The language of the tests: English.
  final text = lookupAppLocalizations(const Locale('en'));
  late FakeChecker checker;
  late MemoryVault vault;
  late FakeImporter importer;

  setUp(() {
    checker = FakeChecker();
    vault = MemoryVault();
    importer = FakeImporter();
  });

  /// Opens the app on « Vérification » of [entry], each line ticking after
  /// [pace].
  Future<void> openCheck(
    WidgetTester tester,
    SubscriptionEntry entry, {
    Duration pace = Duration.zero,
  }) async {
    await openApp(
      tester,
      vault,
      importer: importer,
      overrides: [
        ...checking(checker, pace: pace),
        phoneFormOpenerProvider.overrideWithValue((_) async => null),
      ],
    );
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(WelcomePage)))
        .go(checkPath, extra: entry);
    await tester.pump();
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  String title(WidgetTester tester) =>
      tester.widget<CheckLayout>(find.byType(CheckLayout)).title;

  List<(String, String?, CheckLineState)> lines(WidgetTester tester) => [
    for (final line in tester.widgetList<CheckLine>(find.byType(CheckLine)))
      (line.title, line.detail, line.state),
  ];

  bool selected(WidgetTester tester, String label) =>
      Focus.of(tester.element(find.text(label))).hasFocus;

  const waiting = CheckLineState.waiting;
  const running = CheckLineState.running;
  const done = CheckLineState.done;
  const failed = CheckLineState.failed;

  testWidgets('ticks the lines one after the other', (tester) async {
    await openCheck(tester, _credentials, pace: ScreenOneMotion.checkStep);

    expect(title(tester), text.checkTitle);
    expect(lines(tester), [
      (text.checkServer, null, running),
      (text.checkCredentials, null, waiting),
      (text.checkExpiry, null, waiting),
      (text.checkScreens, null, waiting),
      (text.checkContent, null, waiting),
    ]);
    // « Importer le catalogue » waits, selected.
    expect(tester.widget<NotReady>(find.byType(NotReady)).ready, isFalse);
    expect(selected(tester, text.checkImport), isTrue);

    await tester.pump(ScreenOneMotion.checkStep);
    expect(lines(tester).first, (
      text.checkServerDone,
      'tv.example.net:8080',
      done,
    ));
    expect(lines(tester)[1].$3, running);

    await tester.pumpAndSettle();
    expect(title(tester), text.checkRecognized);
    expect(lines(tester), [
      (text.checkServerDone, 'tv.example.net:8080', done),
      (text.checkCredentialsDone, null, done),
      (
        text.checkActiveUntil(DateTime(2027, 3, 14)),
        text.checkDaysLeft(97),
        done,
      ),
      (text.checkOneScreen, text.checkOneScreenDetail, done),
      (
        text.checkContentFound('live_movies_series'),
        text.checkGuideIncluded,
        done,
      ),
    ]);
    expect(lines(tester)[2].$1, 'Active until March 14, 2027');
    expect(tester.widget<NotReady>(find.byType(NotReady)).ready, isTrue);
    expect(selected(tester, text.checkImport), isTrue);
  });

  testWidgets('says « http:// » was added to the address', (tester) async {
    await openCheck(tester, _credentials);

    expect(find.text(text.checkAddedScheme), findsOneWidget);
    expect(
      tester.widget<NotificationToast>(find.byType(NotificationToast)).visible,
      isTrue,
    );

    await tester.pump(ScreenOneMotion.notification);
    await tester.pumpAndSettle();
    expect(
      tester.widget<NotificationToast>(find.byType(NotificationToast)).visible,
      isFalse,
    );
  });

  testWidgets('says the credentials were found in the link', (tester) async {
    await openCheck(
      tester,
      const EnteredLink(
        playlist:
            'http://tv.example.net/get.php?username=alice&password=s3cret',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(text.checkFromLink), findsOneWidget);
    expect(lines(tester), hasLength(5));
  });

  testWidgets('checks a playlist, and says it is not enough yet', (
    tester,
  ) async {
    await openCheck(
      tester,
      const EnteredLink(playlist: 'https://lists.example.org/fr.m3u'),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NotificationToast), findsNothing);
    expect(title(tester), text.checkPlaylistTitle);
    expect(lines(tester), [
      (text.checkLinkDone, 'lists.example.org', done),
      (text.checkListDone, null, done),
      (text.checkGuide, text.checkGuideMissing, done),
      (text.checkLimits, text.checkLimitsDetail, done),
      (
        text.checkPlaylistImport,
        text.checkPlaylistImportDetail,
        CheckLineState.failed,
      ),
    ]);
  });

  testWidgets('asks to wait for the end of the check', (tester) async {
    final answer = Completer<AccountInfo>();
    checker.answerAccount = () => answer.future;
    await openCheck(tester, _credentials);
    // The dot of the line being checked breathes: no settling.
    await tester.pump(ScreenOneMotion.notification);
    await tester.pump(ScreenOneMotion.fade);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(find.text(text.checkWait), findsOneWidget);
    expect(vault.kept, isEmpty);
    answer.complete(anAccount);
    await tester.pumpAndSettle();
  });

  testWidgets('keeps the subscription, and imports its catalog', (
    tester,
  ) async {
    await openCheck(tester, _credentials);
    await tester.pumpAndSettle();

    await press(tester, LogicalKeyboardKey.enter);

    final kept = vault.kept.single as XtreamSubscription;
    expect(kept.source.username, 'alice');
    expect(importer.runs.single.$1, kept);
    expect(find.byType(CheckPage), findsNothing);
    expect(find.byType(ImportPage), findsOneWidget);
    // Closed from here on, the app opens on the setup again.
    final settings = ProviderScope.containerOf(
      tester.element(find.byType(ImportPage)),
    ).read(appSettingsProvider).value;
    expect(settings?.setups, {kept.id: SetupStep.profiles});
  });

  testWidgets('does not keep a playlist: the entry is edited instead', (
    tester,
  ) async {
    await openCheck(
      tester,
      const EnteredLink(playlist: 'https://lists.example.org/fr.m3u'),
    );
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    // The caret of the entry blinks: no settling.
    await tester.pump();
    await tester.pump(ScreenOneMotion.menuSlide);

    expect(vault.kept, isEmpty);
    expect(importer.runs, isEmpty);
    expect(find.byType(RemoteEntryPage), findsOneWidget);
  });

  testWidgets('says when the subscription could not be kept', (tester) async {
    vault.writeFailure = const VaultFailure.unwritable();
    await openCheck(tester, _credentials);
    await tester.pumpAndSettle();

    await press(tester, LogicalKeyboardKey.enter);

    expect(find.text(text.checkNotKept), findsOneWidget);
    expect(find.byType(CheckPage), findsOneWidget);
  });

  testWidgets('says why it failed, and checks again', (tester) async {
    checker.answerAccount = () =>
        throw const SourceFailure.invalidCredentials();
    await openCheck(tester, _credentials);
    await tester.pumpAndSettle();

    expect(title(tester), text.checkNotRecognized);
    expect(lines(tester).take(2), [
      (text.checkServerDone, 'tv.example.net:8080', done),
      (text.checkCredentialsFailed, text.checkCredentialsFailedDetail, failed),
    ]);
    expect(selected(tester, text.checkRetry), isTrue);

    checker.answerAccount = () => anAccount;
    await press(tester, LogicalKeyboardKey.enter);

    expect(checker.asked, hasLength(2));
    expect(title(tester), text.checkRecognized);
    expect(selected(tester, text.checkImport), isTrue);
  });

  testWidgets('says when the subscription has ended', (tester) async {
    checker.answerAccount = () => throw SourceFailure.subscriptionExpired(
      endedAt: DateTime(2026, 11, 30),
    );
    await openCheck(tester, _credentials);
    await tester.pumpAndSettle();

    expect(lines(tester)[2], (
      'Ended on November 30, 2026',
      text.checkExpiredDetail,
      failed,
    ));
  });

  testWidgets('says when the server does not answer', (tester) async {
    checker.answerAccount = () => throw const SourceFailure.serverUnreachable();
    await openCheck(tester, _credentials);
    await tester.pumpAndSettle();

    expect(lines(tester).first, (
      text.checkServerFailed,
      text.checkServerFailedDetail,
      failed,
    ));
  });

  testWidgets('« Modifier » gives what was received to edit', (tester) async {
    await openCheck(tester, _credentials);
    await tester.pumpAndSettle();

    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(selected(tester, text.checkEdit), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump(ScreenOneMotion.menuSlide);

    expect(
      tester.widget<RemoteEntryPage>(find.byType(RemoteEntryPage)).start,
      _credentials,
    );
    expect(find.text('tv.example.net:8080'), findsOneWidget);
    expect(find.byType(CheckPage), findsNothing);
  });

  testWidgets('Back goes to the QR code too, even while checking', (
    tester,
  ) async {
    final answer = Completer<AccountInfo>();
    checker.answerAccount = () => answer.future;
    await openCheck(tester, _credentials);

    await press(tester, LogicalKeyboardKey.escape);

    expect(find.byType(AddSubscriptionPage), findsOneWidget);
    answer.complete(anAccount);
    await tester.pumpAndSettle();
  });

  testWidgets("the remote's Back key goes to the QR code", (tester) async {
    await openCheck(tester, _credentials);
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(AddSubscriptionPage), findsOneWidget);
  });

  testWidgets('says what is missing, without asking anything', (tester) async {
    await openCheck(
      tester,
      const EnteredCredentials(server: '', username: 'a', password: 'b'),
    );
    await tester.pumpAndSettle();

    expect(title(tester), text.entryMissingServer);
    expect(find.byType(CheckLine), findsNothing);
    expect(checker.asked, isEmpty);
    expect(selected(tester, text.checkEdit), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump(ScreenOneMotion.menuSlide);
    expect(find.byType(RemoteEntryPage), findsOneWidget);
  });
}

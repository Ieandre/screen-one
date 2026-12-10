import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/first_launch/data/phone_form.dart';
import 'package:screen_one/first_launch/state/phone_pairing.dart';
import 'package:screen_one/first_launch/ui/add_subscription_page.dart';
import 'package:screen_one/first_launch/ui/welcome_page.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/kept.dart';

void main() {
  final french = lookupAppLocalizations(const Locale('fr'));
  final english = lookupAppLocalizations(const Locale('en'));
  final waiting = Pairing(
    address: Uri.parse('http://192.168.1.23:8642'),
    link: Uri.parse('http://192.168.1.23:8642/?code=4821'),
    code: '4821',
  );

  /// What « Vérification » was given, in place of the screen.
  Object? checked;

  /// Shows the screen, on the board, with the pairing [shown].
  Future<void> showPage(
    WidgetTester tester,
    AsyncValue<Pairing?> shown, {
    Locale locale = const Locale('fr'),
    bool retry = true,
  }) async {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: retry ? null : (_, _) => null,
        overrides: [
          phonePairingProvider.overrideWithBuild(
            (ref, notifier) => switch (shown) {
              AsyncData(:final value) => Future.syncValue(value),
              AsyncError(:final error) => Future.error(error),
              _ => Completer<Pairing?>().future,
            },
          ),
        ],
        child: WidgetsApp.router(
          color: ScreenOneColors.background,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          textStyle: ScreenOneText.body,
          routerConfig: GoRouter(
            initialLocation: addSubscriptionPath,
            routes: [
              GoRoute(
                path: addSubscriptionPath,
                builder: (context, state) => const AddSubscriptionPage(),
              ),
              GoRoute(
                path: remoteEntryPath,
                builder: (context, state) =>
                    const SizedBox.expand(key: Key('remote')),
              ),
              GoRoute(
                path: checkPath,
                builder: (context, state) {
                  checked = state.extra;
                  return const SizedBox.expand();
                },
              ),
            ],
          ),
        ),
      ),
    );
    // What was received rises into its line; the dot keeps breathing.
    checked = null;
    await tester.pump();
    await tester.pump(ScreenOneMotion.received);
  }

  String status(WidgetTester tester) =>
      tester.widget<PhoneStatus>(find.byType(PhoneStatus)).label;

  testWidgets('shows the QR code, the address and the code', (tester) async {
    await showPage(tester, AsyncData(waiting));

    expect(find.text(french.addTitle), findsOneWidget);
    expect(find.text(french.addLead), findsOneWidget);
    expect(
      tester.widget<QrPlate>(find.byType(QrPlate)).data,
      'http://192.168.1.23:8642/?code=4821',
    );
    expect(find.text('192.168.1.23:8642'), findsOneWidget);
    expect(find.text('4821'), findsOneWidget);
    expect(status(tester), french.addWaiting);
    expect(find.text(french.addPrivacy), findsOneWidget);
  });

  testWidgets('waits for the credentials, a dash for each field', (
    tester,
  ) async {
    await showPage(tester, AsyncData(waiting));

    for (final field in [
      french.phoneServer,
      french.phoneUsername,
      french.phonePassword,
    ]) {
      expect(find.text(field), findsOneWidget);
    }
    expect(find.text('—'), findsNWidgets(3));
  });

  testWidgets('says when the phone is connected', (tester) async {
    await showPage(
      tester,
      AsyncData(waiting.copyWith(progress: PhoneProgress.connected)),
    );

    expect(status(tester), french.addConnected);
    expect(
      tester.widget<PhoneStatus>(find.byType(PhoneStatus)).connected,
      isTrue,
    );
  });

  testWidgets('shows the credentials received, the password hidden', (
    tester,
  ) async {
    await showPage(
      tester,
      AsyncData(
        waiting.copyWith(
          progress: PhoneProgress.received,
          entry: const EnteredCredentials(
            server: 'http://tv.example.net:8080',
            username: 'alice',
            password: 's3cret',
          ),
        ),
      ),
    );

    expect(status(tester), french.addReceived);
    expect(tester.widget<PhoneStatus>(find.byType(PhoneStatus)).done, isTrue);
    expect(find.text('http://tv.example.net:8080'), findsOneWidget);
    expect(find.text('alice'), findsOneWidget);
    expect(find.textContaining('s3cret'), findsNothing);
    expect(find.text('—'), findsNothing);
  });

  testWidgets('checks what was received, once shown for a moment', (
    tester,
  ) async {
    const entry = EnteredCredentials(
      server: 'tv.example.net:8080',
      username: 'alice',
      password: 's3cret',
    );
    await showPage(
      tester,
      AsyncData(
        waiting.copyWith(progress: PhoneProgress.received, entry: entry),
      ),
    );
    expect(checked, isNull);

    await tester.pump(ScreenOneMotion.receivedPause);
    await tester.pump();

    expect(checked, entry);
    expect(find.byType(AddSubscriptionPage), findsNothing);
  });

  testWidgets('shows a playlist link received, and its guide', (tester) async {
    await showPage(
      tester,
      AsyncData(
        waiting.copyWith(
          progress: PhoneProgress.received,
          entry: const EnteredLink(playlist: 'http://tv.example.net/get.php'),
        ),
      ),
    );

    expect(find.text(french.phonePlaylist), findsOneWidget);
    expect(find.text('http://tv.example.net/get.php'), findsOneWidget);
    expect(find.text(french.phoneGuide), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(find.text(french.phoneServer), findsNothing);
  });

  testWidgets('shows only its title while the form opens', (tester) async {
    await showPage(tester, const AsyncLoading());

    expect(find.text(french.addTitle), findsOneWidget);
    expect(find.text(french.addLead), findsOneWidget);
    expect(find.byType(QrPlate), findsNothing);
    expect(find.byType(ReceivedColumn), findsNothing);
  });

  testWidgets('asks for the Wi-Fi when the TV has no home network', (
    tester,
  ) async {
    await showPage(tester, const AsyncData(null));

    expect(find.text(french.addNoNetwork), findsOneWidget);
    expect(find.byType(QrPlate), findsNothing);
  });

  testWidgets('asks for the Wi-Fi when the network cannot be read', (
    tester,
  ) async {
    await showPage(
      tester,
      const AsyncError(OSError('no network'), StackTrace.empty),
      retry: false,
    );

    expect(find.text(french.addNoNetwork), findsOneWidget);
    expect(find.byType(QrPlate), findsNothing);
  });

  testWidgets('asks for the Wi-Fi while it reads the network again', (
    tester,
  ) async {
    await showPage(
      tester,
      const AsyncError(OSError('no network'), StackTrace.empty),
    );

    expect(find.text(french.addNoNetwork), findsOneWidget);
    expect(find.text(french.addLead), findsNothing);
    // Leaving the screen stops reading it again.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('speaks the language of the app', (tester) async {
    await showPage(tester, AsyncData(waiting), locale: const Locale('en'));

    expect(find.text(english.addTitle), findsOneWidget);
    expect(status(tester), english.addWaiting);
    expect(find.text(english.phoneServer), findsOneWidget);
  });

  testWidgets('offers to type with the remote, selected', (tester) async {
    await showPage(tester, AsyncData(waiting));

    expect(
      Focus.of(tester.element(find.text(french.addRemote))).hasFocus,
      isTrue,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump(ScreenOneMotion.menuSlide);
    expect(find.byKey(const Key('remote')), findsOneWidget);
  });

  testWidgets('offers to type with the remote without a network', (
    tester,
  ) async {
    await showPage(tester, const AsyncData(null));

    expect(find.text(french.addRemote), findsOneWidget);
  });

  testWidgets('opens from « Bienvenue », and goes back to it', (tester) async {
    await openApp(
      tester,
      MemoryVault(),
      overrides: [phoneFormOpenerProvider.overrideWithValue((_) async => null)],
    );
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    // The language of the tests: English.
    expect(find.byType(AddSubscriptionPage), findsOneWidget);
    expect(find.text(english.addNoNetwork), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(WelcomePage), findsOneWidget);
  });
}

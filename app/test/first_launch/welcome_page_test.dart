import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/first_launch/state/phone_pairing.dart';
import 'package:screen_one/first_launch/state/start_screen.dart';
import 'package:screen_one/first_launch/ui/add_subscription_page.dart';
import 'package:screen_one/first_launch/ui/welcome_page.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/kept.dart';
import '../support/profiles.dart';
import '../support/settings.dart';

void main() {
  final english = lookupAppLocalizations(const Locale('en'));
  final french = lookupAppLocalizations(const Locale('fr'));

  group('where the app opens', () {
    ProviderContainer containerWith(
      SubscriptionVault vault, {
      MemoryProfiles? profiles,
    }) => ProviderContainer.test(
      overrides: [
        ...settingsOverrides(),
        subscriptionVaultProvider.overrideWithValue(vault),
        ...profiled(profiles: profiles),
      ],
    );

    test('on « Bienvenue », with no subscription kept', () async {
      final container = containerWith(MemoryVault());

      expect(
        await container.read(startScreenProvider.future),
        StartScreen.welcome,
      );
    });

    test('on Home, once a subscription is kept', () async {
      final container = containerWith(MemoryVault([aSubscription]));

      expect(
        await container.read(startScreenProvider.future),
        StartScreen.home,
      );
    });

    test('on « Qui regarde ? », from two profiles', () async {
      final container = containerWith(
        MemoryVault([aSubscription]),
        profiles: MemoryProfiles([camille, sam]),
      );

      expect(
        await container.read(startScreenProvider.future),
        StartScreen.whoIsWatching,
      );
    });

    test(
      'on « Bienvenue », the vault emptied, when it cannot be read',
      () async {
        final vault = MemoryVault([aSubscription])
          ..readFailure = const VaultFailure.unreadable();
        final container = containerWith(vault);

        expect(
          await container.read(startScreenProvider.future),
          StartScreen.welcome,
        );
        expect(vault.clears, 1);
        expect(vault.kept, isEmpty);
      },
    );

    test('on « Bienvenue », even when the vault cannot be emptied', () async {
      final vault = MemoryVault([aSubscription])
        ..readFailure = const VaultFailure.unreadable()
        ..writeFailure = const VaultFailure.unwritable();
      final container = containerWith(vault);

      expect(
        await container.read(startScreenProvider.future),
        StartScreen.welcome,
      );
    });
  });

  group('« Bienvenue »', () {
    /// How many times the app asked to be closed.
    var exits = 0;

    Future<void> open(WidgetTester tester, SubscriptionVault vault) async {
      exits = 0;
      final messenger = tester.binding.defaultBinaryMessenger
        ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'SystemNavigator.pop') exits++;
          return null;
        });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await openApp(
        tester,
        vault,
        overrides: [
          phoneFormOpenerProvider.overrideWithValue((_) async => null),
        ],
      );
      await tester.pumpAndSettle();
    }

    Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    testWidgets('opens first, « Commencer » selected', (tester) async {
      await open(tester, MemoryVault());

      // The language of the tests: English.
      expect(find.byType(WelcomePage), findsOneWidget);
      expect(
        tester.widget<ScreenOneLogo>(find.byType(ScreenOneLogo)).name,
        english.appTitle,
      );
      expect(find.text(english.welcomeLegal), findsOneWidget);
      expect(
        Focus.of(tester.element(find.text(english.welcomeStart))).hasFocus,
        isTrue,
      );
    });

    testWidgets('waits on an empty screen while the vault is read', (
      tester,
    ) async {
      final reading = _SlowVault();
      await openApp(tester, reading);
      await tester.pump();

      expect(find.byType(WelcomePage), findsNothing);
      expect(find.byType(MenuLayout), findsNothing);

      reading.done.complete([]);
      await tester.pumpAndSettle();
      expect(find.byType(WelcomePage), findsOneWidget);
    });

    testWidgets('opens when the vault can no longer be read', (tester) async {
      final vault = MemoryVault([aSubscription])
        ..readFailure = const VaultFailure.unreadable();
      await open(tester, vault);

      expect(find.byType(WelcomePage), findsOneWidget);
      expect(vault.clears, 1);
    });

    testWidgets('changes the language at once', (tester) async {
      await open(tester, MemoryVault());

      // « J'ai déjà un compte » is in between.
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(
        Focus.of(tester.element(find.text(english.languageName))).hasFocus,
        isTrue,
      );
      await press(tester, LogicalKeyboardKey.enter);

      expect(find.text(french.welcomeStart), findsOneWidget);
      expect(find.text(french.welcomeLegal), findsOneWidget);
      expect(find.text(french.languageName), findsOneWidget);

      await press(tester, LogicalKeyboardKey.enter);
      expect(find.text(english.welcomeStart), findsOneWidget);
    });

    testWidgets('« Commencer » leads to the QR code, in the language chosen', (
      tester,
    ) async {
      await open(tester, MemoryVault());
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.enter);
      await press(tester, LogicalKeyboardKey.arrowLeft);
      await press(tester, LogicalKeyboardKey.arrowLeft);

      await press(tester, LogicalKeyboardKey.enter);

      expect(find.byType(AddSubscriptionPage), findsOneWidget);
      expect(find.text(french.addTitle), findsOneWidget);
      expect(
        tester.widget<ScreenOneLogo>(find.byType(ScreenOneLogo)).name,
        french.appTitle,
      );
    });

    testWidgets('Back leaves the app', (tester) async {
      await open(tester, MemoryVault());

      await press(tester, LogicalKeyboardKey.escape);

      expect(exits, 1);
    });

    testWidgets('Back from the QR code comes back to it', (tester) async {
      await open(tester, MemoryVault());
      await press(tester, LogicalKeyboardKey.enter);

      await press(tester, LogicalKeyboardKey.backspace);

      expect(find.byType(WelcomePage), findsOneWidget);
      expect(exits, 0);
    });
  });
}

/// A vault that answers when told.
final class _SlowVault implements SubscriptionVault {
  final done = Completer<List<Subscription>>();

  @override
  Future<List<Subscription>> read() => done.future;

  @override
  Future<void> keep(Subscription subscription) async {}

  @override
  Future<void> forget(SourceId id) async {}

  @override
  Future<void> clear() async {}
}

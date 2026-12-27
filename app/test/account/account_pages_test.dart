import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/account/state/account_phone.dart';
import 'package:screen_one/account/state/device_account.dart';
import 'package:screen_one/account/ui/account_entry_page.dart';
import 'package:screen_one/account/ui/account_pairing_page.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_launch/ui/import_page.dart';
import 'package:screen_one/first_launch/ui/remote_entry_page.dart';
import 'package:screen_one/first_launch/ui/welcome_page.dart';
import 'package:screen_one/first_sorting/ui/last_step_page.dart';
import 'package:screen_one/home/ui/home_page.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/profiles/ui/profiles_page.dart';
import 'package:screen_one/profiles/ui/who_is_watching_page.dart';
import 'package:screen_one/settings/ui/settings_page.dart';
import 'package:screen_one_account/screen_one_account.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/account.dart';
import '../support/importing.dart';
import '../support/kept.dart';
import '../support/profiles.dart';
import '../support/settings.dart';
import '../support/sorting.dart';

void main() {
  // The language of the tests: English.
  final text = lookupAppLocalizations(const Locale('en'));
  final onComputer = TargetPlatformVariant.only(TargetPlatform.macOS);

  late MemorySessionVault sessions;
  late FakeAccountService service;
  late MemorySettings settings;
  late MemoryVault vault;
  late MemoryProfiles profiles;
  late MemoryCountryChoices countries;
  late FakeImporter importer;

  setUp(() {
    sessions = MemorySessionVault();
    service = FakeAccountService();
    settings = MemorySettings();
    vault = MemoryVault();
    profiles = MemoryProfiles([]);
    countries = MemoryCountryChoices();
    importer = FakeImporter();
  });

  /// Lets the screens move: a caret, or a dot that waits, never settles.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(ScreenOneMotion.menuSlide);
    }
  }

  Future<void> open(
    WidgetTester tester, {
    MenuPage opening = MenuPage.home,
  }) async {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openApp(
      tester,
      vault,
      opening: opening,
      settings: settings,
      profiles: profiles,
      importer: importer,
      signedIn: accountOverrides(vault: sessions, service: service),
      overrides: [
        countryChoiceRepositoryProvider.overrideWith((ref) => countries),
        myChannelsRepositoryProvider.overrideWith((ref) => MemoryMyChannels()),
        channelRepositoryProvider.overrideWith((ref) => aSorting()),
      ],
    );
    await settle(tester);
  }

  Future<void> press(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    int times = 1,
  }) async {
    for (var i = 0; i < times; i++) {
      await tester.sendKeyEvent(key);
      await settle(tester);
    }
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last);
    await settle(tester);
  }

  /// The phone signs the TV in, and the TV looks.
  Future<void> phoneSignsIn(WidgetTester tester) async {
    service.left = camilleSession;
    // Step by step: what is said then goes away.
    while (!service.asked.contains('paired')) {
      await tester.pump(ScreenOneMotion.menuSlide);
    }
    await tester.pump();
    await tester.pump(ScreenOneMotion.menuSlide);
    await tester.pump(ScreenOneMotion.menuSlide);
  }

  /// What the account holds: [aSubscription].
  void accountHasSubscription() {
    final merged = MergedSubscriptions.of(here: [aSubscription], there: null);
    service.account = AccountState(
      version: '1',
      revisions: const {},
      sources: merged.sources,
      secrets: merged.secrets,
    );
  }

  String? said(WidgetTester tester) => tester
      .widgetList<NotificationToast>(find.byType(NotificationToast))
      .where((it) => it.visible)
      .firstOrNull
      ?.message;

  String status(WidgetTester tester) =>
      tester.widget<PhoneStatus>(find.byType(PhoneStatus)).label;

  /// Closes what still waits: the timers of the exchanges.
  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox.shrink());

  group('« Bienvenue », on a TV', () {
    Future<void> openPairing(WidgetTester tester) async {
      await open(tester);
      expect(find.byType(WelcomePage), findsOneWidget);
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.enter);
      expect(find.byType(AccountPairingPage), findsOneWidget);
    }

    testWidgets('« J’ai déjà un compte » shows a code for the phone', (
      tester,
    ) async {
      await openPairing(tester);

      expect(find.text(text.accountSignInTitle), findsOneWidget);
      expect(find.byType(QrPlate), findsOneWidget);
      expect(find.text('4821'), findsOneWidget);
      expect(status(tester), text.accountWaiting);

      await press(tester, LogicalKeyboardKey.enter);
      expect(find.byType(WelcomePage), findsOneWidget);
      await close(tester);
    });

    testWidgets('the phone signs in: the import, then « Qui regarde ? »', (
      tester,
    ) async {
      accountHasSubscription();
      profiles = MemoryProfiles([camille, sam]);
      countries.kept[aSubscription.id] = {'FR'};
      await openPairing(tester);

      await phoneSignsIn(tester);

      expect(sessions.session, camilleSession);
      expect(vault.kept, [aSubscription]);
      expect(find.byType(ImportPage), findsOneWidget);
      expect(importer.runs, hasLength(1));

      await press(tester, LogicalKeyboardKey.enter);
      expect(find.byType(WhoIsWatchingPage), findsOneWidget);
      await close(tester);
    });

    testWidgets('an account without its channels sorted goes on with them', (
      tester,
    ) async {
      accountHasSubscription();
      profiles = MemoryProfiles([camille]);
      await openPairing(tester);

      await phoneSignsIn(tester);
      expect(find.byType(ImportPage), findsOneWidget);
      await press(tester, LogicalKeyboardKey.enter);

      expect(find.byType(LastStepPage), findsOneWidget);
      await close(tester);
    });

    testWidgets('an account without a profile makes the first one', (
      tester,
    ) async {
      accountHasSubscription();
      await openPairing(tester);

      await phoneSignsIn(tester);
      await press(tester, LogicalKeyboardKey.enter);

      expect(find.byType(ProfilesPage), findsOneWidget);
      await close(tester);
    });

    testWidgets('after a forgotten password, the subscription is asked again', (
      tester,
    ) async {
      service.account = const AccountState(
        version: '1',
        revisions: {},
        sources: ['lost-one'],
      );
      await openPairing(tester);

      await phoneSignsIn(tester);

      expect(find.text(text.accountAddAgainTitle), findsOneWidget);
      expect(find.text(text.accountAddAgainLead), findsOneWidget);
      await close(tester);
    });

    testWidgets('without a connection, it says so, then goes on', (
      tester,
    ) async {
      await openPairing(tester);
      service.failure = const AccountFailure.unreachable();
      await tester.pump(AccountPhone.lookEvery);
      await settle(tester);
      expect(status(tester), text.accountOffline);

      service.failure = null;
      await tester.pump(AccountPhone.lookEvery);
      await settle(tester);
      expect(status(tester), text.accountWaiting);
      await close(tester);
    });

    testWidgets('signed in but not received: « Réessayer » is selected', (
      tester,
    ) async {
      accountHasSubscription();
      profiles = MemoryProfiles([camille]);
      await openPairing(tester);
      service.readFailure = const AccountFailure.unreachable();
      await phoneSignsIn(tester);
      expect(said(tester), text.accountUnreachable);

      service.readFailure = null;
      await press(tester, LogicalKeyboardKey.enter);

      expect(find.byType(ImportPage), findsOneWidget);
      await close(tester);
    });

    testWidgets('a code nobody read ends, and another is shown', (
      tester,
    ) async {
      await openPairing(tester);
      service.asked.clear();

      for (var i = 0; i <= 150; i++) {
        await tester.pump(AccountPhone.lookEvery);
      }
      await settle(tester);
      expect(status(tester), text.accountExpired);
      expect(find.byType(QrPlate), findsNothing);

      await press(tester, LogicalKeyboardKey.enter);
      expect(service.asked, ['pair']);
      expect(find.byType(QrPlate), findsOneWidget);
      await close(tester);
    });
  });

  group('on a computer', () {
    Future<void> openEntry(
      WidgetTester tester, {
      AccountFrom from = AccountFrom.welcome,
      bool create = false,
    }) async {
      await open(tester);
      GoRouter.of(tester.element(find.byType(WelcomePage)))
          .go(accountLocation(from, create: create));
      await settle(tester);
      expect(find.byType(AccountEntryPage), findsOneWidget);
    }

    /// Types [email] and [password], as a keyboard does.
    Future<void> type(
      WidgetTester tester,
      String email,
      String password,
    ) async {
      final fields = find.byType(EditableText);
      await tester.enterText(fields.at(0), email);
      await tester.enterText(fields.at(1), password);
      await tester.pump();
    }

    testWidgets('the account is typed: the import comes next', (tester) async {
      accountHasSubscription();
      profiles = MemoryProfiles([camille]);
      await openEntry(tester);

      await type(tester, 'camille@example.com', 'un mot de passe');
      await tap(tester, text.accountSignInTab);

      expect(find.byType(ImportPage), findsOneWidget);
      await close(tester);
    }, variant: onComputer);

    testWidgets('says what is missing, or wrong', (tester) async {
      await openEntry(tester);

      await tap(tester, text.accountSignInTab);
      expect(said(tester), text.accountEmailMissing);
      await type(tester, 'camille@example.com', '');
      await tap(tester, text.accountSignInTab);
      expect(said(tester), text.accountPasswordMissing);
      await type(tester, 'camille@example.com', 'un autre');
      await tap(tester, text.accountSignInTab);
      expect(said(tester), text.accountWrong);
      expect(sessions.session, isNull);
      await close(tester);
    }, variant: onComputer);

    testWidgets('a password chosen is long enough', (tester) async {
      await openEntry(tester, create: true);

      await type(tester, 'camille@example.com', 'court');
      await tap(tester, text.accountCreate);
      expect(said(tester), text.accountPasswordShort(accountPasswordMinLength));
      expect(service.asked, isEmpty);
      await close(tester);
    }, variant: onComputer);

    testWidgets('a forgotten password is chosen again from an email', (
      tester,
    ) async {
      await openEntry(tester);

      await tap(tester, text.accountForgotten);
      expect(said(tester), text.accountEmailMissing);
      await type(tester, 'camille@example.com', '');
      await tap(tester, text.accountForgotten);

      expect(said(tester), text.accountLinkSent('camille@example.com'));
      expect(service.asked, ['link camille@example.com en']);
      await close(tester);
    }, variant: onComputer);

    testWidgets('the subscription lost is typed again', (tester) async {
      service.account = const AccountState(
        version: '1',
        revisions: {},
        sources: ['lost-one'],
      );
      await openEntry(tester);

      await type(tester, 'camille@example.com', 'un mot de passe');
      await tap(tester, text.accountSignInTab);

      expect(find.byType(RemoteEntryPage), findsOneWidget);
      expect(find.text(text.accountAddAgainTitle), findsOneWidget);
      await close(tester);
    }, variant: onComputer);
  });

  group('« Compte », in the settings', () {
    setUp(() {
      vault = MemoryVault([aSubscription]);
      profiles = MemoryProfiles([camille]);
    });

    List<String> rows(WidgetTester tester) => [
      for (final row in tester.widgetList<SettingRow>(find.byType(SettingRow)))
        row.label,
    ];

    SidePanel panel(WidgetTester tester) =>
        tester.widget<SidePanel>(find.byType(SidePanel));

    String? selectedChoice(WidgetTester tester) => tester
        .widgetList<PanelChoice>(find.byType(PanelChoice))
        .where((it) => it.selected ?? false)
        .firstOrNull
        ?.label;

    Future<void> openAccount(WidgetTester tester) async {
      await open(tester, opening: MenuPage.settings);
      expect(find.byType(SettingsPage), findsOneWidget);
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.arrowRight);
    }

    testWidgets('without one, creates it with the phone, then comes back', (
      tester,
    ) async {
      await openAccount(tester);
      expect(rows(tester), [text.accountCreateTab, text.accountSignInTab]);
      expect(find.text(text.settingsAccountNone), findsOneWidget);

      await press(tester, LogicalKeyboardKey.enter);
      expect(find.text(text.accountCreateTitle), findsOneWidget);
      await phoneSignsIn(tester);

      expect(find.byType(SettingsPage), findsOneWidget);
      expect(said(tester), text.accountConnected);
      expect(find.text('camille@example.com'), findsOneWidget);
      expect(service.account.sources, [aSubscription.id.value]);
      await close(tester);
    });

    testWidgets('signs out after asking, on « Annuler »', (tester) async {
      sessions.session = camilleSession;
      await openAccount(tester);
      expect(rows(tester), [
        text.settingsAccountPassword,
        text.settingsAccountSignOut,
        text.settingsAccountDelete,
      ]);

      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.enter);
      expect(panel(tester).title, text.settingsAccountSignOutTitle);
      expect(selectedChoice(tester), text.settingsCancel);
      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.enter);

      expect(find.byType(WelcomePage), findsOneWidget);
      expect(find.text(text.welcomeAccount), findsOneWidget);
      expect(vault.kept, isEmpty);
      await close(tester);
    });

    testWidgets('does not sign out without a connection, and says so', (
      tester,
    ) async {
      sessions.session = camilleSession;
      service.failure = const AccountFailure.unreachable();
      await openAccount(tester);

      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.enter);
      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.enter);

      expect(find.byType(SettingsPage), findsOneWidget);
      expect(said(tester), text.accountUnreachable);
      expect(vault.kept, [aSubscription]);
      expect(find.text(text.settingsAccountWaiting), findsOneWidget);
      await close(tester);
    });

    testWidgets('on a TV, the password and the end are for the phone', (
      tester,
    ) async {
      sessions.session = camilleSession;
      await openAccount(tester);

      await press(tester, LogicalKeyboardKey.enter);
      expect(panel(tester).title, text.settingsAccountPassword);
      expect(find.byType(PanelQrLink), findsOneWidget);
      await press(tester, LogicalKeyboardKey.escape);
      await press(tester, LogicalKeyboardKey.arrowDown, times: 2);
      await press(tester, LogicalKeyboardKey.enter);
      expect(panel(tester).title, text.settingsAccountDelete);
      expect(find.byType(PanelQrLink), findsOneWidget);
      await close(tester);
    });

    testWidgets('on a computer, the password is changed in the app', (
      tester,
    ) async {
      sessions.session = camilleSession;
      await openAccount(tester);
      await press(tester, LogicalKeyboardKey.enter);
      final fields = find.byType(EditableText);
      await tester.enterText(fields.at(0), 'faux');
      await tester.enterText(fields.at(1), 'un nouveau mot');
      await tester.pump();
      await tap(tester, text.settingsSave);
      expect(said(tester), text.accountWrongPassword);

      await tester.enterText(fields.at(0), 'un mot de passe');
      await tester.pump();
      await tap(tester, text.settingsSave);

      expect(find.byType(SettingsPage), findsOneWidget);
      expect(said(tester), text.settingsAccountChanged);
      expect(service.password, 'un nouveau mot');
      await close(tester);
    }, variant: onComputer);

    testWidgets('on a computer, the account is deleted in the app', (
      tester,
    ) async {
      sessions.session = camilleSession;
      await openAccount(tester);
      await press(tester, LogicalKeyboardKey.arrowDown, times: 2);
      await press(tester, LogicalKeyboardKey.enter);
      expect(selectedChoice(tester), text.settingsCancel);
      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.enter);
      await tester.enterText(
        find.byType(EditableText).first,
        'un mot de passe',
      );
      await tester.pump();
      await tap(tester, text.settingsAccountDelete);

      expect(said(tester), text.settingsAccountDeleted);
      expect(rows(tester), [text.accountCreateTab, text.accountSignInTab]);
      expect(vault.kept, [aSubscription]);
      await close(tester);
    }, variant: onComputer);
  });

  group('at the opening', () {
    setUp(() {
      vault = MemoryVault([aSubscription]);
      profiles = MemoryProfiles([camille]);
    });

    testWidgets('an account closed elsewhere is asked for, once', (
      tester,
    ) async {
      settings.values[SettingKeys.accountClosed] = 'true';
      await open(tester);

      expect(find.text(text.accountAgainTitle), findsOneWidget);
      expect(settings.values[SettingKeys.accountClosed], isNot('true'));
      await press(tester, LogicalKeyboardKey.enter);

      expect(find.byType(HomePage), findsOneWidget);
      expect(find.byType(AccountPairingPage), findsNothing);
      await close(tester);
    });

    testWidgets('a last subscription deleted elsewhere leads to '
        '« Bienvenue »', (tester) async {
      sessions.session = camilleSession;
      settings.values[SettingKeys.accountOffered] = 'true';
      await open(tester);
      final device = ProviderScope.containerOf(
        tester.element(find.byType(HomePage)),
      );
      await tester.pump(const Duration(seconds: 6));
      await settle(tester);
      service.account = AccountState(
        version: '9',
        revisions: service.account.revisions,
        sources: const [],
        secrets: '{"format":1,"subscriptions":[]}',
      );

      await tester.pump(const Duration(minutes: 30));
      await settle(tester);

      expect(find.byType(WelcomePage), findsOneWidget);
      expect(device.read(deviceAccountProvider).value, camilleSession);
      expect(find.text(text.welcomeAccount), findsNothing);
      await close(tester);
    });
  });
}

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/account/state/account_access.dart';
import 'package:screen_one/account/state/account_exchange.dart';
import 'package:screen_one/account/state/device_account.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/navigation/video_shown.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one/subscriptions/state/active_subscription.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_account/screen_one_account.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/account.dart';
import '../support/importing.dart';
import '../support/kept.dart';
import '../support/profiles.dart';
import '../support/settings.dart';

PersonalRow _row(String key, {int at = 1}) => PersonalRow(
  part: PersonalPart.progress,
  key: [key],
  values: const {'position': 40},
  modifiedAt: at,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MemorySessionVault sessions;
  late FakeAccountService service;
  late MemoryPersonalRows rows;
  late MemoryVault subscriptions;
  late MemorySettings settings;
  late RecordingEraser eraser;
  late FakeImporter importer;

  setUp(() {
    sessions = MemorySessionVault();
    service = FakeAccountService();
    rows = MemoryPersonalRows();
    subscriptions = MemoryVault([aSubscription]);
    settings = MemorySettings();
    eraser = RecordingEraser();
    importer = FakeImporter();
  });

  ProviderContainer open() => ProviderContainer.test(
    overrides: [
      subscriptionVaultProvider.overrideWithValue(subscriptions),
      ...settingsOverrides(settings: settings, eraser: eraser),
      ...importing(importer),
      ...profiled(),
      ...accountOverrides(vault: sessions, service: service, rows: rows),
    ],
  );

  Future<List<Subscription>> keptIn(ProviderContainer device) =>
      device.read(keptSubscriptionsProvider.future);

  /// What the account holds of the subscriptions [given].
  void accountHolds(List<Subscription> given) {
    final merged = MergedSubscriptions.of(here: given, there: null);
    service.account = AccountState(
      version: '1',
      revisions: const {},
      sources: merged.sources,
      secrets: merged.secrets,
    );
  }

  group('the account of the device', () {
    test('created, receives what the device keeps', () async {
      rows.add(_row('dune'));
      final device = open();

      await device
          .read(accountAccessProvider.notifier)
          .create('camille@example.com', 'un mot de passe');

      expect(sessions.session, camilleSession);
      expect(service.parts[PersonalPart.progress], hasLength(1));
      expect(service.account.sources, [aSubscription.id.value]);
      expect(MergedSubscriptions.readSecrets(service.account.secrets!), [
        aSubscription,
      ]);
    });

    test('brings its subscriptions to a new device, in use at once', () async {
      accountHolds([aSubscription]);
      subscriptions = MemoryVault();
      final device = open();

      await device
          .read(accountAccessProvider.notifier)
          .signIn('camille@example.com', 'un mot de passe');

      expect(await keptIn(device), [aSubscription]);
      expect(
        await device.read(activeSubscriptionProvider.future),
        aSubscription,
      );
    });

    test('a wrong password signs nothing in', () async {
      final device = open();

      await expectLater(
        device
            .read(accountAccessProvider.notifier)
            .signIn('camille@example.com', 'un autre'),
        throwsA(isA<AccountWrongCredentials>()),
      );

      expect(sessions.session, isNull);
      expect(await device.read(deviceAccountProvider.future), isNull);
    });

    test('signed in, it stays so when the exchange fails', () async {
      final device = open();
      service.failure = const AccountFailure.unreachable();

      await expectLater(
        device.read(accountAccessProvider.notifier).enter(camilleSession),
        throwsA(isA<AccountUnreachable>()),
      );

      expect(sessions.session, camilleSession);
      expect(
        device.read(accountExchangeProvider),
        const AccountFailure.unreachable(),
      );
    });

    test('signed out, the device is as new, the account untouched', () async {
      sessions.session = camilleSession;
      rows.add(_row('dune'));
      final device = open();
      await device.read(appSettingsProvider.future);
      settings.values[SettingKeys.language] = 'fr';

      await device.read(accountAccessProvider.notifier).signOut();
      await pumpEventQueue();

      expect(await device.read(deviceAccountProvider.future), isNull);
      expect(await keptIn(device), isEmpty);
      expect(subscriptions.clears, 1);
      expect(rows.erasures, 1);
      expect(eraser.erased, [aSubscription.id]);
      // The last changes went first, and nothing was taken from it.
      expect(service.parts[PersonalPart.progress], hasLength(1));
      expect(service.account.sources, [aSubscription.id.value]);
      expect(settings.values[SettingKeys.language], 'fr');
      expect(settings.values, isNot(contains('account.exchange')));
    });

    test('is not left without its last changes', () async {
      sessions.session = camilleSession;
      service.failure = const AccountFailure.unreachable();
      final device = open();

      await expectLater(
        device.read(accountAccessProvider.notifier).signOut(),
        throwsA(isA<AccountUnreachable>()),
      );

      expect(await device.read(deviceAccountProvider.future), isNotNull);
      expect(await keptIn(device), [aSubscription]);
      expect(rows.erasures, 0);
    });

    test('left when the vault cannot be emptied, is kept', () async {
      sessions.session = camilleSession;
      subscriptions.writeFailure = const VaultFailure.unwritable();
      final device = open();

      await expectLater(
        device.read(accountAccessProvider.notifier).signOut(),
        throwsA(isA<VaultUnwritable>()),
      );

      expect(await device.read(deviceAccountProvider.future), isNotNull);
      expect(rows.erasures, 0);
      expect(settings.values, isNot(contains('account.exchange')));
    });

    test('left halfway, is left at the next opening', () async {
      settings.values['account.exchange'] = 'leaving';
      final device = open();

      await device.read(deviceAccountProvider.future);

      expect(rows.erasures, 1);
      expect(settings.values, isNot(contains('account.exchange')));
    });

    test('its password changes, once the current one is given', () async {
      sessions.session = camilleSession;
      final account = open().read(deviceAccountProvider.notifier);

      await expectLater(
        account.changePassword(current: 'faux', next: 'un nouveau mot'),
        throwsA(isA<AccountWrongCredentials>()),
      );
      await account.changePassword(
        current: 'un mot de passe',
        next: 'un nouveau mot',
      );

      expect(sessions.session!.refreshToken, 'another refresh token');
    });

    test('deleted, leaves everything on the device', () async {
      sessions.session = camilleSession;
      final device = open();

      await device
          .read(deviceAccountProvider.notifier)
          .delete('un mot de passe');

      expect(service.asked, contains('delete'));
      expect(sessions.session, isNull);
      expect(await keptIn(device), [aSubscription]);
      expect(rows.erasures, 0);
      final account = device.read(deviceAccountProvider.notifier);
      await expectLater(
        account.delete('un mot de passe'),
        throwsA(isA<AccountSignedOut>()),
      );
      await expectLater(
        account.changePassword(current: 'x', next: 'y'),
        throwsA(isA<AccountSignedOut>()),
      );
    });

    test('closed elsewhere, is offered again at the next opening', () async {
      sessions.session = camilleSession;
      service.failure = const AccountFailure.signedOut();
      final device = open();

      await expectLater(
        device.read(accountExchangeProvider.notifier).exchange(),
        throwsA(isA<AccountSignedOut>()),
      );

      expect(await device.read(deviceAccountProvider.future), isNull);
      expect(settings.values[SettingKeys.accountClosed], 'true');
      expect(await keptIn(device), [aSubscription]);
    });

    test('whose session cannot be read is as none', () async {
      sessions.readFailure = const VaultFailure.unreadable();
      expect(await open().read(deviceAccountProvider.future), isNull);
    });
  });

  group('another device', () {
    test('deletes a subscription: it leaves this one too', () async {
      sessions.session = camilleSession;
      final device = open();
      final exchange = device.read(accountExchangeProvider.notifier);
      await exchange.exchange();
      service.account = AccountState(
        version: '9',
        revisions: service.account.revisions,
        sources: const [],
        secrets: '{"format":1,"subscriptions":[]}',
      );

      await exchange.exchange();

      expect(await keptIn(device), isEmpty);
      expect(eraser.erased, [aSubscription.id]);
    });

    test('had the same one: it takes the place of ours', () async {
      final twin = Subscription.xtream(
        (aSubscription as XtreamSubscription).source.copyWith(
          id: const SourceId('elsewhere'),
        ),
        modifiedAt: DateTime.utc(2026, 12, 10),
      );
      accountHolds([twin]);
      sessions.session = camilleSession;
      settings.values.addAll({
        SettingKeys.activeSource: aSubscription.id.value,
        SettingKeys.update(aSubscription.id): 'onDemand',
      });
      final device = open();

      await device.read(accountExchangeProvider.notifier).exchange();
      await pumpEventQueue();

      expect(await keptIn(device), [twin]);
      expect(settings.values[SettingKeys.activeSource], 'elsewhere');
      expect(settings.values[SettingKeys.update(twin.id)], 'onDemand');
      expect(eraser.erased, [aSubscription.id]);
    });

    test('moved it to another server: it is imported again', () async {
      sessions.session = camilleSession;
      final device = open();
      final exchange = device.read(accountExchangeProvider.notifier);
      await exchange.exchange();
      final moved = Subscription.xtream(
        (aSubscription as XtreamSubscription).source.copyWith(
          servers: [Uri.parse('http://new.example.net')],
        ),
        modifiedAt: DateTime.utc(2026, 12, 20),
      );
      accountHolds([moved]);

      await exchange.exchange();
      await pumpEventQueue();

      expect(await keptIn(device), [moved]);
      expect(importer.runs.single.$1, moved);
    });

    test('lost it with the password: its id waits for it', () async {
      service.account = const AccountState(
        version: '1',
        revisions: {},
        sources: ['lost-one'],
      );
      subscriptions = MemoryVault();
      sessions.session = camilleSession;
      final device = open();
      final exchange = device.read(accountExchangeProvider.notifier);
      expect(await exchange.lost(), isNull);

      await exchange.exchange();

      expect(await exchange.lost(), const SourceId('lost-one'));
    });
  });

  group('while the app runs', () {
    late ProviderContainer device;

    /// Opens the app in [tester], signed in.
    Future<void> start(WidgetTester tester) async {
      sessions.session = camilleSession;
      device = open();
      await device.read(accountExchangeProvider.notifier).start();
      await tester.pump(AccountExchange.startAfter);
      await tester.pump();
      service.asked.clear();
    }

    testWidgets('without an account, nothing is asked', (tester) async {
      device = open();
      await device.read(accountExchangeProvider.notifier).start();
      rows.add(_row('dune'));
      await tester.pump(const Duration(hours: 1));

      expect(service.asked, isEmpty);
    });

    testWidgets('a change is sent once things are quiet', (tester) async {
      await start(tester);

      for (var i = 0; i < 4; i++) {
        rows.add(_row('episode $i'));
        await tester.pump(const Duration(seconds: 15));
      }
      expect(service.asked, isEmpty);
      await tester.pump(AccountExchange.changeAfter);

      expect(service.asked, ['read', 'write']);
      expect(service.parts[PersonalPart.progress], hasLength(4));
      device.dispose();
    });

    testWidgets('leaving the app sends it at once', (tester) async {
      await start(tester);
      rows.add(_row('dune'));
      await tester.pump();

      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump();

      expect(service.asked, ['read', 'write']);
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      device.dispose();
    });

    testWidgets('what arrives shows, but not over a video', (tester) async {
      await start(tester);
      void elsewhere(String key, int revision) {
        service
          ..parts[PersonalPart.progress] = [_row(key, at: revision)]
          ..account = AccountState(
            version: '$revision',
            revisions: {PersonalPart.progress.name: revision},
            sources: service.account.sources,
            secrets: service.account.secrets,
          );
      }

      final exchange = device.read(accountExchangeProvider.notifier);
      elsewhere('dune', 5);
      await exchange.exchange();
      expect(device.read(personalRevisionProvider), 1);

      device.read(videoShownProvider.notifier).begin();
      elsewhere('alien', 8);
      await exchange.exchange();
      expect(device.read(personalRevisionProvider), 1);

      device.read(videoShownProvider.notifier).end();
      await tester.pump();
      expect(device.read(personalRevisionProvider), 2);
      device.dispose();
    });

    testWidgets('it looks now and then, and tries again after a failure', (
      tester,
    ) async {
      await start(tester);
      service.failure = const AccountFailure.unreachable();
      await tester.pump(AccountExchange.checkEvery);
      expect(service.asked, ['read']);

      service
        ..failure = null
        ..asked.clear();
      await tester.pump(AccountExchange.retryAfter);
      await tester.pump();
      expect(service.asked, ['read']);
      expect(device.read(accountExchangeProvider), isNull);

      service
        ..failure = const AccountFailure.tooManyRequests()
        ..asked.clear();
      await tester.pump(AccountExchange.checkEvery);
      expect(service.asked, ['read']);
      device.dispose();
    });
  });
}

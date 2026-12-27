import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/account/data/account_project.dart';
import 'package:screen_one/account/data/exchange_memory.dart';
import 'package:screen_one/account/data/secure_account_session_vault.dart';
import 'package:screen_one/subscriptions/data/secure_subscription_vault.dart';
import 'package:screen_one_account/screen_one_account.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/account.dart';
import '../support/kept.dart';
import '../support/settings.dart';

/// A storage whose keys are lost.
final class _LostStorage extends FlutterSecureStorage {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw PlatformException(code: 'lost');

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => throw PlatformException(code: 'lost');

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => throw PlatformException(code: 'lost');
}

void main() {
  group('the session', () {
    const vault = SecureAccountSessionVault();

    test('is kept, read back, then forgotten', () async {
      FlutterSecureStorage.setMockInitialValues({});
      expect(await vault.read(), isNull);

      await vault.keep(camilleSession);
      final read = await vault.read();
      expect(read!.userId, camilleSession.userId);
      expect(read.email, camilleSession.email);
      expect(read.refreshToken, camilleSession.refreshToken);
      expect(read.vaultKey, camilleSession.vaultKey);

      await vault.forget();
      expect(await vault.read(), isNull);
    });

    test('is not taken for a subscription, and goes with them', () async {
      FlutterSecureStorage.setMockInitialValues({});
      const subscriptions = SecureSubscriptionVault();
      await vault.keep(camilleSession);
      await subscriptions.keep(aSubscription);

      expect(await subscriptions.read(), [aSubscription]);
      await subscriptions.clear();
      expect(await vault.read(), isNull);
    });

    test('damaged, or with its key lost, says so', () async {
      final unreadable = throwsA(const VaultFailure.unreadable());
      for (final kept in ['not json', '{}']) {
        FlutterSecureStorage.setMockInitialValues({'account.session': kept});
        await expectLater(vault.read(), unreadable);
      }
      final lost = SecureAccountSessionVault(_LostStorage());
      await expectLater(lost.read(), unreadable);
      await expectLater(
        lost.keep(camilleSession),
        throwsA(const VaultFailure.unwritable()),
      );
    });
  });

  test('the memory of the exchanges is that of one account', () async {
    final settings = MemorySettings();
    final memory = ExchangeMemory(settings, const SystemClock());
    const kept = SyncMemory(
      marks: {PersonalPart.progress: (revision: 3, digest: 'abc')},
      subscriptions: {SourceId('one'): 12},
      lost: ['two'],
    );
    expect((await memory.read('camille')).isEmpty, isTrue);

    await memory.keep('camille', kept);
    expect((await memory.read('camille')).toJson(), kept.toJson());
    expect((await memory.read('sam')).isEmpty, isTrue);

    await memory.leave();
    expect(await memory.isLeaving, isTrue);
    expect((await memory.read('camille')).isEmpty, isTrue);

    await memory.forget();
    expect(await memory.isLeaving, isFalse);
    expect(settings.values, isEmpty);

    settings.values['account.exchange'] = 'damaged';
    expect((await memory.read('camille')).isEmpty, isTrue);
  });

  test('the QR code keeps what opens the session away from any server', () {
    final link = accountPairingLink(
      const AccountPairing(id: 'an-id', key: 'a-key', code: '4821'),
      language: 'fr',
      create: true,
    );

    expect(link.fragment, 'tv=an-id.a-key');
    expect(link.removeFragment().toString(), isNot(contains('key')));
    expect(link.queryParameters, {'lang': 'fr', 'new': ''});
    expect(accountPageLink('en').queryParameters, {'lang': 'en'});
  });
}

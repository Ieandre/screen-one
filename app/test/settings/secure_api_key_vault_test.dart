import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/settings/data/secure_api_key_vault.dart';
import 'package:screen_one/subscriptions/data/secure_subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('keeps the key, reads it back, and forgets it', () async {
    const vault = SecureApiKeyVault();
    expect(await vault.read(), isNull);

    await vault.keep('0123456789abcdef0123456789abcdef');
    expect(await vault.read(), '0123456789abcdef0123456789abcdef');

    await vault.keep(null);
    expect(await vault.read(), isNull);
  });

  test('is not read as a subscription, and goes with them', () async {
    const vault = SecureApiKeyVault();
    await vault.keep('0123456789abcdef0123456789abcdef');

    expect(await const SecureSubscriptionVault().read(), isEmpty);
    await const SecureSubscriptionVault().clear();
    expect(await vault.read(), isNull);
  });

  test('says so when the system key fails', () async {
    final vault = SecureApiKeyVault(_FailingStorage());

    await expectLater(vault.read(), throwsA(isA<VaultUnreadable>()));
    await expectLater(vault.keep('key'), throwsA(isA<VaultUnwritable>()));
    await expectLater(vault.keep(null), throwsA(isA<VaultUnwritable>()));
  });
}

/// A secure storage whose system key fails, as on some Android TV boxes.
final class _FailingStorage extends Fake implements FlutterSecureStorage {
  static final _failure = PlatformException(code: 'Exception');

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) => Future.error(_failure);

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
  }) => Future.error(_failure);

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) => Future.error(_failure);
}

// Checks that the secure storage of the system keeps, gives back and erases
// the subscriptions, with invented ones: no test in memory shows what the
// keychain of macOS refuses.
//
// On macOS, the CI first makes an item with another program: the app must
// empty it without macOS asking for a password, which nobody would type.
//
// From app/ (the CI runs it on macOS):
//   flutter test integration_test/secure_storage_test.dart -d macos

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:screen_one/device/data/secure_storage.dart';
import 'package:screen_one/settings/data/secure_api_key_vault.dart';
import 'package:screen_one/subscriptions/data/secure_subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// As the app's, under another name: it must not erase the subscriptions of
/// who runs it.
const _storage = GatheredSecureStorage(
  mOptions: MacOsOptions(
    accountName: 'org.screenone.app.test',
    usesDataProtectionKeychain: false,
  ),
);

Subscription _subscription(String id, int day) => Subscription.xtream(
  XtreamSource(
    id: SourceId(id),
    servers: [Uri.parse('http://tv.example.net:8080')],
    username: 'alice',
    password: 's3cret-$day',
  ),
  modifiedAt: DateTime.utc(2026, 12, day),
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const vault = SecureSubscriptionVault(_storage);
  const apiKey = SecureApiKeyVault(_storage);

  setUp(_storage.deleteAll);
  tearDown(_storage.deleteAll);

  testWidgets('keeps, reads, changes and erases the subscriptions', (_) async {
    expect(await vault.read(), isEmpty);

    await vault.keep(_subscription('one', 1));
    await vault.keep(_subscription('two', 2));
    await vault.keep(_subscription('one', 3));
    await apiKey.keep('0123456789abcdef');
    expect(await vault.read(), [
      _subscription('two', 2),
      _subscription('one', 3),
    ]);

    await vault.forget(const SourceId('two'));
    expect(await vault.read(), [_subscription('one', 3)]);

    GatheredSecureStorage.reopen();
    expect(await vault.read(), [_subscription('one', 3)]);
    expect(await apiKey.read(), '0123456789abcdef');

    await vault.clear();
    expect(await vault.read(), isEmpty);
    expect(await apiKey.read(), isNull);
    expect(await _storage.read(key: 'subscription.one'), isNull);
  });
}

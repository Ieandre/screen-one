import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/device/data/secure_storage.dart';

void main() {
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  /// What the system keeps, and the account its secrets are under.
  late Map<String, String> kept;
  late Set<Object?> accounts;

  /// The keychain of the user, as macOS has it: no reading of several
  /// secrets at once, and only one erased when asked for all.
  Future<Object?> keychain(MethodCall call) async {
    final arguments = (call.arguments as Map).cast<String, Object?>();
    accounts.add((arguments['options']! as Map)['accountName']);
    final key = arguments['key'] as String?;
    switch (call.method) {
      case 'read':
        return kept[key];
      case 'write':
        kept[key!] = arguments['value']! as String;
      case 'delete':
        kept.remove(key);
      case 'deleteAll':
        if (kept.isNotEmpty) kept.remove(kept.keys.first);
      case 'readAll':
        throw PlatformException(code: 'Unexpected security result code: -50');
    }
    return null;
  }

  setUp(() {
    kept = {};
    accounts = {};
    messenger.setMockMethodCallHandler(channel, keychain);
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  test('on macOS, reads everything it keeps, one by one', () async {
    expect(await systemSecureStorage.readAll(), isEmpty);

    await systemSecureStorage.write(key: 'a', value: '1');
    await systemSecureStorage.write(key: 'b', value: '2');
    await systemSecureStorage.write(key: 'a', value: '3');

    expect(await systemSecureStorage.readAll(), {'a': '3', 'b': '2'});
    expect(accounts, {'org.screenone.app'});
  });

  test('on macOS, keeps every one of the secrets written at once', () async {
    await Future.wait([
      for (var i = 0; i < 5; i++)
        systemSecureStorage.write(key: 'k$i', value: '$i'),
    ]);

    expect(await systemSecureStorage.readAll(), hasLength(5));
  });

  test('on macOS, forgets one secret, or all of them', () async {
    for (final key in ['a', 'b', 'c']) {
      await systemSecureStorage.write(key: key, value: key);
    }

    await systemSecureStorage.delete(key: 'a');
    expect(await systemSecureStorage.readAll(), {'b': 'b', 'c': 'c'});

    await systemSecureStorage.write(key: 'b', value: null);
    expect(await systemSecureStorage.readAll(), {'c': 'c'});

    await systemSecureStorage.deleteAll();
    expect(kept, isEmpty);
  });

  test('on macOS, says a failure, and goes on after it', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (_) => throw PlatformException(code: 'locked'),
    );
    await expectLater(
      systemSecureStorage.write(key: 'a', value: '1'),
      throwsA(isA<PlatformException>()),
    );

    messenger.setMockMethodCallHandler(channel, keychain);
    await systemSecureStorage.write(key: 'a', value: '1');
    expect(await systemSecureStorage.readAll(), {'a': '1'});
  });
}

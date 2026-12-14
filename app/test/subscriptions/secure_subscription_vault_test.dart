import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/subscriptions/data/secure_subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

void main() {
  final changed = DateTime.utc(2026, 12, 9, 21);
  final xtream = Subscription.xtream(
    XtreamSource(
      id: const SourceId('source-1'),
      servers: [
        Uri.parse('http://tv.example.net:8080'),
        Uri.parse('https://backup.example.net'),
      ],
      username: 'alice',
      password: 's3cret',
      userAgent: 'Box/1.0',
      guides: [Uri.parse('http://guide.example.net/epg.xml')],
    ),
    modifiedAt: changed,
  );
  final playlist = Subscription.playlist(
    PlaylistSource(
      id: const SourceId('source-2'),
      playlists: [Uri.parse('http://tv.example.net/get.php?password=s3cret')],
      guides: [Uri.parse('http://guide.example.net/epg.xml')],
    ),
    modifiedAt: changed.add(const Duration(minutes: 1)),
  );

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('keeps the subscriptions and reads them back', () async {
    const vault = SecureSubscriptionVault();

    await vault.keep(playlist);
    await vault.keep(xtream);

    expect(await vault.read(), [xtream, playlist]);
  });

  test('keeps a subscription in place of the one with the same id', () async {
    const vault = SecureSubscriptionVault();
    final edited = Subscription.xtream(
      XtreamSource(
        id: const SourceId('source-1'),
        servers: [Uri.parse('http://new.example.net')],
        username: 'alice',
        password: 'n3w',
      ),
      modifiedAt: changed.add(const Duration(days: 1)),
    );

    await vault.keep(xtream);
    await vault.keep(edited);

    expect(await vault.read(), [edited]);
  });

  test('forgets a subscription, or all of them', () async {
    const vault = SecureSubscriptionVault();
    await vault.keep(xtream);
    await vault.keep(playlist);

    await vault.forget(const SourceId('source-1'));
    expect(await vault.read(), [playlist]);

    await vault.clear();
    expect(await vault.read(), isEmpty);
  });

  test('reads a subscription kept before its guide links', () async {
    FlutterSecureStorage.setMockInitialValues({
      'subscription.s':
          '{"format": 1, "kind": "xtream", "id": "s", "servers": '
          '["http://tv.example.net"], "username": "alice", "password": '
          '"s3cret", "userAgent": null, "modifiedAt": "2026-12-09T21:00:00Z"}',
    });

    final kept = await const SecureSubscriptionVault().read();

    expect((kept.single as XtreamSubscription).source.guides, isEmpty);
  });

  test('reads only the subscriptions among what is kept', () async {
    FlutterSecureStorage.setMockInitialValues({'other': 'value'});

    expect(await const SecureSubscriptionVault().read(), isEmpty);
  });

  test('is unreadable when what is kept is damaged', () async {
    const notAnAddress =
        '{"format": 1, "kind": "playlist", "id": "s", "playlists": [3], '
        '"guides": [], "userAgent": null, "modifiedAt": "2026-12-09"}';
    const badGuides =
        '{"format": 1, "kind": "xtream", "id": "s", "servers": [], '
        '"username": "a", "password": "p", "userAgent": null, '
        '"guides": "http://guide.example.net", "modifiedAt": "2026-12-09"}';
    for (final damaged in [
      'not json',
      badGuides,
      '{"format": 1, "kind": "xtream"}',
      '{"format": 2, "kind": "xtream"}',
      notAnAddress,
    ]) {
      FlutterSecureStorage.setMockInitialValues({'subscription.s': damaged});

      await expectLater(
        const SecureSubscriptionVault().read(),
        throwsA(isA<VaultUnreadable>()),
        reason: damaged,
      );
    }
  });

  test('is unreadable when the system key fails', () async {
    await expectLater(
      SecureSubscriptionVault(_FailingStorage()).read(),
      throwsA(isA<VaultUnreadable>()),
    );
  });

  test('says so when it cannot keep or forget', () async {
    final vault = SecureSubscriptionVault(_FailingStorage());

    await expectLater(vault.keep(xtream), throwsA(isA<VaultUnwritable>()));
    await expectLater(
      vault.forget(const SourceId('source-1')),
      throwsA(isA<VaultUnwritable>()),
    );
    await expectLater(vault.clear(), throwsA(isA<VaultUnwritable>()));
  });
}

/// A secure storage whose system key fails, as on some Android TV boxes.
final class _FailingStorage extends Fake implements FlutterSecureStorage {
  static final _failure = PlatformException(code: 'Exception');

  @override
  Future<Map<String, String>> readAll({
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

  @override
  Future<void> deleteAll({
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) => Future.error(_failure);
}

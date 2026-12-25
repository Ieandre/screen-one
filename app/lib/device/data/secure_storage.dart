import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The secure storage of the system, where the secrets of the app are kept,
/// encrypted (DECISIONS.md, point 9):
///
/// - on Android, with a key of the Keystore; a key that fails must not
///   erase the secrets in silence: the app tells it, and offers to enter
///   them again;
/// - on Windows, with the protection of the user's data;
/// - on macOS, in the user's keychain: the one every Mac has, which needs
///   no provisioning profile, unlike the keychain of data protection. The
///   name keeps the secrets apart from those of other Flutter apps.
const systemSecureStorage = ListedSecureStorage(
  aOptions: AndroidOptions(resetOnError: false),
  mOptions: MacOsOptions(
    accountName: 'org.screenone.app',
    usesDataProtectionKeychain: false,
  ),
);

/// A secure storage that lists, on macOS, the names of what it keeps.
///
/// The user's keychain refuses to give several secrets at once (error -50),
/// and erases only one when asked to erase them all: there, each is read and
/// erased by its name. The other systems do both by themselves.
///
/// The options are those of the storage: those given to a call are not read.
class ListedSecureStorage extends FlutterSecureStorage {
  /// A storage with the options of each system.
  const new({super.aOptions, super.mOptions});

  /// Where the names are kept, one to a line.
  static const _list = 'names';

  /// The last change: two at once would each write a list without the name
  /// the other adds.
  static Future<void> _last = Future.value();

  static bool get _listed => defaultTargetPlatform == TargetPlatform.macOS;

  Future<List<String>> _names() async =>
      const LineSplitter().convert(await super.read(key: _list) ?? '');

  Future<void> _change(Future<void> Function() change) {
    final done = _last.then((_) => change());
    _last = done.then((_) {}, onError: (_) {});
    return done;
  }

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
  }) {
    if (value == null) return delete(key: key);
    if (!_listed) return super.write(key: key, value: value);
    return _change(() async {
      // Listed first: a name without a secret is skipped, but a secret
      // without its name would never be erased.
      final names = await _names();
      if (!names.contains(key)) {
        await super.write(key: _list, value: [...names, key].join('\n'));
      }
      await super.write(key: key, value: value);
    });
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) =>
      _listed ? _change(() => super.delete(key: key)) : super.delete(key: key);

  @override
  Future<Map<String, String>> readAll({
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (!_listed) return await super.readAll();
    return {
      for (final name in await _names()) name: ?await super.read(key: name),
    };
  }

  @override
  Future<void> deleteAll({
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) {
    if (!_listed) return super.deleteAll();
    return _change(() async {
      for (final name in await _names()) {
        await super.delete(key: name);
      }
      await super.delete(key: _list);
    });
  }
}

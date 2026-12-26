import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logging/logging.dart';

final _log = Logger('SecureStorage');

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
const systemSecureStorage = GatheredSecureStorage(
  aOptions: AndroidOptions(resetOnError: false),
  mOptions: MacOsOptions(
    accountName: 'org.screenone.app',
    usesDataProtectionKeychain: false,
  ),
);

/// A secure storage that gathers, on macOS, all it keeps in one item of the
/// keychain, read once each time the app opens.
///
/// Without an Apple certificate, macOS takes each version of the app for
/// another app, and asks for the password of the Mac each time it reads an
/// item an older one made: one item, one question after an update.
///
/// The options are those of the storage: those given to a call are not read.
class GatheredSecureStorage extends FlutterSecureStorage {
  /// A storage with the options of each system.
  const new({super.aOptions, super.mOptions});

  static final Map<String, _Keychain> _keychains = {};

  /// Reads the keychain again, as when the app opens.
  @visibleForTesting
  static void reopen() => _keychains.clear();

  static bool get _gathered => defaultTargetPlatform == TargetPlatform.macOS;

  _Keychain get _keychain =>
      _keychains[mOptions.accountName!] ??= _Keychain(mOptions);

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async =>
      _gathered ? (await _keychain.secrets)[key] : await super.read(key: key);

  @override
  Future<bool> containsKey({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _gathered
      ? (await _keychain.secrets).containsKey(key)
      : await super.containsKey(key: key);

  @override
  Future<Map<String, String>> readAll({
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _gathered ? {...await _keychain.secrets} : await super.readAll();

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
    return _gathered
        ? _keychain.change((secrets) => secrets[key] = value)
        : super.write(key: key, value: value);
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
  }) => _gathered
      ? _keychain.change((secrets) => secrets.remove(key))
      : super.delete(key: key);

  @override
  Future<void> deleteAll({
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) => _gathered ? _keychain.clear() : super.deleteAll();
}

/// The secrets of one account of the user's keychain.
///
/// Each build of the app has its own item, named after its signature. macOS
/// lets a build list the items of another and write over them, without
/// asking, but not always erase them: they stay, with no secret.
final class _Keychain {
  new(AppleOptions options)
    : _account = options.accountName!,
      _items = FlutterSecureStorage(mOptions: options);

  final String _account;
  final FlutterSecureStorage _items;

  /// `KeychainChannel`, in `MainFlutterWindow.swift`.
  static const _channel = MethodChannel('org.screenone.app/keychain');

  static const _prefix = 'secrets.';

  /// Up to 0.3.0, each secret had its item, and this one listed their names.
  static const _oldList = 'names';

  Future<Map<String, String>>? _secrets;

  /// The last change: two at once would each write without the other.
  Future<void> _last = Future.value();

  /// Read once, a failure too: macOS would ask again after each refusal.
  Future<Map<String, String>> get secrets => _secrets ??= _read();

  Future<void> change(void Function(Map<String, String> secrets) edit) =>
      _next(() async {
        final before = await secrets;
        final after = {...before};
        edit(after);
        if (mapEquals(before, after)) return;
        await _write(after, (await _find()).own);
      });

  /// Reads nothing: it is also how the app goes on after a refusal.
  Future<void> clear() => _next(() async {
    await _secrets?.then((_) {}, onError: (_) {});
    final found = await _find();
    await _write(const {}, found.own);
    await _empty(found);
  });

  Future<void> _next(Future<void> Function() change) {
    final done = _last.then((_) => change());
    _last = done.then((_) {}, onError: (_) {});
    return done;
  }

  Future<Map<String, String>> _read() async {
    final found = await _find();
    final names = found.names;
    // The item in use is unknown when the data of the app was erased, but
    // not the keychain: the items of other builds are not worth a question.
    final current =
        found.current ??
        (names.any((name) => name.startsWith(_prefix)) ? found.own : null);
    final secrets = current == null
        ? {
            for (final name in names)
              if (name != _oldList) name: ?await _items.read(key: name),
          }
        : names.contains(current)
        ? _decode(await _items.read(key: current))
        : <String, String>{};
    if (current == found.own || names.isEmpty) return secrets;
    try {
      await _write(secrets, found.own);
      await _empty(found);
    } on PlatformException catch (error) {
      // What was read is still good: macOS asks again next time.
      _log.warning('The secrets were not taken over: ${error.code}');
    }
    return secrets;
  }

  static Map<String, String> _decode(String? json) {
    try {
      return (jsonDecode(json ?? '{}') as Map<String, Object?>).cast();
    } on FormatException catch (_, stack) {
      Error.throwWithStackTrace(PlatformException(code: 'damaged'), stack);
    }
  }

  /// The item is in use only once written: stopped before, the app finds
  /// the one before it untouched.
  Future<void> _write(Map<String, String> secrets, String own) async {
    await _items.write(key: own, value: jsonEncode(secrets));
    await _channel.invokeMethod<void>('use', {
      'account': _account,
      'name': own,
    });
    _secrets = Future.syncValue(secrets);
  }

  Future<void> _empty(_Found found) => _channel.invokeMethod<void>('empty', {
    'account': _account,
    'names': [
      for (final name in found.names)
        if (name != found.own) name,
    ],
  });

  Future<_Found> _find() async {
    final found = await _channel.invokeMapMethod<String, Object?>('find', {
      'account': _account,
    });
    return (
      own: '$_prefix${found!['build']}',
      current: found['current'] as String?,
      names: (found['names']! as List<Object?>).cast<String>(),
    );
  }
}

/// The item of this build, the one in use, and the names of them all.
typedef _Found = ({String own, String? current, List<String> names});

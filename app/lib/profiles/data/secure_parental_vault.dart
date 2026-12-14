import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// The parental code and the choice it guards, encrypted by the system as
/// the subscriptions are: with a key of the Android Keystore, or with the
/// protection of the user's data on Windows (DECISIONS.md, point 8).
///
/// They lie in the same storage as the subscriptions: when its keys are
/// lost, emptying it forgets the code too, and the app asks for a new one.
final class SecureParentalVault implements ParentalVault {
  /// A vault in [storage], or in the system's secure storage.
  const new([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage(aOptions: _android);

  final FlutterSecureStorage _storage;

  /// A key that fails must not erase the code in silence.
  static const _android = AndroidOptions(resetOnError: false);

  static const _code = 'parental.code';
  static const _adults = 'parental.adults';
  static const _shown = 'shown';

  @override
  Future<bool> hasCode() async => await _read(_code) != null;

  @override
  Future<bool> isCode(String code) async => await _read(_code) == code;

  @override
  Future<void> keepCode(String code) =>
      _writing(() => _storage.write(key: _code, value: code));

  @override
  Future<bool> showsAdults() async => await _read(_adults) == _shown;

  @override
  Future<void> showAdults({required bool shown}) => _writing(
    () => shown
        ? _storage.write(key: _adults, value: _shown)
        : _storage.delete(key: _adults),
  );

  Future<String?> _read(String key) async {
    try {
      return await _storage.read(key: key);
    } on PlatformException catch (_, stack) {
      Error.throwWithStackTrace(const VaultFailure.unreadable(), stack);
    }
  }

  Future<void> _writing(Future<void> Function() change) async {
    try {
      await change();
    } on PlatformException catch (_, stack) {
      Error.throwWithStackTrace(const VaultFailure.unwritable(), stack);
    }
  }
}

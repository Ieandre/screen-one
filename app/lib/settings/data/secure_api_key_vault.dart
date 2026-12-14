import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// The user's own key of TMDB, encrypted by the system, beside the
/// subscriptions (`SecureSubscriptionVault`): emptying the vault forgets it
/// too.
final class SecureApiKeyVault implements ApiKeyVault {
  /// A vault in [storage], or in the system's secure storage.
  const new([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(resetOnError: false),
          );

  final FlutterSecureStorage _storage;

  /// Never starts with `subscription.`: it is not a subscription.
  static const _name = 'metadata.tmdb-key';

  @override
  Future<String?> read() async {
    try {
      return await _storage.read(key: _name);
    } on PlatformException catch (_, stack) {
      Error.throwWithStackTrace(const VaultFailure.unreadable(), stack);
    }
  }

  @override
  Future<void> keep(String? key) async {
    try {
      if (key == null) {
        await _storage.delete(key: _name);
      } else {
        await _storage.write(key: _name, value: key);
      }
    } on PlatformException catch (_, stack) {
      Error.throwWithStackTrace(const VaultFailure.unwritable(), stack);
    }
  }
}

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:screen_one/device/data/secure_storage.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// The session of the account, encrypted by the system, beside the
/// subscriptions (`SecureSubscriptionVault`): emptying the vault forgets it
/// too.
final class SecureAccountSessionVault implements AccountSessionVault {
  /// A vault in [storage], or in the system's secure storage.
  const new([FlutterSecureStorage? storage])
    : _storage = storage ?? systemSecureStorage;

  final FlutterSecureStorage _storage;

  /// Never starts with `subscription.`: it is not a subscription.
  static const _name = 'account.session';

  @override
  Future<AccountSession?> read() async {
    try {
      final kept = await _storage.read(key: _name);
      if (kept == null) return null;
      if (jsonDecode(kept) case {
        'userId': final String userId,
        'email': final String email,
        'refreshToken': final String refreshToken,
        'vaultKey': final String vaultKey,
      }) {
        return AccountSession(
          userId: userId,
          email: email,
          refreshToken: refreshToken,
          vaultKey: vaultKey,
        );
      }
      throw const VaultFailure.unreadable();
    } on PlatformException catch (_, stack) {
      Error.throwWithStackTrace(const VaultFailure.unreadable(), stack);
    } on FormatException catch (_, stack) {
      Error.throwWithStackTrace(const VaultFailure.unreadable(), stack);
    }
  }

  @override
  Future<void> keep(AccountSession session) => _writing(
    () => _storage.write(
      key: _name,
      value: jsonEncode({
        'userId': session.userId,
        'email': session.email,
        'refreshToken': session.refreshToken,
        'vaultKey': session.vaultKey,
      }),
    ),
  );

  @override
  Future<void> forget() => _writing(() => _storage.delete(key: _name));

  Future<void> _writing(Future<void> Function() change) async {
    try {
      await change();
    } on PlatformException catch (_, stack) {
      Error.throwWithStackTrace(const VaultFailure.unwritable(), stack);
    }
  }
}

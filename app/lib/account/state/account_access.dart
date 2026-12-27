import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/account/state/account_exchange.dart';
import 'package:screen_one/account/state/device_account.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'account_access.g.dart';

/// Signs the device in to its account, and out of it: what takes an exchange
/// too. Apart from [DeviceAccount], which [AccountExchange] follows.
///
/// Every method may throw an [AccountFailure], or a [VaultFailure] when the
/// session cannot be kept.
@Riverpod(keepAlive: true)
class AccountAccess extends _$AccountAccess {
  @override
  void build() {}

  /// Creates an account, and signs the device in to it.
  Future<void> create(String email, String password) async => await enter(
    await ref.read(accountServiceProvider).create(email, password),
  );

  /// Signs the device in.
  Future<void> signIn(String email, String password) async => await enter(
    await ref.read(accountServiceProvider).signIn(email, password),
  );

  /// Signs the device in with [session], then exchanges what both keep.
  ///
  /// The device stays signed in when the exchange fails: it is tried again
  /// later.
  Future<void> enter(AccountSession session) async {
    await ref.read(deviceAccountProvider.notifier).open(session);
    await ref.read(accountExchangeProvider.notifier).exchange();
  }

  /// Signs the device out, as new as before its first launch: all stays in
  /// the account.
  ///
  /// Throws an [AccountFailure], and changes nothing, when the account could
  /// not receive the last changes first.
  Future<void> signOut() async {
    try {
      await ref.read(accountExchangeProvider.notifier).exchange();
    } on AccountSignedOut {
      // It receives nothing from this device any more.
    }
    await ref.read(deviceAccountProvider.notifier).leave();
  }
}

import 'dart:async';

import 'package:logging/logging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/account/data/account_project.dart';
import 'package:screen_one/account/data/exchange_memory.dart';
import 'package:screen_one/account/data/secure_account_session_vault.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one/settings/state/own_api_key.dart';
import 'package:screen_one/settings/state/subscription_admin.dart';
import 'package:screen_one/subscriptions/state/active_subscription.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_account/screen_one_account.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'device_account.g.dart';

final _log = Logger('DeviceAccount');

/// The accounts, on their service. Tests have their own.
@Riverpod(keepAlive: true)
AccountService accountService(Ref ref) {
  final service = FirebaseAccountService(
    project: accountProject,
    apiKey: accountApiKey,
    clock: ref.watch(clockProvider),
  );
  ref.onDispose(service.close);
  return service;
}

/// Where the session of the account is kept, encrypted. Tests keep it in
/// memory.
@Riverpod(keepAlive: true)
AccountSessionVault accountSessionVault(Ref ref) =>
    const SecureAccountSessionVault();

/// What the device remembers of its exchanges with the account.
@Riverpod(keepAlive: true)
Future<ExchangeMemory> exchangeMemory(Ref ref) async => ExchangeMemory(
  await ref.watch(settingsRepositoryProvider.future),
  ref.watch(clockProvider),
);

/// The Screen One account of the device (DECISIONS.md, point 7): its session;
/// null without one.
///
/// Every method may throw an [AccountFailure], or a [VaultFailure] when the
/// session cannot be kept.
@Riverpod(keepAlive: true)
class DeviceAccount extends _$DeviceAccount {
  AccountService get _service => ref.read(accountServiceProvider);

  @override
  Future<AccountSession?> build() async {
    try {
      final session = await ref.watch(accountSessionVaultProvider).read();
      if (session == null) await _endLeaving();
      _hide(session);
      return session;
    } on VaultFailure catch (failure) {
      _log.warning('The session can no longer be read: $failure');
      return null;
    }
  }

  /// The device is signed in with [session].
  Future<void> open(AccountSession session) async {
    // What the vault held, still being read, would replace it.
    await future;
    await _keep(session);
    await ref
        .read(appSettingsProvider.notifier)
        .change((settings) => settings.copyWith(accountClosed: false));
  }

  /// Changes the password; the other devices have to sign in again.
  Future<void> changePassword({
    required String current,
    required String next,
  }) async {
    final session = await future;
    if (session == null) throw const AccountFailure.signedOut();
    await _keep(
      await _service.changePassword(session, current: current, next: next),
    );
  }

  /// Deletes the account and all it holds. The device keeps everything, and
  /// goes on without an account.
  Future<void> delete(String password) async {
    final session = await future;
    if (session == null) throw const AccountFailure.signedOut();
    await _service.delete(session, password: password);
    await _forget();
  }

  /// [session] no longer opens the account: the password changed on another
  /// device, or the account was deleted. The device keeps everything; the
  /// next opening offers to sign in again.
  Future<void> closed(AccountSession session) async {
    // Not one replaced meanwhile.
    if (state.value?.refreshToken != session.refreshToken) return;
    await _forget();
    await ref
        .read(appSettingsProvider.notifier)
        .change((settings) => settings.copyWith(accountClosed: true));
  }

  /// Leaves the account, the device as new as before its first launch.
  Future<void> leave() async {
    final session = await future;
    if (session == null) return;
    final kept = await ref.read(keptSubscriptionsProvider.future);
    final memory = await ref.read(exchangeMemoryProvider.future);
    await memory.leave();
    // From here on, nothing erased may reach the account.
    state = const AsyncData(null);
    try {
      await ref.read(subscriptionVaultProvider).clear();
    } on VaultFailure {
      await memory.forget();
      state = AsyncData(session);
      rethrow;
    }
    ref
      ..invalidate(keptSubscriptionsProvider)
      ..invalidate(parentalCodeProvider)
      ..invalidate(adultContentProvider)
      ..invalidate(ownApiKeyProvider);
    await _endLeaving();
    ref.read(personalRevisionProvider.notifier).changed();
    final admin = ref.read(subscriptionAdminProvider.notifier);
    for (final subscription in kept) {
      unawaited(admin.erase(subscription.id));
    }
  }

  /// Erases what was personal, if the device was leaving its account.
  Future<void> _endLeaving() async {
    try {
      final memory = await ref.read(exchangeMemoryProvider.future);
      if (!await memory.isLeaving) return;
      await (await ref.read(personalRowRepositoryProvider.future)).erase();
      await ref
          .read(appSettingsProvider.notifier)
          .change(
            (settings) => settings.copyWith(
              activeSource: null,
              updates: const {},
              setups: const {},
              accountOffered: false,
              accountClosed: false,
            ),
          );
      await memory.forget();
    } on Exception catch (error, stack) {
      // Tried again at the next opening.
      _log.severe(
        ref
            .read(redactorProvider)
            .redact('What the account left could not be erased: $error'),
        null,
        stack,
      );
    }
  }

  Future<void> _keep(AccountSession session) async {
    _hide(session);
    await ref.read(accountSessionVaultProvider).keep(session);
    state = AsyncData(session);
  }

  Future<void> _forget() async {
    await ref.read(accountSessionVaultProvider).forget();
    state = const AsyncData(null);
  }

  void _hide(AccountSession? session) {
    if (session == null) return;
    ref.read(redactorProvider)
      ..addSecret(session.email)
      ..addSecret(session.refreshToken)
      ..addSecret(session.vaultKey);
  }
}

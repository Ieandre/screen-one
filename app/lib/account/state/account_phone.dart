import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/account/state/device_account.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'account_phone.g.dart';

final _log = Logger('AccountPhone');

/// The TV that waits for a phone to sign it in.
@immutable
final class PhoneWait {
  /// The wait of [pairing].
  const new(
    this.pairing, {
    this.session,
    this.offline = false,
    this.expired = false,
  });

  /// What the QR code holds.
  final AccountPairing pairing;

  /// The session the phone left, once it did.
  final AccountSession? session;

  /// The service does not answer.
  final bool offline;

  /// Nobody came in time: another code is needed.
  final bool expired;
}

/// Waits for a phone to sign the TV in, while a screen watches it.
@riverpod
class AccountPhone extends _$AccountPhone {
  /// Between two looks: each counts in the free quota of the service.
  static const lookEvery = Duration(seconds: 4);

  /// How long a code is good for: the website and the rules of the service
  /// agree.
  static const lasts = Duration(minutes: 10);

  Timer? _next;
  var _looks = 0;

  @override
  Future<PhoneWait> build() async {
    ref.onDispose(() => _next?.cancel());
    _looks = 0;
    final pairing = await ref.watch(accountServiceProvider).startPairing();
    if (ref.mounted) _soon(pairing);
    return PhoneWait(pairing);
  }

  /// Shows another code.
  void again() => ref.invalidateSelf();

  void _soon(AccountPairing pairing) {
    _next?.cancel();
    _next = Timer(lookEvery, () => unawaited(_look(pairing)));
  }

  Future<void> _look(AccountPairing pairing) async {
    if (++_looks * lookEvery.inSeconds > lasts.inSeconds) {
      state = AsyncData(PhoneWait(pairing, expired: true));
      return;
    }
    var offline = false;
    try {
      final session = await ref.read(accountServiceProvider).paired(pairing);
      if (!ref.mounted) return;
      if (session != null) {
        state = AsyncData(PhoneWait(pairing, session: session));
        return;
      }
    } on AccountUnreachable {
      offline = true;
    } on AccountFailure catch (failure) {
      _log.warning('The wait of a phone stopped: $failure');
      if (ref.mounted) {
        state = AsyncData(PhoneWait(pairing, expired: true));
      }
      return;
    }
    if (!ref.mounted) return;
    if (state.value?.offline != offline) {
      state = AsyncData(PhoneWait(pairing, offline: offline));
    }
    _soon(pairing);
  }
}

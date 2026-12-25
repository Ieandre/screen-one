import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_trouble.dart';
import 'package:screen_one/live/state/read_once.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'account_check.g.dart';

final _log = Logger('AccountCheck');

/// From how many days before its end the app says, at the opening, that
/// the subscription ends soon (`DECISIONS.md`, point 6).
const endsSoonDays = 7;

/// The name of the notice « Votre abonnement expire dans 5 jours », given
/// once a day at most.
const endsSoonNotice = 'ends-soon';

/// How many days of the device are left from [now] until [endsAt]: 0 on
/// its last day.
int daysLeft(DateTime endsAt, DateTime now) =>
    _day(endsAt).difference(_day(now)).inDays;

/// Whether [one] and [other] fall on the same day of the device.
bool sameDay(DateTime one, DateTime other) => _day(one) == _day(other);

/// The day of the device of [time], at midnight UTC: days counted from it
/// all have 24 hours.
DateTime _day(DateTime time) {
  final local = time.toLocal();
  return DateTime.utc(local.year, local.month, local.day);
}

/// What the check of the subscription found: the [trouble] that stops it,
/// if any, else how many days are left ([endsIn]) when its end is near and
/// it was not said yet today.
@immutable
final class AccountState {
  /// What the check found: nothing, before.
  const new({this.trouble, this.endsIn});

  /// What stops the subscription.
  final AccountTrouble? trouble;

  /// The days left before the end, to say.
  final int? endsIn;
}

/// Checks the subscription played (`DECISIONS.md`, point 6): at each
/// opening, then each hour while it is stopped, and when asked. When the
/// provider cannot be reached, what was known stays: the app can be
/// browsed, and a channel that does not play says why.
@Riverpod(keepAlive: true)
class AccountCheck extends _$AccountCheck {
  Timer? _again;

  @override
  AccountState build() {
    ref.onDispose(() => _again?.cancel());
    return const AccountState();
  }

  /// Asks the provider, and tells what stops the subscription, if anything.
  Future<AccountTrouble?> check() async {
    _again?.cancel();
    _again = null;
    final source = await ref.once(liveSourceProvider.future);
    // A playlist says nothing of the subscription.
    if (source is! XtreamSubscription || !ref.mounted) return null;
    final clock = ref.read(clockProvider);
    AccountTrouble? trouble;
    int? endsIn;
    try {
      // Asked anew: what it said a moment ago may still be kept.
      ref.invalidate(liveAccountProvider(source));
      final info = await ref.once(liveAccountProvider(source).future);
      final at = clock.now();
      trouble = accountTroubleOf(info, at: at);
      if (info.expiresAt case final endsAt? when trouble == null) {
        final days = daysLeft(endsAt, at);
        if (days <= endsSoonDays && !await _saidToday(source, at)) {
          endsIn = days;
        }
      }
    } on SourceFailure catch (failure) {
      trouble = accountFailureOf(failure, at: clock.now());
      if (trouble == null) {
        _log.info('The subscription could not be checked: $failure');
        trouble = state.trouble;
      }
    }
    if (!ref.mounted) return trouble;
    state = AccountState(trouble: trouble, endsIn: endsIn);
    if (trouble != null) {
      _again = Timer(AccountTrouble.checkEvery, () => unawaited(check()));
    }
    return trouble;
  }

  /// The end near was said: not again today.
  Future<void> endsSoonSaid() async {
    state = AccountState(trouble: state.trouble);
    final source = await ref.once(liveSourceProvider.future);
    if (source == null || !ref.mounted) return;
    final notices = await ref.read(noticeRepositoryProvider.future);
    await notices.given(
      source.id,
      endsSoonNotice,
      at: ref.read(clockProvider).now(),
    );
  }

  Future<bool> _saidToday(Subscription source, DateTime now) async {
    final notices = await ref.read(noticeRepositoryProvider.future);
    final said = await notices.givenAt(source.id, endsSoonNotice);
    return said != null && sameDay(said, now);
  }
}

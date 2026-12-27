import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:logging/logging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/account/state/device_account.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/navigation/video_shown.dart';
import 'package:screen_one/settings/state/subscription_admin.dart';
import 'package:screen_one/subscriptions/state/active_subscription.dart';
import 'package:screen_one_account/screen_one_account.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'account_exchange.g.dart';

final _log = Logger('AccountExchange');

/// Exchanges what the device keeps with its account, while the app runs: at
/// the opening, a moment after each change, when the app is left, then now
/// and then for what the other devices changed (DECISIONS.md, point 7).
///
/// Its state is why the last exchange failed; null when it did not.
@Riverpod(keepAlive: true)
class AccountExchange extends _$AccountExchange {
  /// After the opening of the app, which has better to do.
  static const startAfter = Duration(seconds: 5);

  /// After a change. More than the time between two keepings of the progress
  /// of a video: one that plays is sent once it is paused or left, for each
  /// writing counts in the free quota.
  static const changeAfter = Duration(seconds: 20);

  /// Between two looks at what the other devices changed.
  static const checkEvery = Duration(minutes: 30);

  /// Back to the app sooner than this after an exchange, it does not look.
  static const freshFor = Duration(minutes: 2);

  /// After an exchange that failed.
  static const retryAfter = Duration(minutes: 5);

  /// After one the service refused: its quota comes back during the day.
  static const refusedRetryAfter = Duration(hours: 1);

  var _started = false;
  Timer? _checks;
  Timer? _next;
  StreamSubscription<void>? _changes;
  AppLifecycleListener? _lifecycle;

  Future<void>? _running;
  var _again = false;
  DateTime? _lastAt;

  /// Something changed that the account does not have yet.
  var _unsent = false;

  /// Something arrived that waits for the end of the video.
  var _unshown = false;

  @override
  AccountFailure? build() {
    ref
      ..onDispose(_stop)
      ..listen(deviceAccountProvider, (_, account) {
        if (!_started || account.isLoading) return;
        account.value == null ? _stop() : unawaited(_follow());
      })
      ..listen(keptSubscriptionsProvider, (before, now) {
        if (before?.value != null && now.hasValue && !now.isLoading) _changed();
      })
      ..listen(videoShownProvider, (_, shown) {
        if (!shown) _videoEnded();
      });
    return null;
  }

  /// Begins, once the app shows its first screen: does nothing without an
  /// account, until there is one.
  Future<void> start() async {
    _started = true;
    if (await ref.read(deviceAccountProvider.future) != null) await _follow();
  }

  /// Exchanges now; ends with the exchange. Asked while one runs, another
  /// follows it.
  ///
  /// Throws an [AccountFailure], or what the device could not read or write.
  Future<void> exchange() {
    if (_running case final running?) {
      _again = true;
      return running;
    }
    return _running = _exchangeAll().whenComplete(() => _running = null);
  }

  /// The subscription a forgotten password lost, to type again; null when
  /// there is none.
  Future<SourceId?> lost() async {
    final session = await ref.read(deviceAccountProvider.future);
    if (session == null) return null;
    final kept = await ref.read(keptSubscriptionsProvider.future);
    final memory = await ref.read(exchangeMemoryProvider.future);
    final lost = (await memory.read(session.userId)).lost;
    return lost
        .map(SourceId.new)
        .where((id) => kept.every((it) => it.id != id))
        .firstOrNull;
  }

  Future<void> _exchangeAll() async {
    do {
      _again = false;
      await _exchange();
    } while (_again && ref.mounted);
  }

  Future<void> _exchange() async {
    final session = await ref.read(deviceAccountProvider.future);
    if (session == null) return;
    _next?.cancel();
    _unsent = false;
    final memory = await ref.read(exchangeMemoryProvider.future);
    final before = await memory.read(session.userId);
    final SyncResult result;
    try {
      result =
          await AccountSync(
            ref.read(accountServiceProvider),
            await ref.read(personalRowRepositoryProvider.future),
            _DeviceSubscriptions(ref),
            ref.read(clockProvider),
          ).run(
            session,
            memory: before,
            // Another subscription would stop the video.
            withSubscriptions: before.isEmpty || !ref.read(videoShownProvider),
          );
    } on AccountFailure catch (failure) {
      if (!ref.mounted) return;
      state = failure;
      if (failure is AccountSignedOut) {
        await ref.read(deviceAccountProvider.notifier).closed(session);
      }
      rethrow;
    }
    if (!ref.mounted) return;
    // Signed out meanwhile: there is nothing to remember.
    if (ref.read(deviceAccountProvider).value?.userId != session.userId) return;
    await memory.keep(session.userId, result.memory);
    if (!ref.mounted) return;
    _lastAt = ref.read(clockProvider).now();
    state = null;
    if (result.deviceChanged) _show();
  }

  void _show() {
    _unshown = ref.read(videoShownProvider);
    if (!_unshown) ref.read(personalRevisionProvider.notifier).changed();
  }

  void _videoEnded() {
    if (_unshown) _show();
    // The subscriptions were left aside.
    if (_changes != null) _soon(startAfter);
  }

  // ---------- While the app runs

  Future<void> _follow() async {
    if (_checks != null) return;
    _checks = Timer.periodic(checkEvery, (_) => unawaited(_quietly()));
    _lifecycle = AppLifecycleListener(
      onHide: () {
        if (_unsent) unawaited(_quietly());
      },
      onResume: () {
        final last = _lastAt;
        final now = ref.read(clockProvider).now();
        if (last == null || now.difference(last) >= freshFor) {
          unawaited(_quietly());
        }
      },
    );
    _soon(startAfter);
    final rows = await ref.read(personalRowRepositoryProvider.future);
    // Signed out meanwhile.
    if (_checks == null || !ref.mounted) return;
    _changes ??= rows.changes.listen((_) => _changed());
  }

  void _stop() {
    _checks?.cancel();
    _checks = null;
    _next?.cancel();
    unawaited(_changes?.cancel());
    _changes = null;
    _lifecycle?.dispose();
    _lifecycle = null;
    _unsent = false;
  }

  void _changed() {
    if (_checks == null) return;
    _unsent = true;
    _soon(changeAfter);
  }

  void _soon(Duration after) {
    _next?.cancel();
    _next = Timer(after, () => unawaited(_quietly()));
  }

  /// An exchange nobody waits for: one that fails is tried again later.
  Future<void> _quietly() async {
    try {
      await exchange();
    } on AccountSignedOut {
      _log.info('The device is no longer signed in');
    } on AccountTooManyRequests {
      _retry(refusedRetryAfter);
    } on AccountFailure catch (failure) {
      _log.info('No exchange with the account: $failure');
      _retry(retryAfter);
    } on Exception catch (error, stack) {
      // The database, or the vault of the device.
      if (!ref.mounted) return;
      final said = ref
          .read(redactorProvider)
          .redact('The exchange with the account stopped: $error');
      _log.severe(said, null, stack);
      _retry(retryAfter);
    }
  }

  void _retry(Duration after) {
    if (ref.mounted && _checks != null) _soon(after);
  }
}

/// The subscription a forgotten password lost, to type again
/// ([AccountExchange.lost]); null when there is none.
@riverpod
Future<SourceId?> lostSubscription(Ref ref) {
  ref
    ..watch(deviceAccountProvider)
    ..watch(keptSubscriptionsProvider)
    ..watch(accountExchangeProvider);
  return ref.watch(accountExchangeProvider.notifier).lost();
}

/// The subscriptions of the device, as the account changes them.
final class _DeviceSubscriptions implements DeviceSubscriptions {
  const new(this._ref);

  final Ref _ref;

  @override
  Future<List<Subscription>> read() =>
      _ref.read(keptSubscriptionsProvider.future);

  @override
  Future<void> apply(SubscriptionChanges changes) =>
      _ref.read(subscriptionAdminProvider.notifier).follow(changes);
}

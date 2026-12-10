import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/data/live_streams.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'live_trouble.g.dart';

final _log = Logger('LiveTrouble');

/// What the provider of [source] says of the subscription, asked anew each
/// time it is read: see `XtreamClient.account`. It is asked once: the
/// trouble screen tries again itself.
@Riverpod(retry: _askOnce)
Future<AccountInfo> liveAccount(Ref ref, XtreamSource source) async {
  final streams = LiveStreams(
    source,
    redactor: ref.read(redactorProvider),
    clock: ref.read(clockProvider),
  );
  try {
    return await streams.account();
  } finally {
    streams.close();
  }
}

Duration? _askOnce(int retryCount, Object error) => null;

/// A version of a channel that did not play, and why.
typedef VersionTry = ({ChannelVersion version, PlaybackFailure failure});

/// What went wrong while watching a live channel, beyond one of its
/// versions: what « Quand ça ne va pas » shows (`DECISIONS.md`, point 6).
@immutable
sealed class LiveTrouble {
  const new({required this.at});

  /// When it went wrong.
  final DateTime at;

  /// How long until the app tries again by itself, the time shown; null
  /// when it waits to be asked.
  Duration? get retryEvery;
}

/// No version of the channel played, though the server answers: the
/// channel is down at the provider (`ErreurChaine.dc.html`).
final class ChannelTrouble extends LiveTrouble {
  /// The channel down since [at], after its versions were [tried].
  const new({required this.tried, required super.at});

  /// Its versions, each with why it did not play.
  final List<VersionTry> tried;

  @override
  Duration get retryEvery => const Duration(seconds: 30);
}

/// The device no longer reaches internet (`ErreurConnexion.dc.html`).
final class ConnectionTrouble extends LiveTrouble {
  /// The connection lost since [at].
  const new({required super.at});

  @override
  Duration get retryEvery => const Duration(seconds: 6);
}

/// Internet works, but the server of the subscription does not answer
/// (`ErreurServeur.dc.html`).
final class ServerTrouble extends LiveTrouble {
  /// The server silent since [at].
  const new({required super.at});

  @override
  Duration get retryEvery => const Duration(seconds: 30);
}

/// Why the provider no longer lets the subscription play.
enum AccountProblem {
  /// It has ended.
  expired,

  /// The provider has suspended it.
  suspended,

  /// The provider no longer knows its credentials.
  refused,
}

/// The subscription can no longer be used (`ErreurExpire.dc.html`): the
/// app checks it again each hour, and at each opening.
final class AccountTrouble extends LiveTrouble {
  /// The subscription stopped by [problem] since [at]; [endedAt], the end
  /// of an expired one, if the provider tells it.
  const new({required this.problem, required super.at, this.endedAt});

  /// Why.
  final AccountProblem problem;

  /// When an expired subscription ended.
  final DateTime? endedAt;

  /// The app checks again, unseen, this often.
  static const checkEvery = Duration(hours: 1);

  @override
  Duration? get retryEvery => null;
}

/// Another device uses the screens the subscription allows
/// (`ErreurEcran.dc.html`).
final class ScreensTrouble extends LiveTrouble {
  /// [used] of the [allowed] screens taken since [at]; [cut] when the
  /// stream stopped as it played.
  const new({
    required this.allowed,
    required this.used,
    required this.cut,
    required super.at,
  });

  /// The screens the subscription allows at once.
  final int allowed;

  /// The screens in use.
  final int used;

  /// The other device cut the stream that played here; else, the provider
  /// refused a stream while the other device plays.
  final bool cut;

  @override
  Duration? get retryEvery => null;
}

/// Tells where the [failure] of a stream comes from, as `DECISIONS.md`
/// (point 6) says: the system tells whether the device reaches internet
/// ([network]); the [account] tells whether the subscription is the cause;
/// else the channel is, and null is returned.
///
/// A stream not found, or that the device cannot play, is the fault of
/// its version: null, without asking anything, unless [lastVersion].
Future<LiveTrouble?> diagnose({
  required PlaybackFailure failure,
  required NetworkStatus network,
  required Future<AccountInfo> Function() account,
  required Clock clock,
  bool lastVersion = false,
}) async {
  if (!lastVersion &&
      (failure is StreamNotFound || failure is StreamUnplayable)) {
    return null;
  }
  final at = clock.now();
  final bool? internet;
  try {
    internet = await network.hasInternet();
  } on Exception catch (error) {
    // The device cannot tell: the account tells instead.
    _log.warning('The device did not tell its connection', error);
    return await _fromAccount(failure, account, at, internet: null);
  }
  if (internet == false) return ConnectionTrouble(at: at);
  return await _fromAccount(failure, account, at, internet: internet);
}

Future<LiveTrouble?> _fromAccount(
  PlaybackFailure failure,
  Future<AccountInfo> Function() account,
  DateTime at, {
  required bool? internet,
}) async {
  final AccountInfo info;
  try {
    info = await account();
  } on SourceFailure catch (error) {
    return switch (error) {
      // Unsure of internet, a server that does not answer is a lost
      // connection more likely than not.
      ServerUnreachable() || UnexpectedResponse() =>
        internet ?? false ? ServerTrouble(at: at) : ConnectionTrouble(at: at),
      _ => accountFailureOf(error, at: at),
    };
  }
  if (accountTroubleOf(info, at: at) case final trouble?) return trouble;
  final allowed = info.maxConnections;
  final used = info.activeConnections;
  if (allowed != null && allowed > 0 && used != null && used >= allowed) {
    return ScreensTrouble(
      allowed: allowed,
      used: used,
      cut: failure is StreamInterrupted,
      at: at,
    );
  }
  return null;
}

/// The trouble that stops the subscription, as the provider's [failure]
/// says at [at]; null when it says nothing of the subscription.
AccountTrouble? accountFailureOf(
  SourceFailure failure, {
  required DateTime at,
}) => switch (failure) {
  InvalidCredentials() => AccountTrouble(
    problem: AccountProblem.refused,
    at: at,
  ),
  SubscriptionExpired(:final endedAt) => AccountTrouble(
    problem: AccountProblem.expired,
    endedAt: endedAt,
    at: at,
  ),
  SubscriptionSuspended() => AccountTrouble(
    problem: AccountProblem.suspended,
    at: at,
  ),
  ServerUnreachable() ||
  UnexpectedResponse() ||
  SourceRequestCancelled() => null,
};

/// The trouble that stops the subscription, as its [info] says at [at]:
/// ended, or suspended; null when it can be used.
AccountTrouble? accountTroubleOf(AccountInfo info, {required DateTime at}) {
  final expiresAt = info.expiresAt;
  if (info.status == AccountStatus.expired ||
      (expiresAt != null && !expiresAt.isAfter(at))) {
    return AccountTrouble(
      problem: AccountProblem.expired,
      endedAt: expiresAt,
      at: at,
    );
  }
  if (info.status == AccountStatus.suspended) {
    return AccountTrouble(problem: AccountProblem.suspended, at: at);
  }
  return null;
}

import 'package:freezed_annotation/freezed_annotation.dart';

part 'source_failure.freezed.dart';

/// An expected failure while talking to a provider.
///
/// Each case leads to one of the "When it goes wrong" screens (DECISIONS.md,
/// point 6). None of them carries a URL, a credential or a server name.
@freezed
sealed class SourceFailure with _$SourceFailure implements Exception {
  /// No server of the source answered: neither the main one nor the backups.
  const factory serverUnreachable() = ServerUnreachable;

  /// The provider refused the user name or the password.
  const factory invalidCredentials() = InvalidCredentials;

  /// The subscription has ended, on [endedAt] when the provider says so.
  const factory subscriptionExpired({DateTime? endedAt}) = SubscriptionExpired;

  /// The provider has suspended the subscription.
  const factory subscriptionSuspended() = SubscriptionSuspended;

  /// The server answered something else than what was asked: it is probably
  /// not an IPTV server, or it is broken. [detail] is already redacted: it is
  /// shown in the "Details" panel, for the provider.
  const factory unexpectedResponse(String detail) = UnexpectedResponse;

  /// The app cancelled the request (quick zapping, screen left).
  const factory cancelled() = SourceRequestCancelled;
}

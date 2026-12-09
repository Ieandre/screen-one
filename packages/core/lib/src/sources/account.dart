import 'package:freezed_annotation/freezed_annotation.dart';

part 'account.freezed.dart';

/// State of a subscription, as the provider reports it.
enum AccountStatus {
  /// The subscription works.
  active,

  /// The subscription has ended.
  expired,

  /// The provider has suspended the subscription (banned or disabled).
  suspended,

  /// The provider reports another state.
  unknown,
}

/// What the provider says about a subscription.
@freezed
abstract class AccountInfo with _$AccountInfo {
  /// Creates the information of a subscription.
  const factory({
    required AccountStatus status,

    /// End of the subscription, `null` when it has none.
    DateTime? expiresAt,

    /// Number of screens allowed at the same time.
    int? maxConnections,

    /// Number of screens in use right now.
    int? activeConnections,

    /// Whether the subscription is a trial.
    @Default(false) bool isTrial,

    /// When the subscription was created.
    DateTime? createdAt,

    /// How far the server's clock is ahead of UTC. Event channels give the
    /// time of their match in it.
    Duration? serverUtcOffset,
  }) = _AccountInfo;
}

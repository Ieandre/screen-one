import 'package:freezed_annotation/freezed_annotation.dart';

part 'vault_failure.freezed.dart';

/// An expected failure of the place where the subscriptions are kept,
/// encrypted.
///
/// On some Android TV boxes, the system key that encrypts them fails. The
/// app then offers to enter the subscription again, instead of crashing
/// (DECISIONS.md, point 9).
@freezed
sealed class VaultFailure with _$VaultFailure implements Exception {
  /// What was kept can no longer be read: the system key failed, or what was
  /// kept is damaged.
  const factory unreadable() = VaultUnreadable;

  /// The subscription could not be kept.
  const factory unwritable() = VaultUnwritable;
}

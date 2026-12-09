import 'package:screen_one_core/src/errors/vault_failure.dart';
import 'package:screen_one_core/src/sources/subscription.dart';
import 'package:screen_one_core/src/sources/xtream_source.dart';

/// Where the subscriptions are kept, encrypted by the system (DECISIONS.md,
/// point 9): their addresses and credentials never lie in the clear on the
/// device.
abstract interface class SubscriptionVault {
  /// The subscriptions kept, in the order they were last changed.
  ///
  /// Throws [VaultFailure.unreadable] when they can no longer be read.
  Future<List<Subscription>> read();

  /// Keeps [subscription], in place of the one with the same id.
  ///
  /// Throws [VaultFailure.unwritable] when it cannot be kept.
  Future<void> keep(Subscription subscription);

  /// Forgets the subscription [id].
  ///
  /// Throws [VaultFailure.unwritable] when it cannot be forgotten.
  Future<void> forget(SourceId id);

  /// Forgets everything the vault holds, even what can no longer be read:
  /// before the subscriptions are entered again.
  ///
  /// Throws [VaultFailure.unwritable] when it cannot be emptied.
  Future<void> clear();
}

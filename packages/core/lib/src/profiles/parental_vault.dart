import 'package:screen_one_core/src/errors/vault_failure.dart';

/// Where the parental code and what it guards are kept, encrypted by the
/// system: the code never lies in the clear on the device (DECISIONS.md,
/// point 6: one code for the whole device).
abstract interface class ParentalVault {
  /// Whether a code was made.
  ///
  /// Throws [VaultFailure.unreadable] when it can no longer be read.
  Future<bool> hasCode();

  /// Whether [code] is the code kept.
  ///
  /// Throws [VaultFailure.unreadable] when it can no longer be read.
  Future<bool> isCode(String code);

  /// Keeps [code] as the code, in place of the one before.
  ///
  /// Throws [VaultFailure.unwritable] when it cannot be kept.
  Future<void> keepCode(String code);

  /// Whether the contents for adults show, but on a child's profile: hidden
  /// until the code shows them.
  ///
  /// Throws [VaultFailure.unreadable] when it can no longer be read.
  Future<bool> showsAdults();

  /// Shows the contents for adults, or hides them.
  ///
  /// Throws [VaultFailure.unwritable] when it cannot be kept.
  Future<void> showAdults({required bool shown});
}

/// Where the user's own key of the metadata source is kept, encrypted:
/// « Ma propre clé TMDB » (DECISIONS.md, point 5).
abstract interface class ApiKeyVault {
  /// The key kept; null when there is none.
  ///
  /// Throws `VaultFailure.unreadable` when it can no longer be read.
  Future<String?> read();

  /// Keeps [key] in place of the one kept; none forgets it.
  ///
  /// Throws `VaultFailure.unwritable` when it cannot be kept.
  Future<void> keep(String? key);
}

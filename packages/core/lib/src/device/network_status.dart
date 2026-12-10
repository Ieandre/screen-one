/// What the device knows of its way to internet, and its network settings.
///
/// When a stream stops, it tells a lost connection of the device from a
/// server that does not answer (`DECISIONS.md`, point 6, « Quand ça ne va
/// pas »).
abstract interface class NetworkStatus {
  /// Whether the device reaches internet, as its system tells it; null when
  /// the system cannot tell.
  Future<bool?> hasInternet();

  /// Opens the network settings of the device: those of the box, or of
  /// Windows.
  Future<void> openSettings();
}

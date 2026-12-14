/// Where the settings of the device are kept (Paramètres): each under a
/// stable key, with when it was last changed (DECISIONS.md, point 7).
///
/// `DeviceSettings` reads and writes them.
abstract interface class SettingsRepository {
  /// Every setting that has a value, by key.
  Future<Map<String, String>> read();

  /// Gives each key of [changes] its value, or removes it when the value is
  /// null; each setting written notes that it changed [at].
  Future<void> write(Map<String, String?> changes, {required DateTime at});
}

import 'dart:convert';

import 'package:screen_one_account/screen_one_account.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// What the device remembers of its exchanges with the account, among its
/// settings: neither an address nor a credential.
final class ExchangeMemory {
  /// The memory kept in [_settings].
  const new(this._settings, this._clock);

  final SettingsRepository _settings;
  final Clock _clock;

  static const _name = 'account.exchange';

  /// Written while the device leaves its account: cut short, the next
  /// opening ends it.
  static const _leaving = 'leaving';

  /// What is remembered of the account [userId]; nothing for another one.
  Future<SyncMemory> read(String userId) async {
    final kept = (await _settings.read())[_name];
    if (kept == null || kept == _leaving) return const SyncMemory();
    try {
      if (jsonDecode(kept) case {'user': final String user, 'memory': final it}
          when user == userId) {
        return SyncMemory.fromJson(it);
      }
    } on FormatException {
      // Everything is read again, as the first time.
    }
    return const SyncMemory();
  }

  /// Remembers [memory] of the account [userId].
  Future<void> keep(String userId, SyncMemory memory) =>
      _write(jsonEncode({'user': userId, 'memory': memory}));

  /// Whether the device was leaving its account when the app closed.
  Future<bool> get isLeaving async =>
      (await _settings.read())[_name] == _leaving;

  /// The device begins to leave its account.
  Future<void> leave() => _write(_leaving);

  /// Remembers nothing.
  Future<void> forget() => _write(null);

  Future<void> _write(String? value) =>
      _settings.write({_name: value}, at: _clock.now());
}

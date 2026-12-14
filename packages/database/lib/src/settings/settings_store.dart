import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';

/// The settings of the device, kept in the local database.
final class SettingsStore implements SettingsRepository {
  /// The settings kept in [_database].
  const new(this._database);

  final ScreenOneDatabase _database;

  $SettingValuesTable get _table => _database.settingValues;

  @override
  Future<Map<String, String>> read() async {
    final rows = await (_database.select(
      _table,
    )..where((s) => s.value.isNotNull())).get();
    return {for (final row in rows) row.key: row.value!};
  }

  @override
  Future<void> write(Map<String, String?> changes, {required DateTime at}) {
    final modifiedAt = toSeconds(at)!;
    return _database.batch((batch) {
      for (final MapEntry(:key, :value) in changes.entries) {
        batch.insert(
          _table,
          SettingValuesCompanion.insert(
            key: key,
            value: Value(value),
            modifiedAt: modifiedAt,
          ),
          onConflict: DoUpdate(
            (_) => SettingValuesCompanion(
              value: Value(value),
              modifiedAt: Value(modifiedAt),
            ),
          ),
        );
      }
    });
  }
}

import 'package:drift/drift.dart';
import 'package:screen_one_database/src/database.dart';

/// The profiles deleted, remembered so that no other device of the account
/// brings them back (DECISIONS.md, point 7).
extension DeletedProfiles on ScreenOneDatabase {
  // Among the settings, whose rows already keep when they were emptied.
  static const _prefix = 'profile.';
  static const _suffix = '.deleted';

  /// When each profile deleted was, in seconds since 1970, by its id.
  Future<Map<String, int>> deletedProfiles() async {
    final rows = await (select(settingValues)..where(_isDeletion)).get();
    return {
      for (final row in rows)
        row.key.substring(_prefix.length, row.key.length - _suffix.length):
            row.modifiedAt,
    };
  }

  static Expression<bool> _isDeletion($SettingValuesTable row) =>
      row.key.like('$_prefix%$_suffix');

  /// Forgets which profiles were deleted: the device leaves its account.
  Future<void> forgetDeletedProfiles() =>
      (delete(settingValues)..where(_isDeletion)).go();

  /// Deletes the profile [id] with what it kept, as of [at], in seconds
  /// since 1970.
  Future<void> deleteProfile(
    String id, {
    required int at,
  }) => transaction(() async {
    await (delete(
      watchProgresses,
    )..where((row) => row.profileId.equals(id))).go();
    await (delete(
      myListEntries,
    )..where((row) => row.profileId.equals(id))).go();
    await (delete(titleChoices)..where((row) => row.profileId.equals(id))).go();
    await (delete(
      recentChannels,
    )..where((row) => row.profileId.equals(id))).go();
    await (delete(
      recentSearches,
    )..where((row) => row.profileId.equals(id))).go();
    await (delete(profiles)..where((row) => row.id.equals(id))).go();
    await into(settingValues).insertOnConflictUpdate(
      SettingValuesCompanion.insert(key: '$_prefix$id$_suffix', modifiedAt: at),
    );
  });
}

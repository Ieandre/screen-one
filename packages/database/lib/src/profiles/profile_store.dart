import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';
import 'package:screen_one_database/src/profiles/deleted_profiles.dart';

/// The profiles of the device, kept in the local database.
final class ProfileStore implements ProfileRepository {
  /// The profiles kept in [_database].
  const new(this._database);

  final ScreenOneDatabase _database;

  $ProfilesTable get _table => _database.profiles;

  @override
  Future<List<Profile>> profiles() async {
    final rows =
        await (_database.select(_table)..orderBy([
              (p) => OrderingTerm(expression: p.createdAt),
              (p) => OrderingTerm(expression: p.id),
            ]))
            .get();
    return [
      for (final row in rows)
        Profile(
          id: ProfileId(row.id),
          name: row.name,
          color: row.color,
          kid: row.kid,
          createdAt: fromSeconds(row.createdAt)!,
          modifiedAt: fromSeconds(row.modifiedAt)!,
          chosenAt: fromSeconds(row.chosenAt),
        ),
    ];
  }

  @override
  Future<void> save(Profile profile) => _database
      .into(_table)
      .insertOnConflictUpdate(
        ProfilesCompanion.insert(
          id: profile.id.value,
          name: profile.name,
          color: profile.color,
          kid: profile.kid,
          createdAt: toSeconds(profile.createdAt)!,
          modifiedAt: toSeconds(profile.modifiedAt)!,
          chosenAt: Value(toSeconds(profile.chosenAt)),
        ),
      );

  @override
  Future<void> delete(ProfileId id, {required DateTime at}) =>
      _database.deleteProfile(id.value, at: toSeconds(at)!);

  @override
  Future<void> chosen(ProfileId id, {required DateTime at}) =>
      (_database.update(_table)..where((row) => row.id.equals(id.value))).write(
        ProfilesCompanion(chosenAt: Value(toSeconds(at))),
      );
}

import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';

/// « Recherches récentes », kept in the local database.
final class RecentSearchesStore implements RecentSearchesRepository {
  /// The searches kept in [_database].
  const new(this._database);

  final ScreenOneDatabase _database;

  $RecentSearchesTable get _searches => _database.recentSearches;

  @override
  Future<List<RecentSearch>> recent() async {
    final rows =
        await (_database.select(_searches)
              ..orderBy([
                (s) => OrderingTerm.desc(s.modifiedAt),
                (s) => OrderingTerm.asc(s.searchKey),
              ])
              ..limit(recentSearchesKept))
            .get();
    return [
      for (final row in rows)
        (query: row.query, searchedAt: fromSeconds(row.modifiedAt)!),
    ];
  }

  @override
  Future<void> searched(String query, {required DateTime at}) {
    final key = searchKeyOf(query);
    if (key.isEmpty) return Future.value();
    return _database.transaction(() async {
      await _database
          .into(_searches)
          .insertOnConflictUpdate(
            RecentSearchesCompanion.insert(
              searchKey: key,
              query: query.trim(),
              modifiedAt: toSeconds(at)!,
            ),
          );
      // Beyond the last ones, a search is no longer recent.
      final kept =
          await (_database.selectOnly(_searches)
                ..addColumns([_searches.searchKey])
                ..orderBy([
                  OrderingTerm.desc(_searches.modifiedAt),
                  OrderingTerm.asc(_searches.searchKey),
                ])
                ..limit(recentSearchesKept))
              .map((row) => row.read(_searches.searchKey)!)
              .get();
      await (_database.delete(
        _searches,
      )..where((s) => s.searchKey.isNotIn(kept))).go();
    });
  }
}

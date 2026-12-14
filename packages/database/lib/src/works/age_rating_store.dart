import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';

/// The age ratings of the titles, kept in the local database: the works of
/// a child's profile are those rated for its age (`WorkStore`).
final class AgeRatingStore implements AgeRatingRepository {
  /// The ratings kept in [_database].
  const new(this._database);

  final ScreenOneDatabase _database;

  @override
  Future<void> save(
    CatalogKind kind,
    int id,
    String country, {
    required int? age,
    required DateTime at,
  }) => _database
      .into(_database.ageRatings)
      .insertOnConflictUpdate(
        AgeRatingsCompanion.insert(
          kind: kind,
          id: id,
          country: country.toUpperCase(),
          age: Value(age),
          checkedAt: toSeconds(at)!,
        ),
      );

  @override
  Future<List<({CatalogKind kind, int id})>> unrated(
    SourceId source,
    String country, {
    required Set<String> languages,
    required DateTime retryBefore,
    int limit = 50,
  }) async {
    final where = StringBuffer();
    final variables = <Variable<Object>>[];
    if (languages.isNotEmpty) {
      final tests = List.filled(languages.length, 'w.languages LIKE ?');
      where.write(' AND (${tests.join(' OR ')})');
      variables.addAll([
        for (final language in languages) Variable('%,$language,%'),
      ]);
    }
    // Along the index of the popularity of the works: the titles shown
    // first are rated first.
    final rows = await _database
        .customSelect(
          'SELECT m.kind AS kind, m.metadata_id AS id FROM works w '
          'JOIN work_matches m ON m.source_id = ? '
          'AND m.kind = w.kind AND m.work = w."key" '
          'LEFT JOIN age_ratings r ON r.kind = m.kind '
          'AND r.id = m.metadata_id AND r.country = ? '
          'WHERE w.source = (SELECT "key" FROM sources WHERE source_id = ?) '
          'AND m.metadata_id IS NOT NULL '
          'AND (r.id IS NULL OR (r.age IS NULL AND r.checked_at < ?))$where '
          'ORDER BY w.rank_popularity DESC, w.added_at DESC, w.id DESC '
          'LIMIT ?',
          variables: [
            Variable(source.value),
            Variable(country.toUpperCase()),
            Variable(source.value),
            Variable(toSeconds(retryBefore)),
            ...variables,
            Variable(limit),
          ],
          readsFrom: {
            _database.works,
            _database.workMatches,
            _database.ageRatings,
          },
        )
        .get();
    // Two works may be matched with the same title.
    final titles = <({CatalogKind kind, int id})>{
      for (final row in rows)
        (
          kind: CatalogKind.values[row.read<int>('kind')],
          id: row.read<int>('id'),
        ),
    };
    return titles.toList();
  }
}

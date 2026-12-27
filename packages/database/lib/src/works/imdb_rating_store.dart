import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';
import 'package:screen_one_database/src/works/ranks.dart';

/// The ratings of IMDb of the titles of the catalog, kept in the local
/// database: the cards and the order « Mieux notés » read them
/// (`WorkStore`).
final class ImdbRatingStore implements ImdbRatingRepository {
  /// The ratings kept in [_database].
  const new(this._database);

  final ScreenOneDatabase _database;

  $ImdbRatingsTable get _ratings => _database.imdbRatings;

  @override
  Future<({int? imdb, ImdbRating? rating})?> of(
    CatalogKind kind,
    int id,
  ) async {
    final row =
        await (_database.select(_ratings)
              ..where((r) => r.kind.equalsValue(kind) & r.id.equals(id)))
            .getSingleOrNull();
    if (row == null) return null;
    return (imdb: row.imdb, rating: _rating(row.average, row.votes));
  }

  @override
  Future<void> save(List<ImdbTitle> titles, {required DateTime at}) =>
      _database.transaction(() async {
        await _database.batch((batch) {
          batch.insertAllOnConflictUpdate(_ratings, [
            for (final title in titles)
              ImdbRatingsCompanion.insert(
                kind: title.kind,
                id: title.id,
                imdb: Value(title.imdb),
                average: Value(title.rating?.average),
                votes: Value(title.rating?.votes),
                checkedAt: toSeconds(at)!,
              ),
          ]);
        });
        final works = <CatalogKind, Set<String>>{};
        for (final title in titles) {
          (works[title.kind] ??= {}).add(title.work.value);
        }
        for (final MapEntry(key: kind, value: keys) in works.entries) {
          final all = keys.toList();
          // SQLite takes up to 999 values in a query.
          for (var start = 0; start < all.length; start += 500) {
            final chunk = all.skip(start).take(500).toList();
            await _database.customUpdate(
              rankWorks(
                // Every source: another one may hold the same work.
                'source IN (SELECT "key" FROM sources) AND kind = ? '
                'AND "key" IN (${List.filled(chunk.length, '?').join(', ')})',
              ),
              variables: [
                Variable(kind.index),
                for (final work in chunk) Variable(work),
              ],
              updates: {_database.works},
            );
          }
        }
      });

  @override
  Future<({List<ImdbTitle> titles, WorkKey? reached})> unlinked(
    SourceId source,
    CatalogKind kind, {
    required Set<String> languages,
    required DateTime retryBefore,
    WorkKey? after,
    int among = 200,
  }) async {
    const reached =
        '(SELECT p.rank_popularity, IFNULL(p.added_at, -1), p.id '
        'FROM works p WHERE p.source = s."key" AND p.kind = ?2 '
        'AND p."key" = ?3)';
    final works = await _database
        .customSelect(
          'SELECT w."key" AS work, w.languages AS languages FROM sources s '
          'JOIN works w ON w.source = s."key" AND w.kind = ?2 '
          'WHERE s.source_id = ?1 AND w.rank_popularity IS NOT NULL '
          '${after == null ? '' : 'AND w.rank_popularity <= '
                    '(SELECT p.rank_popularity FROM works p '
                    'WHERE p.source = s."key" AND p.kind = ?2 '
                    'AND p."key" = ?3) '
                    'AND (w.rank_popularity, IFNULL(w.added_at, -1), w.id) '
                    '< $reached '}'
          'ORDER BY w.rank_popularity DESC, w.added_at DESC, w.id DESC '
          'LIMIT ${after == null ? '?3' : '?4'}',
          variables: [
            Variable(source.value),
            Variable(kind.index),
            if (after != null) Variable(after.value),
            Variable(among),
          ],
          readsFrom: {_database.works},
        )
        .get();
    if (works.isEmpty) return (titles: const <ImdbTitle>[], reached: null);
    final spoken = [
      for (final row in works)
        if (languages.isEmpty ||
            languages.any(
              (it) => row.read<String>('languages').contains(',$it,'),
            ))
          row.read<String>('work'),
    ];
    final found = {
      for (final title in await _titles(
        'SELECT m.kind AS kind, m.metadata_id AS id, m.work AS work, '
        'i.imdb AS imdb, i.average AS average, i.votes AS votes '
        'FROM work_matches m '
        'LEFT JOIN imdb_ratings i ON i.kind = m.kind AND i.id = m.metadata_id '
        'WHERE m.source_id = ? AND m.kind = ? AND m.metadata_id IS NOT NULL '
        'AND (i.id IS NULL OR (i.imdb IS NULL AND i.checked_at < ?)) '
        'AND m.work IN (${List.filled(spoken.length, '?').join(', ')})',
        [
          Variable(source.value),
          Variable(kind.index),
          Variable(toSeconds(retryBefore)),
          for (final work in spoken) Variable(work),
        ],
      ))
        title.work.value: title,
    };
    return (
      titles: [for (final work in spoken) ?found[work]],
      reached: WorkKey(works.last.read<String>('work')),
    );
  }

  @override
  Future<List<ImdbTitle>> linked(
    SourceId source, {
    ImdbTitle? after,
    int limit = 500,
  }) => _titles(
    // Along the primary key of the matches: a page never reads those before.
    'SELECT m.kind AS kind, m.metadata_id AS id, m.work AS work, '
    'i.imdb AS imdb, i.average AS average, i.votes AS votes '
    'FROM work_matches m '
    'CROSS JOIN imdb_ratings i ON i.kind = m.kind AND i.id = m.metadata_id '
    'WHERE m.source_id = ? AND (m.kind, m.work) > (?, ?) '
    'AND i.imdb IS NOT NULL ORDER BY m.kind, m.work LIMIT ?',
    [
      Variable(source.value),
      Variable(after?.kind.index ?? -1),
      Variable(after?.work.value ?? ''),
      Variable(limit),
    ],
  );

  Future<List<ImdbTitle>> _titles(
    String query,
    List<Variable<Object>> variables,
  ) async {
    final rows = await _database
        .customSelect(
          query,
          variables: variables,
          readsFrom: {_database.works, _database.workMatches, _ratings},
        )
        .get();
    return [
      for (final row in rows)
        ImdbTitle(
          kind: CatalogKind.values[row.read<int>('kind')],
          id: row.read<int>('id'),
          work: WorkKey(row.read<String>('work')),
          imdb: row.read<int?>('imdb'),
          rating: _rating(
            row.read<double?>('average'),
            row.read<int?>('votes'),
          ),
        ),
    ];
  }

  static ImdbRating? _rating(double? average, int? votes) =>
      average == null || votes == null
      ? null
      : ImdbRating(average: average, votes: votes);
}

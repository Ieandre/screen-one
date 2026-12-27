import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';
import 'package:screen_one_database/src/works/ranks.dart';
import 'package:screen_one_database/src/works/search_index.dart';
import 'package:screen_one_database/src/works/work_columns.dart';
import 'package:screen_one_database/src/works/work_pages.dart';
import 'package:screen_one_database/src/works/work_store.dart';

/// What the device keeps of the metadata source and of the provider's
/// detailed pages, in the local database.
final class MetadataStore implements MetadataCache {
  /// The metadata kept in [_database].
  const new(this._database);

  final ScreenOneDatabase _database;

  $WorkMatchesTable get _matches => _database.workMatches;

  @override
  Future<WorkMatch?> match(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
  ) async {
    final row = await _matchRow(source, kind, work);
    if (row == null) return null;
    return WorkMatch(
      metadataId: row.metadataId,
      method: row.method,
      confidence: row.confidence,
      matchedAt: fromSeconds(row.matchedAt)!,
    );
  }

  @override
  Future<void> saveMatch(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    WorkMatch match,
  ) => _database.transaction(() async {
    final kept = await _matchRow(source, kind, work);
    if (kept?.method == MatchMethod.manual &&
        match.method != MatchMethod.manual) {
      return;
    }
    await _database
        .into(_matches)
        .insertOnConflictUpdate(
          WorkMatchesCompanion.insert(
            sourceId: source.value,
            kind: kind,
            work: work.value,
            metadataId: Value(match.metadataId),
            method: match.method,
            confidence: match.confidence,
            matchedAt: toSeconds(match.matchedAt)!,
          ),
        );
    const where =
        'source = (SELECT "key" FROM sources WHERE source_id = ?) '
        'AND kind = ? AND "key" = ?';
    final variables = [
      Variable<Object>(source.value),
      Variable<Object>(kind.index),
      Variable<Object>(work.value),
    ];
    await _database.customUpdate(
      rankWorks(where),
      variables: variables,
      updates: {_database.works},
    );
    // Its names, as the metadata source writes them, for the search.
    await _database.customUpdate(indexWorks(where), variables: variables);
    await WorkPages(_database)
        .matched(source, kind, work, {?kept?.metadataId, ?match.metadataId});
  });

  @override
  Future<void> saveSummaries(
    List<TitleSummary> titles,
    MetadataLanguage language, {
    required DateTime at,
  }) async {
    if (titles.isEmpty) return;
    final tag = languageTag(language);
    final savedAt = toSeconds(at)!;
    await _database.batch((batch) {
      batch.insertAllOnConflictUpdate(_database.titleSummaries, [
        for (final title in titles)
          TitleSummariesCompanion.insert(
            kind: title.kind,
            id: title.id,
            language: tag,
            title: title.title,
            originalTitle: Value(title.originalTitle),
            originalLanguage: Value(title.originalLanguage),
            releasedAt: Value(toSeconds(title.releaseDate)),
            overview: Value(title.overview),
            genres: joinNames({for (final genre in title.genres) genre.name}),
            voteAverage: Value(title.voteAverage),
            voteCount: title.voteCount,
            popularity: title.popularity,
            poster: Value(title.poster?.toString()),
            backdrop: Value(title.backdrop?.toString()),
            savedAt: savedAt,
          ),
      ]);
    });
    // The works matched before their summary was kept: only a match given
    // by the provider, along the index of the titles (`work_matches_title`).
    for (final kind in {for (final title in titles) title.kind}) {
      final all = [
        for (final title in titles)
          if (title.kind == kind) title.id,
      ];
      // SQLite takes up to 999 values in a query.
      for (var start = 0; start < all.length; start += 500) {
        final ids = all.skip(start).take(500).toList();
        final where =
            'EXISTS (SELECT 1 FROM work_matches m '
            'JOIN sources s ON s.source_id = m.source_id '
            'WHERE m.method = ${MatchMethod.provider.index} AND m.kind = ? '
            'AND m.metadata_id IN (${List.filled(ids.length, '?').join(', ')}) '
            'AND s."key" = works.source AND m.kind = works.kind '
            'AND m.work = works."key")';
        final variables = [
          Variable<Object>(kind.index),
          for (final id in ids) Variable<Object>(id),
        ];
        await _database.customUpdate(
          rankWorks(where),
          variables: variables,
          updates: {_database.works},
        );
        await _database.customUpdate(indexWorks(where), variables: variables);
      }
    }
  }

  @override
  Future<TitleSummary?> summary(
    CatalogKind kind,
    int id,
    MetadataLanguage language,
  ) async {
    final table = _database.titleSummaries;
    final row =
        await (_database.select(table)..where(
              (t) =>
                  t.kind.equalsValue(kind) &
                  t.id.equals(id) &
                  t.language.equals(languageTag(language)),
            ))
            .getSingleOrNull();
    if (row == null) return null;
    return TitleSummary(
      id: row.id,
      kind: row.kind,
      title: row.title,
      originalTitle: row.originalTitle,
      originalLanguage: row.originalLanguage,
      releaseDate: fromSeconds(row.releasedAt),
      overview: row.overview,
      genres: genresOf(row.genres),
      voteAverage: row.voteAverage,
      voteCount: row.voteCount,
      popularity: row.popularity,
      poster: uriOf(row.poster),
      backdrop: uriOf(row.backdrop),
    );
  }

  @override
  Future<CachedText?> read(String key) async {
    final table = _database.cachedTexts;
    final row = await (_database.select(
      table,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    if (row == null) return null;
    return CachedText(text: row.body, savedAt: fromSeconds(row.savedAt)!);
  }

  @override
  Future<void> write(String key, String text, {required DateTime at}) =>
      _database
          .into(_database.cachedTexts)
          .insertOnConflictUpdate(
            CachedTextsCompanion.insert(
              key: key,
              body: text,
              savedAt: toSeconds(at)!,
            ),
          );

  Future<WorkMatchRow?> _matchRow(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
  ) =>
      (_database.select(_matches)..where(
            (m) =>
                m.sourceId.equals(source.value) &
                m.kind.equalsValue(kind) &
                m.work.equals(work.value),
          ))
          .getSingleOrNull();
}

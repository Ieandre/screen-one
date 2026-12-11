import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';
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

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';

/// Rows written at once: enough to be quick, few enough to keep the memory
/// low.
const _chunkSize = 2000;

/// The works of the catalog, kept in the local database.
final class WorkStore implements WorkRepository {
  /// The works kept in [_database].
  const new(this._database);

  final ScreenOneDatabase _database;

  @override
  Future<void> replace(
    SourceId source,
    CatalogKind kind,
    List<Work> works,
  ) async {
    await _database.customStatement(
      'INSERT OR IGNORE INTO sources (source_id) VALUES (?)',
      [source.value],
    );
    final key = (await _database.sourceKey(source))!;
    final table = _database.works;
    await _database.transaction(() async {
      await (_database.delete(
        table,
      )..where((w) => w.source.equals(key) & w.kind.equalsValue(kind))).go();
      // Row numbers follow the ones already used, whatever the source.
      final last = await _database
          .customSelect('SELECT MAX(id) AS last FROM works')
          .getSingle();
      final first = (last.read<int?>('last') ?? 0) + 1;
      for (var start = 0; start < works.length; start += _chunkSize) {
        final chunk = works.skip(start).take(_chunkSize).toList();
        await _database.batch((batch) {
          batch.insertAll(table, [
            for (final (index, work) in chunk.indexed)
              _row(first + start + index, key, kind, work),
          ]);
        });
      }
    });
  }

  @override
  Future<List<CatalogTitle>> titles(
    SourceId source,
    CatalogKind kind, {
    required Set<String> languages,
    required MetadataLanguage metadata,
    WorkOrder order = WorkOrder.added,
    Genre? genre,
    int offset = 0,
    int limit = 40,
  }) {
    final where = StringBuffer();
    final variables = <Variable<Object>>[];
    _languagesFilter(where, variables, languages);
    if (genre != null) {
      where.write(' AND (w.genres LIKE ? OR t.genres LIKE ?)');
      final pattern = '%,${genre.name},%';
      variables.addAll([Variable(pattern), Variable(pattern)]);
    }
    return _select(
      source,
      kind,
      metadata,
      where: '$where',
      variables: variables,
      orderBy: _orders[order]!,
      limit: limit,
      offset: offset,
    );
  }

  @override
  Future<List<CatalogTitle>> titlesOf(
    SourceId source,
    CatalogKind kind,
    List<WorkKey> keys, {
    required MetadataLanguage metadata,
  }) async {
    if (keys.isEmpty) return const [];
    final found = <WorkKey, CatalogTitle>{};
    // SQLite takes up to 999 values in a query: a few hundred keys at once.
    for (var start = 0; start < keys.length; start += 500) {
      final chunk = keys.skip(start).take(500).toList();
      final titles = await _select(
        source,
        kind,
        metadata,
        where: ' AND w."key" IN (${List.filled(chunk.length, '?').join(', ')})',
        variables: [for (final key in chunk) Variable(key.value)],
        orderBy: 'w.id',
      );
      for (final title in titles) {
        found[title.work.key] = title;
      }
    }
    return [for (final key in keys) ?found[key]];
  }

  @override
  Future<List<CatalogTitle>> titled(
    SourceId source,
    CatalogKind kind,
    Set<String> titleKeys, {
    required Set<String> languages,
    required MetadataLanguage metadata,
  }) async {
    if (titleKeys.isEmpty) return const [];
    final titles = <CatalogTitle>[];
    final keys = titleKeys.toList();
    for (var start = 0; start < keys.length; start += 500) {
      final chunk = keys.skip(start).take(500).toList();
      final where = StringBuffer(
        ' AND w.title_key IN (${List.filled(chunk.length, '?').join(', ')})',
      );
      final variables = <Variable<Object>>[
        for (final key in chunk) Variable(key),
      ];
      _languagesFilter(where, variables, languages);
      titles.addAll(
        await _select(
          source,
          kind,
          metadata,
          where: '$where',
          variables: variables,
          orderBy: 'w.id',
        ),
      );
    }
    return titles;
  }

  @override
  Future<List<Work>> unmatched(
    SourceId source,
    CatalogKind kind, {
    required Set<String> languages,
    int limit = 50,
  }) async {
    final where = StringBuffer(' AND m.work IS NULL');
    final variables = <Variable<Object>>[];
    _languagesFilter(where, variables, languages);
    final rows = await _database
        .customSelect(
          'SELECT $_workColumns FROM works w '
          'JOIN sources s ON s."key" = w.source '
          'LEFT JOIN work_matches m ON m.source_id = s.source_id '
          'AND m.kind = w.kind AND m.work = w."key" '
          'WHERE s.source_id = ? AND w.kind = ?$where '
          'ORDER BY ${_orders[WorkOrder.added]} LIMIT ?',
          variables: [
            Variable(source.value),
            Variable(kind.index),
            ...variables,
            Variable(limit),
          ],
          readsFrom: {_database.works, _database.workMatches},
        )
        .get();
    return [for (final row in rows) _work(row, kind)];
  }

  Future<List<CatalogTitle>> _select(
    SourceId source,
    CatalogKind kind,
    MetadataLanguage metadata, {
    required String where,
    required List<Variable<Object>> variables,
    required String orderBy,
    int? limit,
    int offset = 0,
  }) async {
    final rows = await _database
        .customSelect(
          'SELECT $_workColumns, $_summaryColumns FROM works w '
          'JOIN sources s ON s."key" = w.source '
          'LEFT JOIN work_matches m ON m.source_id = s.source_id '
          'AND m.kind = w.kind AND m.work = w."key" '
          'LEFT JOIN title_summaries t ON t.kind = w.kind '
          'AND t.id = m.metadata_id AND t.language = ? '
          'WHERE s.source_id = ? AND w.kind = ?$where '
          'ORDER BY $orderBy'
          '${limit == null ? '' : ' LIMIT ? OFFSET ?'}',
          variables: [
            Variable(languageTag(metadata)),
            Variable(source.value),
            Variable(kind.index),
            ...variables,
            if (limit != null) ...[Variable(limit), Variable(offset)],
          ],
          readsFrom: {
            _database.works,
            _database.workMatches,
            _database.titleSummaries,
          },
        )
        .get();
    return [
      for (final row in rows)
        CatalogTitle(work: _work(row, kind), metadata: _summary(row, kind)),
    ];
  }

  static void _languagesFilter(
    StringBuffer where,
    List<Variable<Object>> variables,
    Set<String> languages,
  ) {
    if (languages.isEmpty) return;
    final tests = List.filled(languages.length, 'w.languages LIKE ?');
    where.write(' AND (${tests.join(' OR ')})');
    variables.addAll([
      for (final language in languages) Variable('%,$language,%'),
    ]);
  }

  static WorksCompanion _row(int id, int source, CatalogKind kind, Work work) {
    final year = work.year;
    return WorksCompanion.insert(
      id: Value(id),
      source: source,
      kind: kind,
      key: work.key.value,
      title: work.title,
      titleKey: work.titleKey,
      year: Value(year),
      releasedAt: Value(year == null ? null : toSeconds(DateTime.utc(year))),
      poster: Value(work.poster?.toString()),
      backdrop: Value(work.backdrop?.toString()),
      addedAt: Value(toSeconds(work.addedAt)),
      languages: joinNames(work.languages),
      genres: joinNames({for (final genre in work.genres) genre.name}),
      plot: Value(work.plot),
      versions: jsonEncode([
        for (final version in work.versions) version.toJson(),
      ]),
    );
  }

  static Work _work(QueryRow row, CatalogKind kind) {
    final versions =
        jsonDecode(row.read<String>('w_versions')) as List<Object?>;
    return Work(
      key: WorkKey(row.read<String>('w_key')),
      kind: kind,
      title: row.read<String>('w_title'),
      titleKey: row.read<String>('w_title_key'),
      year: row.read<int?>('w_year'),
      poster: uriOf(row.read<String?>('w_poster')),
      backdrop: uriOf(row.read<String?>('w_backdrop')),
      addedAt: fromSeconds(row.read<int?>('w_added_at')),
      languages: splitNames(row.read<String>('w_languages')),
      genres: genresOf(row.read<String>('w_genres')),
      plot: row.read<String?>('w_plot'),
      versions: [
        for (final version in versions)
          WorkVersion.fromJson(version! as Map<String, Object?>),
      ],
    );
  }

  static TitleSummary? _summary(QueryRow row, CatalogKind kind) {
    final id = row.read<int?>('t_id');
    if (id == null) return null;
    return TitleSummary(
      id: id,
      kind: kind,
      title: row.read<String>('t_title'),
      originalTitle: row.read<String?>('t_original_title'),
      originalLanguage: row.read<String?>('t_original_language'),
      releaseDate: fromSeconds(row.read<int?>('t_released_at')),
      overview: row.read<String?>('t_overview'),
      genres: genresOf(row.read<String>('t_genres')),
      voteAverage: row.read<double?>('t_vote_average'),
      voteCount: row.read<int>('t_vote_count'),
      popularity: row.read<double>('t_popularity'),
      poster: uriOf(row.read<String?>('t_poster')),
      backdrop: uriOf(row.read<String?>('t_backdrop')),
    );
  }
}

const _workColumns =
    'w."key" AS w_key, w.title AS w_title, w.title_key AS w_title_key, '
    'w.year AS w_year, w.poster AS w_poster, w.backdrop AS w_backdrop, '
    'w.added_at AS w_added_at, w.languages AS w_languages, '
    'w.genres AS w_genres, w.plot AS w_plot, w.versions AS w_versions';

const _summaryColumns =
    't.id AS t_id, t.title AS t_title, t.original_title AS t_original_title, '
    't.original_language AS t_original_language, '
    't.released_at AS t_released_at, t.overview AS t_overview, '
    't.genres AS t_genres, t.vote_average AS t_vote_average, '
    't.vote_count AS t_vote_count, t.popularity AS t_popularity, '
    't.poster AS t_poster, t.backdrop AS t_backdrop';

/// The ORDER BY of each order. The works without a value come last; the
/// row number breaks ties, so that pages never overlap.
const Map<WorkOrder, String> _orders = {
  WorkOrder.added: 'w.added_at IS NULL, w.added_at DESC, w.id',
  WorkOrder.popular:
      't.popularity IS NULL, t.popularity DESC, w.added_at DESC, w.id',
  WorkOrder.released:
      'COALESCE(t.released_at, w.released_at) IS NULL, '
      'COALESCE(t.released_at, w.released_at) DESC, w.id',
  WorkOrder.rating:
      '(t.vote_count >= 50) IS NOT 1, t.vote_average IS NULL, '
      't.vote_average DESC, t.vote_count DESC, w.id',
  WorkOrder.title: 'w.title_key, w.id',
};

/// The tag of [language] in the tables: `fr-FR`.
String languageTag(MetadataLanguage language) =>
    '${language.language}-${language.country}';

/// [names], each between commas (`,fr,en,`): one is found with
/// `LIKE '%,fr,%'`.
String joinNames(Iterable<String> names) =>
    names.isEmpty ? ',' : ',${names.join(',')},';

/// The names joined by [joinNames].
Set<String> splitNames(String text) => {
  for (final name in text.split(','))
    if (name.isNotEmpty) name,
};

/// The genres joined by [joinNames]; unknown names are skipped.
Set<Genre> genresOf(String text) => {
  for (final name in splitNames(text)) ?Genre.values.asNameMap()[name],
};

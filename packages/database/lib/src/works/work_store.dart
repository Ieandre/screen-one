import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';
import 'package:screen_one_database/src/works/ranks.dart';
import 'package:screen_one_database/src/works/search_index.dart';
import 'package:screen_one_database/src/works/work_columns.dart';
import 'package:screen_one_database/src/works/work_pages.dart';

/// Rows written at once: enough to be quick, few enough to keep the memory
/// low.
const _chunkSize = 2000;

/// The works of the catalog, kept in the local database.
final class WorkStore implements WorkRepository {
  /// The works kept in [_database].
  const new(this._database);

  final ScreenOneDatabase _database;

  /// [written] is told, as they are, how many works are written so far:
  /// writing the works of a large catalog takes a while.
  @override
  Future<void> replace(
    SourceId source,
    CatalogKind kind,
    List<Work> works, {
    void Function(int written)? written,
  }) async {
    await _database.customStatement(
      'INSERT OR IGNORE INTO sources (source_id) VALUES (?)',
      [source.value],
    );
    final key = (await _database.sourceKey(source))!;
    final table = _database.works;
    await _database.transaction(() async {
      // Their row numbers will not come back: out of the search index.
      await _database.customStatement(unindexWorks, [key, kind.index]);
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
        written?.call(start + chunk.length);
      }
      // The matches outlive the imports: their ranks come back with them.
      await _database.customUpdate(
        rankWorks(
          'source = ? AND kind = ? AND "key" IN (SELECT work '
          'FROM work_matches WHERE source_id = ? AND kind = ?)',
        ),
        variables: [
          Variable(key),
          Variable(kind.index),
          Variable(source.value),
          Variable(kind.index),
        ],
        updates: {table},
      );
      await _database.customStatement(indexWorks('source = ? AND kind = ?'), [
        key,
        kind.index,
      ]);
      await WorkPages(_database).gatherAll(source: source, kind: kind);
    });
    await _database.customStatement(optimizeWorkSearch);
  }

  /// The works of [kind] whose row numbers are [ids], by their row numbers;
  /// those no longer kept are left out. For the search
  /// (`TitleSearchStore`).
  Future<Map<int, CatalogTitle>> titlesWithIds(
    SourceId source,
    CatalogKind kind,
    List<int> ids, {
    required MetadataLanguage metadata,
  }) async {
    final found = <int, CatalogTitle>{};
    for (var start = 0; start < ids.length; start += 500) {
      final chunk = ids.skip(start).take(500).toList();
      // Read by their row numbers: the works of the source and kind are
      // not gone through.
      final rows = await _database
          .customSelect(
            'SELECT w.id AS w_id, $_workColumns, $_summaryColumns FROM works w '
            'LEFT JOIN work_matches m ON m.source_id = ? '
            'AND m.kind = w.kind AND m.work = w."key" '
            'LEFT JOIN title_summaries t ON t.kind = w.kind '
            'AND t.id = m.metadata_id AND t.language = ? '
            'LEFT JOIN imdb_ratings i ON i.kind = w.kind '
            'AND i.id = m.metadata_id '
            'WHERE w.id IN (${List.filled(chunk.length, '?').join(', ')}) '
            'AND +w.kind = ?',
            variables: [
              Variable(source.value),
              Variable(languageTag(metadata)),
              for (final id in chunk) Variable(id),
              Variable(kind.index),
            ],
            readsFrom: {
              _database.works,
              _database.workMatches,
              _database.titleSummaries,
              _database.imdbRatings,
            },
          )
          .get();
      for (final row in rows) {
        found[row.read<int>('w_id')] = CatalogTitle(
          work: _work(row, kind),
          metadata: _summary(row, kind),
          imdb: _imdb(row),
        );
      }
    }
    return found;
  }

  /// The works of [kind] matched with the titles [ids] of the metadata
  /// source, held by a list in one of [languages] (all when empty), the
  /// most popular first: the titles of a person, for the search.
  Future<List<CatalogTitle>> titlesMatched(
    SourceId source,
    CatalogKind kind,
    Set<int> ids, {
    required Set<String> languages,
    required MetadataLanguage metadata,
    AgeLimit? ages,
  }) async {
    if (ids.isEmpty) return const [];
    final titles = <CatalogTitle>[];
    final all = ids.toList();
    for (var start = 0; start < all.length; start += 500) {
      final chunk = all.skip(start).take(500).toList();
      final where = StringBuffer(hasOwnPage);
      final variables = <Variable<Object>>[];
      _languagesFilter(where, variables, languages);
      _agesFilter(where, variables, ages);
      final asked = List.filled(chunk.length, '?').join(', ');
      // From the matches to their works, along the index of their keys.
      final rows = await _database
          .customSelect(
            'SELECT $_workColumns, $_summaryColumns FROM work_matches m '
            'CROSS JOIN works w ON w.source = '
            '(SELECT "key" FROM sources WHERE source_id = m.source_id) '
            'AND w.kind = m.kind AND w."key" = m.work '
            'LEFT JOIN title_summaries t ON t.kind = w.kind '
            'AND t.id = m.metadata_id AND t.language = ? '
            'LEFT JOIN imdb_ratings i ON i.kind = w.kind '
            'AND i.id = m.metadata_id '
            'WHERE m.source_id = ? AND m.kind = ? '
            'AND m.metadata_id IN ($asked)$where ORDER BY '
            ' ${_orders[WorkOrder.popular]}',
            variables: [
              Variable(languageTag(metadata)),
              Variable(source.value),
              Variable(kind.index),
              for (final id in chunk) Variable(id),
              ...variables,
            ],
            readsFrom: {
              _database.works,
              _database.workMatches,
              _database.titleSummaries,
              _database.imdbRatings,
              _database.ageRatings,
            },
          )
          .get();
      titles.addAll([
        for (final row in rows)
          CatalogTitle(
            work: _work(row, kind),
            metadata: _summary(row, kind),
            imdb: _imdb(row),
          ),
      ]);
    }
    return titles;
  }

  @override
  Future<List<CatalogTitle>> titles(
    SourceId source,
    CatalogKind kind, {
    required Set<String> languages,
    required MetadataLanguage metadata,
    WorkOrder order = WorkOrder.added,
    Genre? genre,
    WorkFilter filter = const WorkFilter(),
    int offset = 0,
    int limit = 40,
    AgeLimit? ages,
  }) {
    final where = StringBuffer(hasOwnPage);
    final variables = <Variable<Object>>[];
    final orderBy = _orders[order]!;
    var from = 'works w';
    final fromVariables = <Variable<Object>>[];
    if (filter.among case final among?) {
      // The first works of the order, along its index, without reading
      // their metadata; only those are joined, filtered and sorted again,
      // however few the filter keeps.
      final scope = StringBuffer(hasOwnPage);
      _languagesFilter(scope, fromVariables, languages);
      from =
          '(SELECT * FROM works w WHERE $_ofSource AND w.kind = ?$scope '
          'ORDER BY $orderBy LIMIT ?) w';
      fromVariables
        ..insertAll(0, [Variable(source.value), Variable(kind.index)])
        ..add(Variable(among));
    } else {
      _languagesFilter(where, variables, languages);
    }
    _agesFilter(where, variables, ages);
    if (genre != null) {
      where.write(' AND (w.genres LIKE ? OR t.genres LIKE ?)');
      final pattern = '%,${genre.name},%';
      variables.addAll([Variable(pattern), Variable(pattern)]);
    }
    _filter(where, variables, filter);
    return _select(
      source,
      kind,
      metadata,
      from: from,
      fromVariables: fromVariables,
      where: '$where',
      variables: variables,
      orderBy: orderBy,
      limit: limit,
      offset: offset,
    );
  }

  /// The conditions of [filter], but [WorkFilter.among].
  static void _filter(
    StringBuffer where,
    List<Variable<Object>> variables,
    WorkFilter filter,
  ) {
    final languages = filter.originalLanguages;
    if (languages.isNotEmpty) {
      where.write(
        ' AND t.original_language IN '
        '(${List.filled(languages.length, '?').join(', ')})',
      );
      variables.addAll([for (final language in languages) Variable(language)]);
    }
    void compare(String test, Object? value) {
      if (value == null) return;
      where.write(' AND $test ?');
      variables.add(Variable(value));
    }

    compare('t.vote_count >=', filter.minVotes);
    compare('t.vote_count <=', filter.maxVotes);
    compare('t.vote_average >=', filter.minRating);
    // The date of the metadata, else the provider's year, as the works are
    // ranked by release.
    compare('w.rank_released >=', toSeconds(filter.releasedFrom));
    compare('w.rank_released <', toSeconds(filter.releasedBefore));
    if (filter.uhd) {
      // The flag of the picture in 4K, sixth of each version
      // ([encodeVersions]).
      where.write(
        ' AND EXISTS (SELECT 1 FROM json_each(w.versions) v '
        r"WHERE json_extract(v.value, '$[5]') = 1)",
      );
    }
    for (final genre in filter.withoutGenres) {
      where.write(" AND NOT (w.genres LIKE ? OR IFNULL(t.genres, '') LIKE ?)");
      final pattern = '%,${genre.name},%';
      variables.addAll([Variable(pattern), Variable(pattern)]);
    }
  }

  @override
  Future<List<CatalogTitle>> titlesOf(
    SourceId source,
    CatalogKind kind,
    List<WorkKey> keys, {
    required MetadataLanguage metadata,
    AgeLimit? ages,
  }) async {
    if (keys.isEmpty) return const [];
    final pages = await _pagesOf(source, kind, keys);
    final shown = pages.values.toSet().toList();
    final found = <WorkKey, CatalogTitle>{};
    // SQLite takes up to 999 values in a query: a few hundred keys at once.
    for (var start = 0; start < shown.length; start += 500) {
      final chunk = shown.skip(start).take(500).toList();
      final where = StringBuffer(
        ' AND w."key" IN (${List.filled(chunk.length, '?').join(', ')})',
      );
      final variables = <Variable<Object>>[
        for (final key in chunk) Variable(key.value),
      ];
      _agesFilter(where, variables, ages);
      final titles = await _select(
        source,
        kind,
        metadata,
        where: '$where',
        variables: variables,
        orderBy: 'w.id',
      );
      for (final title in titles) {
        found[title.work.key] = title;
      }
    }
    return [
      for (final page in {for (final key in keys) ?pages[key]}) ?found[page],
    ];
  }

  /// The work whose page shows each of [keys]; those that left the catalog
  /// are left out.
  Future<Map<WorkKey, WorkKey>> _pagesOf(
    SourceId source,
    CatalogKind kind,
    List<WorkKey> keys,
  ) async {
    final pages = <WorkKey, WorkKey>{};
    for (var start = 0; start < keys.length; start += 500) {
      final chunk = keys.skip(start).take(500).toList();
      final rows = await _database
          .customSelect(
            'SELECT w."key" AS asked, IFNULL((SELECT l."key" FROM works l '
            'WHERE l.id = w.page), w."key") AS page FROM works w '
            'WHERE $_ofSource AND w.kind = ? '
            'AND w."key" IN (${List.filled(chunk.length, '?').join(', ')})',
            variables: [
              Variable(source.value),
              Variable(kind.index),
              for (final key in chunk) Variable(key.value),
            ],
            readsFrom: {_database.works},
          )
          .get();
      for (final row in rows) {
        pages[WorkKey(row.read<String>('asked'))] = WorkKey(
          row.read<String>('page'),
        );
      }
    }
    return pages;
  }

  @override
  Future<WorkKey> holding(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    int version,
  ) => WorkPages(_database).holding(source, kind, work, version);

  @override
  Future<List<CatalogTitle>> titled(
    SourceId source,
    CatalogKind kind,
    Set<String> titleKeys, {
    required Set<String> languages,
    required MetadataLanguage metadata,
    AgeLimit? ages,
  }) async {
    if (titleKeys.isEmpty) return const [];
    final titles = <CatalogTitle>[];
    final keys = titleKeys.toList();
    for (var start = 0; start < keys.length; start += 500) {
      final chunk = keys.skip(start).take(500).toList();
      // A work that joined a page is found by its own name too.
      final where = StringBuffer(
        ' AND w.id IN (SELECT IFNULL(k.page, k.id) FROM works k '
        'WHERE k.source = (SELECT "key" FROM sources WHERE source_id = ?) '
        'AND k.kind = ? '
        'AND k.title_key IN (${List.filled(chunk.length, '?').join(', ')}))',
      );
      final variables = <Variable<Object>>[
        Variable(source.value),
        Variable(kind.index),
        for (final key in chunk) Variable(key),
      ];
      _languagesFilter(where, variables, languages);
      _agesFilter(where, variables, ages);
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
  }) {
    final where = StringBuffer();
    final variables = <Variable<Object>>[];
    _languagesFilter(where, variables, languages);
    return _unmatched(source, kind, '$where', variables, limit);
  }

  @override
  Future<List<Work>> unmatchedAmong(
    SourceId source,
    CatalogKind kind,
    List<WorkKey> keys,
  ) async {
    final works = <Work>[];
    for (var start = 0; start < keys.length; start += 500) {
      final chunk = keys.skip(start).take(500).toList();
      works.addAll(
        await _unmatched(
          source,
          kind,
          ' AND w."key" IN (${List.filled(chunk.length, '?').join(', ')})',
          [for (final key in chunk) Variable(key.value)],
          chunk.length,
        ),
      );
    }
    return works;
  }

  /// The works never matched, among those of [where] with its [variables],
  /// the last added first.
  Future<List<Work>> _unmatched(
    SourceId source,
    CatalogKind kind,
    String where,
    List<Variable<Object>> variables,
    int limit,
  ) async {
    final rows = await _database
        .customSelect(
          'SELECT $_workColumns FROM works w '
          'LEFT JOIN work_matches m ON m.source_id = ? '
          'AND m.kind = w.kind AND m.work = w."key" '
          'WHERE $_ofSource AND w.kind = ? AND m.work IS NULL$where '
          'ORDER BY ${_orders[WorkOrder.added]} LIMIT ?',
          variables: [
            Variable(source.value),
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

  /// The works of [from], the table `works` or a part of it, with their
  /// [fromVariables].
  Future<List<CatalogTitle>> _select(
    SourceId source,
    CatalogKind kind,
    MetadataLanguage metadata, {
    required String where,
    required List<Variable<Object>> variables,
    required String orderBy,
    String from = 'works w',
    List<Variable<Object>> fromVariables = const [],
    int? limit,
    int offset = 0,
  }) async {
    final rows = await _database
        .customSelect(
          'SELECT $_workColumns, $_summaryColumns FROM $from '
          'LEFT JOIN work_matches m ON m.source_id = ? '
          'AND m.kind = w.kind AND m.work = w."key" '
          'LEFT JOIN title_summaries t ON t.kind = w.kind '
          'AND t.id = m.metadata_id AND t.language = ? '
          'LEFT JOIN imdb_ratings i ON i.kind = w.kind '
          'AND i.id = m.metadata_id '
          'WHERE $_ofSource AND w.kind = ?$where '
          'ORDER BY $orderBy'
          '${limit == null ? '' : ' LIMIT ? OFFSET ?'}',
          variables: [
            ...fromVariables,
            Variable(source.value),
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
            _database.imdbRatings,
            _database.ageRatings,
          },
        )
        .get();
    return [
      for (final row in rows)
        CatalogTitle(
          work: _work(row, kind),
          metadata: _summary(row, kind),
          imdb: _imdb(row),
        ),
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

  /// Only the works matched with a title rated [ages] allows, for a
  /// child's profile: a title whose rating is not known does not show.
  static void _agesFilter(
    StringBuffer where,
    List<Variable<Object>> variables,
    AgeLimit? ages,
  ) {
    if (ages == null) return;
    where.write(
      ' AND EXISTS (SELECT 1 FROM age_ratings r WHERE r.kind = w.kind '
      'AND r.id = m.metadata_id AND r.country = ? AND r.age <= ?)',
    );
    variables.addAll([
      Variable(ages.country.toUpperCase()),
      Variable(ages.maxAge),
    ]);
  }

  static WorksCompanion _row(int id, int source, CatalogKind kind, Work work) {
    final year = work.year;
    final released = year == null ? null : toSeconds(DateTime.utc(year));
    return WorksCompanion.insert(
      id: Value(id),
      source: source,
      kind: kind,
      key: work.key.value,
      title: work.title,
      titleKey: work.titleKey,
      year: Value(year),
      releasedAt: Value(released),
      rankReleased: Value(released),
      poster: Value(work.poster?.toString()),
      backdrop: Value(work.backdrop?.toString()),
      addedAt: Value(toSeconds(work.addedAt)),
      languages: joinNames(work.languages),
      genres: joinNames({for (final genre in work.genres) genre.name}),
      plot: Value(work.plot),
      versions: encodeVersions(work.versions),
    );
  }

  static Work _work(QueryRow row, CatalogKind kind) {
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
      versions: decodeVersions(row.read<String>('w_versions')),
    );
  }

  static ImdbRating? _imdb(QueryRow row) =>
      switch ((row.read<double?>('i_average'), row.read<int?>('i_votes'))) {
        (final average?, final votes?) => ImdbRating(
          average: average,
          votes: votes,
        ),
        _ => null,
      };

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
    't.poster AS t_poster, t.backdrop AS t_backdrop, '
    'i.average AS i_average, i.votes AS i_votes';

/// The works of the source given: its key, looked up once, so that SQLite
/// reads the works along an index of the source.
const _ofSource = 'w.source = (SELECT "key" FROM sources WHERE source_id = ?)';

/// The ORDER BY of each order, each read along an index of the works
/// (`works_added`…): a page never sorts the whole catalog. The works
/// without a value come last, as SQLite puts null last in a descending
/// order; the row number breaks ties, so that pages never overlap.
const Map<WorkOrder, String> _orders = {
  WorkOrder.added: 'w.added_at DESC, w.id DESC',
  WorkOrder.popular: 'w.rank_popularity DESC, w.added_at DESC, w.id DESC',
  WorkOrder.released: 'w.rank_released DESC, w.id DESC',
  WorkOrder.rating: 'w.rank_rating DESC, w.id DESC',
  WorkOrder.title: 'w.title_key, w.id',
};

/// The tag of [language] in the tables: `fr-FR`.
String languageTag(MetadataLanguage language) =>
    '${language.language}-${language.country}';

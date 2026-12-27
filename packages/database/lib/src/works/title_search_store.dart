import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/database.dart';
import 'package:screen_one_database/src/works/search_index.dart';
import 'package:screen_one_database/src/works/work_pages.dart';
import 'package:screen_one_database/src/works/work_store.dart';

/// Matches the index sorts by popularity at most. Beyond, the works are
/// read along their popularity (`works_popular`) until enough of them
/// match: a common beginning (« the », « les ») matches tens of thousands
/// of titles, whose most popular come early.
const _sortedMatches = 2000;

/// The search of the movies and series, along the index of their names
/// (`work_search`), kept in the local database.
///
/// What it finds is read in two steps: the row numbers and names of the
/// most popular matches first, then, once the search kept the best of
/// them, their whole works ([titles]).
final class TitleSearchStore implements TitleSearchRepository {
  /// The search of the works kept in [_database].
  new(this._database) : _works = WorkStore(_database);

  final ScreenOneDatabase _database;
  final WorkStore _works;

  @override
  Future<List<TitleCandidate>> find(
    SourceId source,
    CatalogKind kind,
    TitleQuery query, {
    required Set<String> languages,
    required MetadataLanguage metadata,
    AgeLimit? ages,
    int limit = 40,
  }) async {
    final key = await _database.sourceKey(source);
    if (key == null) return const [];
    final shown = _shownFilter(source, languages, ages);
    final best = switch (query) {
      TitleStart(key: final start) when start.isNotEmpty => await _starting(
        key,
        kind,
        start,
        shown,
      ),
      TitleTerms(:final clauses) when clauses.isNotEmpty => await _matching(
        key,
        kind,
        workSearchMatch(clauses),
        shown,
      ),
      _ => null,
    };
    if (best == null) return const [];
    final (select, variables) = best;
    final rows = await _database
        .customSelect(
          'SELECT w.id AS id, w.title AS title, t.title AS t_title, '
          't.original_title AS t_original, t.vote_count AS t_votes, '
          't.popularity AS t_popularity '
          'FROM ($select LIMIT ?) best CROSS JOIN works w ON w.id = best.id '
          'LEFT JOIN work_matches m ON m.source_id = ? '
          'AND m.kind = w.kind AND m.work = w."key" '
          'LEFT JOIN title_summaries t ON t.kind = w.kind '
          'AND t.id = m.metadata_id AND t.language = ? '
          'ORDER BY w.rank_popularity DESC, w.id',
          variables: [
            ...variables,
            Variable(limit),
            Variable(source.value),
            Variable(languageTag(metadata)),
          ],
          readsFrom: {
            _database.works,
            _database.workMatches,
            _database.titleSummaries,
            _database.ageRatings,
          },
        )
        .get();
    return [
      for (final row in rows)
        (
          id: row.read<int>('id'),
          title: row.read<String>('title'),
          metadataTitle: row.read<String?>('t_title'),
          originalTitle: row.read<String?>('t_original'),
          votes: row.read<int?>('t_votes') ?? 0,
          popularity: row.read<double?>('t_popularity') ?? 0,
        ),
    ];
  }

  @override
  Future<Map<int, CatalogTitle>> titles(
    SourceId source,
    CatalogKind kind,
    List<int> ids, {
    required MetadataLanguage metadata,
  }) => _works.titlesWithIds(source, kind, ids, metadata: metadata);

  @override
  Future<List<CatalogTitle>> matched(
    SourceId source,
    CatalogKind kind,
    Set<int> ids, {
    required Set<String> languages,
    required MetadataLanguage metadata,
    AgeLimit? ages,
  }) => _works.titlesMatched(
    source,
    kind,
    ids,
    languages: languages,
    metadata: metadata,
    ages: ages,
  );

  @override
  Future<List<String>> vocabulary() async {
    final rows = await _database
        .customSelect("SELECT term FROM work_search_terms WHERE col = 'words'")
        .get();
    return [for (final row in rows) row.read<String>('term')];
  }

  /// The row numbers of the works whose title key begins with [start], the
  /// most popular first: the statement, without its limit, and its values.
  Future<(String, List<Variable<Object>>)> _starting(
    int source,
    CatalogKind kind,
    String start,
    (String, List<Variable<Object>>) shown,
  ) async {
    final last = start.codeUnitAt(start.length - 1);
    final end =
        start.substring(0, start.length - 1) + String.fromCharCode(last + 1);
    const range = 'w.title_key >= ? AND w.title_key < ?';
    final values = <Variable<Object>>[
      Variable(source),
      Variable(kind.index),
      Variable(start),
      Variable(end),
    ];
    final count = await _count(
      'SELECT 1 FROM works w INDEXED BY works_title '
      'WHERE w.source = ? AND w.kind = ? AND $range',
      values,
    );
    final (filter, languageValues) = shown;
    return (
      count <= _sortedMatches
          ? 'SELECT w.id AS id FROM works w INDEXED BY works_title '
                'WHERE w.source = ? AND w.kind = ? AND $range$filter '
                'ORDER BY w.rank_popularity DESC, w.id'
          : 'SELECT w.id AS id FROM works w INDEXED BY works_popular '
                'WHERE w.source = ? AND w.kind = ? AND $range$filter '
                'ORDER BY w.rank_popularity DESC',
      [...values, ...languageValues],
    );
  }

  /// The row numbers of the works that [match] finds in the index, the
  /// most popular first: the statement, without its limit, and its values.
  Future<(String, List<Variable<Object>>)> _matching(
    int source,
    CatalogKind kind,
    String match,
    (String, List<Variable<Object>>) shown,
  ) async {
    final count = await _count(
      'SELECT 1 FROM work_search WHERE work_search MATCH ?',
      [Variable(match)],
    );
    final (filter, languageValues) = shown;
    if (count <= _sortedMatches) {
      // CROSS JOIN makes SQLite start from the matches.
      return (
        'SELECT w.id AS id FROM (SELECT rowid AS id FROM work_search '
            'WHERE work_search MATCH ?) m CROSS JOIN works w '
            'ON w.id = m.id WHERE w.source = ? AND w.kind = ?$filter '
            'ORDER BY w.rank_popularity DESC, w.id',
        [
          Variable<Object>(match),
          Variable<Object>(source),
          Variable<Object>(kind.index),
          ...languageValues,
        ],
      );
    }
    // The matches are only looked up, along the index of popularity.
    return (
      'SELECT w.id AS id FROM works w INDEXED BY works_popular '
          'WHERE w.source = ? AND w.kind = ?$filter '
          'AND +w.id IN (SELECT rowid FROM work_search '
          'WHERE work_search MATCH ?) '
          'ORDER BY w.rank_popularity DESC',
      [
        Variable<Object>(source),
        Variable<Object>(kind.index),
        ...languageValues,
        Variable<Object>(match),
      ],
    );
  }

  /// How many rows [select] gives, counted up to [_sortedMatches] + 1.
  Future<int> _count(String select, List<Variable<Object>> variables) async {
    final row = await _database
        .customSelect(
          'SELECT count(*) AS found '
          'FROM ($select LIMIT ${_sortedMatches + 1})',
          variables: variables,
        )
        .getSingle();
    return row.read<int>('found');
  }

  /// What the works found must be, besides found: with a page of their own,
  /// in one of [languages]
  /// (any when empty), and for a child's profile, matched with a title
  /// rated [ages] allows; a title whose rating is not known does not show.
  static (String, List<Variable<Object>>) _shownFilter(
    SourceId source,
    Set<String> languages,
    AgeLimit? ages,
  ) {
    final where = StringBuffer(hasOwnPage);
    final values = <Variable<Object>>[];
    if (languages.isNotEmpty) {
      final tests = List.filled(languages.length, 'w.languages LIKE ?');
      where.write(' AND (${tests.join(' OR ')})');
      values.addAll([
        for (final language in languages) Variable('%,$language,%'),
      ]);
    }
    if (ages != null) {
      where.write(
        ' AND EXISTS (SELECT 1 FROM work_matches m '
        'CROSS JOIN age_ratings r ON r.kind = m.kind AND r.id = m.metadata_id '
        'WHERE m.source_id = ? AND m.kind = w.kind AND m.work = w."key" '
        'AND r.country = ? AND r.age <= ?)',
      );
      values.addAll([
        Variable(source.value),
        Variable(ages.country.toUpperCase()),
        Variable(ages.maxAge),
      ]);
    }
    return (where.toString(), values);
  }
}

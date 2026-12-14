import 'package:screen_one_core/screen_one_core.dart';
import 'package:sqlite3/sqlite3.dart';

/// The search index of the movies and series (DECISIONS.md, point 6,
/// « Recherche »): for each work, under its row number, the words of its
/// names and each of its names with its words joined (`spiderman`), as
/// `searchWords` writes them. Its names: its title as the provider writes
/// it, and its titles and original title as the metadata source writes
/// them, once it is matched.
///
/// - It keeps no copy of the names, and no position of the words: only
///   which column holds them, for a small index. Its words are read in
///   [createWorkSearchTerms].
/// - Ready-made beginnings of 2 and 3 letters; shorter ones are looked for
///   along the index of the titles (`works_title`).
/// - It follows the works ([indexWorks], [unindexWorks]): when they are
///   replaced, and when they are matched or ranked again.
const createWorkSearch = '''
CREATE VIRTUAL TABLE work_search USING fts5(
  words,
  joined,
  content = '',
  contentless_delete = 1,
  detail = column,
  tokenize = 'unicode61',
  prefix = '2 3'
)''';

/// Every word of [createWorkSearch], with the column that holds it.
const createWorkSearchTerms =
    'CREATE VIRTUAL TABLE work_search_terms '
    "USING fts5vocab(work_search, 'col')";

/// The statement that writes, or writes again, the names of the works
/// chosen by [where] in the index; [where] is the condition on the table
/// `works`, as for `rankWorks`.
String indexWorks(String where) =>
    'INSERT OR REPLACE INTO work_search (rowid, words, joined) '
    'SELECT id, search_words(title, names), search_joined(title, names) '
    'FROM (SELECT works.id AS id, works.title AS title, '
    '(SELECT group_concat(t.title || char($_separator) '
    "|| coalesce(t.original_title, ''), char($_separator)) "
    'FROM work_matches m '
    'JOIN title_summaries t ON t.kind = m.kind AND t.id = m.metadata_id '
    'WHERE m.source_id = (SELECT source_id FROM sources s '
    'WHERE s."key" = works.source) '
    'AND m.kind = works.kind AND m.work = works."key") AS names '
    'FROM works WHERE $where)';

/// The statement that takes the works of a source and a kind out of the
/// index, before they are replaced: their row numbers will not come back.
const unindexWorks =
    'DELETE FROM work_search WHERE rowid IN '
    '(SELECT id FROM works WHERE source = ? AND kind = ?)';

/// The statement that merges the parts of the index into one, once many
/// works were written: smaller, and quicker to read.
const optimizeWorkSearch =
    "INSERT INTO work_search (work_search) VALUES ('optimize')";

/// Between two names given to [registerSearchFunctions]' functions in one
/// text: the unit separator.
const _separator = 31;

/// Gives [database] the functions the index is written with:
/// - `search_words(names…)`: the words of the names, once each, separated
///   by spaces;
/// - `search_joined(names…)`: each name with its words joined, once each,
///   separated by spaces.
///
/// Each argument holds one or more names, separated by the unit separator
/// (`char(31)`); null ones are skipped.
void registerSearchFunctions(Database database) {
  database
    ..createFunction(
      functionName: 'search_words',
      deterministic: true,
      function: (arguments) =>
          {for (final name in _names(arguments)) ...searchWords(name)}
              .join(' '),
    )
    ..createFunction(
      functionName: 'search_joined',
      deterministic: true,
      function: (arguments) => {
        for (final name in _names(arguments))
          if (searchWords(name).join() case final joined when joined.isNotEmpty)
            joined,
      }.join(' '),
    );
}

Iterable<String> _names(List<Object?> arguments) sync* {
  for (final argument in arguments) {
    if (argument is String) {
      yield* argument.split(String.fromCharCode(_separator));
    }
  }
}

/// The FTS5 query for [clauses]: each must hold, in its column, one of its
/// terms. The terms are quoted: what was typed is never read as FTS5
/// syntax.
String workSearchMatch(List<SearchClause> clauses) => [
  for (final clause in clauses)
    '${clause.column.name} : (${clause.terms.map(_term).join(' OR ')})',
].join(' AND ');

String _term(SearchTerm term) =>
    '"${term.text.replaceAll('"', '""')}"${term.prefix ? '*' : ''}';

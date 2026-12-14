/// The tables added by version 10 of the database: the tests that make a
/// database of an earlier version drop them, with their indexes.
const tablesOfVersion10 = [
  'works',
  'work_matches',
  'title_summaries',
  'cached_texts',
  'watch_progresses',
  'my_list_entries',
  'title_choices',
];

/// The tables added by version 13: the search index of the works, the list
/// of its words, and « Recherches récentes ».
const tablesOfVersion13 = [
  'work_search_terms',
  'work_search',
  'recent_searches',
];

/// The statements that drop [tablesOfVersion13].
final List<String> dropTablesOfVersion13 = [
  for (final table in tablesOfVersion13) 'DROP TABLE $table',
];

/// The statements that drop [tablesOfVersion10], and those added after
/// them.
final List<String> dropTablesOfVersion10 = [
  ...dropTablesOfVersion13,
  for (final table in tablesOfVersion10) 'DROP TABLE $table',
];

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

/// The statements that drop [tablesOfVersion10].
final List<String> dropTablesOfVersion10 = [
  for (final table in tablesOfVersion10) 'DROP TABLE $table',
];

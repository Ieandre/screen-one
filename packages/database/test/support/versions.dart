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

/// The tables added by version 15: the search index of the works, the list
/// of its words, and « Recherches récentes ».
const tablesOfVersion15 = [
  'work_search_terms',
  'work_search',
  'recent_searches',
];

/// The statements that drop the columns added by version 20, with their
/// index, and give the index it replaced back.
const List<String> dropColumnsOfVersion20 = [
  'DROP INDEX works_page',
  'ALTER TABLE works DROP COLUMN page',
  'ALTER TABLE works DROP COLUMN alone',
  'DROP INDEX work_matches_title',
  _offeredMatchesOfVersion19,
];

const _offeredMatchesOfVersion19 =
    'CREATE INDEX work_matches_offered ON work_matches (kind, metadata_id) '
    'WHERE method = 0';

/// The statements that drop the columns added by version 18, and what was
/// added after them.
const List<String> dropColumnsOfVersion18 = [
  ...dropColumnsOfVersion20,
  'DROP TABLE imdb_ratings',
  'ALTER TABLE title_choices DROP COLUMN online_language',
  'ALTER TABLE title_choices DROP COLUMN online_subtitle',
];

/// The statements that drop the table added by version 17, and what was
/// added after it.
const List<String> dropTableOfVersion17 = [
  ...dropColumnsOfVersion18,
  'DROP TABLE playlist_videos',
];

/// The statements that drop [tablesOfVersion15], and those added after
/// them.
final List<String> dropTablesOfVersion15 = [
  ...dropTableOfVersion17,
  for (final table in tablesOfVersion15) 'DROP TABLE $table',
];

/// The statements that drop [tablesOfVersion10], and those added after
/// them.
final List<String> dropTablesOfVersion10 = [
  ...dropTablesOfVersion15,
  for (final table in tablesOfVersion10) 'DROP TABLE $table',
];

/// The statements that drop what version 13 changed: the tables it added,
/// and the personal tables it gave a profile to.
const dropTablesOfVersion13 = [
  'DROP TABLE profiles',
  'DROP TABLE age_ratings',
  'DROP TABLE watch_progresses',
  'DROP TABLE my_list_entries',
  'DROP TABLE title_choices',
  'DROP TABLE recent_channels',
];

/// The personal tables as version 12 made them: without profiles.
final List<String> createPersonalTablesOfVersion12 = [
  _watchProgressesOfVersion12,
  _watchProgressesByTimeOfVersion12,
  _myListEntriesOfVersion12,
  _titleChoicesOfVersion12,
  _recentChannelsOfVersion12,
];

const _watchProgressesOfVersion12 =
    'CREATE TABLE watch_progresses (source_id TEXT NOT NULL, '
    'kind INTEGER NOT NULL, work TEXT NOT NULL, season INTEGER NOT NULL, '
    'episode INTEGER NOT NULL, position INTEGER NOT NULL, '
    'duration INTEGER NOT NULL, finished INTEGER NOT NULL '
    'CHECK (finished IN (0, 1)), modified_at INTEGER NOT NULL, '
    'PRIMARY KEY (source_id, kind, work, season, episode))';

const _watchProgressesByTimeOfVersion12 =
    'CREATE INDEX watch_progresses_by_time '
    'ON watch_progresses (source_id, modified_at)';

const _myListEntriesOfVersion12 =
    'CREATE TABLE my_list_entries (source_id TEXT NOT NULL, '
    'kind INTEGER NOT NULL, work TEXT NOT NULL, removed INTEGER NOT NULL '
    'CHECK (removed IN (0, 1)), modified_at INTEGER NOT NULL, '
    'PRIMARY KEY (source_id, kind, work))';

const _titleChoicesOfVersion12 =
    'CREATE TABLE title_choices (source_id TEXT NOT NULL, '
    'kind INTEGER NOT NULL, work TEXT NOT NULL, version INTEGER NULL, '
    'subtitle_delay INTEGER NOT NULL, modified_at INTEGER NOT NULL, '
    'PRIMARY KEY (source_id, kind, work))';

const _recentChannelsOfVersion12 =
    'CREATE TABLE recent_channels (source_id TEXT NOT NULL, '
    'channel TEXT NOT NULL, list TEXT NOT NULL, '
    'modified_at INTEGER NOT NULL, PRIMARY KEY (source_id, channel))';

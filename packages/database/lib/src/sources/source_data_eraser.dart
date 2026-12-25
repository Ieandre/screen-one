import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/database.dart';

/// The tables that keep what the user did with a source, under its
/// identifier.
const _personalTables = [
  'shown_countries',
  'my_channels',
  'recent_channels',
  'given_notices',
  'work_matches',
  'watch_progresses',
  'my_list_entries',
  'title_choices',
];

/// The small tables of the catalog of a source, under its key.
const _smallTables = [
  'guide_imports',
  'catalog_imports',
  'categories',
  'channel_sortings',
  'sorted_channels',
];

/// How many rows a large table loses at a time, so that an import running
/// meanwhile never waits long to write.
const _rowsAtOnce = 5000;

/// Erases what the local database stores for a source.
///
/// What tells the source first goes at once, together: its personal data,
/// and the tables that point to its catalog and its guide. The catalog and
/// the guide follow, a chunk at a time. Stopped halfway, what is left is
/// read by nothing, and the next import of a guide deletes its rows.
final class SourceDataEraser implements SourceEraser {
  /// Erases sources from [_database].
  const new(this._database);

  final ScreenOneDatabase _database;

  @override
  Future<void> erase(SourceId source) async {
    final key = await _database.sourceKey(source);
    final guides = key == null
        ? const <int>[]
        : [
            for (final row
                in await _database
                    .customSelect(
                      'SELECT guide FROM guide_imports WHERE source = ?',
                      variables: [Variable.withInt(key)],
                    )
                    .get())
              row.read<int>('guide'),
          ];
    await _database.transaction(() async {
      for (final table in _personalTables) {
        await _database.customStatement(
          'DELETE FROM $table WHERE source_id = ?',
          [source.value],
        );
      }
      if (key == null) return;
      for (final table in _smallTables) {
        await _database.customStatement('DELETE FROM $table WHERE source = ?', [
          key,
        ]);
      }
    });
    if (key != null) {
      await _deleteRows('works', 'source', key);
      await _deleteVideos(key);
      for (final guide in guides) {
        await _deleteRows('guide_programs', 'guide', guide);
        await _deleteRows('guide_channels', 'guide', guide);
      }
      if (await _deleteRows('catalog_items', 'source', key) > 0) {
        // The search index is told the names that are gone: see
        // CatalogImport.commit.
        await _database.customStatement(
          "INSERT INTO catalog_search (catalog_search) VALUES ('rebuild')",
        );
      }
      await _database.customStatement('DELETE FROM sources WHERE key = ?', [
        key,
      ]);
    }
    _database.notifyUpdates({
      for (final table in _database.allTables) TableUpdate.onTable(table),
    });
  }

  /// Deletes the videos of the playlist [source], a chunk at a time. Their
  /// table has no row number: its key stands for it.
  Future<void> _deleteVideos(int source) async {
    int deleted;
    do {
      deleted = await _database.customUpdate(
        'DELETE FROM playlist_videos WHERE (source, kind, item_id) IN '
        '(SELECT source, kind, item_id FROM playlist_videos '
        'WHERE source = ? LIMIT ?)',
        variables: [Variable.withInt(source), Variable.withInt(_rowsAtOnce)],
        updateKind: UpdateKind.delete,
      );
    } while (deleted > 0);
  }

  /// Deletes the rows of [table] whose [column] is [value], a chunk at a
  /// time; how many it deleted.
  Future<int> _deleteRows(String table, String column, int value) async {
    var total = 0;
    int deleted;
    do {
      deleted = await _database.customUpdate(
        'DELETE FROM $table WHERE rowid IN '
        '(SELECT rowid FROM $table WHERE $column = ? LIMIT ?)',
        variables: [Variable.withInt(value), Variable.withInt(_rowsAtOnce)],
        updateKind: UpdateKind.delete,
      );
      total += deleted;
    } while (deleted > 0);
    return total;
  }
}

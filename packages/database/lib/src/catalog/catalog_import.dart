import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';

/// Rows written to the staging file at once.
const _chunkSize = 2000;

const _videoColumns =
    'kind, item_id, place, file, series_id, season, number, title, picture';

const _stagingColumns =
    'kind, item_id, name, category_id, image, added_at, rating, number, '
    'guide_id, archive_days, extension, genre, released_at';

/// Replaces the catalog of a source with a new one, received part by part.
///
/// - While the new catalog arrives, it is written to a separate staging
///   file: the current catalog stays as it is, and the app can still browse
///   it and write to the database.
/// - [commit] then swaps it in, in one transaction of a few seconds, and
///   updates the search index. Until then, nothing has changed.
/// - Only the parts received (live, movies, series) are replaced.
/// - On failure, call [abandon]: the current catalog stays as it was.
///
/// One import at a time per database. It is meant to run away from the
/// interface, on a database opened with [ScreenOneDatabase.openHere].
final class CatalogImport {
  new _(this._database, this._source, this._clock, this._staging);

  /// Begins an import of the catalog of [source] into [database].
  static Future<CatalogImport> begin(
    ScreenOneDatabase database, {
    required SourceId source,
    required Clock clock,
  }) async {
    final path = database.file == null
        ? ':memory:'
        : '${database.file!.path}-import';
    final staging = path == ':memory:' ? null : File(path);
    await _deleteFile(staging); // Left over by an interrupted import.
    await database.customStatement('ATTACH DATABASE ? AS staging', [path]);
    await database.customStatement('''
      CREATE TABLE staging.items (
        kind INTEGER NOT NULL, item_id INTEGER NOT NULL, name TEXT NOT NULL,
        category_id TEXT, image TEXT, added_at INTEGER, rating REAL,
        number INTEGER, guide_id TEXT, archive_days INTEGER NOT NULL,
        extension TEXT, genre TEXT, released_at INTEGER
      )''');
    await database.customStatement('''
      CREATE TABLE staging.videos (
        kind INTEGER NOT NULL, item_id INTEGER NOT NULL,
        place INTEGER NOT NULL, file TEXT NOT NULL, series_id INTEGER,
        season INTEGER, number INTEGER, title TEXT, picture TEXT
      )''');
    await database.customStatement('PRAGMA staging.journal_mode = OFF');
    await database.customStatement(
      'INSERT OR IGNORE INTO sources (source_id) VALUES (?)',
      [source.value],
    );
    final key = (await database.sourceKey(source))!;
    return CatalogImport._(database, key, clock, staging);
  }

  final ScreenOneDatabase _database;

  /// The key of the source in the catalog tables.
  final int _source;
  final Clock _clock;
  final File? _staging;
  final _categories = <CatalogKind, List<CatalogCategory>>{};
  final _counts = <CatalogKind, int>{};
  var _closed = false;

  /// Whether the parts received are those of a playlist.
  var _playlist = false;

  /// Sets the categories of [kind]. The categories of a part not given here
  /// stay as they are; their counts are updated.
  void addCategories(CatalogKind kind, Iterable<CatalogCategory> categories) {
    _checkOpen();
    _categories[kind] = categories.where((c) => c.kind == kind).toList();
  }

  /// Receives every live channel. Returns how many were received;
  /// [onProgress] is told along the way.
  Future<int> addLiveChannels(
    Stream<LiveEntry> entries, {
    void Function(int count)? onProgress,
  }) => _stage(CatalogKind.live, entries, onProgress);

  /// Receives every movie. See [addLiveChannels].
  Future<int> addMovies(
    Stream<MovieEntry> entries, {
    void Function(int count)? onProgress,
  }) => _stage(CatalogKind.movie, entries, onProgress);

  /// Receives every series. See [addLiveChannels].
  Future<int> addSeries(
    Stream<SeriesEntry> entries, {
    void Function(int count)? onProgress,
  }) => _stage(CatalogKind.series, entries, onProgress);

  /// Receives the videos of a playlist, all its parts at once, as they
  /// come. [series] is read once they are all received: they tell it.
  ///
  /// A playlist does not say when a title was added: it is when an import
  /// first saw it, but for the titles of the first import.
  Future<void> addPlaylist(
    Stream<ListedVideo> videos, {
    required Iterable<SeriesEntry> Function() series,
  }) async {
    _checkOpen();
    if (_counts.isNotEmpty) throw StateError('A part was already received.');
    _playlist = true;
    _counts.addAll({for (final kind in CatalogKind.values) kind: 0});
    var chunk = <ListedVideo>[];
    Future<void> flush() async {
      final rows = chunk;
      chunk = [];
      await _database.batch((batch) {
        for (final video in rows) {
          if (_entryOf(video) case final entry?) _stageItem(batch, entry);
          batch.customStatement(
            'INSERT INTO staging.videos ($_videoColumns) '
            'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
            stagedVideo(video),
          );
        }
      });
    }

    await for (final video in videos) {
      if (_entryOf(video) case final entry?) {
        final kind = entry is LiveEntry ? CatalogKind.live : CatalogKind.movie;
        _counts[kind] = _counts[kind]! + 1;
      }
      chunk.add(video);
      if (chunk.length >= _chunkSize) await flush();
    }
    await flush();
    await _database.batch((batch) {
      for (final entry in series()) {
        _stageItem(batch, entry);
        _counts[CatalogKind.series] = _counts[CatalogKind.series]! + 1;
      }
    });
  }

  static CatalogEntry? _entryOf(ListedVideo video) => switch (video) {
    ListedChannel(:final entry) => entry,
    ListedMovie(:final entry) => entry,
    ListedEpisode() => null,
  };

  static void _stageItem(Batch batch, CatalogEntry entry) =>
      batch.customStatement(
        'INSERT INTO staging.items ($_stagingColumns) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        stagedRow(entry),
      );

  /// Replaces the parts received, then frees the staging file.
  ///
  /// The app can commit the live channels first, so that they are ready
  /// while the movies arrive. Entries listed twice by the provider are kept
  /// once: the first one.
  Future<void> commit() async {
    _checkOpen();
    final now = toSeconds(_clock.now())!;
    await _database.transaction(() async {
      // Adding the new names to the search index is fast. Removing the old
      // ones is not: the index must be told each of them, and rebuilding it
      // whole is ten times faster (1 s against 13 s for 160,000 movies, on a
      // PC). A first import adds; a refresh rebuilds.
      final replacing = await _holdsAny(_counts.keys);
      if (_playlist) {
        await _dateNewTitles(now);
        await _replaceVideos();
      }
      for (final kind in _counts.keys) {
        await _replaceEntries(kind, now, indexNames: !replacing);
      }
      for (final kind in {..._counts.keys, ..._categories.keys}) {
        await _replaceCategories(kind);
      }
      if (replacing) {
        await _database.customStatement(
          "INSERT INTO catalog_search (catalog_search) VALUES ('rebuild')",
        );
      }
    });
    await _close();
  }

  /// Whether the catalog already holds entries of one of [kinds].
  Future<bool> _holdsAny(Iterable<CatalogKind> kinds) async {
    if (kinds.isEmpty) return false;
    final row = await _database
        .customSelect(
          'SELECT EXISTS (SELECT 1 FROM catalog_items WHERE source = ? '
          'AND kind IN (${kinds.map((_) => '?').join(', ')})) AS held',
          variables: [
            Variable.withInt(_source),
            for (final kind in kinds) Variable.withInt(kind.index),
          ],
        )
        .getSingle();
    return row.read<bool>('held');
  }

  /// Dates the titles staged: those the catalog holds keep their date, the
  /// others are new [now], unless their part was never imported.
  Future<void> _dateNewTitles(int now) => _database.customStatement(
    '''
      UPDATE staging.items AS staged SET added_at = CASE
        WHEN EXISTS (
          SELECT 1 FROM catalog_items old WHERE old.source = ?1
            AND old.kind = staged.kind AND old.item_id = staged.item_id
        ) THEN (
          SELECT added_at FROM catalog_items old WHERE old.source = ?1
            AND old.kind = staged.kind AND old.item_id = staged.item_id
        )
        WHEN EXISTS (
          SELECT 1 FROM catalog_imports i
          WHERE i.source = ?1 AND i.kind = staged.kind AND i.item_count > 0
        ) THEN ?2
      END''',
    [_source, now],
  );

  Future<void> _replaceVideos() async {
    await _database.customStatement(
      'DELETE FROM playlist_videos WHERE source = ?',
      [_source],
    );
    await _database.customStatement(
      'INSERT OR IGNORE INTO playlist_videos (source, $_videoColumns) '
      'SELECT ?, $_videoColumns FROM staging.videos',
      [_source],
    );
  }

  Future<void> _replaceEntries(
    CatalogKind kind,
    int now, {
    required bool indexNames,
  }) async {
    final key = [_source, kind.index];
    await _database.customStatement(
      'DELETE FROM catalog_items WHERE source = ? AND kind = ?',
      key,
    );
    // New rows are numbered after the last one, together: see
    // CatalogImports.
    final last = await _database
        .customSelect('SELECT coalesce(max(id), 0) AS last FROM catalog_items')
        .getSingle();
    await _database.customStatement(
      'INSERT OR IGNORE INTO catalog_items (source, $_stagingColumns) '
      'SELECT ?, $_stagingColumns FROM staging.items WHERE kind = ? '
      'ORDER BY rowid',
      key,
    );
    if (indexNames) {
      await _database.customStatement(
        'INSERT INTO catalog_search (rowid, name) '
        'SELECT id, name FROM catalog_items WHERE id > ?',
        [last.read<int>('last')],
      );
    }
    await _database.customStatement(
      'INSERT OR REPLACE INTO catalog_imports '
      '(source, kind, imported_at, item_count, first_id, last_id) '
      'SELECT ?, ?, ?, count(*), min(id), max(id) FROM catalog_items '
      'WHERE id > ?',
      [...key, now, last.read<int>('last')],
    );
  }

  Future<void> _replaceCategories(CatalogKind kind) async {
    final key = [_source, kind.index];
    if (_categories[kind] case final categories?) {
      await _database.customStatement(
        'DELETE FROM categories WHERE source = ? AND kind = ?',
        key,
      );
      await _database.batch((batch) {
        for (final (position, category) in categories.indexed) {
          batch.insert(
            _database.categories,
            CategoriesCompanion.insert(
              source: _source,
              kind: kind,
              categoryId: category.id,
              name: category.name,
              position: position,
            ),
            mode: InsertMode.insertOrIgnore,
          );
        }
      });
    }
    await _database.customStatement('''
      UPDATE categories SET item_count = (
        SELECT count(*) FROM catalog_items i
        WHERE i.source = categories.source
          AND i.kind = categories.kind
          AND i.category_id = categories.category_id
      )
      WHERE source = ? AND kind = ?''', key);
  }

  /// Drops what was received: the current catalog stays as it was.
  Future<void> abandon() async {
    if (!_closed) await _close();
  }

  Future<int> _stage<T extends CatalogEntry>(
    CatalogKind kind,
    Stream<T> entries,
    void Function(int count)? onProgress,
  ) async {
    _checkOpen();
    if (_counts.containsKey(kind)) {
      throw StateError('${kind.name} was already received.');
    }
    _counts[kind] = 0;
    var count = 0;
    var chunk = <T>[];
    Future<void> flush() async {
      final rows = chunk;
      chunk = [];
      await _database.batch((batch) {
        for (final entry in rows) {
          _stageItem(batch, entry);
        }
      });
      count += rows.length;
      _counts[kind] = count;
      onProgress?.call(count);
    }

    await for (final entry in entries) {
      chunk.add(entry);
      if (chunk.length >= _chunkSize) await flush();
    }
    if (chunk.isNotEmpty) await flush();
    return count;
  }

  Future<void> _close() async {
    _closed = true;
    await _database.customStatement('DETACH DATABASE staging');
    await _deleteFile(_staging);
    // Moves the new catalog from the write-ahead log into the database, so
    // that the log can shrink back, when no reader holds it.
    await _database.customStatement('PRAGMA wal_checkpoint(PASSIVE)');
  }

  void _checkOpen() {
    if (_closed) throw StateError('This import is over.');
  }

  static Future<void> _deleteFile(File? file) async {
    if (file != null && file.existsSync()) await file.delete();
  }
}

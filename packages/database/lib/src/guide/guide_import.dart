import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';
import 'package:screen_one_database/src/guide/guide_rows.dart';

/// Items written at once, in one short transaction.
const _chunkSize = 2000;

/// Rows updated or deleted at once, in one short transaction.
const _rowsAtOnce = 5000;

/// Channels whose missing ends are filled at once.
const _channelsAtOnce = 200;

/// The tables that hold the stored guides, by their number.
const _tables = ['guide_programs', 'guide_channels'];

/// Replaces the TV guide of a source with a new one, received as it is
/// read.
///
/// - The new guide is written under a number of its own, a chunk at a
///   time: the current guide stays in use, and every write of the app
///   waits for one chunk at most, never for the whole guide.
/// - [commit] then puts it in use in one short transaction, and deletes
///   the previous one, a chunk at a time.
/// - A source can have several guides (a playlist can announce one per
///   country): [add] can be called once for each. When two guides give a
///   program for the same channel at the same time, the first one is kept.
/// - On failure, call [abandon]: the current guide stays as it was. What an
///   interrupted import leaves is deleted by the next one.
///
/// One guide import at a time per database. It is meant to run away from
/// the interface, on a database opened with [ScreenOneDatabase.openHere].
final class GuideImport {
  new _(this._database, this._source, this._guide, this._clock);

  /// Begins an import of the TV guide of [source] into [database].
  static Future<GuideImport> begin(
    ScreenOneDatabase database, {
    required SourceId source,
    required Clock clock,
  }) async {
    await database.customStatement(
      'INSERT OR IGNORE INTO sources (source_id) VALUES (?)',
      [source.value],
    );
    final key = (await database.sourceKey(source))!;
    await _deleteUnused(database);
    final last = await database
        .customSelect(
          'SELECT coalesce(max(guide), 0) AS last FROM guide_imports',
        )
        .getSingle();
    return GuideImport._(database, key, last.read<int>('last') + 1, clock);
  }

  final ScreenOneDatabase _database;

  /// The key of the source in the tables.
  final int _source;

  /// The number of the new guide.
  final int _guide;
  final Clock _clock;
  var _programs = 0;
  var _closed = false;

  /// Start of the first program received, in seconds.
  int? _from;

  /// The latest end the guides give, in seconds; a program whose end they
  /// do not give counts by its start.
  int? _until;

  /// The keys of the channels with a program whose end is not given.
  final _withoutEnd = <String>{};

  /// Receives the channels and programs of one guide. Returns how many
  /// programs it held; [onProgress] is told the number of programs
  /// received so far, by all the guides.
  Future<int> add(
    Stream<GuideItem> items, {
    void Function(int programs)? onProgress,
  }) async {
    _checkOpen();
    final before = _programs;
    var chunk = <GuideItem>[];
    Future<void> flush() async {
      final written = chunk;
      chunk = [];
      await _database.batch((batch) {
        for (final item in written) {
          switch (item) {
            case GuideChannel():
              batch.customStatement(
                'INSERT OR IGNORE INTO guide_channels '
                '(guide, channel_key, channel_id, names, logo) '
                'VALUES (?, ?, ?, ?, ?)',
                [_guide, ...stagedChannel(item)],
              );
            case GuideProgram():
              batch.customStatement(
                'INSERT OR IGNORE INTO guide_programs '
                '(guide, $programColumns) '
                'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
                [_guide, ...stagedProgram(item)],
              );
              _note(item);
              _programs++;
          }
        }
      });
      onProgress?.call(_programs);
    }

    await for (final item in items) {
      chunk.add(item);
      if (chunk.length >= _chunkSize) await flush();
    }
    if (chunk.isNotEmpty) await flush();
    return _programs - before;
  }

  /// Puts the guides received in use, in place of the current guide of the
  /// source, then deletes the latter.
  Future<void> commit() async {
    _checkOpen();
    await _fillEnds();
    // Counted before the switch, so that it holds the lock only for an
    // instant: nothing changes the new guide any more. The count reads the
    // index alone, not the programs.
    final stored = await _database
        .customSelect(
          'SELECT count(*) AS programs FROM guide_programs WHERE guide = ?',
          variables: [Variable.withInt(_guide)],
        )
        .getSingle();
    final now = toSeconds(_clock.now())!;
    final previous = await _database.transaction(() async {
      final row = await _database
          .customSelect(
            'SELECT guide FROM guide_imports WHERE source = ?',
            variables: [Variable.withInt(_source)],
          )
          .getSingleOrNull();
      await _database.customStatement(
        'INSERT OR REPLACE INTO guide_imports '
        '(source, guide, imported_at, program_count, first_start, last_end) '
        'VALUES (?, ?, ?, ?, ?, ?)',
        [_source, _guide, now, stored.read<int>('programs'), _from, _until],
      );
      return row?.read<int>('guide');
    });
    _closed = true;
    if (previous != null) await _delete(_database, previous);
    await _checkpoint();
  }

  /// Drops what was received: the current guide stays as it was.
  Future<void> abandon() async {
    if (_closed) return;
    _closed = true;
    await _delete(_database, _guide);
    await _checkpoint();
  }

  /// Notes what [program] tells about the whole guide.
  void _note(GuideProgram program) {
    final start = toSeconds(program.start)!;
    final end = toSeconds(program.end);
    if (_from == null || start < _from!) _from = start;
    final last = end ?? start;
    if (_until == null || last > _until!) _until = last;
    if (end == null) _withoutEnd.add(channelKey(program.channelId));
  }

  /// Gives a program whose end the guide does not say the start of the
  /// next one of its channel, a few channels at a time: only the channels
  /// that have such a program, read through the index.
  Future<void> _fillEnds() async {
    final channels = _withoutEnd.toList();
    for (var i = 0; i < channels.length; i += _channelsAtOnce) {
      final some = channels.sublist(
        i,
        min(i + _channelsAtOnce, channels.length),
      );
      await _database.customStatement(
        '''
        UPDATE guide_programs SET ends_at = (
          SELECT min(next.starts_at) FROM guide_programs next
          WHERE next.guide = guide_programs.guide
            AND next.channel = guide_programs.channel
            AND next.starts_at > guide_programs.starts_at
        )
        WHERE guide = ? AND channel IN (${some.map((_) => '?').join(', ')})
          AND ends_at IS NULL''',
        [_guide, ...some],
      );
    }
  }

  /// Moves the new guide from the write-ahead log into the database, so
  /// that the log can shrink back, when no reader holds it.
  Future<void> _checkpoint() =>
      _database.customStatement('PRAGMA wal_checkpoint(PASSIVE)');

  void _checkOpen() {
    if (_closed) throw StateError('This import is over.');
  }

  /// Deletes the guides no source uses: left over by an interrupted import.
  static Future<void> _deleteUnused(ScreenOneDatabase database) async {
    final inUse = {
      for (final row
          in await database
              .customSelect('SELECT guide FROM guide_imports')
              .get())
        row.read<int>('guide'),
    };
    for (final table in _tables) {
      // One index lookup per stored guide, rather than a read of every row.
      int? guide = 0;
      while (true) {
        final row = await database
            .customSelect(
              'SELECT min(guide) AS guide FROM $table WHERE guide > ?',
              variables: [Variable.withInt(guide!)],
            )
            .getSingle();
        guide = row.read<int?>('guide');
        if (guide == null) break;
        if (!inUse.contains(guide)) await _delete(database, guide);
      }
    }
  }

  /// Deletes the guide numbered [guide], a chunk at a time.
  static Future<void> _delete(ScreenOneDatabase database, int guide) async {
    for (final table in _tables) {
      int deleted;
      do {
        deleted = await database.customUpdate(
          'DELETE FROM $table WHERE rowid IN '
          '(SELECT rowid FROM $table WHERE guide = ? LIMIT ?)',
          variables: [Variable.withInt(guide), Variable.withInt(_rowsAtOnce)],
          updateKind: UpdateKind.delete,
        );
      } while (deleted > 0);
    }
  }
}

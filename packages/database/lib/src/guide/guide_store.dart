import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';
import 'package:screen_one_database/src/guide/guide_rows.dart';

/// The TV guide stored in a [ScreenOneDatabase].
final class GuideStore implements GuideRepository {
  /// Creates the store of the guide held in a database.
  const new(this._database);

  final ScreenOneDatabase _database;

  $GuideProgramsTable get _programs => _database.guidePrograms;

  /// The number of the guide in use for the source given first: the one
  /// its last import stored.
  static const _guideInUse =
      '(SELECT i.guide FROM guide_imports i JOIN sources s ON s.key = i.source '
      'WHERE s.source_id = ?)';

  @override
  Future<Map<String, List<GuideProgram>>> programs(
    SourceId source,
    Iterable<String> channelIds, {
    required DateTime from,
    required DateTime until,
  }) => _read(
    source,
    channelIds,
    (channels) => (
      'SELECT * FROM guide_programs WHERE guide = $_guideInUse '
          'AND channel IN ($channels) AND starts_at < ? '
          'AND (ends_at IS NULL OR ends_at > ?) ORDER BY channel, starts_at',
      [toSeconds(until)!, toSeconds(from)!],
    ),
  );

  @override
  Future<Map<String, List<GuideProgram>>> onNow(
    SourceId source,
    Iterable<String> channelIds, {
    required DateTime at,
    int next = 2,
  }) async {
    final time = toSeconds(at)!;
    // The programs not over yet, the first [next] + 1 of each channel: the
    // one on now, if any, then the following ones.
    final found = await _read(
      source,
      channelIds,
      (channels) => (
        'SELECT * FROM (SELECT *, row_number() OVER '
            '(PARTITION BY channel ORDER BY starts_at) AS place '
            'FROM guide_programs WHERE guide = $_guideInUse '
            'AND channel IN ($channels) AND (ends_at IS NULL OR ends_at > ?)) '
            'WHERE place <= ? ORDER BY channel, starts_at',
        [time, next + 1],
      ),
    );
    return {
      for (final MapEntry(key: id, value: programs) in found.entries)
        id: programs.isNotEmpty && programs.first.start.isAfter(at)
            ? programs.take(next).toList()
            : programs,
    };
  }

  @override
  Future<GuideCoverage?> coverage(SourceId source) async {
    final key = await _database.sourceKey(source);
    if (key == null) return null;
    final row = await (_database.select(
      _database.guideImports,
    )..where((i) => i.source.equals(key))).getSingleOrNull();
    if (row == null) return null;
    return (
      importedAt: fromSeconds(row.importedAt)!,
      programs: row.programCount,
      from: fromSeconds(row.firstStart),
      until: fromSeconds(row.lastEnd),
    );
  }

  /// The programs that [query] finds for each channel of [channelIds].
  ///
  /// [query] receives the placeholders of the channels, and returns the
  /// SQL, which names the source first, then the channels, and the values
  /// that follow them.
  Future<Map<String, List<GuideProgram>>> _read(
    SourceId source,
    Iterable<String> channelIds,
    (String, List<Object>) Function(String channels) query,
  ) async {
    final result = {for (final id in channelIds) id: <GuideProgram>[]};
    final asked = <String, List<String>>{};
    for (final id in result.keys) {
      (asked[channelKey(id)] ??= []).add(id);
    }
    if (asked.isEmpty) return result;
    final (sql, values) = query(asked.keys.map((_) => '?').join(', '));
    final rows = await _database
        .customSelect(
          sql,
          variables: [
            Variable.withString(source.value),
            for (final channel in asked.keys) Variable.withString(channel),
            for (final value in values) Variable(value),
          ],
          readsFrom: {_programs, _database.guideImports, _database.sources},
        )
        .get();
    for (final row in rows) {
      final program = _programs.map(row.data);
      for (final id in asked[program.channel]!) {
        result[id]!.add(programOf(program, id));
      }
    }
    return result;
  }
}

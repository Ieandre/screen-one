import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';

/// « Mes chaînes » of each source, kept in the local database.
final class MyChannelsStore implements MyChannelsRepository {
  /// The lists kept in [_database].
  const new(this._database);

  final ScreenOneDatabase _database;

  $MyChannelsTable get _channels => _database.myChannels;

  @override
  Future<Map<String, int>?> numbers(SourceId source) async {
    final rows = await (_database.select(
      _channels,
    )..where((c) => c.sourceId.equals(source.value))).get();
    if (rows.isEmpty) return null;
    return {for (final row in rows) row.channel: ?row.number};
  }

  @override
  Future<void> keep(
    SourceId source,
    Map<String, int> numbers, {
    required DateTime at,
  }) => _database.transaction(() async {
    final rows = await (_database.select(
      _channels,
    )..where((c) => c.sourceId.equals(source.value))).get();
    final kept = {for (final row in rows) row.channel: row.number};
    final changed = <String, int?>{
      // Numbered now, or numbered otherwise.
      for (final MapEntry(key: channel, value: number) in numbers.entries)
        if (kept[channel] != number) channel: number,
      // Removed now.
      for (final MapEntry(key: channel, value: number) in kept.entries)
        if (number != null && !numbers.containsKey(channel)) channel: null,
    };
    if (changed.isEmpty) return;
    final modifiedAt = toSeconds(at)!;
    await _database.batch((batch) {
      batch.insertAllOnConflictUpdate(_channels, [
        for (final MapEntry(key: channel, value: number) in changed.entries)
          MyChannelsCompanion.insert(
            sourceId: source.value,
            channel: channel,
            number: Value(number),
            modifiedAt: modifiedAt,
          ),
      ]);
    });
  });
}

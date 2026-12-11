import 'dart:io';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:test/test.dart';

import 'support/versions.dart';

const _source = SourceId('source-1');
final DateTime _monday = DateTime.utc(2026, 12, 7, 20);
final DateTime _tuesday = DateTime.utc(2026, 12, 8, 21);

void main() {
  late ScreenOneDatabase database;
  late MyChannelsStore store;

  setUp(() {
    database = ScreenOneDatabase.inMemory();
    store = MyChannelsStore(database);
  });

  tearDown(() => database.close());

  /// The rows kept: channel, number, modified at.
  Future<List<(String, int?, DateTime)>> rows() async => [
    for (final row in await (database.select(
      database.myChannels,
    )..orderBy([(c) => OrderingTerm(expression: c.channel)])).get())
      (
        row.channel,
        row.number,
        DateTime.fromMillisecondsSinceEpoch(row.modifiedAt * 1000, isUtc: true),
      ),
  ];

  test('has no list before the user sets one', () async {
    expect(await store.numbers(_source), isNull);
  });

  test('keeps the numbers, for each source', () async {
    await store.keep(_source, {'FR/TF1': 1, 'FR/Canal+': 26}, at: _monday);
    await store.keep(const SourceId('source-2'), {'FR/M6': 6}, at: _monday);

    expect(await store.numbers(_source), {'FR/TF1': 1, 'FR/Canal+': 26});
    expect(await store.numbers(const SourceId('source-2')), {'FR/M6': 6});
  });

  test('keeps when each channel was numbered or removed', () async {
    await store.keep(_source, {'FR/TF1': 1, 'FR/Canal+': 26}, at: _monday);
    await store.keep(_source, {
      'FR/TF1': 1,
      'FR/Canal+': 27,
      'FR/M6': 6,
    }, at: _tuesday);
    await store.keep(_source, {'FR/Canal+': 27, 'FR/M6': 6}, at: _tuesday);

    expect(await store.numbers(_source), {'FR/Canal+': 27, 'FR/M6': 6});
    expect(await rows(), [
      ('FR/Canal+', 27, _tuesday),
      ('FR/M6', 6, _tuesday),
      ('FR/TF1', null, _tuesday),
    ]);
  });

  test('changes nothing for the same list', () async {
    await store.keep(_source, {'FR/TF1': 1}, at: _monday);
    await store.keep(_source, {'FR/TF1': 1}, at: _tuesday);

    expect(await rows(), [('FR/TF1', 1, _monday)]);
  });

  test('keeps an emptied list apart from no list', () async {
    await store.keep(_source, {'FR/TF1': 1}, at: _monday);
    await store.keep(_source, {}, at: _tuesday);

    expect(await store.numbers(_source), isEmpty);
  });

  test('is added to a database made before it', () async {
    final folder = await Directory.systemTemp.createTemp('my_channels');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}${Platform.pathSeparator}screen_one.db');
    // A database of the version before: without « Mes chaînes ».
    final before = ScreenOneDatabase.openHere(file);
    await before.customStatement('DROP TABLE my_channels');
    await before.customStatement('DROP TABLE recent_channels');
    for (final statement in dropTablesOfVersion10) {
      await before.customStatement(statement);
    }
    await before.customStatement('PRAGMA user_version = 6');
    await before.close();

    final after = ScreenOneDatabase.openHere(file);
    addTearDown(after.close);
    final upgraded = MyChannelsStore(after);
    expect(await upgraded.numbers(_source), isNull);
    await upgraded.keep(_source, {'FR/TF1': 1}, at: _monday);

    expect(await upgraded.numbers(_source), {'FR/TF1': 1});
  });
}

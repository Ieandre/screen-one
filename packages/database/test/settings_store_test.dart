import 'dart:io';

import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:test/test.dart';

import 'support/versions.dart';

final DateTime _monday = DateTime.utc(2026, 12, 7, 20);
final DateTime _tuesday = DateTime.utc(2026, 12, 8, 21);
const _profile = ProfileId('profile-1');

void main() {
  late ScreenOneDatabase database;
  late SettingsStore store;

  setUp(() {
    database = ScreenOneDatabase.inMemory();
    store = SettingsStore(database);
  });
  tearDown(() => database.close());

  Future<List<(String, String?, int)>> rows() async => [
    for (final row in await (database.select(
      database.settingValues,
    )..orderBy([(s) => OrderingTerm(expression: s.key)])).get())
      (row.key, row.value, row.modifiedAt),
  ];

  test('holds no setting at first', () async {
    expect(await store.read(), isEmpty);
  });

  test('keeps each setting with when it was last changed', () async {
    await store.write({
      'playback.quality': 'hd',
      'live.zapping': 'upIsLower',
    }, at: _monday);
    await store.write({'playback.quality': 'sd'}, at: _tuesday);

    expect(await store.read(), {
      'playback.quality': 'sd',
      'live.zapping': 'upIsLower',
    });
    expect(await rows(), [
      ('live.zapping', 'upIsLower', _monday.millisecondsSinceEpoch ~/ 1000),
      ('playback.quality', 'sd', _tuesday.millisecondsSinceEpoch ~/ 1000),
    ]);
  });

  test('keeps when a setting went back to its default', () async {
    await store.write({'interface.language': 'en'}, at: _monday);
    await store.write({'interface.language': null}, at: _tuesday);

    expect(await store.read(), isEmpty);
    expect(await rows(), [
      ('interface.language', null, _tuesday.millisecondsSinceEpoch ~/ 1000),
    ]);
  });

  test('is added to a database made before it', () async {
    final folder = await Directory.systemTemp.createTemp('settings');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}${Platform.pathSeparator}screen_one.db');
    // A database of version 13, with something kept: without the settings,
    // nor the search that comes after them.
    final before = ScreenOneDatabase.openHere(file);
    await MyListStore(before, profile: _profile).add(
      const SourceId('source-1'),
      CatalogKind.movie,
      const WorkKey('dune|2021'),
      at: _monday,
    );
    for (final statement in dropTablesOfVersion15) {
      await before.customStatement(statement);
    }
    await before.customStatement('DROP TABLE setting_values');
    await before.customStatement('PRAGMA user_version = 13');
    await before.close();

    final after = ScreenOneDatabase.openHere(file);
    addTearDown(after.close);
    final upgraded = SettingsStore(after);
    expect(await upgraded.read(), isEmpty);
    await upgraded.write({'playback.quality': 'hd'}, at: _tuesday);

    expect(await upgraded.read(), {'playback.quality': 'hd'});
    expect(
      await MyListStore(after, profile: _profile).contains(
        const SourceId('source-1'),
        CatalogKind.movie,
        const WorkKey('dune|2021'),
      ),
      isTrue,
    );
  });
}

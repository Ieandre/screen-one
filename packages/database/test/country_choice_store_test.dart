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
  late CountryChoiceStore store;

  setUp(() {
    database = ScreenOneDatabase.inMemory();
    store = CountryChoiceStore(database);
  });

  tearDown(() => database.close());

  /// The rows kept for [_source]: country, shown, modified at.
  Future<List<(String, bool, DateTime)>> rows() async => [
    for (final row in await (database.select(
      database.shownCountries,
    )..orderBy([(c) => OrderingTerm(expression: c.country)])).get())
      (
        row.country,
        row.shown,
        DateTime.fromMillisecondsSinceEpoch(row.modifiedAt * 1000, isUtc: true),
      ),
  ];

  test('has no choice before the user makes one', () async {
    expect(await store.shown(_source), isNull);
  });

  test('keeps the countries shown, for each source', () async {
    await store.choose(_source, {'FR', 'INT'}, at: _monday);
    await store.choose(const SourceId('source-2'), {'BR'}, at: _monday);

    expect(await store.shown(_source), {'FR', 'INT'});
    expect(await store.shown(const SourceId('source-2')), {'BR'});
  });

  test('keeps when each country was shown or left', () async {
    await store.choose(_source, {'FR', 'INT'}, at: _monday);
    await store.choose(_source, {'FR', 'BE'}, at: _tuesday);

    expect(await store.shown(_source), {'FR', 'BE'});
    expect(await rows(), [
      ('BE', true, _tuesday),
      // Unchanged: it keeps its date.
      ('FR', true, _monday),
      ('INT', false, _tuesday),
    ]);
  });

  test('shows again a country left', () async {
    await store.choose(_source, {'FR', 'INT'}, at: _monday);
    await store.choose(_source, {'FR'}, at: _monday);
    await store.choose(_source, {'FR', 'INT'}, at: _tuesday);

    expect(await store.shown(_source), {'FR', 'INT'});
    expect((await rows()).last, ('INT', true, _tuesday));
  });

  test('keeps a choice of no country apart from no choice', () async {
    await store.choose(_source, {'FR'}, at: _monday);
    await store.choose(_source, {}, at: _tuesday);

    expect(await store.shown(_source), isEmpty);
  });

  test('changes nothing for the same choice', () async {
    await store.choose(_source, {'FR'}, at: _monday);
    await store.choose(_source, {'FR'}, at: _tuesday);

    expect(await rows(), [('FR', true, _monday)]);
  });

  test('is added to a database made before it', () async {
    final folder = await Directory.systemTemp.createTemp('countries');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}${Platform.pathSeparator}screen_one.db');
    // A database of the version before: without the countries shown.
    final before = ScreenOneDatabase.openHere(file);
    await before.customStatement('DROP TABLE shown_countries');
    await before.customStatement('DROP TABLE my_channels');
    await before.customStatement('DROP TABLE recent_channels');
    for (final statement in dropTablesOfVersion10) {
      await before.customStatement(statement);
    }
    await before.customStatement('PRAGMA user_version = 5');
    await before.close();

    final after = ScreenOneDatabase.openHere(file);
    addTearDown(after.close);
    final upgraded = CountryChoiceStore(after);
    expect(await upgraded.shown(_source), isNull);
    await upgraded.choose(_source, {'FR'}, at: _monday);

    expect(await upgraded.shown(_source), {'FR'});
  });
}

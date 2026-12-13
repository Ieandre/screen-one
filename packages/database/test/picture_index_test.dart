import 'dart:io';

import 'package:screen_one_database/screen_one_database.dart';
import 'package:test/test.dart';

import 'support/versions.dart';

final Uri _logo = Uri.parse('http://logos.example.org/tf1.png');
final Uri _poster = Uri.parse('https://posters.example.org/odyssey.jpg');
final Uri _still = Uri.parse('https://posters.example.org/still.jpg');

final _monday = DateTime.utc(2026, 12, 7);
final _tuesday = DateTime.utc(2026, 12, 8);
final _wednesday = DateTime.utc(2026, 12, 9);

void main() {
  late ScreenOneDatabase database;
  late PictureIndex index;

  setUp(() async {
    database = ScreenOneDatabase.inMemory();
    index = PictureIndex(database);
    await index.keep('a', _logo, 100, _monday);
    await index.keep('b', _poster, 300, _tuesday);
    await index.keep('c', _still, 200, _wednesday);
  });
  tearDown(() => database.close());

  test('finds the picture kept under a key', () async {
    expect(await index.find('b'), (url: _poster, bytes: 300, usedAt: _tuesday));
    expect(await index.find('d'), isNull);
  });

  test('reads every picture kept at once', () async {
    expect(await index.all(), {
      'a': (url: _logo, bytes: 100, usedAt: _monday),
      'b': (url: _poster, bytes: 300, usedAt: _tuesday),
      'c': (url: _still, bytes: 200, usedAt: _wednesday),
    });
    expect(await PictureIndex(ScreenOneDatabase.inMemory()).all(), isEmpty);
  });

  test('keeps a new picture in place of the one under its key', () async {
    await index.keep('a', _still, 50, _wednesday);

    expect(await index.find('a'), (url: _still, bytes: 50, usedAt: _wednesday));
    expect(await index.size(), 550);
  });

  test('adds the size of the pictures kept', () async {
    expect(await index.size(), 600);
    expect(await PictureIndex(ScreenOneDatabase.inMemory()).size(), 0);
  });

  test('forgets the pictures shown the longest ago first', () async {
    // The logo, kept first, was shown last.
    await index.shown('a', DateTime.utc(2026, 12, 10));

    expect(await index.shrinkTo(350), ['b']);
    expect(await index.size(), 300);
    expect(await index.shrinkTo(0), ['c', 'a']);
    expect(await index.size(), 0);
  });

  test('forgets nothing while the pictures fit', () async {
    expect(await index.shrinkTo(600), isEmpty);
    expect(await index.size(), 600);
  });

  test('forgets every picture', () async {
    expect(await index.clear(), unorderedEquals(['a', 'b', 'c']));
    expect(await index.find('a'), isNull);
    expect(await index.size(), 0);
  });

  test('is added to a database made before it', () async {
    final folder = await Directory.systemTemp.createTemp('pictures');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}${Platform.pathSeparator}screen_one.db');
    // A database of the version before: without the pictures.
    final before = ScreenOneDatabase.openHere(file);
    await before.customStatement('DROP TABLE picture_files');
    await before.customStatement(
      'ALTER TABLE channel_sortings DROP COLUMN examples',
    );
    await before.customStatement('DROP TABLE shown_countries');
    await before.customStatement('DROP TABLE my_channels');
    for (final statement in dropTablesOfVersion10) {
      await before.customStatement(statement);
    }
    await before.customStatement('PRAGMA user_version = 3');
    await before.close();

    final after = ScreenOneDatabase.openHere(file);
    addTearDown(after.close);
    await PictureIndex(after).keep('a', _logo, 100, _monday);

    expect(await PictureIndex(after).size(), 100);
  });
}

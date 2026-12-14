import 'dart:io';

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:test/test.dart';

import 'support/versions.dart';

const _source = SourceId('source-1');
const _other = SourceId('source-2');
const _profile = ProfileId('profile-1');
const _otherProfile = ProfileId('profile-2');
final DateTime _monday = DateTime.utc(2026, 12, 7, 20);

void main() {
  late ScreenOneDatabase database;
  late RecentChannelsStore store;

  setUp(() {
    database = ScreenOneDatabase.inMemory();
    store = RecentChannelsStore(database, profile: _profile);
  });

  tearDown(() => database.close());

  test('keeps the channels watched, the last one first', () async {
    await store.watched(_source, 'FR/TF1', list: 'mine', at: _monday);
    await store.watched(
      _source,
      'FR/France 2',
      list: 'genre:general',
      at: _monday.add(const Duration(minutes: 1)),
    );
    await store.watched(
      _other,
      'BE/La Une',
      list: 'mine',
      at: _monday.add(const Duration(minutes: 2)),
    );

    expect(await store.recent(_source), [
      (
        channel: 'FR/France 2',
        list: 'genre:general',
        watchedAt: _monday.add(const Duration(minutes: 1)),
      ),
      (channel: 'FR/TF1', list: 'mine', watchedAt: _monday),
    ]);
    expect(await store.recent(const SourceId('none')), isEmpty);
  });

  test('moves a channel watched again to the head, with its list', () async {
    await store.watched(_source, 'FR/TF1', list: 'mine', at: _monday);
    await store.watched(
      _source,
      'FR/M6',
      list: 'mine',
      at: _monday.add(const Duration(minutes: 1)),
    );
    await store.watched(
      _source,
      'FR/TF1',
      list: 'recent',
      at: _monday.add(const Duration(minutes: 2)),
    );

    expect(await store.recent(_source), [
      (
        channel: 'FR/TF1',
        list: 'recent',
        watchedAt: _monday.add(const Duration(minutes: 2)),
      ),
      (
        channel: 'FR/M6',
        list: 'mine',
        watchedAt: _monday.add(const Duration(minutes: 1)),
      ),
    ]);
  });

  test('keeps the last ones only', () async {
    for (var n = 0; n < recentChannelsKept + 3; n++) {
      await store.watched(
        _source,
        'FR/channel $n',
        list: 'mine',
        at: _monday.add(Duration(minutes: n)),
      );
    }

    final recent = await store.recent(_source);
    expect(recent, hasLength(recentChannelsKept));
    expect(recent.first.channel, 'FR/channel ${recentChannelsKept + 2}');
    expect(recent.last.channel, 'FR/channel 3');
    expect(
      await database.select(database.recentChannels).get(),
      hasLength(recentChannelsKept),
    );
  });

  test('keeps the channels of each profile apart', () async {
    final other = RecentChannelsStore(database, profile: _otherProfile);
    await store.watched(_source, 'FR/TF1', list: 'mine', at: _monday);
    for (var i = 0; i < recentChannelsKept + 1; i++) {
      await other.watched(
        _source,
        'FR/channel $i',
        list: 'mine',
        at: _monday.add(Duration(minutes: i)),
      );
    }

    // The other profile's channels push none of the first one's out.
    expect(await store.recent(_source), [
      (channel: 'FR/TF1', list: 'mine', watchedAt: _monday),
    ]);
    expect(await other.recent(_source), hasLength(recentChannelsKept));
  });

  test('is added to a database made before it', () async {
    final folder = await Directory.systemTemp.createTemp('recent_channels');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}${Platform.pathSeparator}screen_one.db');
    // A database of the version before: without « Récentes ».
    final before = ScreenOneDatabase.openHere(file);
    await before.customStatement('DROP TABLE recent_channels');
    for (final statement in dropTablesOfVersion10) {
      await before.customStatement(statement);
    }
    await before.customStatement('PRAGMA user_version = 7');
    await before.close();

    final after = ScreenOneDatabase.openHere(file);
    addTearDown(after.close);
    final upgraded = RecentChannelsStore(after, profile: _profile);
    expect(await upgraded.recent(_source), isEmpty);
    await upgraded.watched(_source, 'FR/TF1', list: 'mine', at: _monday);

    expect(await upgraded.recent(_source), hasLength(1));
  });
}

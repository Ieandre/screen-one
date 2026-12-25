import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/subscriptions/data/catalog_importer.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';

import '../support/kept.dart';
import '../support/provider.dart';

void main() {
  late Directory folder;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('import');
    addTearDown(() => folder.delete(recursive: true));
  });

  test('imports into the database file, away from the interface', () async {
    final provider = await FakeProvider.start();
    final file = File('${folder.path}${Platform.pathSeparator}catalog.db');

    final told = await IsolateCatalogImporter(
      file,
      references: _references,
      places: MemoryPlaces(),
    ).run(provider.subscription, parts: {ImportPart.channels}).toList();

    expect(told.first, isA<PartBegun>());
    expect(told.last, isA<PartReady>().having((it) => it.count, 'count', 2));
    final database = ScreenOneDatabase.openHere(file);
    addTearDown(database.close);
    expect(
      await CatalogStore(database).liveChannels(const SourceId('provider')),
      hasLength(3),
    );
  });

  test('imports a playlist, its places kept by the interface', () async {
    final provider = await FakeProvider.start();
    provider.playlist =
        '#EXTM3U\n#EXTINF:-1,FR| TF1\nSERVER/live/alice/s3cret/1.ts\n';
    final file = File('${folder.path}${Platform.pathSeparator}catalog.db');
    final places = MemoryPlaces();
    final importer = IsolateCatalogImporter(
      file,
      references: _references,
      places: places,
    );
    const parts = {ImportPart.channels, ImportPart.movies};

    final told = await importer
        .run(provider.playlistSubscription, parts: parts)
        .toList();

    expect(told.whereType<PartReady>().map((it) => it.count), [1, 0]);
    expect(
      places.kept[const SourceId('list')]!.values.single.before,
      endsWith('/live/alice/s3cret/'),
    );

    // The vault fails: the import stops, and says so.
    places.kept.clear();
    final failing = IsolateCatalogImporter(
      file,
      references: _references,
      places: places..failure = const VaultFailure.unwritable(),
    );
    await expectLater(
      failing.run(provider.playlistSubscription, parts: parts),
      emitsThrough(emitsError(isA<VaultFailure>())),
    );
  });

  test('fails when it cannot run', () async {
    final provider = await FakeProvider.start();
    // A folder in place of the file: the database cannot be opened.
    final file = File(folder.path);

    await expectLater(
      IsolateCatalogImporter(
        file,
        references: _references,
        places: MemoryPlaces(),
      ).run(provider.subscription),
      emitsThrough(emitsError(isA<ImportStopped>())),
    );
  });
}

/// The reference channels the app carries.
Future<Uint8List> _references() =>
    File('assets/references/channels.json.gz').readAsBytes();

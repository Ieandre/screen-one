import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/subscriptions/data/catalog_importer.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';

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

  test('fails when it cannot run', () async {
    final provider = await FakeProvider.start();
    // A folder in place of the file: the database cannot be opened.
    final file = File(folder.path);

    await expectLater(
      IsolateCatalogImporter(
        file,
        references: _references,
      ).run(provider.subscription),
      emitsThrough(emitsError(isA<ImportStopped>())),
    );
  });
}

/// The reference channels the app carries.
Future<Uint8List> _references() =>
    File('assets/references/channels.json.gz').readAsBytes();

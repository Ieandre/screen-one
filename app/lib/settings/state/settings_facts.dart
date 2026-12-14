import 'dart:io';

import 'package:logging/logging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'settings_facts.g.dart';

final _log = Logger('SettingsFacts');

/// When the channels of the subscription [id] were last imported; null
/// before.
@riverpod
Future<DateTime?> lastUpdate(Ref ref, SourceId id) async {
  final catalog = await ref.watch(catalogRepositoryProvider.future);
  return (await catalog.importedAt(id))[CatalogKind.live];
}

/// The room the app takes on the device, in bytes: its database, and the
/// pictures it keeps. Null when it cannot be told.
typedef StorageSizes = ({int? database, int? pictures});

/// The room the app takes on the device (Paramètres › Avancé).
@riverpod
Future<StorageSizes> storageSizes(Ref ref) async {
  int? database;
  int? pictures;
  try {
    final file = await ref.watch(databaseFileProvider.future);
    database = 0;
    // Its journal holds what is not written in it yet.
    for (final part in [file, File('${file.path}-wal')]) {
      if (part.existsSync()) database = database! + await part.length();
    }
  } on Exception catch (error) {
    _log.info('The size of the database is not known: ${error.runtimeType}');
    database = null;
  }
  try {
    pictures = await (await ref.watch(pictureCacheProvider.future)).size();
  } on Exception catch (error) {
    _log.info('The size of the pictures is not known: ${error.runtimeType}');
  }
  return (database: database, pictures: pictures);
}

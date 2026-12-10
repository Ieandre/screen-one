import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';

part 'app_services.g.dart';

/// The time, for the logic: never `DateTime.now()` itself.
@Riverpod(keepAlive: true)
Clock clock(Ref ref) => const SystemClock();

/// Hides addresses, credentials and server names from logs and errors. The
/// sources register what to hide in it.
@Riverpod(keepAlive: true)
Redactor redactor(Ref ref) => Redactor();

/// The file of the database of the device: the catalogs and their guide, in
/// the private folder of the app.
@Riverpod(keepAlive: true)
Future<File> databaseFile(Ref ref) async {
  final folder = await getApplicationSupportDirectory();
  return File('${folder.path}${Platform.pathSeparator}screen_one.db');
}

/// The database of the device, opened for the interface: its queries run
/// on another isolate.
@Riverpod(keepAlive: true)
Future<ScreenOneDatabase> localDatabase(Ref ref) async {
  final database = ScreenOneDatabase.open(
    await ref.watch(databaseFileProvider.future),
  );
  ref.onDispose(database.close);
  return database;
}

/// The catalogs stored on the device.
@Riverpod(keepAlive: true)
Future<CatalogRepository> catalogRepository(Ref ref) async =>
    CatalogStore(await ref.watch(localDatabaseProvider.future));

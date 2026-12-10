import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/pictures/data/picture_cache.dart';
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

/// The live channels of the sources, once sorted.
@Riverpod(keepAlive: true)
Future<ChannelRepository> channelRepository(Ref ref) async =>
    ChannelStore(await ref.watch(localDatabaseProvider.future));

/// The countries and regions shown for each source.
@Riverpod(keepAlive: true)
Future<CountryChoiceRepository> countryChoiceRepository(Ref ref) async =>
    CountryChoiceStore(await ref.watch(localDatabaseProvider.future));

/// « Mes chaînes » of each source.
@Riverpod(keepAlive: true)
Future<MyChannelsRepository> myChannelsRepository(Ref ref) async =>
    MyChannelsStore(await ref.watch(localDatabaseProvider.future));

/// The pictures shown, logos and posters, kept in the cache folder of the
/// app: the system may empty it when the device lacks room.
@Riverpod(keepAlive: true)
Future<PictureCache> pictureCache(Ref ref) async {
  final folder = await getApplicationCacheDirectory();
  final cache = PictureCache(
    folder: Directory('${folder.path}${Platform.pathSeparator}pictures'),
    index: PictureIndex(await ref.watch(localDatabaseProvider.future)),
    clock: ref.watch(clockProvider),
  );
  ref.onDispose(cache.close);
  return cache;
}

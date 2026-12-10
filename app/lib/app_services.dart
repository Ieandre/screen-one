import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/device/data/device_network.dart';
import 'package:screen_one/pictures/data/picture_cache.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:screen_one_player/screen_one_player.dart';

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

/// How many times the catalogs were imported again while the app runs.
///
/// The catalogs, their channels and their guide are read anew when it
/// changes: what reads them reads them again, keeping what it showed until
/// then.
@Riverpod(keepAlive: true)
class CatalogRevision extends _$CatalogRevision {
  @override
  int build() => 0;

  /// The catalogs changed.
  void changed() => state++;
}

/// The catalogs stored on the device.
@Riverpod(keepAlive: true)
Future<CatalogRepository> catalogRepository(Ref ref) async {
  ref.watch(catalogRevisionProvider);
  return CatalogStore(await ref.watch(localDatabaseProvider.future));
}

/// The live channels of the sources, once sorted.
@Riverpod(keepAlive: true)
Future<ChannelRepository> channelRepository(Ref ref) async {
  ref.watch(catalogRevisionProvider);
  return ChannelStore(await ref.watch(localDatabaseProvider.future));
}

/// The countries and regions shown for each source.
@Riverpod(keepAlive: true)
Future<CountryChoiceRepository> countryChoiceRepository(Ref ref) async =>
    CountryChoiceStore(await ref.watch(localDatabaseProvider.future));

/// « Mes chaînes » of each source.
@Riverpod(keepAlive: true)
Future<MyChannelsRepository> myChannelsRepository(Ref ref) async =>
    MyChannelsStore(await ref.watch(localDatabaseProvider.future));

/// « Récentes » of each source.
@Riverpod(keepAlive: true)
Future<RecentChannelsRepository> recentChannelsRepository(Ref ref) async =>
    RecentChannelsStore(await ref.watch(localDatabaseProvider.future));

/// The notices given now and then, for each source.
@Riverpod(keepAlive: true)
Future<NoticeRepository> noticeRepository(Ref ref) async =>
    NoticeStore(await ref.watch(localDatabaseProvider.future));

/// The TV guide of each source.
@Riverpod(keepAlive: true)
Future<GuideRepository> guideRepository(Ref ref) async {
  ref.watch(catalogRevisionProvider);
  return GuideStore(await ref.watch(localDatabaseProvider.future));
}

/// The video player: one for the whole app, as the device has one surface
/// for the picture (DECISIONS.md, point 9).
@Riverpod(keepAlive: true)
MediaPlayer mediaPlayer(Ref ref) {
  final player = platformMediaPlayer();
  ref.onDispose(player.dispose);
  return player;
}

/// The network of the device, as its system tells it.
@Riverpod(keepAlive: true)
NetworkStatus networkStatus(Ref ref) => const DeviceNetwork();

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

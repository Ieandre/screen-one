import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/device/data/device_network.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/pictures/data/picture_cache.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/settings/data/app_version.dart';
import 'package:screen_one/settings/state/own_api_key.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:screen_one_metadata/screen_one_metadata.dart';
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
    // What was kept before the profiles goes to a first one.
    firstProfile: lookupAppLocalizations(ref.read(interfaceLocaleProvider))
        .profileMain,
    clock: ref.watch(clockProvider),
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

/// Where the videos of the playlists are.
@Riverpod(keepAlive: true)
Future<PlaylistVideoRepository> playlistVideoRepository(Ref ref) async =>
    PlaylistVideoStore(await ref.watch(localDatabaseProvider.future));

/// The live channels of the sources, once sorted.
@Riverpod(keepAlive: true)
Future<ChannelRepository> channelRepository(Ref ref) async {
  ref.watch(catalogRevisionProvider);
  return ChannelStore(await ref.watch(localDatabaseProvider.future));
}

/// What the devices of the account share, as the database keeps it.
@Riverpod(keepAlive: true)
Future<PersonalRowRepository> personalRowRepository(Ref ref) async =>
    PersonalRowStore(await ref.watch(localDatabaseProvider.future));

/// How many times what the device keeps came from the account since the app
/// opened: what reads it reads it again then.
@Riverpod(keepAlive: true)
class PersonalRevision extends _$PersonalRevision {
  @override
  int build() => 0;

  /// Another device changed it.
  void changed() => state++;
}

/// The countries and regions shown for each source.
@Riverpod(keepAlive: true)
Future<CountryChoiceRepository> countryChoiceRepository(Ref ref) async {
  ref.watch(personalRevisionProvider);
  return CountryChoiceStore(await ref.watch(localDatabaseProvider.future));
}

/// « Mes chaînes » of each source.
@Riverpod(keepAlive: true)
Future<MyChannelsRepository> myChannelsRepository(Ref ref) async {
  ref.watch(personalRevisionProvider);
  return MyChannelsStore(await ref.watch(localDatabaseProvider.future));
}

/// « Récentes » of each source, for the profile watching.
@Riverpod(keepAlive: true)
Future<RecentChannelsRepository> recentChannelsRepository(Ref ref) async =>
    RecentChannelsStore(
      await ref.watch(localDatabaseProvider.future),
      profile: await ref.watch(currentProfileIdProvider.future),
    );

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

/// The movies and the series of the catalogs, grouped into works.
@Riverpod(keepAlive: true)
Future<WorkRepository> workRepository(Ref ref) async {
  ref.watch(catalogRevisionProvider);
  return WorkStore(await ref.watch(localDatabaseProvider.future));
}

/// What the device keeps of the metadata source and of the provider's
/// detailed pages.
@Riverpod(keepAlive: true)
Future<MetadataCache> metadataCache(Ref ref) async =>
    MetadataStore(await ref.watch(localDatabaseProvider.future));

/// How far each movie and episode has been watched, by the profile
/// watching.
@Riverpod(keepAlive: true)
Future<WatchRepository> watchRepository(Ref ref) async {
  ref.watch(personalRevisionProvider);
  return WatchStore(
    await ref.watch(localDatabaseProvider.future),
    profile: await ref.watch(currentProfileIdProvider.future),
  );
}

/// « Ma liste » of each source, of the profile watching.
@Riverpod(keepAlive: true)
Future<MyListRepository> myListRepository(Ref ref) async {
  ref.watch(personalRevisionProvider);
  return MyListStore(
    await ref.watch(localDatabaseProvider.future),
    profile: await ref.watch(currentProfileIdProvider.future),
  );
}

/// What the profile watching chose for each work: version, delay of the
/// subtitles.
@Riverpod(keepAlive: true)
Future<TitleChoiceRepository> titleChoiceRepository(Ref ref) async {
  ref.watch(personalRevisionProvider);
  return TitleChoiceStore(
    await ref.watch(localDatabaseProvider.future),
    profile: await ref.watch(currentProfileIdProvider.future),
  );
}

/// The profiles of the device.
@Riverpod(keepAlive: true)
Future<ProfileRepository> profileRepository(Ref ref) async {
  ref.watch(personalRevisionProvider);
  return ProfileStore(await ref.watch(localDatabaseProvider.future));
}

/// The age ratings of the titles, for the children's profiles.
@Riverpod(keepAlive: true)
Future<AgeRatingRepository> ageRatingRepository(Ref ref) async =>
    AgeRatingStore(await ref.watch(localDatabaseProvider.future));

/// The ratings of IMDb of the titles, for the cards and the pages.
@Riverpod(keepAlive: true)
Future<ImdbRatingRepository> imdbRatingRepository(Ref ref) async =>
    ImdbRatingStore(await ref.watch(localDatabaseProvider.future));

// ---------- The search (step 4).

/// The search of the movies and series of the catalogs, through their
/// index.
@Riverpod(keepAlive: true)
Future<TitleSearchRepository> titleSearchRepository(Ref ref) async {
  ref.watch(catalogRevisionProvider);
  return TitleSearchStore(await ref.watch(localDatabaseProvider.future));
}

/// « Recherches récentes » of the profile watching.
@Riverpod(keepAlive: true)
Future<RecentSearchesRepository> recentSearchesRepository(Ref ref) async =>
    RecentSearchesStore(
      await ref.watch(localDatabaseProvider.future),
      profile: await ref.watch(currentProfileIdProvider.future),
    );

/// The key of TMDB. It is not in the public repository: the official builds
/// are given it with `--dart-define=TMDB_API_KEY=…` (DECISIONS.md, point 5).
/// Without it, the pages show what the provider gives.
const tmdbApiKey = String.fromEnvironment('TMDB_API_KEY');

/// The metadata of movies and series: TMDB, behind its interface, with the
/// user's own key when one is kept (Paramètres › Avancé).
@Riverpod(keepAlive: true)
MetadataService metadataService(Ref ref) {
  final service = TmdbMetadataService(
    apiKey: ref.watch(ownApiKeyProvider).value ?? tmdbApiKey,
    redactor: ref.watch(redactorProvider),
  );
  ref.onDispose(service.close);
  return service;
}

/// The subtitles found online: The Subtitle Database, behind its interface.
@Riverpod(keepAlive: true)
OnlineSubtitleService onlineSubtitleService(Ref ref) {
  final service = TheSubtitleDbService();
  ref.onDispose(service.close);
  return service;
}

/// The ratings of IMDb: the file it publishes, kept in the private folder
/// of the app, behind its interface.
@Riverpod(keepAlive: true)
Future<ImdbRatingService> imdbRatingService(Ref ref) async {
  final folder = await getApplicationSupportDirectory();
  final service = ImdbRatingFile(
    File('${folder.path}${Platform.pathSeparator}imdb_ratings.bin'),
  );
  ref.onDispose(service.close);
  return service;
}

/// The ratings of the press: Wikidata, behind its interface.
@Riverpod(keepAlive: true)
PressRatingService pressRatingService(Ref ref) {
  final service = WikidataPressRatingService(
    userAgent: 'ScreenOne/$appVersion',
  );
  ref.onDispose(service.close);
  return service;
}

/// Where the recap, the intro and the credits of an episode are:
/// TheIntroDB, behind its interface.
@Riverpod(keepAlive: true)
SegmentService segmentService(Ref ref) {
  final service = TheIntroDbSegmentService();
  ref.onDispose(service.close);
  return service;
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_services.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The time, for the logic: never `DateTime.now()` itself.

@ProviderFor(clock)
final clockProvider = ClockProvider._();

/// The time, for the logic: never `DateTime.now()` itself.

final class ClockProvider extends $FunctionalProvider<Clock, Clock, Clock>
    with $Provider<Clock> {
  /// The time, for the logic: never `DateTime.now()` itself.
  ClockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clockProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clockHash();

  @$internal
  @override
  $ProviderElement<Clock> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Clock create(Ref ref) {
    return clock(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Clock value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Clock>(value),
    );
  }
}

String _$clockHash() => r'55214d6539f7396a3ae1aa23b06eea79fdac0ebe';

/// Hides addresses, credentials and server names from logs and errors. The
/// sources register what to hide in it.

@ProviderFor(redactor)
final redactorProvider = RedactorProvider._();

/// Hides addresses, credentials and server names from logs and errors. The
/// sources register what to hide in it.

final class RedactorProvider
    extends $FunctionalProvider<Redactor, Redactor, Redactor>
    with $Provider<Redactor> {
  /// Hides addresses, credentials and server names from logs and errors. The
  /// sources register what to hide in it.
  RedactorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'redactorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$redactorHash();

  @$internal
  @override
  $ProviderElement<Redactor> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Redactor create(Ref ref) {
    return redactor(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Redactor value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Redactor>(value),
    );
  }
}

String _$redactorHash() => r'4c1ffe46d11b6ebe71c93de191f9654ee1c29a84';

/// The file of the database of the device: the catalogs and their guide, in
/// the private folder of the app.

@ProviderFor(databaseFile)
final databaseFileProvider = DatabaseFileProvider._();

/// The file of the database of the device: the catalogs and their guide, in
/// the private folder of the app.

final class DatabaseFileProvider
    extends $FunctionalProvider<AsyncValue<File>, File, FutureOr<File>>
    with $FutureModifier<File>, $FutureProvider<File> {
  /// The file of the database of the device: the catalogs and their guide, in
  /// the private folder of the app.
  DatabaseFileProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'databaseFileProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$databaseFileHash();

  @$internal
  @override
  $FutureProviderElement<File> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<File> create(Ref ref) {
    return databaseFile(ref);
  }
}

String _$databaseFileHash() => r'f333313a521e9f4ba569baefdd03a3aa26cce235';

/// The database of the device, opened for the interface: its queries run
/// on another isolate.

@ProviderFor(localDatabase)
final localDatabaseProvider = LocalDatabaseProvider._();

/// The database of the device, opened for the interface: its queries run
/// on another isolate.

final class LocalDatabaseProvider
    extends
        $FunctionalProvider<
          AsyncValue<ScreenOneDatabase>,
          ScreenOneDatabase,
          FutureOr<ScreenOneDatabase>
        >
    with
        $FutureModifier<ScreenOneDatabase>,
        $FutureProvider<ScreenOneDatabase> {
  /// The database of the device, opened for the interface: its queries run
  /// on another isolate.
  LocalDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localDatabaseHash();

  @$internal
  @override
  $FutureProviderElement<ScreenOneDatabase> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ScreenOneDatabase> create(Ref ref) {
    return localDatabase(ref);
  }
}

String _$localDatabaseHash() => r'e0dda20cf860372b0d44dbbf0bd2a306c5340249';

/// How many times the catalogs were imported again while the app runs.
///
/// The catalogs, their channels and their guide are read anew when it
/// changes: what reads them reads them again, keeping what it showed until
/// then.

@ProviderFor(CatalogRevision)
final catalogRevisionProvider = CatalogRevisionProvider._();

/// How many times the catalogs were imported again while the app runs.
///
/// The catalogs, their channels and their guide are read anew when it
/// changes: what reads them reads them again, keeping what it showed until
/// then.
final class CatalogRevisionProvider
    extends $NotifierProvider<CatalogRevision, int> {
  /// How many times the catalogs were imported again while the app runs.
  ///
  /// The catalogs, their channels and their guide are read anew when it
  /// changes: what reads them reads them again, keeping what it showed until
  /// then.
  CatalogRevisionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogRevisionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogRevisionHash();

  @$internal
  @override
  CatalogRevision create() => CatalogRevision();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$catalogRevisionHash() => r'5b8a28520908afdca713712e12cd39f709025a44';

/// How many times the catalogs were imported again while the app runs.
///
/// The catalogs, their channels and their guide are read anew when it
/// changes: what reads them reads them again, keeping what it showed until
/// then.

abstract class _$CatalogRevision extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The catalogs stored on the device.

@ProviderFor(catalogRepository)
final catalogRepositoryProvider = CatalogRepositoryProvider._();

/// The catalogs stored on the device.

final class CatalogRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<CatalogRepository>,
          CatalogRepository,
          FutureOr<CatalogRepository>
        >
    with
        $FutureModifier<CatalogRepository>,
        $FutureProvider<CatalogRepository> {
  /// The catalogs stored on the device.
  CatalogRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<CatalogRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<CatalogRepository> create(Ref ref) {
    return catalogRepository(ref);
  }
}

String _$catalogRepositoryHash() => r'0f6a5de6eed2f1a86fc5cbdda832ed21ed58aafd';

/// Where the videos of the playlists are.

@ProviderFor(playlistVideoRepository)
final playlistVideoRepositoryProvider = PlaylistVideoRepositoryProvider._();

/// Where the videos of the playlists are.

final class PlaylistVideoRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<PlaylistVideoRepository>,
          PlaylistVideoRepository,
          FutureOr<PlaylistVideoRepository>
        >
    with
        $FutureModifier<PlaylistVideoRepository>,
        $FutureProvider<PlaylistVideoRepository> {
  /// Where the videos of the playlists are.
  PlaylistVideoRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playlistVideoRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playlistVideoRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<PlaylistVideoRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PlaylistVideoRepository> create(Ref ref) {
    return playlistVideoRepository(ref);
  }
}

String _$playlistVideoRepositoryHash() =>
    r'a537e6d6d2487cf5d9758954f0c75f3f8f952f73';

/// The live channels of the sources, once sorted.

@ProviderFor(channelRepository)
final channelRepositoryProvider = ChannelRepositoryProvider._();

/// The live channels of the sources, once sorted.

final class ChannelRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<ChannelRepository>,
          ChannelRepository,
          FutureOr<ChannelRepository>
        >
    with
        $FutureModifier<ChannelRepository>,
        $FutureProvider<ChannelRepository> {
  /// The live channels of the sources, once sorted.
  ChannelRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'channelRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$channelRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<ChannelRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ChannelRepository> create(Ref ref) {
    return channelRepository(ref);
  }
}

String _$channelRepositoryHash() => r'06ed53e6589c0a181c6ce552f6b6f095b80512a7';

/// What the devices of the account share, as the database keeps it.

@ProviderFor(personalRowRepository)
final personalRowRepositoryProvider = PersonalRowRepositoryProvider._();

/// What the devices of the account share, as the database keeps it.

final class PersonalRowRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<PersonalRowRepository>,
          PersonalRowRepository,
          FutureOr<PersonalRowRepository>
        >
    with
        $FutureModifier<PersonalRowRepository>,
        $FutureProvider<PersonalRowRepository> {
  /// What the devices of the account share, as the database keeps it.
  PersonalRowRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'personalRowRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$personalRowRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<PersonalRowRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PersonalRowRepository> create(Ref ref) {
    return personalRowRepository(ref);
  }
}

String _$personalRowRepositoryHash() =>
    r'df77cf7ecd7bfab3e1f3a275826831cb70330a21';

/// How many times what the device keeps came from the account since the app
/// opened: what reads it reads it again then.

@ProviderFor(PersonalRevision)
final personalRevisionProvider = PersonalRevisionProvider._();

/// How many times what the device keeps came from the account since the app
/// opened: what reads it reads it again then.
final class PersonalRevisionProvider
    extends $NotifierProvider<PersonalRevision, int> {
  /// How many times what the device keeps came from the account since the app
  /// opened: what reads it reads it again then.
  PersonalRevisionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'personalRevisionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$personalRevisionHash();

  @$internal
  @override
  PersonalRevision create() => PersonalRevision();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$personalRevisionHash() => r'65f18cf232791c0f8654c6e702a87f632e8b8415';

/// How many times what the device keeps came from the account since the app
/// opened: what reads it reads it again then.

abstract class _$PersonalRevision extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The countries and regions shown for each source.

@ProviderFor(countryChoiceRepository)
final countryChoiceRepositoryProvider = CountryChoiceRepositoryProvider._();

/// The countries and regions shown for each source.

final class CountryChoiceRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<CountryChoiceRepository>,
          CountryChoiceRepository,
          FutureOr<CountryChoiceRepository>
        >
    with
        $FutureModifier<CountryChoiceRepository>,
        $FutureProvider<CountryChoiceRepository> {
  /// The countries and regions shown for each source.
  CountryChoiceRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'countryChoiceRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$countryChoiceRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<CountryChoiceRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<CountryChoiceRepository> create(Ref ref) {
    return countryChoiceRepository(ref);
  }
}

String _$countryChoiceRepositoryHash() =>
    r'7274261c44ac2b135f500f95685e0dc383eeef40';

/// « Mes chaînes » of each source.

@ProviderFor(myChannelsRepository)
final myChannelsRepositoryProvider = MyChannelsRepositoryProvider._();

/// « Mes chaînes » of each source.

final class MyChannelsRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<MyChannelsRepository>,
          MyChannelsRepository,
          FutureOr<MyChannelsRepository>
        >
    with
        $FutureModifier<MyChannelsRepository>,
        $FutureProvider<MyChannelsRepository> {
  /// « Mes chaînes » of each source.
  MyChannelsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myChannelsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myChannelsRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<MyChannelsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<MyChannelsRepository> create(Ref ref) {
    return myChannelsRepository(ref);
  }
}

String _$myChannelsRepositoryHash() =>
    r'5c88752fe0201fe536f089f29a05c3df9cc0bed6';

/// « Récentes » of each source, for the profile watching.

@ProviderFor(recentChannelsRepository)
final recentChannelsRepositoryProvider = RecentChannelsRepositoryProvider._();

/// « Récentes » of each source, for the profile watching.

final class RecentChannelsRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<RecentChannelsRepository>,
          RecentChannelsRepository,
          FutureOr<RecentChannelsRepository>
        >
    with
        $FutureModifier<RecentChannelsRepository>,
        $FutureProvider<RecentChannelsRepository> {
  /// « Récentes » of each source, for the profile watching.
  RecentChannelsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentChannelsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentChannelsRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<RecentChannelsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<RecentChannelsRepository> create(Ref ref) {
    return recentChannelsRepository(ref);
  }
}

String _$recentChannelsRepositoryHash() =>
    r'9cfc85383eb941b28395ffc4a5b3b87b42001599';

/// The notices given now and then, for each source.

@ProviderFor(noticeRepository)
final noticeRepositoryProvider = NoticeRepositoryProvider._();

/// The notices given now and then, for each source.

final class NoticeRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<NoticeRepository>,
          NoticeRepository,
          FutureOr<NoticeRepository>
        >
    with $FutureModifier<NoticeRepository>, $FutureProvider<NoticeRepository> {
  /// The notices given now and then, for each source.
  NoticeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<NoticeRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<NoticeRepository> create(Ref ref) {
    return noticeRepository(ref);
  }
}

String _$noticeRepositoryHash() => r'494e25dca7218ccd8679292fc0ad95fde6465770';

/// The TV guide of each source.

@ProviderFor(guideRepository)
final guideRepositoryProvider = GuideRepositoryProvider._();

/// The TV guide of each source.

final class GuideRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<GuideRepository>,
          GuideRepository,
          FutureOr<GuideRepository>
        >
    with $FutureModifier<GuideRepository>, $FutureProvider<GuideRepository> {
  /// The TV guide of each source.
  GuideRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'guideRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$guideRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<GuideRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<GuideRepository> create(Ref ref) {
    return guideRepository(ref);
  }
}

String _$guideRepositoryHash() => r'bababb0535a807e7e956c0eb7b6d9e185f7c713f';

/// The video player: one for the whole app, as the device has one surface
/// for the picture (DECISIONS.md, point 9).

@ProviderFor(mediaPlayer)
final mediaPlayerProvider = MediaPlayerProvider._();

/// The video player: one for the whole app, as the device has one surface
/// for the picture (DECISIONS.md, point 9).

final class MediaPlayerProvider
    extends $FunctionalProvider<MediaPlayer, MediaPlayer, MediaPlayer>
    with $Provider<MediaPlayer> {
  /// The video player: one for the whole app, as the device has one surface
  /// for the picture (DECISIONS.md, point 9).
  MediaPlayerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mediaPlayerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mediaPlayerHash();

  @$internal
  @override
  $ProviderElement<MediaPlayer> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MediaPlayer create(Ref ref) {
    return mediaPlayer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MediaPlayer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MediaPlayer>(value),
    );
  }
}

String _$mediaPlayerHash() => r'6a5077ecc11b71c5a9399bd2d297276f11dd1467';

/// The network of the device, as its system tells it.

@ProviderFor(networkStatus)
final networkStatusProvider = NetworkStatusProvider._();

/// The network of the device, as its system tells it.

final class NetworkStatusProvider
    extends $FunctionalProvider<NetworkStatus, NetworkStatus, NetworkStatus>
    with $Provider<NetworkStatus> {
  /// The network of the device, as its system tells it.
  NetworkStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'networkStatusProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$networkStatusHash();

  @$internal
  @override
  $ProviderElement<NetworkStatus> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NetworkStatus create(Ref ref) {
    return networkStatus(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NetworkStatus value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NetworkStatus>(value),
    );
  }
}

String _$networkStatusHash() => r'945e21490bfa6ba7f4feea4b7e260d46184b92bd';

/// The pictures shown, logos and posters, kept in the cache folder of the
/// app: the system may empty it when the device lacks room.

@ProviderFor(pictureCache)
final pictureCacheProvider = PictureCacheProvider._();

/// The pictures shown, logos and posters, kept in the cache folder of the
/// app: the system may empty it when the device lacks room.

final class PictureCacheProvider
    extends
        $FunctionalProvider<
          AsyncValue<PictureCache>,
          PictureCache,
          FutureOr<PictureCache>
        >
    with $FutureModifier<PictureCache>, $FutureProvider<PictureCache> {
  /// The pictures shown, logos and posters, kept in the cache folder of the
  /// app: the system may empty it when the device lacks room.
  PictureCacheProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pictureCacheProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pictureCacheHash();

  @$internal
  @override
  $FutureProviderElement<PictureCache> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PictureCache> create(Ref ref) {
    return pictureCache(ref);
  }
}

String _$pictureCacheHash() => r'026661d7350b8f71f0dbaaf64c048d53d666e54e';

/// The movies and the series of the catalogs, grouped into works.

@ProviderFor(workRepository)
final workRepositoryProvider = WorkRepositoryProvider._();

/// The movies and the series of the catalogs, grouped into works.

final class WorkRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<WorkRepository>,
          WorkRepository,
          FutureOr<WorkRepository>
        >
    with $FutureModifier<WorkRepository>, $FutureProvider<WorkRepository> {
  /// The movies and the series of the catalogs, grouped into works.
  WorkRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<WorkRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<WorkRepository> create(Ref ref) {
    return workRepository(ref);
  }
}

String _$workRepositoryHash() => r'133c67f4a97b00927058d48c4bcc5ae3a3c0f827';

/// What the device keeps of the metadata source and of the provider's
/// detailed pages.

@ProviderFor(metadataCache)
final metadataCacheProvider = MetadataCacheProvider._();

/// What the device keeps of the metadata source and of the provider's
/// detailed pages.

final class MetadataCacheProvider
    extends
        $FunctionalProvider<
          AsyncValue<MetadataCache>,
          MetadataCache,
          FutureOr<MetadataCache>
        >
    with $FutureModifier<MetadataCache>, $FutureProvider<MetadataCache> {
  /// What the device keeps of the metadata source and of the provider's
  /// detailed pages.
  MetadataCacheProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'metadataCacheProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$metadataCacheHash();

  @$internal
  @override
  $FutureProviderElement<MetadataCache> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<MetadataCache> create(Ref ref) {
    return metadataCache(ref);
  }
}

String _$metadataCacheHash() => r'f7d46bbc9684c50aaaea77f6c0a4e7de6cd1554a';

/// How far each movie and episode has been watched, by the profile
/// watching.

@ProviderFor(watchRepository)
final watchRepositoryProvider = WatchRepositoryProvider._();

/// How far each movie and episode has been watched, by the profile
/// watching.

final class WatchRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<WatchRepository>,
          WatchRepository,
          FutureOr<WatchRepository>
        >
    with $FutureModifier<WatchRepository>, $FutureProvider<WatchRepository> {
  /// How far each movie and episode has been watched, by the profile
  /// watching.
  WatchRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'watchRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$watchRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<WatchRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<WatchRepository> create(Ref ref) {
    return watchRepository(ref);
  }
}

String _$watchRepositoryHash() => r'9c89e27dffbe444a2ea250ab80fac0d3005c2e17';

/// « Ma liste » of each source, of the profile watching.

@ProviderFor(myListRepository)
final myListRepositoryProvider = MyListRepositoryProvider._();

/// « Ma liste » of each source, of the profile watching.

final class MyListRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<MyListRepository>,
          MyListRepository,
          FutureOr<MyListRepository>
        >
    with $FutureModifier<MyListRepository>, $FutureProvider<MyListRepository> {
  /// « Ma liste » of each source, of the profile watching.
  MyListRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myListRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myListRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<MyListRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<MyListRepository> create(Ref ref) {
    return myListRepository(ref);
  }
}

String _$myListRepositoryHash() => r'9994b9a8c1bdc8b0d97b17bcebc82d288dd7990b';

/// What the profile watching chose for each work: version, delay of the
/// subtitles.

@ProviderFor(titleChoiceRepository)
final titleChoiceRepositoryProvider = TitleChoiceRepositoryProvider._();

/// What the profile watching chose for each work: version, delay of the
/// subtitles.

final class TitleChoiceRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<TitleChoiceRepository>,
          TitleChoiceRepository,
          FutureOr<TitleChoiceRepository>
        >
    with
        $FutureModifier<TitleChoiceRepository>,
        $FutureProvider<TitleChoiceRepository> {
  /// What the profile watching chose for each work: version, delay of the
  /// subtitles.
  TitleChoiceRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'titleChoiceRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$titleChoiceRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<TitleChoiceRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<TitleChoiceRepository> create(Ref ref) {
    return titleChoiceRepository(ref);
  }
}

String _$titleChoiceRepositoryHash() =>
    r'6d6a377d5a6cd00c708d81281fa9f2f9bb55907c';

/// The profiles of the device.

@ProviderFor(profileRepository)
final profileRepositoryProvider = ProfileRepositoryProvider._();

/// The profiles of the device.

final class ProfileRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProfileRepository>,
          ProfileRepository,
          FutureOr<ProfileRepository>
        >
    with
        $FutureModifier<ProfileRepository>,
        $FutureProvider<ProfileRepository> {
  /// The profiles of the device.
  ProfileRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profileRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profileRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<ProfileRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ProfileRepository> create(Ref ref) {
    return profileRepository(ref);
  }
}

String _$profileRepositoryHash() => r'ae12a2f1d64756e9d1d1b3c121f822c94daf3f2d';

/// The age ratings of the titles, for the children's profiles.

@ProviderFor(ageRatingRepository)
final ageRatingRepositoryProvider = AgeRatingRepositoryProvider._();

/// The age ratings of the titles, for the children's profiles.

final class AgeRatingRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<AgeRatingRepository>,
          AgeRatingRepository,
          FutureOr<AgeRatingRepository>
        >
    with
        $FutureModifier<AgeRatingRepository>,
        $FutureProvider<AgeRatingRepository> {
  /// The age ratings of the titles, for the children's profiles.
  AgeRatingRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ageRatingRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ageRatingRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<AgeRatingRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<AgeRatingRepository> create(Ref ref) {
    return ageRatingRepository(ref);
  }
}

String _$ageRatingRepositoryHash() =>
    r'544cad14011f598ed7e01ec892317fdcd7645e41';

/// The ratings of IMDb of the titles, for the cards and the pages.

@ProviderFor(imdbRatingRepository)
final imdbRatingRepositoryProvider = ImdbRatingRepositoryProvider._();

/// The ratings of IMDb of the titles, for the cards and the pages.

final class ImdbRatingRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<ImdbRatingRepository>,
          ImdbRatingRepository,
          FutureOr<ImdbRatingRepository>
        >
    with
        $FutureModifier<ImdbRatingRepository>,
        $FutureProvider<ImdbRatingRepository> {
  /// The ratings of IMDb of the titles, for the cards and the pages.
  ImdbRatingRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'imdbRatingRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$imdbRatingRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<ImdbRatingRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ImdbRatingRepository> create(Ref ref) {
    return imdbRatingRepository(ref);
  }
}

String _$imdbRatingRepositoryHash() =>
    r'7d8b20702478c86427a5a59f33591c46032aabcc';

/// The search of the movies and series of the catalogs, through their
/// index.

@ProviderFor(titleSearchRepository)
final titleSearchRepositoryProvider = TitleSearchRepositoryProvider._();

/// The search of the movies and series of the catalogs, through their
/// index.

final class TitleSearchRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<TitleSearchRepository>,
          TitleSearchRepository,
          FutureOr<TitleSearchRepository>
        >
    with
        $FutureModifier<TitleSearchRepository>,
        $FutureProvider<TitleSearchRepository> {
  /// The search of the movies and series of the catalogs, through their
  /// index.
  TitleSearchRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'titleSearchRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$titleSearchRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<TitleSearchRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<TitleSearchRepository> create(Ref ref) {
    return titleSearchRepository(ref);
  }
}

String _$titleSearchRepositoryHash() =>
    r'7244faae38874faf0dca6bd4d293d914af9d516a';

/// « Recherches récentes » of the profile watching.

@ProviderFor(recentSearchesRepository)
final recentSearchesRepositoryProvider = RecentSearchesRepositoryProvider._();

/// « Recherches récentes » of the profile watching.

final class RecentSearchesRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<RecentSearchesRepository>,
          RecentSearchesRepository,
          FutureOr<RecentSearchesRepository>
        >
    with
        $FutureModifier<RecentSearchesRepository>,
        $FutureProvider<RecentSearchesRepository> {
  /// « Recherches récentes » of the profile watching.
  RecentSearchesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentSearchesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentSearchesRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<RecentSearchesRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<RecentSearchesRepository> create(Ref ref) {
    return recentSearchesRepository(ref);
  }
}

String _$recentSearchesRepositoryHash() =>
    r'2b219c7c319cdfa714a356a753941115f48b8b39';

/// The metadata of movies and series: TMDB, behind its interface, with the
/// user's own key when one is kept (Paramètres › Avancé).

@ProviderFor(metadataService)
final metadataServiceProvider = MetadataServiceProvider._();

/// The metadata of movies and series: TMDB, behind its interface, with the
/// user's own key when one is kept (Paramètres › Avancé).

final class MetadataServiceProvider
    extends
        $FunctionalProvider<MetadataService, MetadataService, MetadataService>
    with $Provider<MetadataService> {
  /// The metadata of movies and series: TMDB, behind its interface, with the
  /// user's own key when one is kept (Paramètres › Avancé).
  MetadataServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'metadataServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$metadataServiceHash();

  @$internal
  @override
  $ProviderElement<MetadataService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MetadataService create(Ref ref) {
    return metadataService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MetadataService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MetadataService>(value),
    );
  }
}

String _$metadataServiceHash() => r'c9de09d47bd0b2752d94bee489363aa0b183a3fe';

/// The subtitles found online: The Subtitle Database, behind its interface.

@ProviderFor(onlineSubtitleService)
final onlineSubtitleServiceProvider = OnlineSubtitleServiceProvider._();

/// The subtitles found online: The Subtitle Database, behind its interface.

final class OnlineSubtitleServiceProvider
    extends
        $FunctionalProvider<
          OnlineSubtitleService,
          OnlineSubtitleService,
          OnlineSubtitleService
        >
    with $Provider<OnlineSubtitleService> {
  /// The subtitles found online: The Subtitle Database, behind its interface.
  OnlineSubtitleServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onlineSubtitleServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onlineSubtitleServiceHash();

  @$internal
  @override
  $ProviderElement<OnlineSubtitleService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  OnlineSubtitleService create(Ref ref) {
    return onlineSubtitleService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OnlineSubtitleService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OnlineSubtitleService>(value),
    );
  }
}

String _$onlineSubtitleServiceHash() =>
    r'94827b18174c1e098c224ebf975321b13f30defc';

/// The ratings of IMDb: the file it publishes, kept in the private folder
/// of the app, behind its interface.

@ProviderFor(imdbRatingService)
final imdbRatingServiceProvider = ImdbRatingServiceProvider._();

/// The ratings of IMDb: the file it publishes, kept in the private folder
/// of the app, behind its interface.

final class ImdbRatingServiceProvider
    extends
        $FunctionalProvider<
          AsyncValue<ImdbRatingService>,
          ImdbRatingService,
          FutureOr<ImdbRatingService>
        >
    with
        $FutureModifier<ImdbRatingService>,
        $FutureProvider<ImdbRatingService> {
  /// The ratings of IMDb: the file it publishes, kept in the private folder
  /// of the app, behind its interface.
  ImdbRatingServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'imdbRatingServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$imdbRatingServiceHash();

  @$internal
  @override
  $FutureProviderElement<ImdbRatingService> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ImdbRatingService> create(Ref ref) {
    return imdbRatingService(ref);
  }
}

String _$imdbRatingServiceHash() => r'ebcdc0f0e45c81546b5badb88710c1021d6d67c2';

/// The ratings of the press: Wikidata, behind its interface.

@ProviderFor(pressRatingService)
final pressRatingServiceProvider = PressRatingServiceProvider._();

/// The ratings of the press: Wikidata, behind its interface.

final class PressRatingServiceProvider
    extends
        $FunctionalProvider<
          PressRatingService,
          PressRatingService,
          PressRatingService
        >
    with $Provider<PressRatingService> {
  /// The ratings of the press: Wikidata, behind its interface.
  PressRatingServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pressRatingServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pressRatingServiceHash();

  @$internal
  @override
  $ProviderElement<PressRatingService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PressRatingService create(Ref ref) {
    return pressRatingService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PressRatingService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PressRatingService>(value),
    );
  }
}

String _$pressRatingServiceHash() =>
    r'774190fed2393ee37740d9fe89615d96f3abdc5e';

/// Where the recap, the intro and the credits of an episode are:
/// TheIntroDB, behind its interface.

@ProviderFor(segmentService)
final segmentServiceProvider = SegmentServiceProvider._();

/// Where the recap, the intro and the credits of an episode are:
/// TheIntroDB, behind its interface.

final class SegmentServiceProvider
    extends $FunctionalProvider<SegmentService, SegmentService, SegmentService>
    with $Provider<SegmentService> {
  /// Where the recap, the intro and the credits of an episode are:
  /// TheIntroDB, behind its interface.
  SegmentServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'segmentServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$segmentServiceHash();

  @$internal
  @override
  $ProviderElement<SegmentService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SegmentService create(Ref ref) {
    return segmentService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SegmentService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SegmentService>(value),
    );
  }
}

String _$segmentServiceHash() => r'9cbcda8897e9ec2e6455fb8d95cf0b111bae4fb9';

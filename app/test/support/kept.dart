import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/app.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/opening.dart';
import 'package:screen_one/navigation/opening_page.dart';
import 'package:screen_one/navigation/opening_soundtrack.dart';
import 'package:screen_one/settings/state/device_region.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

import 'account.dart';
import 'importing.dart';
import 'live.dart';
import 'opening.dart';
import 'profiles.dart';
import 'settings.dart';
import 'update.dart';

/// A subscription, invented for the tests.
final Subscription aSubscription = Subscription.xtream(
  XtreamSource(
    id: const SourceId('test'),
    servers: [Uri.parse('http://tv.example.net:8080')],
    username: 'alice',
    password: 's3cret',
  ),
  modifiedAt: DateTime.utc(2026, 12, 9),
);

/// A subscription given as a playlist, invented for the tests.
final Subscription aPlaylist = Subscription.playlist(
  PlaylistSource(
    id: const SourceId('list'),
    playlists: [Uri.parse('https://lists.example.org/fr.m3u')],
  ),
  modifiedAt: DateTime.utc(2026, 12, 9),
);

/// The places of the videos of the playlists, in memory.
final class MemoryPlaces implements VideoPlaceVault {
  /// What it holds.
  final Map<SourceId, Map<int, VideoPlace>> kept = {};

  /// What [places] and [keepPlaces] throw, if anything.
  VaultFailure? failure;

  @override
  Future<Map<int, VideoPlace>> places(SourceId source) async {
    if (failure case final failure?) throw failure;
    return kept[source] ?? const {};
  }

  @override
  Future<void> keepPlaces(SourceId source, Map<int, VideoPlace> places) async {
    if (failure case final failure?) throw failure;
    kept[source] = places;
  }
}

/// A vault in memory, that keeps [kept], or fails as told.
final class MemoryVault implements SubscriptionVault {
  /// A vault that holds [kept].
  new([List<Subscription> kept = const []]) : kept = [...kept];

  /// What it holds.
  final List<Subscription> kept;

  /// What [read] throws, if anything.
  VaultFailure? readFailure;

  /// What [keep] and [clear] throw, if anything.
  VaultFailure? writeFailure;

  /// How many times it was emptied.
  int clears = 0;

  @override
  Future<List<Subscription>> read() async {
    if (readFailure case final failure?) throw failure;
    return [...kept];
  }

  @override
  Future<void> keep(Subscription subscription) async {
    if (writeFailure case final failure?) throw failure;
    kept
      ..removeWhere((it) => it.id == subscription.id)
      ..add(subscription);
  }

  @override
  Future<void> forget(SourceId id) async {
    if (writeFailure case final failure?) throw failure;
    kept.removeWhere((it) => it.id == id);
  }

  @override
  Future<void> clear() async {
    if (writeFailure case final failure?) throw failure;
    clears++;
    readFailure = null;
    kept.clear();
  }
}

/// Opens the app, with [vault] in place of the encrypted one, imports
/// through [importer] from [catalog], and [overrides]. With [aSubscription]
/// kept, it opens on [opening]: Home unless told, an empty page from which
/// the tests go where they want.
///
/// The catalog has every part imported, unless told otherwise. The
/// provider says what [account] tells of the subscription: that it works,
/// unless told; the notices given are kept in [notices].
///
/// The device has the [profiles] given, Camille's alone unless told, and
/// the parental code in [parental], none unless told.
///
/// The app opens without its curtain, unless [curtain]: its tests are
/// `opening_test.dart`. Its settings are kept in [settings], the own key
/// of TMDB in [keys], and [eraser] notes what is erased: in memory. The
/// update of the app is faked by [update] (`updateOverrides`): up to date,
/// unless told. The account of the device is faked by [signedIn]
/// (`accountOverrides`): none, unless told. The device is set to [region]:
/// French, in France, unless told.
Future<void> openApp(
  WidgetTester tester,
  SubscriptionVault vault, {
  List<Override> overrides = const [],
  FakeImporter? importer,
  CatalogRepository? catalog,
  MenuPage opening = MenuPage.home,
  FakeAccount? account,
  NoticeRepository? notices,
  MemoryProfiles? profiles,
  MemoryParentalVault? parental,
  bool curtain = false,
  MemorySettings? settings,
  MemoryKeyVault? keys,
  RecordingEraser? eraser,
  List<Override>? update,
  List<Override>? signedIn,
  DeviceRegion region = frenchDevice,
  FakeOpeningSound? sound,
}) => tester.pumpWidget(
  ProviderScope(
    overrides: [
      showsOpeningProvider.overrideWithValue(curtain),
      openingSoundProvider.overrideWithValue(sound ?? FakeOpeningSound()),
      subscriptionVaultProvider.overrideWithValue(vault),
      openingPageProvider.overrideWithValue(opening),
      accountOverride(account ?? FakeAccount()),
      noticeRepositoryProvider.overrideWith(
        (ref) => notices ?? MemoryNotices(),
      ),
      ...importing(importer ?? FakeImporter(), catalog: catalog),
      ...settingsOverrides(
        settings: settings,
        keys: keys,
        eraser: eraser,
        region: region,
      ),
      ...profiled(profiles: profiles, vault: parental),
      ...(update ?? updateOverrides()),
      ...(signedIn ?? accountOverrides()),
      ...overrides,
    ],
    child: const ScreenOneApp(),
  ),
);

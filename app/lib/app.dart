import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/account/state/account_exchange.dart';
import 'package:screen_one/device/computer.dart';
import 'package:screen_one/device/state/full_screen.dart';
import 'package:screen_one/first_launch/state/setup.dart';
import 'package:screen_one/first_launch/state/start_screen.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/account_check.dart';
import 'package:screen_one/navigation/opening.dart';
import 'package:screen_one/navigation/opening_page.dart';
import 'package:screen_one/navigation/router.dart';
import 'package:screen_one/navigation/video_shown.dart';
import 'package:screen_one/profiles/state/age_rating_upkeep.dart';
import 'package:screen_one/settings/state/app_language.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one/settings/state/opening_channel.dart';
import 'package:screen_one/subscriptions/state/active_subscription.dart';
import 'package:screen_one/subscriptions/state/catalog_import.dart';
import 'package:screen_one/titles/state/imdb_upkeep.dart';
import 'package:screen_one/titles/state/title_upkeep.dart';
import 'package:screen_one/update/state/app_update.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// Root of the app: languages, title, and the screens.
class ScreenOneApp extends ConsumerStatefulWidget {
  /// Creates the root of the app.
  const new({super.key});

  @override
  ConsumerState<ScreenOneApp> createState() => _ScreenOneAppState();
}

class _ScreenOneAppState extends ConsumerState<ScreenOneApp> {
  final GoRouter _router = createRouter();

  /// Whether a live channel or the player is shown: the background is then
  /// clear, for the video lies under the app on Android.
  var _video = false;

  /// The first screen, once the app knows it.
  StartScreen? _start;

  /// The first screen, once its route is built: the opening may end.
  StartScreen? _shown;

  /// The app opens on the last channel watched (« Ouvrir Screen One sur »).
  var _onChannel = false;

  @override
  void initState() {
    super.initState();
    _router.routerDelegate.addListener(_routeChanged);
    // Its first screen, once the app knows it; once only.
    ref.listenManual(startScreenProvider, (previous, next) {
      if (previous?.value != null) return;
      if (next.value case final start?) {
        _start = start;
        unawaited(_open(start));
        // In the background: what the first import missed, if the app was
        // closed during it, then the update of the catalogs every night.
        unawaited(
          ref
              .read(catalogImportProvider.notifier)
              .keepUpToDate(resuming: start != StartScreen.welcome),
        );
        if (start != StartScreen.welcome) unawaited(_checkAccount());
        // Movies and series: their versions grouped, and matched with the
        // metadata source, in the background; after the first import, for
        // a first launch.
        unawaited(ref.read(titleUpkeepProvider.notifier).start());
        // The age ratings, for the children's profiles.
        unawaited(ref.read(ageRatingUpkeepProvider.notifier).start());
        // The ratings of IMDb, a moment after the opening.
        ref.read(imdbUpkeepProvider.notifier).start();
        // The latest version of the app, a moment after the opening.
        ref.read(appUpdateProvider.notifier).start();
        // What the devices of the account share.
        unawaited(ref.read(accountExchangeProvider.notifier).start());
      }
    }, fireImmediately: true);
    // The last subscription left: deleted here or on another device of the
    // account, or the device signed out.
    ref.listenManual(keptSubscriptionsProvider, (before, now) {
      if (_shown == null || now.isLoading) return;
      if ((before?.value?.isNotEmpty ?? false) &&
          (now.value?.isEmpty ?? false)) {
        _router.go(welcomePath);
      }
    });
  }

  /// Goes to the first screen: the last channel watched, when the settings
  /// say so and there is one, else [startPath].
  Future<void> _open(StartScreen start) async {
    String? channel;
    if (start == StartScreen.home) {
      // Kept alive until it comes: nothing else listens to it.
      final reading = ref.listenManual(openingChannelProvider, (_, _) {});
      try {
        channel = await ref.read(openingChannelProvider.future);
      } finally {
        reading.close();
      }
    }
    if (!mounted) return;
    _onChannel = channel != null;
    final page = ref.read(openingPageProvider);
    final setup = ref.read(setupProvider);
    final again =
        channel == null &&
        (start == StartScreen.home || start == StartScreen.whoIsWatching) &&
        await _asksAccountAgain();
    if (!mounted) return;
    _router.go(
      again
          ? accountLocation(AccountFrom.closed)
          : channel ?? startPath(start, page, setup: setup),
    );
  }

  /// Once, after the password of the account changed on another device.
  Future<bool> _asksAccountAgain() async {
    final settings = await ref.read(appSettingsProvider.future);
    if (!settings.accountClosed) return false;
    await ref
        .read(appSettingsProvider.notifier)
        .change((settings) => settings.copyWith(accountClosed: false));
    return true;
  }

  /// Checks the subscription at the opening: stopped, its screen shows,
  /// unless a channel was opened meanwhile, that says it too.
  Future<void> _checkAccount() async {
    final trouble = await ref.read(accountCheckProvider.notifier).check();
    if (trouble == null || !mounted) return;
    if (_router.routerDelegate.currentConfiguration.uri.path != watchPath) {
      _router.go(accountPath);
    }
  }

  /// The router tells while it builds the screens: the background changes
  /// at the next frame.
  void _routeChanged() {
    final shown = _router.routerDelegate.currentConfiguration;
    // The player is pushed over a page: the address stays the page's.
    final video =
        shown.uri.path == watchPath ||
        shown.lastOrNull?.matchedLocation == playerPath;
    final start = shown.uri.path == openingPath ? null : _start;
    if (video == _video && (_shown != null || start == null)) return;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) {
          final shown = ref.read(videoShownProvider.notifier);
          video ? shown.begin() : shown.end();
          setState(() {
            _video = video;
            _shown ??= start;
          });
        }
      })
      ..ensureVisualUpdate();
  }

  /// The Back button of a mouse does as the remote's.
  Future<void> _goBack() async {
    await _router.backButtonDispatcher.invokeCallback(Future.syncValue(false));
  }

  @override
  void dispose() {
    _router.routerDelegate.removeListener(_routeChanged);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WidgetsApp.router(
      routerConfig: _router,
      locale: ref.watch(appLanguageProvider),
      color: ScreenOneColors.background,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      textStyle: ScreenOneText.body,
      // Every screen is laid out on the board, 1920 units wide, over the
      // background the glass is frosted with; clear under a live channel.
      // The opening covers them until the first one is ready.
      builder: (context, screens) => DesignCanvas(
        child: PointerWatch(
          onBack: () => unawaited(_goBack()),
          child: CallbackShortcuts(
            bindings: {
              if (onComputer)
                const SingleActivator(LogicalKeyboardKey.f11): () =>
                    unawaited(ref.read(fullScreenProvider.notifier).toggle()),
            },
            child: Opening(
              start: _shown,
              onChannel: _onChannel,
              screens: GlassBackdrop(
                background: ColoredBox(
                  color: _video
                      ? ScreenOneColors.clear
                      : ScreenOneColors.background,
                ),
                child: screens ?? const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

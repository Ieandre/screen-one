import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/first_launch/state/start_screen.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/opening_page.dart';
import 'package:screen_one/navigation/opening_soundtrack.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one/titles/state/title_upkeep.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

part 'opening.g.dart';

/// Whether the app opens behind its curtain (`Ouverture.dc.html`): the
/// tests of the screens open without it, on the screen at once.
@Riverpod(keepAlive: true)
bool showsOpening(Ref ref) => true;

/// How long the opening waits to know whether the movies and series must
/// be grouped: the database answers within a moment, unless something is
/// wrong, and the app then opens anyway.
const Duration groupingCheckPatience = Duration(seconds: 3);

/// The opening of the app over its [screens] (`Ouverture.dc.html`): the
/// logo alone, as Android left it, until the first screen is ready, then
/// the logo glides to that screen's own.
///
/// [start] is the first screen, once its route is built: null before. The
/// home waits for the movies and series, grouped after an update of the
/// app; the opening then says so, with how much is done.
class Opening extends ConsumerStatefulWidget {
  /// The opening of [screens], whose first one is [start].
  const new({
    required this.start,
    required this.screens,
    this.onChannel = false,
    super.key,
  });

  /// The first screen, once built.
  final StartScreen? start;

  /// The first screen is the last channel watched, which shows no logo.
  final bool onChannel;

  /// The screens of the app.
  final Widget screens;

  @override
  ConsumerState<Opening> createState() => _OpeningState();
}

class _OpeningState extends ConsumerState<Opening> {
  /// Whether the movies and series must be grouped is waited for no longer.
  var _checkWaited = false;
  late final Timer _checkPatience;

  /// Its sound; null without the curtain.
  OpeningSoundtrack? _soundtrack;

  @override
  void initState() {
    super.initState();
    _checkPatience = Timer(groupingCheckPatience, () {
      if (mounted) setState(() => _checkWaited = true);
    });
    if (!ref.read(showsOpeningProvider)) return;
    final soundtrack = OpeningSoundtrack(ref.read(openingSoundProvider));
    _soundtrack = soundtrack;
    ref.listenManual(appSettingsProvider, (_, settings) {
      if (settings.value?.openingSound ?? false) {
        unawaited(soundtrack.prepare());
      }
    }, fireImmediately: true);
  }

  /// Whether the opening is silent: the settings say so, or it leads to a
  /// channel, whose own sound comes.
  bool get _silent {
    final settings = ref.read(appSettingsProvider).value;
    if (settings == null || !settings.openingSound) return true;
    return widget.onChannel ||
        // Not known yet: the opening takes long.
        (widget.start == null && settings.openOn == OpeningScreen.lastChannel);
  }

  @override
  void dispose() {
    _checkPatience.cancel();
    _soundtrack?.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final start = widget.start;
    final screens = widget.screens;
    if (!ref.watch(showsOpeningProvider)) return screens;
    final page = ref.watch(openingPageProvider);
    final grouping = ref.watch(worksGroupingProvider);
    final onChannel = widget.onChannel;
    // « Qui regarde ? » leads to the page of the menu: it waits for the
    // works as the page would.
    final showsWorks =
        (start == StartScreen.home || start == StartScreen.whoIsWatching) &&
        !onChannel &&
        page != MenuPage.live &&
        page != MenuPage.settings;
    final grouped =
        !showsWorks || grouping == 1 || (grouping == null && _checkWaited);
    return LaunchCurtain(
      name: AppLocalizations.of(context).appTitle,
      landing: switch (start) {
        StartScreen.welcome => CurtainLanding.welcome,
        // « Qui regarde ? » and the last channel watched have no logo, and
        // the setup shows it elsewhere: they fade out.
        StartScreen.whoIsWatching || StartScreen.setup => CurtainLanding.none,
        StartScreen.home ||
        null => onChannel ? CurtainLanding.none : _landingOn(page),
      },
      ready: start != null && grouped,
      markHeight: _markHeight(context),
      wait: showsWorks && grouping != null && grouping < 1
          ? CurtainWait(
              label: AppLocalizations.of(context).openingUpdate,
              progress: grouping,
            )
          : null,
      onMove: (move) =>
          _soundtrack?.play(move, silent: _silent) ?? Duration.zero,
      child: screens,
    );
  }

  /// Where [page] shows the logo.
  static CurtainLanding _landingOn(MenuPage page) => switch (page) {
    MenuPage.home ||
    MenuPage.films ||
    MenuPage.series ||
    MenuPage.live => CurtainLanding.top,
    MenuPage.search ||
    MenuPage.myList ||
    MenuPage.settings => CurtainLanding.none,
  };

  /// How tall the S is at first: on Android, as its launch screen drew it,
  /// on a screen as wide as the device's; elsewhere, as large as on
  /// « Bienvenue ».
  static double _markHeight(BuildContext context) {
    final view = View.maybeOf(context);
    final width = view == null
        ? 0.0
        : view.physicalSize.width / view.devicePixelRatio;
    return defaultTargetPlatform == TargetPlatform.android && width > 0
        ? LaunchCurtain.markHeightFor(width)
        : ScreenOneLogo.largeHeight;
  }
}

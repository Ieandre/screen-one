import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/first_launch/state/start_screen.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/router.dart';
import 'package:screen_one/settings/state/app_language.dart';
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

  @override
  void initState() {
    super.initState();
    // Its first screen, once the app knows it; once only.
    ref.listenManual(startScreenProvider, (previous, next) {
      if (previous?.value != null) return;
      if (next.value case final start?) _router.go(startPath(start));
    }, fireImmediately: true);
  }

  @override
  void dispose() {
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
      // background the glass is frosted with.
      builder: (context, screens) => DesignCanvas(
        child: GlassBackdrop(
          background: const ColoredBox(color: ScreenOneColors.background),
          child: screens ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}

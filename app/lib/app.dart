import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/router.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// Root of the app: languages, title, and the screens.
class ScreenOneApp extends StatefulWidget {
  /// Creates the root of the app.
  const new({super.key});

  @override
  State<ScreenOneApp> createState() => _ScreenOneAppState();
}

class _ScreenOneAppState extends State<ScreenOneApp> {
  final GoRouter _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WidgetsApp.router(
      routerConfig: _router,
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

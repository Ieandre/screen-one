import 'package:flutter/widgets.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// Root of the app: languages, title and, for now, an empty screen.
class ScreenOneApp extends StatelessWidget {
  /// Creates the root of the app.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: ScreenOneColors.background,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, _) =>
          const ColoredBox(color: ScreenOneColors.background),
    );
  }
}

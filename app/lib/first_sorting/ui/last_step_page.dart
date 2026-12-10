import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// « Dernière étape » (`PremierLancement.dc.html`): a short pause before
/// the first sorting, « Vos pays et vos chaînes. »
class LastStepPage extends StatelessWidget {
  /// The screen before the first sorting.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    // Back to the import, which goes on.
    void back() => context.go(importPath);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) back();
      },
      child: Shortcuts(
        shortcuts: goBackKeys,
        child: Actions(
          actions: {
            GoBackIntent: CallbackAction<GoBackIntent>(onInvoke: (_) => back()),
          },
          child: FirstLaunchFrame(
            logo: ScreenOneLogo.small(text.appTitle),
            child: LastStepLayout(
              title: text.lastStepTitle,
              lead: text.lastStepLead,
              actions: ButtonRow(
                children: [
                  PrimaryButton(
                    label: text.lastStepContinue,
                    icon: null,
                    autofocus: true,
                    onPressed: () => context.go(sortedPath),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

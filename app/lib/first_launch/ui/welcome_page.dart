import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/account/state/device_account.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/settings/state/app_language.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// « Bienvenue » (`PremierLancement.dc.html`): the first screen, until a
/// subscription is added. « Commencer » leads to the QR code; « J'ai déjà un
/// compte », to the account, that brings it; the other button changes the
/// language at once.
class WelcomePage extends ConsumerWidget {
  /// The first screen of the app.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final current = Localizations.localeOf(context);
    return WelcomeLayout(
      logo: ScreenOneLogo.large(text.appTitle),
      actions: ButtonRow(
        children: [
          PrimaryButton(
            label: text.welcomeStart,
            icon: null,
            autofocus: true,
            onPressed: () => context.push(newSubscriptionPath),
          ),
          if (ref.watch(deviceAccountProvider).value == null)
            GlassButton(
              label: text.welcomeAccount,
              onPressed: () =>
                  context.push(accountLocation(AccountFrom.welcome)),
            ),
          GlassButton(
            label: text.languageName,
            icon: ScreenOneIcons.globe,
            onPressed: () =>
                ref.read(appLanguageProvider.notifier).next(current),
          ),
        ],
      ),
      legal: text.welcomeLegal,
    );
  }
}

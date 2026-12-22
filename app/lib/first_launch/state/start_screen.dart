import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/first_launch/state/setup.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one/subscriptions/state/active_subscription.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'start_screen.g.dart';

/// The screen the app opens on.
enum StartScreen {
  /// « Bienvenue »: no subscription is kept yet.
  welcome,

  /// The page of the menu the app opens on: a subscription is kept.
  home,

  /// « Qui regarde ? », then the page of the menu the app opens on: a
  /// subscription is kept, and the device has two profiles or more.
  whoIsWatching,

  /// The setup of the subscription in use, left before its end: it goes on
  /// where it was ([Setup]).
  setup,
}

/// The screen the app opens on, once the kept subscriptions are read, and
/// the settings: the first screen speaks the language chosen.
@riverpod
Future<StartScreen> startScreen(Ref ref) async {
  final vault = ref.watch(subscriptionVaultProvider);
  final settings = await ref.read(appSettingsProvider.future);
  try {
    final kept = await vault.read();
    if (kept.isEmpty) return StartScreen.welcome;
    final before = await ref.read(profileListProvider.future);
    final setup = await ref
        .read(setupProvider.notifier)
        .resume(
          activeAmong(kept, settings.activeSource),
          withProfiles: before.isNotEmpty,
        );
    // From the import on, the setup makes the first profile itself.
    if (setup == importPath) return StartScreen.setup;
    await ref.read(profileListProvider.notifier).makeFirst();
    if (setup != null) return StartScreen.setup;
    final profiles = await ref.read(profileListProvider.future);
    return profiles.length >= 2 ? StartScreen.whoIsWatching : StartScreen.home;
  } on VaultUnreadable {
    // The keys of the device are lost, as happens with the Keystore of some
    // boxes: what can no longer be read is forgotten, and the subscription
    // is added again, rather than the app failing.
    try {
      await vault.clear();
      ref.invalidate(keptSubscriptionsProvider);
    } on VaultUnwritable {
      // Not even emptied: keeping the new subscription will fail too, and
      // the check of the subscription says so.
      return StartScreen.welcome;
    }
    return StartScreen.welcome;
  }
}

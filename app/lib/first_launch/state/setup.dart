import 'package:logging/logging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/account/state/device_account.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one/subscriptions/state/active_subscription.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'setup.g.dart';

final _log = Logger('Setup');

/// The setup of the subscription in use: its profiles, its countries,
/// « Mes chaînes ». Its state is where it goes on at this opening, when the
/// app was closed before the end; null when there is nothing to finish.
///
/// Each step is kept as it is reached, and forgotten at « Bonne séance ».
/// Doing the first sorting again from the settings is not a setup: left
/// halfway, it is not taken up again.
@Riverpod(keepAlive: true)
class Setup extends _$Setup {
  @override
  String? build() => null;

  /// The setup of [subscription], just added, begins: with the profiles,
  /// unless the device has them since [another] subscription. What came with
  /// the account is not asked again.
  Future<void> begin(SourceId subscription, {required bool another}) async {
    var hasProfiles = another;
    if (await ref.read(deviceAccountProvider.future) != null) {
      if (await _isSorted(subscription)) return;
      final profiles = await ref.read(profileListProvider.future);
      hasProfiles = another || profiles.isNotEmpty;
    }
    await _keep(
      subscription,
      hasProfiles ? SetupStep.sorting : SetupStep.profiles,
    );
  }

  /// Whether the countries of [source] were chosen, on another device.
  Future<bool> _isSorted(SourceId source) async {
    final choices = await ref.read(countryChoiceRepositoryProvider.future);
    return await choices.shown(source) != null;
  }

  /// The setup reached [step], if one is going on.
  Future<void> reached(SetupStep step) => _goOn(step);

  /// The setup is over, or has nothing to choose from.
  Future<void> finish() => _goOn(null);

  /// Where the setup of [subscription] goes on, on a device [withProfiles]
  /// or not; null when it is over, or waits for channels that did not come.
  Future<String?> resume(
    Subscription? subscription, {
    required bool withProfiles,
  }) async {
    if (subscription == null) return state = null;
    final settings = await ref.read(appSettingsProvider.future);
    return state = switch (settings.setups[subscription.id]) {
      null => null,
      SetupStep.profiles => withProfiles ? profilesPath : importPath,
      SetupStep.sorting => lastStepPath,
      SetupStep.countries => countriesPath,
      SetupStep.channels => myChannelsPath,
      SetupStep.later =>
        await _hasChannels(subscription.id) ? lastStepPath : null,
    };
  }

  Future<bool> _hasChannels(SourceId id) async {
    try {
      final catalog = await ref.read(catalogRepositoryProvider.future);
      return (await catalog.importedAt(id)).containsKey(CatalogKind.live);
    } on Exception catch (error, stack) {
      // Asked again at the next opening.
      final said = ref
          .read(redactorProvider)
          .redact('The catalog could not be read: $error');
      _log.severe(said, null, stack);
      return false;
    }
  }

  Future<void> _goOn(SetupStep? step) async {
    try {
      // The screens say it as they are built: nothing changes before the
      // end of the frame.
      final id = (await ref.read(activeSubscriptionProvider.future))?.id;
      if (id == null || !ref.mounted) return;
      final settings = await ref.read(appSettingsProvider.future);
      if (ref.mounted && settings.setups.containsKey(id)) {
        await _keep(id, step);
      }
    } on VaultFailure catch (failure) {
      // The next opening deals with it: « Bienvenue » again.
      _log.warning('The subscriptions could not be read: $failure');
    }
  }

  Future<void> _keep(SourceId id, SetupStep? step) => ref
      .read(appSettingsProvider.notifier)
      .change(
        (settings) => settings.copyWith(
          setups: {
            for (final MapEntry(:key, :value) in settings.setups.entries)
              if (key != id) key: value,
            id: ?step,
          },
        ),
      );
}

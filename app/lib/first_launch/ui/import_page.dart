import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:screen_one/account/state/device_account.dart';
import 'package:screen_one/first_sorting/ui/last_step_page.dart'
    show LastStepPage;
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/opening_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one/subscriptions/state/active_subscription.dart';
import 'package:screen_one/subscriptions/state/catalog_import.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The import of the catalog of the subscription just kept
/// (`PremierLancement.dc.html`): where each part stands, without a counter.
///
/// It does not hold the user: the import goes on in the background, and
/// the buttons go on to the profiles; for a subscription added after the
/// first one, straight to the first sorting. The first sorting itself waits
/// for the channels ([LastStepPage]). What did not arrive can be asked
/// again.
class ImportPage extends ConsumerStatefulWidget {
  /// The import screen.
  const new({super.key});

  @override
  ConsumerState<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends ConsumerState<ImportPage> {
  var _messageShown = false;
  Timer? _hideMessage;

  @override
  void dispose() {
    _hideMessage?.cancel();
    super.dispose();
  }

  /// Back stays here: there is nothing to go back to.
  void _back() {
    setState(() => _messageShown = true);
    _hideMessage?.cancel();
    _hideMessage = Timer(ScreenOneMotion.notification, () {
      if (mounted) setState(() => _messageShown = false);
    });
  }

  /// The profiles come next, then the first sorting.
  void _createProfiles() => context.go(profilesPath);

  /// The first sorting comes next: the profiles are there already. Or the
  /// app opens: the account brought the profiles, the countries and « Mes
  /// chaînes » too.
  Future<void> _goOn(SetupStep? step) async {
    if (step != null || ref.read(deviceAccountProvider).value == null) {
      context.go(lastStepPath);
      return;
    }
    final path = await ref.read(openedPathProvider.future);
    if (mounted) context.go(path);
  }

  /// The first sorting comes next, with a first profile, « Principal ».
  Future<void> _later() async {
    await ref.read(profileListProvider.notifier).makeFirst();
    if (mounted) context.go(lastStepPath);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    // Without an import, the setup goes on after another launch: all is
    // there already.
    final progress =
        ref.watch(catalogImportProvider) ?? ImportProgress.starting(const {});
    final count = progress.channels;
    // Without the guide, the catalog is there all the same.
    const catalog = {ImportPart.channels, ImportPart.movies, ImportPart.series};
    final missing = progress.failed.intersection(catalog);
    final step = ref
        .watch(appSettingsProvider)
        .value
        ?.setups[ref.watch(activeSubscriptionProvider).value?.id];
    // The device has its profiles: since its first subscription, or since
    // its account.
    final added =
        (ref.watch(keptSubscriptionsProvider).value?.length ?? 0) > 1 ||
        (step != SetupStep.profiles &&
            ref.watch(deviceAccountProvider).value != null);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Shortcuts(
        shortcuts: goBackKeys,
        child: Actions(
          actions: {
            GoBackIntent: CallbackAction<GoBackIntent>(
              onInvoke: (_) => _back(),
            ),
          },
          child: FirstLaunchFrame(
            logo: ScreenOneLogo.small(text.appTitle),
            child: ImportLayout(
              title: switch (missing.length) {
                _ when !progress.ended => text.importTitle,
                0 => text.importDoneTitle,
                final count when count == catalog.length =>
                  text.importNotReceivedTitle,
                _ => text.importPartialTitle,
              },
              lines: [
                for (final part in ImportPart.values)
                  ImportLine(
                    switch (part) {
                      ImportPart.channels => text.importChannels,
                      ImportPart.movies => text.importMovies,
                      ImportPart.series => text.importSeries,
                      ImportPart.guide => text.importGuide,
                    },
                    state: switch (progress.parts[part]!) {
                      PartState.next => ImportLineState.next,
                      PartState.running => ImportLineState.running,
                      PartState.ready => ImportLineState.ready,
                      PartState.failed => ImportLineState.failed,
                    },
                    status: switch (progress.parts[part]!) {
                      PartState.next => text.importNext,
                      PartState.running => text.importRunning,
                      // How many channels, once they are there.
                      PartState.ready
                          when part == ImportPart.channels && count != null =>
                        NumberFormat.decimalPattern(text.localeName)
                            .format(count),
                      PartState.ready => text.importReady,
                      PartState.failed => text.importNotReceived,
                    },
                  ),
              ],
              actions: ButtonRow(
                children: [
                  // Always first, and the same button: the selection stays
                  // on it as the import goes.
                  PrimaryButton(
                    label: added ? text.importGoOn : text.importCreateProfiles,
                    icon: null,
                    autofocus: true,
                    onPressed: added
                        ? () => unawaited(_goOn(step))
                        : _createProfiles,
                  ),
                  if (!added)
                    GlassButton(
                      label: text.importLater,
                      onPressed: () => unawaited(_later()),
                    ),
                  if (progress.ended && missing.isNotEmpty)
                    GlassButton(
                      label: text.checkRetry,
                      onPressed: () => unawaited(
                        ref.read(catalogImportProvider.notifier).retry(),
                      ),
                    ),
                ],
              ),
              notification: NotificationToast(
                progress.ended ? text.importStay : text.importContinues,
                visible: _messageShown,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

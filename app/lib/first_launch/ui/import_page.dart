import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/subscriptions/state/catalog_import.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The import of the catalog of the subscription just kept
/// (`PremierLancement.dc.html`): where each part stands, without a counter.
///
/// It does not hold the user: the import goes on in the background, and
/// the buttons go on to the profiles.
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

  /// The first sorting comes next, with a first profile, « Principal ».
  Future<void> _later() async {
    await ref.read(profileListProvider.notifier).makeFirst();
    if (mounted) context.go(lastStepPath);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    // Every part waiting, until the import tells.
    final progress =
        ref.watch(catalogImportProvider) ??
        ImportProgress.starting(const {...ImportPart.values});
    final channels = progress.parts[ImportPart.channels];
    final count = progress.channels;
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
              title: switch (channels) {
                PartState.failed => text.importNotReceivedTitle,
                _ when progress.ended => text.importDoneTitle,
                _ => text.importTitle,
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
                  PrimaryButton(
                    label: text.importCreateProfiles,
                    icon: null,
                    autofocus: true,
                    onPressed: _createProfiles,
                  ),
                  GlassButton(
                    label: text.importLater,
                    onPressed: () => unawaited(_later()),
                  ),
                ],
              ),
              notification: NotificationToast(
                text.importContinues,
                visible: _messageShown,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

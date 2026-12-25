import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/first_launch/state/setup.dart';
import 'package:screen_one/first_launch/ui/import_follow.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/opening_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/subscriptions/state/catalog_import.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// « Dernière étape » (`PremierLancement.dc.html`): a short pause before
/// the first sorting, « Vos pays et vos chaînes. »
///
/// The first sorting shows and numbers the channels: « Continuer » waits
/// for them. The movies, the series and the guide go on arriving behind.
/// When the channels did not come, they can be asked again, or left for
/// later.
class LastStepPage extends ConsumerStatefulWidget {
  /// The screen before the first sorting.
  const new({super.key});

  @override
  ConsumerState<LastStepPage> createState() => _LastStepPageState();
}

class _LastStepPageState extends ConsumerState<LastStepPage> {
  var _messageShown = false;
  Timer? _hideMessage;

  Setup get _setup => ref.read(setupProvider.notifier);

  @override
  void initState() {
    super.initState();
    unawaited(_setup.reached(SetupStep.sorting));
  }

  @override
  void dispose() {
    _hideMessage?.cancel();
    super.dispose();
  }

  void _sayWait() {
    setState(() => _messageShown = true);
    _hideMessage?.cancel();
    _hideMessage = Timer(ScreenOneMotion.notification, () {
      if (mounted) setState(() => _messageShown = false);
    });
  }

  /// Back to the import, which goes on.
  void _back() => context.go(importPath);

  /// Without channels, the setup ends here: the page the app opens on.
  void _leave() {
    unawaited(_setup.finish());
    context.go(ref.read(openingPageProvider).path);
  }

  /// « Plus tard »: at an opening of the app that finds the channels.
  void _later() {
    unawaited(_setup.reached(SetupStep.later));
    context.go(ref.read(openingPageProvider).path);
  }

  void _retry() => unawaited(ref.read(catalogImportProvider.notifier).retry());

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final import = ref.watch(catalogImportProvider);
    // Without an import, they are there since another launch.
    final channels = import?.parts[ImportPart.channels] ?? PartState.ready;
    final failed = channels == PartState.failed;
    final ready = channels == PartState.ready;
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
          child: WithBackButton(
            onBack: _back,
            child: FirstLaunchFrame(
              logo: ScreenOneLogo.small(text.appTitle),
              corner: const ImportFollow(),
              child: LastStepLayout(
                title: failed ? text.lastStepFailedTitle : text.lastStepTitle,
                lead: switch (channels) {
                  PartState.ready => text.lastStepLead,
                  PartState.failed => text.lastStepFailedLead,
                  _ => text.lastStepWaiting,
                },
                actions: ButtonRow(
                  children: [
                    // Always the same button: the selection stays on it.
                    NotReady(
                      ready: ready || failed,
                      child: PrimaryButton(
                        label: failed ? text.checkRetry : text.lastStepContinue,
                        icon: null,
                        autofocus: true,
                        onPressed: switch (channels) {
                          // A subscription without channels: nothing to sort.
                          PartState.ready when import?.channels == 0 => _leave,
                          PartState.ready => () => context.go(sortedPath),
                          PartState.failed => _retry,
                          _ => _sayWait,
                        },
                      ),
                    ),
                    if (failed)
                      GlassButton(label: text.importLater, onPressed: _later),
                  ],
                ),
                notification: NotificationToast(
                  text.lastStepWait,
                  visible: _messageShown,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

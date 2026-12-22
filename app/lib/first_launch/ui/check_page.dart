import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/first_launch/data/subscription_entry.dart';
import 'package:screen_one/first_launch/state/setup.dart';
import 'package:screen_one/first_launch/state/subscription_check.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/subscriptions/state/active_subscription.dart';
import 'package:screen_one/subscriptions/state/catalog_import.dart';
import 'package:screen_one/subscriptions/state/subscription_editing.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// « Vérification » (`PremierLancement.dc.html`): the lines tick one after
/// the other while the provider is asked, then the subscription is kept on
/// « Importer le catalogue ».
class CheckPage extends ConsumerStatefulWidget {
  /// The check of [entry].
  const new({required this.entry, super.key});

  /// What was typed.
  final SubscriptionEntry entry;

  @override
  ConsumerState<CheckPage> createState() => _CheckPageState();
}

class _CheckPageState extends ConsumerState<CheckPage> {
  /// What the notification says, once it has said something.
  String? _message;
  var _messageShown = false;
  Timer? _hideMessage;
  var _greeted = false;
  var _keeping = false;

  SubscriptionCheckProvider get _check =>
      subscriptionCheckProvider(widget.entry);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_greeted) return;
    _greeted = true;
    // What was changed in the entry, said once at the start.
    final text = AppLocalizations.of(context);
    switch (readEntry(widget.entry)) {
      case XtreamPlan(fromLink: true):
        _say(text.checkFromLink, rebuild: false);
      case CheckPlan(addedScheme: true):
        _say(text.checkAddedScheme, rebuild: false);
      case _:
    }
  }

  @override
  void dispose() {
    _hideMessage?.cancel();
    super.dispose();
  }

  void _say(String message, {bool rebuild = true}) {
    void show() {
      _message = message;
      _messageShown = true;
    }

    rebuild ? setState(show) : show();
    _hideMessage?.cancel();
    _hideMessage = Timer(ScreenOneMotion.notification, () {
      if (mounted) setState(() => _messageShown = false);
    });
  }

  /// « Modifier »: what was received, to edit with the remote.
  void _edit() => context.pushReplacement(remoteEntryPath, extra: widget.entry);

  Future<void> _keep(AppLocalizations text) async {
    if (_keeping) return;
    _keeping = true;
    try {
      final editing = ref.read(subscriptionEditingProvider);
      final subscription = await ref.read(_check.notifier).keep();
      if (!mounted) return;
      // Edited from the settings: kept under the same id.
      final edited = subscription.id == editing;
      switch (subscription) {
        case XtreamSubscription() when edited:
          // Edited from the settings: its catalog again, in the background,
          // and back to them.
          unawaited(
            ref.read(catalogImportProvider.notifier).start(subscription),
          );
          context.go(MenuPage.settings.path);
        case XtreamSubscription():
          final kept = await ref.read(keptSubscriptionsProvider.future);
          await ref
              .read(setupProvider.notifier)
              .begin(subscription.id, another: kept.length > 1);
          if (!mounted) return;
          // It runs on its own: the import screen only follows it.
          unawaited(
            ref.read(catalogImportProvider.notifier).start(subscription),
          );
          context.go(importPath);
        case PlaylistSubscription():
          // Not reached: a playlist is not imported yet, nor kept.
          break;
      }
    } on VaultFailure {
      // The encrypted storage of the device failed: kept nothing.
      if (mounted) _say(text.checkNotKept);
    } finally {
      _keeping = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final progress = ref.watch(_check);
    final reading = progress.reading;
    final message = _message;
    // A plain link is not imported yet: said here, rather than an app that
    // stays empty.
    final notYet = reading is PlaylistPlan && progress.recognized;
    return FirstLaunchFrame(
      logo: ScreenOneLogo.small(text.appTitle),
      child: CheckLayout(
        title: switch (reading) {
          EntryProblem() => _problem(text, reading),
          _ when progress.failure != null => text.checkNotRecognized,
          _ when notYet => text.checkPlaylistTitle,
          _ when progress.recognized => text.checkRecognized,
          _ => text.checkTitle,
        },
        lines: [
          if (reading is CheckPlan)
            for (final MapEntry(key: step, value: state)
                in progress.lines.entries)
              _line(text, reading, progress, step, state),
          if (notYet)
            CheckLine(
              text.checkPlaylistImport,
              detail: text.checkPlaylistImportDetail,
              state: CheckLineState.failed,
            ),
        ],
        actions: ButtonRow(
          children: [
            // Always first, and the same button: the selection stays on it
            // as the check goes.
            NotReady(
              ready:
                  reading is EntryProblem ||
                  progress.failure != null ||
                  progress.recognized,
              child: PrimaryButton(
                label: switch (reading) {
                  EntryProblem() => text.checkEdit,
                  _ when progress.failure != null => text.checkRetry,
                  _ when notYet => text.checkEdit,
                  _ => text.checkImport,
                },
                icon: null,
                autofocus: true,
                onPressed: switch (reading) {
                  EntryProblem() => _edit,
                  _ when progress.failure != null =>
                    ref.read(_check.notifier).retry,
                  _ when notYet => _edit,
                  _ when progress.recognized => () => unawaited(_keep(text)),
                  _ => () => _say(text.checkWait),
                },
              ),
            ),
            if (reading is CheckPlan && !notYet)
              GlassButton(label: text.checkEdit, onPressed: _edit),
          ],
        ),
        notification: message == null
            ? null
            : NotificationToast(message, visible: _messageShown),
      ),
    );
  }

  static String _problem(AppLocalizations text, EntryProblem problem) =>
      switch (problem) {
        EntryProblem(missing: true, field: EntryField.server) =>
          text.entryMissingServer,
        EntryProblem(missing: true, field: EntryField.username) =>
          text.entryMissingUsername,
        EntryProblem(missing: true, field: EntryField.password) =>
          text.entryMissingPassword,
        EntryProblem(missing: true) => text.entryMissingPlaylist,
        EntryProblem(field: EntryField.guide) => text.entryGuideNotAnAddress,
        EntryProblem() => text.entryNotAnAddress,
      };

  static CheckLine _line(
    AppLocalizations text,
    CheckPlan plan,
    CheckProgress progress,
    CheckStep step,
    StepState state,
  ) {
    final done = state == StepState.done;
    final failure = state == StepState.failed ? progress.failure : null;
    final (String title, String? detail) = switch (step) {
      CheckStep.server => switch (failure) {
        UnexpectedResponse() => (
          text.checkServerWrong,
          text.checkServerWrongDetail,
        ),
        SourceFailure() => (
          text.checkServerFailed,
          text.checkServerFailedDetail,
        ),
        null when done => (text.checkServerDone, plan.host),
        null => (text.checkServer, null),
      },
      CheckStep.credentials => switch (failure) {
        SourceFailure() => (
          text.checkCredentialsFailed,
          text.checkCredentialsFailedDetail,
        ),
        null when done => (text.checkCredentialsDone, null),
        null => (text.checkCredentials, null),
      },
      CheckStep.expiry => switch (failure) {
        SubscriptionExpired(:final endedAt?) => (
          text.checkEnded(endedAt.toLocal()),
          text.checkExpiredDetail,
        ),
        SubscriptionSuspended() => (
          text.checkSuspended,
          text.checkSuspendedDetail,
        ),
        SourceFailure() => (text.checkExpired, text.checkExpiredDetail),
        null when !done => (text.checkExpiry, null),
        null => switch ((progress.account?.expiresAt, progress.daysLeft)) {
          (final end?, final days?) => (
            text.checkActiveUntil(end.toLocal()),
            text.checkDaysLeft(days),
          ),
          _ => (text.checkNoEnd, null),
        },
      },
      CheckStep.screens => switch (progress.account?.maxConnections) {
        _ when !done => (text.checkScreens, null),
        1 => (text.checkOneScreen, text.checkOneScreenDetail),
        final screens? when screens > 1 => (
          text.checkManyScreens(screens),
          null,
        ),
        _ => (text.checkScreens, text.checkScreensUnknown),
      },
      CheckStep.content => switch (failure) {
        SourceFailure() => (text.checkContent, text.checkContentFailedDetail),
        null when !done => (text.checkContent, null),
        null => _content(text, progress.content ?? const {}),
      },
      CheckStep.link => switch (failure) {
        SourceFailure() => (text.checkLinkFailed, text.checkLinkFailedDetail),
        null when done => (text.checkLinkDone, plan.host),
        null => (text.checkLink, null),
      },
      CheckStep.list => switch (failure) {
        SourceFailure() => (text.checkListFailed, text.checkListFailedDetail),
        null when done => (text.checkListDone, null),
        null => (text.checkList, null),
      },
      CheckStep.guide => (
        text.checkGuide,
        switch (plan) {
          _ when !done => null,
          PlaylistPlan(guide: _?) => text.checkGuideAdded,
          _ => text.checkGuideMissing,
        },
      ),
      CheckStep.limits => (
        text.checkLimits,
        done ? text.checkLimitsDetail : null,
      ),
    };
    return CheckLine(
      title,
      detail: detail,
      state: switch (state) {
        StepState.waiting => CheckLineState.waiting,
        StepState.running => CheckLineState.running,
        StepState.done => CheckLineState.done,
        StepState.failed => CheckLineState.failed,
      },
    );
  }

  static (String, String?) _content(
    AppLocalizations text,
    Set<CatalogKind> kinds,
  ) => (
    text.checkContentFound(
      [
        if (kinds.contains(CatalogKind.live)) 'live',
        if (kinds.contains(CatalogKind.movie)) 'movies',
        if (kinds.contains(CatalogKind.series)) 'series',
      ].join('_'),
    ),
    // The TV guide comes with the channels.
    kinds.contains(CatalogKind.live) ? text.checkGuideIncluded : null,
  );
}

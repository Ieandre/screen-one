import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/account/state/account_exchange.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_launch/data/entry_reading.dart';
import 'package:screen_one/first_launch/data/subscription_checker.dart';
import 'package:screen_one/first_launch/data/subscription_entry.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one/subscriptions/state/active_subscription.dart';
import 'package:screen_one/subscriptions/state/subscription_editing.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

export 'package:screen_one/first_launch/data/entry_reading.dart';

part 'subscription_check.g.dart';

/// Asks the provider, for the check in progress.
@riverpod
SubscriptionChecker subscriptionChecker(Ref ref) {
  final checker = SourcesChecker(
    redactor: ref.watch(redactorProvider),
    clock: ref.watch(clockProvider),
  );
  ref.onDispose(checker.close);
  return checker;
}

/// The time between two lines that tick, for each to be read.
@riverpod
Duration checkPace(Ref ref) => ScreenOneMotion.checkStep;

/// A line of « Vérification ».
enum CheckStep {
  /// The server answers.
  server,

  /// It accepts the credentials.
  credentials,

  /// Until when the subscription is active.
  expiry,

  /// How many screens may play at the same time.
  screens,

  /// Channels, movies, series.
  content,

  /// The link of the playlist answers.
  link,

  /// What it leads to is a playlist.
  list,

  /// The TV guide.
  guide,

  /// What a playlist does not say: expiry, screens.
  limits,
}

/// Where a line stands.
enum StepState {
  /// Not reached yet.
  waiting,

  /// Being checked.
  running,

  /// Checked.
  done,

  /// Failed.
  failed,
}

/// Where the check of an entry stands.
@immutable
final class CheckProgress {
  /// The check of [reading], with its [lines] and what it found.
  const new({
    required this.reading,
    this.lines = const {},
    this.account,
    this.daysLeft,
    this.content,
    this.failure,
  });

  /// What was typed, read.
  final EntryReading reading;

  /// Where each line stands, in the order of the screen.
  final Map<CheckStep, StepState> lines;

  /// What the provider says about the account.
  final AccountInfo? account;

  /// Days until the subscription ends, when it has an end.
  final int? daysLeft;

  /// What the subscription holds.
  final Set<CatalogKind>? content;

  /// Why the check failed.
  final SourceFailure? failure;

  /// Whether every line is checked: the subscription can be kept.
  bool get recognized =>
      lines.isNotEmpty && lines.values.every((s) => s == StepState.done);

  /// A copy, with [step] at [to], and the next one running.
  CheckProgress tick(CheckStep step, {StepState to = StepState.done}) {
    final steps = lines.keys.toList();
    final next = steps.indexOf(step) + 1;
    return copyWith(
      lines: {
        ...lines,
        step: to,
        if (to == StepState.done && next < steps.length)
          steps[next]: StepState.running,
      },
    );
  }

  /// A copy, with what changes.
  CheckProgress copyWith({
    Map<CheckStep, StepState>? lines,
    AccountInfo? account,
    int? daysLeft,
    Set<CatalogKind>? content,
    SourceFailure? failure,
  }) => CheckProgress(
    reading: reading,
    lines: lines ?? this.lines,
    account: account ?? this.account,
    daysLeft: daysLeft ?? this.daysLeft,
    content: content ?? this.content,
    failure: failure ?? this.failure,
  );
}

/// The lines of the check of [plan].
List<CheckStep> stepsOf(CheckPlan plan) => switch (plan) {
  XtreamPlan() => const [
    CheckStep.server,
    CheckStep.credentials,
    CheckStep.expiry,
    CheckStep.screens,
    CheckStep.content,
  ],
  PlaylistPlan() => const [
    CheckStep.link,
    CheckStep.list,
    CheckStep.guide,
    CheckStep.limits,
  ],
};

/// « Vérification » (DECISIONS.md, point 6): the entry received is checked
/// with the provider, one line after the other, then kept when asked.
@riverpod
class SubscriptionCheck extends _$SubscriptionCheck {
  @override
  CheckProgress build(SubscriptionEntry entry) {
    final reading = readEntry(entry);
    if (reading is! CheckPlan) return CheckProgress(reading: reading);
    final checker = ref.watch(subscriptionCheckerProvider);
    final steps = stepsOf(reading);
    unawaited(switch (reading) {
      XtreamPlan() => _xtream(reading, checker),
      PlaylistPlan() => _playlist(reading, checker),
    });
    return CheckProgress(
      reading: reading,
      lines: {
        for (final step in steps)
          step: step == steps.first ? StepState.running : StepState.waiting,
      },
    );
  }

  /// Checks again, from the start.
  void retry() => ref
    ..invalidate(subscriptionCheckerProvider)
    ..invalidateSelf();

  /// Keeps the subscription checked, encrypted, and gives it: in place of
  /// the one being edited ([SubscriptionEditing]), else as a new one. It
  /// becomes the subscription in use.
  ///
  /// Throws [VaultFailure] when the vault cannot be read or written.
  Future<Subscription> keep() async {
    final plan = state.reading;
    if (plan is! CheckPlan || !state.recognized) {
      throw StateError('Only a subscription recognized can be kept.');
    }
    final now = ref.read(clockProvider).now();
    final editing = ref.read(subscriptionEditingProvider);
    final before = editing == null
        ? null
        : (await ref.read(keptSubscriptionsProvider.future))
              .where((it) => it.id == editing)
              .firstOrNull;
    final subscription = before == null
        // In the place of one a forgotten password lost, if any: what was
        // watched with it is still under its id.
        ? subscriptionOf(
            plan,
            await ref.read(accountExchangeProvider.notifier).lost() ??
                newSourceId(),
            now,
          )
        : editedSubscription(before, plan, now);
    final kept = ref.read(keptSubscriptionsProvider.notifier);
    await kept.keep(subscription);
    ref.read(subscriptionEditingProvider.notifier).add();
    await ref
        .read(appSettingsProvider.notifier)
        .change((settings) => settings.copyWith(activeSource: subscription.id));
    return subscription;
  }

  Future<void> _xtream(XtreamPlan plan, SubscriptionChecker checker) async {
    final AccountInfo account;
    try {
      account = await checker.account(plan);
    } on SourceFailure catch (failure) {
      await _fail(
        failure,
        at: switch (failure) {
          InvalidCredentials() => CheckStep.credentials,
          SubscriptionExpired() || SubscriptionSuspended() => CheckStep.expiry,
          _ => CheckStep.server,
        },
      );
      return;
    }
    if (!ref.mounted) return;
    // Asked now, read while the first lines tick.
    final content = _settle(checker.content(plan));
    state = state.copyWith(account: account, daysLeft: _daysLeft(account));
    for (final step in const [
      CheckStep.server,
      CheckStep.credentials,
      CheckStep.expiry,
      CheckStep.screens,
    ]) {
      if (!await _tick(step)) return;
    }
    switch (await content) {
      case (final Set<CatalogKind> kinds, null):
        if (!ref.mounted) return;
        state = state.copyWith(content: kinds);
        await _tick(CheckStep.content);
      case (_, final SourceFailure failure):
        await _fail(failure, at: CheckStep.content);
    }
  }

  Future<void> _playlist(PlaylistPlan plan, SubscriptionChecker checker) async {
    try {
      await checker.readPlaylist(plan);
    } on SourceFailure catch (failure) {
      await _fail(
        failure,
        at: switch (failure) {
          ServerUnreachable() => CheckStep.link,
          _ => CheckStep.list,
        },
      );
      return;
    }
    for (final step in stepsOf(plan)) {
      if (!await _tick(step)) return;
    }
  }

  /// Waits for the pace, then ticks [step], or marks it failed with
  /// [failure]. False once the check is left.
  Future<bool> _tick(CheckStep step, {SourceFailure? failure}) async {
    await Future<void>.delayed(ref.read(checkPaceProvider));
    if (!ref.mounted) return false;
    state = failure == null
        ? state.tick(step)
        : state.tick(step, to: StepState.failed).copyWith(failure: failure);
    return true;
  }

  /// Ticks the lines before [at], then marks it failed with [failure].
  Future<void> _fail(SourceFailure failure, {required CheckStep at}) async {
    if (!ref.mounted) return;
    for (final step in state.lines.keys.takeWhile((step) => step != at)) {
      if (state.lines[step] == StepState.done) continue;
      if (!await _tick(step)) return;
    }
    await _tick(at, failure: failure);
  }

  int? _daysLeft(AccountInfo account) {
    final end = account.expiresAt?.toLocal();
    if (end == null) return null;
    final now = ref.read(clockProvider).now();
    return DateTime(
      end.year,
      end.month,
      end.day,
    ).difference(DateTime(now.year, now.month, now.day)).inDays;
  }
}

/// [future], once it ends: its value, or the [SourceFailure] it threw.
Future<(T?, SourceFailure?)> _settle<T>(Future<T> future) async {
  try {
    return (await future, null);
  } on SourceFailure catch (failure) {
    return (null, failure);
  }
}

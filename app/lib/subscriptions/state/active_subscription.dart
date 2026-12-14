import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'active_subscription.g.dart';

/// The subscriptions kept on the device, in the order they were last
/// changed. Every change goes through here, so that what reads them reads
/// them again.
@Riverpod(keepAlive: true)
class KeptSubscriptions extends _$KeptSubscriptions {
  @override
  Future<List<Subscription>> build() =>
      ref.watch(subscriptionVaultProvider).read();

  /// Keeps [subscription], in place of the one with the same id.
  ///
  /// Throws [VaultFailure.unwritable] when it cannot be kept.
  Future<void> keep(Subscription subscription) async {
    await ref.read(subscriptionVaultProvider).keep(subscription);
    await _readAgain();
  }

  /// Forgets the subscription [id].
  ///
  /// Throws [VaultFailure.unwritable] when it cannot be forgotten.
  Future<void> forget(SourceId id) async {
    await ref.read(subscriptionVaultProvider).forget(id);
    await _readAgain();
  }

  Future<void> _readAgain() async {
    ref.invalidateSelf();
    await future;
  }
}

/// The subscription in use: the one chosen in the settings, else the first
/// Xtream subscription kept, else the first one; null without any.
@Riverpod(keepAlive: true)
Future<Subscription?> activeSubscription(Ref ref) async {
  final kept = await ref.watch(keptSubscriptionsProvider.future);
  final chosen = await ref.watch(
    appSettingsProvider.selectAsync((settings) => settings.activeSource),
  );
  return activeAmong(kept, chosen);
}

/// The subscription in use among [kept]: [chosen] when it is kept, else
/// the first Xtream subscription, else the first one.
Subscription? activeAmong(List<Subscription> kept, SourceId? chosen) =>
    kept.where((it) => it.id == chosen).firstOrNull ??
    kept.whereType<XtreamSubscription>().firstOrNull ??
    kept.firstOrNull;

/// The Xtream source in use, whose channels, movies and series the screens
/// show; null without one.
@Riverpod(keepAlive: true)
Future<XtreamSource?> activeXtreamSource(Ref ref) async =>
    switch (await ref.watch(activeSubscriptionProvider.future)) {
      XtreamSubscription(:final source) => source,
      _ => null,
    };

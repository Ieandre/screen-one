// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_admin.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the settings change in the subscriptions kept (Paramètres ›
/// Abonnements). A change that cannot be kept throws
/// [VaultFailure.unwritable], and nothing changes.

@ProviderFor(SubscriptionAdmin)
final subscriptionAdminProvider = SubscriptionAdminProvider._();

/// What the settings change in the subscriptions kept (Paramètres ›
/// Abonnements). A change that cannot be kept throws
/// [VaultFailure.unwritable], and nothing changes.
final class SubscriptionAdminProvider
    extends $NotifierProvider<SubscriptionAdmin, void> {
  /// What the settings change in the subscriptions kept (Paramètres ›
  /// Abonnements). A change that cannot be kept throws
  /// [VaultFailure.unwritable], and nothing changes.
  SubscriptionAdminProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'subscriptionAdminProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$subscriptionAdminHash();

  @$internal
  @override
  SubscriptionAdmin create() => SubscriptionAdmin();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$subscriptionAdminHash() => r'cbf21ef7c10c31b52a87795180ed4f62bd72d904';

/// What the settings change in the subscriptions kept (Paramètres ›
/// Abonnements). A change that cannot be kept throws
/// [VaultFailure.unwritable], and nothing changes.

abstract class _$SubscriptionAdmin extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

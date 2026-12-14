// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_editing.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The subscription being edited, from the settings, through the screens
/// that add one (« Modifier l'abonnement »): it keeps its id, and what was
/// kept under it. Null to add a new one.

@ProviderFor(SubscriptionEditing)
final subscriptionEditingProvider = SubscriptionEditingProvider._();

/// The subscription being edited, from the settings, through the screens
/// that add one (« Modifier l'abonnement »): it keeps its id, and what was
/// kept under it. Null to add a new one.
final class SubscriptionEditingProvider
    extends $NotifierProvider<SubscriptionEditing, SourceId?> {
  /// The subscription being edited, from the settings, through the screens
  /// that add one (« Modifier l'abonnement »): it keeps its id, and what was
  /// kept under it. Null to add a new one.
  SubscriptionEditingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'subscriptionEditingProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$subscriptionEditingHash();

  @$internal
  @override
  SubscriptionEditing create() => SubscriptionEditing();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SourceId? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SourceId?>(value),
    );
  }
}

String _$subscriptionEditingHash() =>
    r'f4c97514aa20b8c001983bd3ed23984ec50564e3';

/// The subscription being edited, from the settings, through the screens
/// that add one (« Modifier l'abonnement »): it keeps its id, and what was
/// kept under it. Null to add a new one.

abstract class _$SubscriptionEditing extends $Notifier<SourceId?> {
  SourceId? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SourceId?, SourceId?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SourceId?, SourceId?>,
              SourceId?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_subscription.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The subscriptions kept on the device, in the order they were last
/// changed. Every change goes through here, so that what reads them reads
/// them again.

@ProviderFor(KeptSubscriptions)
final keptSubscriptionsProvider = KeptSubscriptionsProvider._();

/// The subscriptions kept on the device, in the order they were last
/// changed. Every change goes through here, so that what reads them reads
/// them again.
final class KeptSubscriptionsProvider
    extends $AsyncNotifierProvider<KeptSubscriptions, List<Subscription>> {
  /// The subscriptions kept on the device, in the order they were last
  /// changed. Every change goes through here, so that what reads them reads
  /// them again.
  KeptSubscriptionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'keptSubscriptionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$keptSubscriptionsHash();

  @$internal
  @override
  KeptSubscriptions create() => KeptSubscriptions();
}

String _$keptSubscriptionsHash() => r'7fbecefda02eec8a7b91c3b1072e20a85338cf46';

/// The subscriptions kept on the device, in the order they were last
/// changed. Every change goes through here, so that what reads them reads
/// them again.

abstract class _$KeptSubscriptions extends $AsyncNotifier<List<Subscription>> {
  FutureOr<List<Subscription>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<Subscription>>, List<Subscription>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Subscription>>, List<Subscription>>,
              AsyncValue<List<Subscription>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The subscription in use: the one chosen in the settings, else the first
/// Xtream subscription kept, else the first one; null without any.

@ProviderFor(activeSubscription)
final activeSubscriptionProvider = ActiveSubscriptionProvider._();

/// The subscription in use: the one chosen in the settings, else the first
/// Xtream subscription kept, else the first one; null without any.

final class ActiveSubscriptionProvider
    extends
        $FunctionalProvider<
          AsyncValue<Subscription?>,
          Subscription?,
          FutureOr<Subscription?>
        >
    with $FutureModifier<Subscription?>, $FutureProvider<Subscription?> {
  /// The subscription in use: the one chosen in the settings, else the first
  /// Xtream subscription kept, else the first one; null without any.
  ActiveSubscriptionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeSubscriptionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeSubscriptionHash();

  @$internal
  @override
  $FutureProviderElement<Subscription?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Subscription?> create(Ref ref) {
    return activeSubscription(ref);
  }
}

String _$activeSubscriptionHash() =>
    r'e851547541f4456b66bcb471d7a40bc46479f84b';

/// The Xtream source in use, whose channels, movies and series the screens
/// show; null without one.

@ProviderFor(activeXtreamSource)
final activeXtreamSourceProvider = ActiveXtreamSourceProvider._();

/// The Xtream source in use, whose channels, movies and series the screens
/// show; null without one.

final class ActiveXtreamSourceProvider
    extends
        $FunctionalProvider<
          AsyncValue<XtreamSource?>,
          XtreamSource?,
          FutureOr<XtreamSource?>
        >
    with $FutureModifier<XtreamSource?>, $FutureProvider<XtreamSource?> {
  /// The Xtream source in use, whose channels, movies and series the screens
  /// show; null without one.
  ActiveXtreamSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeXtreamSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeXtreamSourceHash();

  @$internal
  @override
  $FutureProviderElement<XtreamSource?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<XtreamSource?> create(Ref ref) {
    return activeXtreamSource(ref);
  }
}

String _$activeXtreamSourceHash() =>
    r'6078292c4d808150efc37337ccedb6bc5a580e0f';

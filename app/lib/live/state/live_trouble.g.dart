// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_trouble.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the provider says of [subscription], asked anew each time it is
/// read: see `SubscriptionClient.account`. It is asked once: the trouble
/// screen tries again itself.

@ProviderFor(liveAccount)
final liveAccountProvider = LiveAccountFamily._();

/// What the provider says of [subscription], asked anew each time it is
/// read: see `SubscriptionClient.account`. It is asked once: the trouble
/// screen tries again itself.

final class LiveAccountProvider
    extends
        $FunctionalProvider<
          AsyncValue<AccountInfo>,
          AccountInfo,
          FutureOr<AccountInfo>
        >
    with $FutureModifier<AccountInfo>, $FutureProvider<AccountInfo> {
  /// What the provider says of [subscription], asked anew each time it is
  /// read: see `SubscriptionClient.account`. It is asked once: the trouble
  /// screen tries again itself.
  LiveAccountProvider._({
    required LiveAccountFamily super.from,
    required Subscription super.argument,
  }) : super(
         retry: _askOnce,
         name: r'liveAccountProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$liveAccountHash();

  @override
  String toString() {
    return r'liveAccountProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<AccountInfo> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<AccountInfo> create(Ref ref) {
    final argument = this.argument as Subscription;
    return liveAccount(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LiveAccountProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$liveAccountHash() => r'63228475ffe1bb16b054ddacbc0fef18ab41a4b0';

/// What the provider says of [subscription], asked anew each time it is
/// read: see `SubscriptionClient.account`. It is asked once: the trouble
/// screen tries again itself.

final class LiveAccountFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<AccountInfo>, Subscription> {
  LiveAccountFamily._()
    : super(
        retry: _askOnce,
        name: r'liveAccountProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What the provider says of [subscription], asked anew each time it is
  /// read: see `SubscriptionClient.account`. It is asked once: the trouble
  /// screen tries again itself.

  LiveAccountProvider call(Subscription subscription) =>
      LiveAccountProvider._(argument: subscription, from: this);

  @override
  String toString() => r'liveAccountProvider';
}

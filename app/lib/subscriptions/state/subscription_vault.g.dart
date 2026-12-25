// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_vault.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Where the subscriptions are kept, encrypted. Tests keep them in memory.

@ProviderFor(subscriptionVault)
final subscriptionVaultProvider = SubscriptionVaultProvider._();

/// Where the subscriptions are kept, encrypted. Tests keep them in memory.

final class SubscriptionVaultProvider
    extends
        $FunctionalProvider<
          SubscriptionVault,
          SubscriptionVault,
          SubscriptionVault
        >
    with $Provider<SubscriptionVault> {
  /// Where the subscriptions are kept, encrypted. Tests keep them in memory.
  SubscriptionVaultProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'subscriptionVaultProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$subscriptionVaultHash();

  @$internal
  @override
  $ProviderElement<SubscriptionVault> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SubscriptionVault create(Ref ref) {
    return subscriptionVault(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SubscriptionVault value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SubscriptionVault>(value),
    );
  }
}

String _$subscriptionVaultHash() => r'5447a8a714ed6542d17b9853f62e56db1060170f';

/// Where the places of the videos of the playlists are kept, encrypted.
/// Tests keep them in memory.

@ProviderFor(videoPlaceVault)
final videoPlaceVaultProvider = VideoPlaceVaultProvider._();

/// Where the places of the videos of the playlists are kept, encrypted.
/// Tests keep them in memory.

final class VideoPlaceVaultProvider
    extends
        $FunctionalProvider<VideoPlaceVault, VideoPlaceVault, VideoPlaceVault>
    with $Provider<VideoPlaceVault> {
  /// Where the places of the videos of the playlists are kept, encrypted.
  /// Tests keep them in memory.
  VideoPlaceVaultProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'videoPlaceVaultProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$videoPlaceVaultHash();

  @$internal
  @override
  $ProviderElement<VideoPlaceVault> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  VideoPlaceVault create(Ref ref) {
    return videoPlaceVault(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VideoPlaceVault value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VideoPlaceVault>(value),
    );
  }
}

String _$videoPlaceVaultHash() => r'49a3c585671682242cc27d30ac5fa37e6e07d4e3';

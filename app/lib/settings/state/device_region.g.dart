// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_region.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The language and the country the device is set to, as its system
/// settings give them. Read from the platform, it needs no widget.

@ProviderFor(deviceRegion)
final deviceRegionProvider = DeviceRegionProvider._();

/// The language and the country the device is set to, as its system
/// settings give them. Read from the platform, it needs no widget.

final class DeviceRegionProvider
    extends $FunctionalProvider<DeviceRegion, DeviceRegion, DeviceRegion>
    with $Provider<DeviceRegion> {
  /// The language and the country the device is set to, as its system
  /// settings give them. Read from the platform, it needs no widget.
  DeviceRegionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceRegionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceRegionHash();

  @$internal
  @override
  $ProviderElement<DeviceRegion> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DeviceRegion create(Ref ref) {
    return deviceRegion(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceRegion value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceRegion>(value),
    );
  }
}

String _$deviceRegionHash() => r'f40b8de0f00884646ad393773ada55898711257e';

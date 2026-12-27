// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'opening_soundtrack.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What plays the sound of the opening. Tests note what it is asked.

@ProviderFor(openingSound)
final openingSoundProvider = OpeningSoundProvider._();

/// What plays the sound of the opening. Tests note what it is asked.

final class OpeningSoundProvider
    extends $FunctionalProvider<OpeningSound, OpeningSound, OpeningSound>
    with $Provider<OpeningSound> {
  /// What plays the sound of the opening. Tests note what it is asked.
  OpeningSoundProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openingSoundProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openingSoundHash();

  @$internal
  @override
  $ProviderElement<OpeningSound> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  OpeningSound create(Ref ref) {
    return openingSound(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OpeningSound value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OpeningSound>(value),
    );
  }
}

String _$openingSoundHash() => r'1c84acc983811b2fdeea3a8055c5604fd556a3cb';

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_search.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What listens to the viewer; null where the app has nothing for it, as on
/// a computer. Tests give their own.

@ProviderFor(voiceInput)
final voiceInputProvider = VoiceInputProvider._();

/// What listens to the viewer; null where the app has nothing for it, as on
/// a computer. Tests give their own.

final class VoiceInputProvider
    extends $FunctionalProvider<VoiceInput?, VoiceInput?, VoiceInput?>
    with $Provider<VoiceInput?> {
  /// What listens to the viewer; null where the app has nothing for it, as on
  /// a computer. Tests give their own.
  VoiceInputProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceInputProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceInputHash();

  @$internal
  @override
  $ProviderElement<VoiceInput?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  VoiceInput? create(Ref ref) {
    return voiceInput(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VoiceInput? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VoiceInput?>(value),
    );
  }
}

String _$voiceInputHash() => r'4ba43071759476a04fe84dd4506d50e69d45d687';

/// Whether the search offers the voice: only where the device can listen.

@ProviderFor(voiceSearchOffered)
final voiceSearchOfferedProvider = VoiceSearchOfferedProvider._();

/// Whether the search offers the voice: only where the device can listen.

final class VoiceSearchOfferedProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether the search offers the voice: only where the device can listen.
  VoiceSearchOfferedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceSearchOfferedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceSearchOfferedHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return voiceSearchOffered(ref);
  }
}

String _$voiceSearchOfferedHash() =>
    r'20b8f85afbc5e838fccc053ff8234f323178172d';

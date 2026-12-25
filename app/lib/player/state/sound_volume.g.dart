// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sound_volume.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The volume of the videos on a computer, whose other apps have their own
/// sound. It holds from one video to the next until the app is closed.

@ProviderFor(SoundVolume)
final soundVolumeProvider = SoundVolumeProvider._();

/// The volume of the videos on a computer, whose other apps have their own
/// sound. It holds from one video to the next until the app is closed.
final class SoundVolumeProvider extends $NotifierProvider<SoundVolume, Sound> {
  /// The volume of the videos on a computer, whose other apps have their own
  /// sound. It holds from one video to the next until the app is closed.
  SoundVolumeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'soundVolumeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$soundVolumeHash();

  @$internal
  @override
  SoundVolume create() => SoundVolume();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Sound value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Sound>(value),
    );
  }
}

String _$soundVolumeHash() => r'd76448048a53065fedcbb80474c131e7b70d0f0d';

/// The volume of the videos on a computer, whose other apps have their own
/// sound. It holds from one video to the next until the app is closed.

abstract class _$SoundVolume extends $Notifier<Sound> {
  Sound build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Sound, Sound>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Sound, Sound>,
              Sound,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

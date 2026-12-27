// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'video_shown.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether a live channel or the player is on the whole screen: what would
/// stop the video waits.

@ProviderFor(VideoShown)
final videoShownProvider = VideoShownProvider._();

/// Whether a live channel or the player is on the whole screen: what would
/// stop the video waits.
final class VideoShownProvider extends $NotifierProvider<VideoShown, bool> {
  /// Whether a live channel or the player is on the whole screen: what would
  /// stop the video waits.
  VideoShownProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'videoShownProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$videoShownHash();

  @$internal
  @override
  VideoShown create() => VideoShown();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$videoShownHash() => r'971874627ea1e35b82f331d771759466bc3f4d59';

/// Whether a live channel or the player is on the whole screen: what would
/// stop the video waits.

abstract class _$VideoShown extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

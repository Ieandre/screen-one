// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_options.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The option selected in the panel of the options of the live channel;
/// null while the panel is closed.

@ProviderFor(LiveOptionsFocus)
final liveOptionsFocusProvider = LiveOptionsFocusProvider._();

/// The option selected in the panel of the options of the live channel;
/// null while the panel is closed.
final class LiveOptionsFocusProvider
    extends $NotifierProvider<LiveOptionsFocus, LiveOption?> {
  /// The option selected in the panel of the options of the live channel;
  /// null while the panel is closed.
  LiveOptionsFocusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveOptionsFocusProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveOptionsFocusHash();

  @$internal
  @override
  LiveOptionsFocus create() => LiveOptionsFocus();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LiveOption? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LiveOption?>(value),
    );
  }
}

String _$liveOptionsFocusHash() => r'75a86582f391d35cf8a82eb56d3af011e1237399';

/// The option selected in the panel of the options of the live channel;
/// null while the panel is closed.

abstract class _$LiveOptionsFocus extends $Notifier<LiveOption?> {
  LiveOption? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LiveOption?, LiveOption?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LiveOption?, LiveOption?>,
              LiveOption?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// How the picture of the live channel fills the screen: the whole picture
/// each time the live channel is opened.

@ProviderFor(LivePicture)
final livePictureProvider = LivePictureProvider._();

/// How the picture of the live channel fills the screen: the whole picture
/// each time the live channel is opened.
final class LivePictureProvider
    extends $NotifierProvider<LivePicture, PictureFit> {
  /// How the picture of the live channel fills the screen: the whole picture
  /// each time the live channel is opened.
  LivePictureProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'livePictureProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$livePictureHash();

  @$internal
  @override
  LivePicture create() => LivePicture();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PictureFit value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PictureFit>(value),
    );
  }
}

String _$livePictureHash() => r'43c8b48c6c2b383b894ef9ab07506d9edcfc5437';

/// How the picture of the live channel fills the screen: the whole picture
/// each time the live channel is opened.

abstract class _$LivePicture extends $Notifier<PictureFit> {
  PictureFit build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PictureFit, PictureFit>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PictureFit, PictureFit>,
              PictureFit,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The subtitles of the stream played, each time they change.

@ProviderFor(liveSubtitles)
final liveSubtitlesProvider = LiveSubtitlesProvider._();

/// The subtitles of the stream played, each time they change.

final class LiveSubtitlesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          Stream<List<String>>
        >
    with $FutureModifier<List<String>>, $StreamProvider<List<String>> {
  /// The subtitles of the stream played, each time they change.
  LiveSubtitlesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveSubtitlesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveSubtitlesHash();

  @$internal
  @override
  $StreamProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<String>> create(Ref ref) {
    return liveSubtitles(ref);
  }
}

String _$liveSubtitlesHash() => r'4be93952f014ff20eb469e0611f73c20282bb8b4';

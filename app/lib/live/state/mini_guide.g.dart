// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mini_guide.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The mini-guide over the live channel: null while it is closed.

@ProviderFor(MiniGuide)
final miniGuideProvider = MiniGuideProvider._();

/// The mini-guide over the live channel: null while it is closed.
final class MiniGuideProvider
    extends $NotifierProvider<MiniGuide, MiniGuideFocus?> {
  /// The mini-guide over the live channel: null while it is closed.
  MiniGuideProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'miniGuideProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$miniGuideHash();

  @$internal
  @override
  MiniGuide create() => MiniGuide();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MiniGuideFocus? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MiniGuideFocus?>(value),
    );
  }
}

String _$miniGuideHash() => r'7f88b7aa9aee650e81caea888a47f9c3574f1466';

/// The mini-guide over the live channel: null while it is closed.

abstract class _$MiniGuide extends $Notifier<MiniGuideFocus?> {
  MiniGuideFocus? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<MiniGuideFocus?, MiniGuideFocus?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MiniGuideFocus?, MiniGuideFocus?>,
              MiniGuideFocus?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

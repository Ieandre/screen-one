// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'guide_focus.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the remote does in the TV guide: it stays where it was left while
/// the app runs.

@ProviderFor(GuideNavigator)
final guideNavigatorProvider = GuideNavigatorProvider._();

/// What the remote does in the TV guide: it stays where it was left while
/// the app runs.
final class GuideNavigatorProvider
    extends $NotifierProvider<GuideNavigator, GuideFocus> {
  /// What the remote does in the TV guide: it stays where it was left while
  /// the app runs.
  GuideNavigatorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'guideNavigatorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$guideNavigatorHash();

  @$internal
  @override
  GuideNavigator create() => GuideNavigator();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GuideFocus value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GuideFocus>(value),
    );
  }
}

String _$guideNavigatorHash() => r'716663d4ad22d1b1ba129a11859767f7dabe8794';

/// What the remote does in the TV guide: it stays where it was left while
/// the app runs.

abstract class _$GuideNavigator extends $Notifier<GuideFocus> {
  GuideFocus build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<GuideFocus, GuideFocus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<GuideFocus, GuideFocus>,
              GuideFocus,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

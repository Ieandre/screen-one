// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'full_screen.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The window of the app, on a computer.

@ProviderFor(appWindow)
final appWindowProvider = AppWindowProvider._();

/// The window of the app, on a computer.

final class AppWindowProvider
    extends $FunctionalProvider<AppWindow, AppWindow, AppWindow>
    with $Provider<AppWindow> {
  /// The window of the app, on a computer.
  AppWindowProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appWindowProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appWindowHash();

  @$internal
  @override
  $ProviderElement<AppWindow> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppWindow create(Ref ref) {
    return appWindow(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppWindow value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppWindow>(value),
    );
  }
}

String _$appWindowHash() => r'699103753ef495bb2aa29fbc4b1424b6a7e4063e';

/// Whether the window of the app takes the full screen, on a computer.

@ProviderFor(FullScreen)
final fullScreenProvider = FullScreenProvider._();

/// Whether the window of the app takes the full screen, on a computer.
final class FullScreenProvider extends $NotifierProvider<FullScreen, bool> {
  /// Whether the window of the app takes the full screen, on a computer.
  FullScreenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fullScreenProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fullScreenHash();

  @$internal
  @override
  FullScreen create() => FullScreen();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$fullScreenHash() => r'31121b7663d6352c98b19be620371452341cd526';

/// Whether the window of the app takes the full screen, on a computer.

abstract class _$FullScreen extends $Notifier<bool> {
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

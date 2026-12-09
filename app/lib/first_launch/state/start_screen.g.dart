// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'start_screen.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The screen the app opens on, once the kept subscriptions are read.

@ProviderFor(startScreen)
final startScreenProvider = StartScreenProvider._();

/// The screen the app opens on, once the kept subscriptions are read.

final class StartScreenProvider
    extends
        $FunctionalProvider<
          AsyncValue<StartScreen>,
          StartScreen,
          FutureOr<StartScreen>
        >
    with $FutureModifier<StartScreen>, $FutureProvider<StartScreen> {
  /// The screen the app opens on, once the kept subscriptions are read.
  StartScreenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'startScreenProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$startScreenHash();

  @$internal
  @override
  $FutureProviderElement<StartScreen> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<StartScreen> create(Ref ref) {
    return startScreen(ref);
  }
}

String _$startScreenHash() => r'4ea67ad4d93c8519d55ef736ff35e514574284c7';

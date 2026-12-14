// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'start_screen.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The screen the app opens on, once the kept subscriptions are read, and
/// the settings: the first screen speaks the language chosen.

@ProviderFor(startScreen)
final startScreenProvider = StartScreenProvider._();

/// The screen the app opens on, once the kept subscriptions are read, and
/// the settings: the first screen speaks the language chosen.

final class StartScreenProvider
    extends
        $FunctionalProvider<
          AsyncValue<StartScreen>,
          StartScreen,
          FutureOr<StartScreen>
        >
    with $FutureModifier<StartScreen>, $FutureProvider<StartScreen> {
  /// The screen the app opens on, once the kept subscriptions are read, and
  /// the settings: the first screen speaks the language chosen.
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

String _$startScreenHash() => r'02e7995277ddd88dfcf67094702c66fd70e2f542';

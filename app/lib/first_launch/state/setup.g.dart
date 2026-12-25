// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'setup.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The setup of the subscription in use: its profiles, its countries,
/// « Mes chaînes ». Its state is where it goes on at this opening, when the
/// app was closed before the end; null when there is nothing to finish.
///
/// Each step is kept as it is reached, and forgotten at « Bonne séance ».
/// Doing the first sorting again from the settings is not a setup: left
/// halfway, it is not taken up again.

@ProviderFor(Setup)
final setupProvider = SetupProvider._();

/// The setup of the subscription in use: its profiles, its countries,
/// « Mes chaînes ». Its state is where it goes on at this opening, when the
/// app was closed before the end; null when there is nothing to finish.
///
/// Each step is kept as it is reached, and forgotten at « Bonne séance ».
/// Doing the first sorting again from the settings is not a setup: left
/// halfway, it is not taken up again.
final class SetupProvider extends $NotifierProvider<Setup, String?> {
  /// The setup of the subscription in use: its profiles, its countries,
  /// « Mes chaînes ». Its state is where it goes on at this opening, when the
  /// app was closed before the end; null when there is nothing to finish.
  ///
  /// Each step is kept as it is reached, and forgotten at « Bonne séance ».
  /// Doing the first sorting again from the settings is not a setup: left
  /// halfway, it is not taken up again.
  SetupProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'setupProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$setupHash();

  @$internal
  @override
  Setup create() => Setup();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$setupHash() => r'82a72ab66dfc2dc738a0070034beb9f015d571bb';

/// The setup of the subscription in use: its profiles, its countries,
/// « Mes chaînes ». Its state is where it goes on at this opening, when the
/// app was closed before the end; null when there is nothing to finish.
///
/// Each step is kept as it is reached, and forgotten at « Bonne séance ».
/// Doing the first sorting again from the settings is not a setup: left
/// halfway, it is not taken up again.

abstract class _$Setup extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

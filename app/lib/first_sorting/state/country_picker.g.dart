// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'country_picker.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The countries of the subscription kept, to tick, as the second step of
/// the first sorting: null without a subscription, or before its
/// channels are there.
///
/// The channels are read once: an import that ends meanwhile does not undo
/// what is being ticked.

@ProviderFor(CountryPicker)
final countryPickerProvider = CountryPickerProvider._();

/// The countries of the subscription kept, to tick, as the second step of
/// the first sorting: null without a subscription, or before its
/// channels are there.
///
/// The channels are read once: an import that ends meanwhile does not undo
/// what is being ticked.
final class CountryPickerProvider
    extends $AsyncNotifierProvider<CountryPicker, CountryPicking?> {
  /// The countries of the subscription kept, to tick, as the second step of
  /// the first sorting: null without a subscription, or before its
  /// channels are there.
  ///
  /// The channels are read once: an import that ends meanwhile does not undo
  /// what is being ticked.
  CountryPickerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'countryPickerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$countryPickerHash();

  @$internal
  @override
  CountryPicker create() => CountryPicker();
}

String _$countryPickerHash() => r'f65d44de70f757fa6ab263e9f5aa29f629b568e3';

/// The countries of the subscription kept, to tick, as the second step of
/// the first sorting: null without a subscription, or before its
/// channels are there.
///
/// The channels are read once: an import that ends meanwhile does not undo
/// what is being ticked.

abstract class _$CountryPicker extends $AsyncNotifier<CountryPicking?> {
  FutureOr<CountryPicking?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<CountryPicking?>, CountryPicking?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<CountryPicking?>, CountryPicking?>,
              AsyncValue<CountryPicking?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

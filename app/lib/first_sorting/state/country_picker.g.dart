// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'country_picker.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The countries of the subscription kept, to tick, as the second step of
/// the first sorting: null without an Xtream subscription.

@ProviderFor(CountryPicker)
final countryPickerProvider = CountryPickerProvider._();

/// The countries of the subscription kept, to tick, as the second step of
/// the first sorting: null without an Xtream subscription.
final class CountryPickerProvider
    extends $AsyncNotifierProvider<CountryPicker, CountryPicking?> {
  /// The countries of the subscription kept, to tick, as the second step of
  /// the first sorting: null without an Xtream subscription.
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

String _$countryPickerHash() => r'0a4aa265445bc98f29d787cca2d3875c1c46246c';

/// The countries of the subscription kept, to tick, as the second step of
/// the first sorting: null without an Xtream subscription.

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

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_channels_picker.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The countries « Mes chaînes » of the subscription kept starts from,
/// from the country of the device and the countries shown (DECISIONS.md,
/// point 8, « Au-delà de la France »). No country without a
/// subscription, or before its channels are there.
///
/// The channels are read once, as `CountryPicker` does.

@ProviderFor(myChannelsCountries)
final myChannelsCountriesProvider = MyChannelsCountriesProvider._();

/// The countries « Mes chaînes » of the subscription kept starts from,
/// from the country of the device and the countries shown (DECISIONS.md,
/// point 8, « Au-delà de la France »). No country without a
/// subscription, or before its channels are there.
///
/// The channels are read once, as `CountryPicker` does.

final class MyChannelsCountriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<MyChannelsCountries>,
          MyChannelsCountries,
          FutureOr<MyChannelsCountries>
        >
    with
        $FutureModifier<MyChannelsCountries>,
        $FutureProvider<MyChannelsCountries> {
  /// The countries « Mes chaînes » of the subscription kept starts from,
  /// from the country of the device and the countries shown (DECISIONS.md,
  /// point 8, « Au-delà de la France »). No country without a
  /// subscription, or before its channels are there.
  ///
  /// The channels are read once, as `CountryPicker` does.
  MyChannelsCountriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myChannelsCountriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myChannelsCountriesHash();

  @$internal
  @override
  $FutureProviderElement<MyChannelsCountries> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<MyChannelsCountries> create(Ref ref) {
    return myChannelsCountries(ref);
  }
}

String _$myChannelsCountriesHash() =>
    r'db7f9fac59a18557b2ac125fde16e6e2585ee5fc';

/// « Mes chaînes » of the subscription kept, as the third step of the
/// first sorting sets it: null without a subscription, or before
/// its channels are there. An import that ends meanwhile does not undo what
/// is being set.

@ProviderFor(MyChannelsPicker)
final myChannelsPickerProvider = MyChannelsPickerProvider._();

/// « Mes chaînes » of the subscription kept, as the third step of the
/// first sorting sets it: null without a subscription, or before
/// its channels are there. An import that ends meanwhile does not undo what
/// is being set.
final class MyChannelsPickerProvider
    extends $AsyncNotifierProvider<MyChannelsPicker, MyChannelsPicking?> {
  /// « Mes chaînes » of the subscription kept, as the third step of the
  /// first sorting sets it: null without a subscription, or before
  /// its channels are there. An import that ends meanwhile does not undo what
  /// is being set.
  MyChannelsPickerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myChannelsPickerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myChannelsPickerHash();

  @$internal
  @override
  MyChannelsPicker create() => MyChannelsPicker();
}

String _$myChannelsPickerHash() => r'743e0392e030fd1c112beaa2e3dc16f54d2e0b31';

/// « Mes chaînes » of the subscription kept, as the third step of the
/// first sorting sets it: null without a subscription, or before
/// its channels are there. An import that ends meanwhile does not undo what
/// is being set.

abstract class _$MyChannelsPicker extends $AsyncNotifier<MyChannelsPicking?> {
  FutureOr<MyChannelsPicking?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<MyChannelsPicking?>, MyChannelsPicking?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<MyChannelsPicking?>, MyChannelsPicking?>,
              AsyncValue<MyChannelsPicking?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

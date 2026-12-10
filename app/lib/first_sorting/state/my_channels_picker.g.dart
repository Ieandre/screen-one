// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_channels_picker.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// « Mes chaînes » of the subscription kept, as the third step of the
/// first sorting sets it: null without an Xtream subscription.

@ProviderFor(MyChannelsPicker)
final myChannelsPickerProvider = MyChannelsPickerProvider._();

/// « Mes chaînes » of the subscription kept, as the third step of the
/// first sorting sets it: null without an Xtream subscription.
final class MyChannelsPickerProvider
    extends $AsyncNotifierProvider<MyChannelsPicker, MyChannelsPicking?> {
  /// « Mes chaînes » of the subscription kept, as the third step of the
  /// first sorting sets it: null without an Xtream subscription.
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

String _$myChannelsPickerHash() => r'cd4813d777fa316afed4720a981554d37a7c0786';

/// « Mes chaînes » of the subscription kept, as the third step of the
/// first sorting sets it: null without an Xtream subscription.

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

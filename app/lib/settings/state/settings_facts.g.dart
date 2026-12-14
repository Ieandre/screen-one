// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_facts.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// When the channels of the subscription [id] were last imported; null
/// before.

@ProviderFor(lastUpdate)
final lastUpdateProvider = LastUpdateFamily._();

/// When the channels of the subscription [id] were last imported; null
/// before.

final class LastUpdateProvider
    extends
        $FunctionalProvider<
          AsyncValue<DateTime?>,
          DateTime?,
          FutureOr<DateTime?>
        >
    with $FutureModifier<DateTime?>, $FutureProvider<DateTime?> {
  /// When the channels of the subscription [id] were last imported; null
  /// before.
  LastUpdateProvider._({
    required LastUpdateFamily super.from,
    required SourceId super.argument,
  }) : super(
         retry: null,
         name: r'lastUpdateProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$lastUpdateHash();

  @override
  String toString() {
    return r'lastUpdateProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<DateTime?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<DateTime?> create(Ref ref) {
    final argument = this.argument as SourceId;
    return lastUpdate(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LastUpdateProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$lastUpdateHash() => r'babfcf8473324ee6d10fb33faa2af03ee831bee3';

/// When the channels of the subscription [id] were last imported; null
/// before.

final class LastUpdateFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<DateTime?>, SourceId> {
  LastUpdateFamily._()
    : super(
        retry: null,
        name: r'lastUpdateProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// When the channels of the subscription [id] were last imported; null
  /// before.

  LastUpdateProvider call(SourceId id) =>
      LastUpdateProvider._(argument: id, from: this);

  @override
  String toString() => r'lastUpdateProvider';
}

/// The room the app takes on the device (Paramètres › Avancé).

@ProviderFor(storageSizes)
final storageSizesProvider = StorageSizesProvider._();

/// The room the app takes on the device (Paramètres › Avancé).

final class StorageSizesProvider
    extends
        $FunctionalProvider<
          AsyncValue<StorageSizes>,
          StorageSizes,
          FutureOr<StorageSizes>
        >
    with $FutureModifier<StorageSizes>, $FutureProvider<StorageSizes> {
  /// The room the app takes on the device (Paramètres › Avancé).
  StorageSizesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'storageSizesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$storageSizesHash();

  @$internal
  @override
  $FutureProviderElement<StorageSizes> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<StorageSizes> create(Ref ref) {
    return storageSizes(ref);
  }
}

String _$storageSizesHash() => r'02922b162ee2209d655665d65da88a312a395114';

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'guide_lists.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The genres that have channels in the countries shown, in the order of
/// the screens; adult channels stay hidden.

@ProviderFor(guideGenres)
final guideGenresProvider = GuideGenresProvider._();

/// The genres that have channels in the countries shown, in the order of
/// the screens; adult channels stay hidden.

final class GuideGenresProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<GuideGenre>>,
          List<GuideGenre>,
          FutureOr<List<GuideGenre>>
        >
    with $FutureModifier<List<GuideGenre>>, $FutureProvider<List<GuideGenre>> {
  /// The genres that have channels in the countries shown, in the order of
  /// the screens; adult channels stay hidden.
  GuideGenresProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'guideGenresProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$guideGenresHash();

  @$internal
  @override
  $FutureProviderElement<List<GuideGenre>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<GuideGenre>> create(Ref ref) {
    return guideGenres(ref);
  }
}

String _$guideGenresHash() => r'dc4c913d5b39720c2ce5624371f4b89126c8f9cb';

/// What the lists of the guide and of the mini-guide are made of, as far
/// as it is read.

@ProviderFor(guideShelf)
final guideShelfProvider = GuideShelfProvider._();

/// What the lists of the guide and of the mini-guide are made of, as far
/// as it is read.

final class GuideShelfProvider
    extends $FunctionalProvider<GuideShelf, GuideShelf, GuideShelf>
    with $Provider<GuideShelf> {
  /// What the lists of the guide and of the mini-guide are made of, as far
  /// as it is read.
  GuideShelfProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'guideShelfProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$guideShelfHash();

  @$internal
  @override
  $ProviderElement<GuideShelf> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GuideShelf create(Ref ref) {
    return guideShelf(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GuideShelf value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GuideShelf>(value),
    );
  }
}

String _$guideShelfHash() => r'11cff7fa86b1ed83cc89d7453eac2f28c318461c';

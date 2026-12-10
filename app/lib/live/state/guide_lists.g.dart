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

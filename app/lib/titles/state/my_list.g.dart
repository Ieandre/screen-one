// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_list.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The titles of « Ma liste »: those to go on with, then those to watch,
/// then those seen already; in each part, the last added first.

@ProviderFor(MyList)
final myListProvider = MyListProvider._();

/// The titles of « Ma liste »: those to go on with, then those to watch,
/// then those seen already; in each part, the last added first.
final class MyListProvider
    extends $AsyncNotifierProvider<MyList, List<MyListTitle>> {
  /// The titles of « Ma liste »: those to go on with, then those to watch,
  /// then those seen already; in each part, the last added first.
  MyListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myListHash();

  @$internal
  @override
  MyList create() => MyList();
}

String _$myListHash() => r'fb095b6cadb38925d2b45ce5a690e25ab49754cd';

/// The titles of « Ma liste »: those to go on with, then those to watch,
/// then those seen already; in each part, the last added first.

abstract class _$MyList extends $AsyncNotifier<List<MyListTitle>> {
  FutureOr<List<MyListTitle>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<MyListTitle>>, List<MyListTitle>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<MyListTitle>>, List<MyListTitle>>,
              AsyncValue<List<MyListTitle>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The posters shown beside « Ma liste est vide »: three popular movies of
/// the catalog; none when fewer are known.

@ProviderFor(myListEmptyPosters)
final myListEmptyPostersProvider = MyListEmptyPostersProvider._();

/// The posters shown beside « Ma liste est vide »: three popular movies of
/// the catalog; none when fewer are known.

final class MyListEmptyPostersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Uri>>,
          List<Uri>,
          FutureOr<List<Uri>>
        >
    with $FutureModifier<List<Uri>>, $FutureProvider<List<Uri>> {
  /// The posters shown beside « Ma liste est vide »: three popular movies of
  /// the catalog; none when fewer are known.
  MyListEmptyPostersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myListEmptyPostersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myListEmptyPostersHash();

  @$internal
  @override
  $FutureProviderElement<List<Uri>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<Uri>> create(Ref ref) {
    return myListEmptyPosters(ref);
  }
}

String _$myListEmptyPostersHash() =>
    r'c9bb6e1235d0a6ee5563bec422decc27a076d3d4';

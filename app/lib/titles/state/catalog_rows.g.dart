// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_rows.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The trends of the week of [kind] on the metadata source that the
/// catalog holds, in the languages shown: « Tendances de la semaine ».

@ProviderFor(trendingTitles)
final trendingTitlesProvider = TrendingTitlesFamily._();

/// The trends of the week of [kind] on the metadata source that the
/// catalog holds, in the languages shown: « Tendances de la semaine ».

final class TrendingTitlesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RowTitle>>,
          List<RowTitle>,
          FutureOr<List<RowTitle>>
        >
    with $FutureModifier<List<RowTitle>>, $FutureProvider<List<RowTitle>> {
  /// The trends of the week of [kind] on the metadata source that the
  /// catalog holds, in the languages shown: « Tendances de la semaine ».
  TrendingTitlesProvider._({
    required TrendingTitlesFamily super.from,
    required CatalogKind super.argument,
  }) : super(
         retry: null,
         name: r'trendingTitlesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$trendingTitlesHash();

  @override
  String toString() {
    return r'trendingTitlesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<RowTitle>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<RowTitle>> create(Ref ref) {
    final argument = this.argument as CatalogKind;
    return trendingTitles(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TrendingTitlesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$trendingTitlesHash() => r'76a20b34e712370f07e05546ffa47b652fac5894';

/// The trends of the week of [kind] on the metadata source that the
/// catalog holds, in the languages shown: « Tendances de la semaine ».

final class TrendingTitlesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<RowTitle>>, CatalogKind> {
  TrendingTitlesFamily._()
    : super(
        retry: null,
        name: r'trendingTitlesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The trends of the week of [kind] on the metadata source that the
  /// catalog holds, in the languages shown: « Tendances de la semaine ».

  TrendingTitlesProvider call(CatalogKind kind) =>
      TrendingTitlesProvider._(argument: kind, from: this);

  @override
  String toString() => r'trendingTitlesProvider';
}

/// The works of [kind] last added to the catalog, in the languages shown:
/// « Nouveautés ». A movie released more than [newestYears] years before
/// this one is not new; one whose year is not known may be.

@ProviderFor(newestTitles)
final newestTitlesProvider = NewestTitlesFamily._();

/// The works of [kind] last added to the catalog, in the languages shown:
/// « Nouveautés ». A movie released more than [newestYears] years before
/// this one is not new; one whose year is not known may be.

final class NewestTitlesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RowTitle>>,
          List<RowTitle>,
          FutureOr<List<RowTitle>>
        >
    with $FutureModifier<List<RowTitle>>, $FutureProvider<List<RowTitle>> {
  /// The works of [kind] last added to the catalog, in the languages shown:
  /// « Nouveautés ». A movie released more than [newestYears] years before
  /// this one is not new; one whose year is not known may be.
  NewestTitlesProvider._({
    required NewestTitlesFamily super.from,
    required CatalogKind super.argument,
  }) : super(
         retry: null,
         name: r'newestTitlesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$newestTitlesHash();

  @override
  String toString() {
    return r'newestTitlesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<RowTitle>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<RowTitle>> create(Ref ref) {
    final argument = this.argument as CatalogKind;
    return newestTitles(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is NewestTitlesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$newestTitlesHash() => r'b76c0e99616e7485ba6280229082db8059079cdd';

/// The works of [kind] last added to the catalog, in the languages shown:
/// « Nouveautés ». A movie released more than [newestYears] years before
/// this one is not new; one whose year is not known may be.

final class NewestTitlesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<RowTitle>>, CatalogKind> {
  NewestTitlesFamily._()
    : super(
        retry: null,
        name: r'newestTitlesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The works of [kind] last added to the catalog, in the languages shown:
  /// « Nouveautés ». A movie released more than [newestYears] years before
  /// this one is not new; one whose year is not known may be.

  NewestTitlesProvider call(CatalogKind kind) =>
      NewestTitlesProvider._(argument: kind, from: this);

  @override
  String toString() => r'newestTitlesProvider';
}

/// The works of [kind] that may make the row of [theme] (themeQuery), in
/// the languages shown: the row takes its titles among them, after the
/// rows above took theirs.

@ProviderFor(themeTitles)
final themeTitlesProvider = ThemeTitlesFamily._();

/// The works of [kind] that may make the row of [theme] (themeQuery), in
/// the languages shown: the row takes its titles among them, after the
/// rows above took theirs.

final class ThemeTitlesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RowTitle>>,
          List<RowTitle>,
          FutureOr<List<RowTitle>>
        >
    with $FutureModifier<List<RowTitle>>, $FutureProvider<List<RowTitle>> {
  /// The works of [kind] that may make the row of [theme] (themeQuery), in
  /// the languages shown: the row takes its titles among them, after the
  /// rows above took theirs.
  ThemeTitlesProvider._({
    required ThemeTitlesFamily super.from,
    required (CatalogKind, CatalogTheme) super.argument,
  }) : super(
         retry: null,
         name: r'themeTitlesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$themeTitlesHash();

  @override
  String toString() {
    return r'themeTitlesProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<RowTitle>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<RowTitle>> create(Ref ref) {
    final argument = this.argument as (CatalogKind, CatalogTheme);
    return themeTitles(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is ThemeTitlesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$themeTitlesHash() => r'66690be43fb63d758acaeef4cff39a2ebb78d218';

/// The works of [kind] that may make the row of [theme] (themeQuery), in
/// the languages shown: the row takes its titles among them, after the
/// rows above took theirs.

final class ThemeTitlesFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<RowTitle>>,
          (CatalogKind, CatalogTheme)
        > {
  ThemeTitlesFamily._()
    : super(
        retry: null,
        name: r'themeTitlesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The works of [kind] that may make the row of [theme] (themeQuery), in
  /// the languages shown: the row takes its titles among them, after the
  /// rows above took theirs.

  ThemeTitlesProvider call(CatalogKind kind, CatalogTheme theme) =>
      ThemeTitlesProvider._(argument: (kind, theme), from: this);

  @override
  String toString() => r'themeTitlesProvider';
}

/// The page [page] of the works of [kind] in [order], of [genre] when
/// given, in the languages shown: [gridPageLength] works at most. Read
/// again after each import, and as the matching brings what it finds.

@ProviderFor(gridPage)
final gridPageProvider = GridPageFamily._();

/// The page [page] of the works of [kind] in [order], of [genre] when
/// given, in the languages shown: [gridPageLength] works at most. Read
/// again after each import, and as the matching brings what it finds.

final class GridPageProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CatalogTitle>>,
          List<CatalogTitle>,
          FutureOr<List<CatalogTitle>>
        >
    with
        $FutureModifier<List<CatalogTitle>>,
        $FutureProvider<List<CatalogTitle>> {
  /// The page [page] of the works of [kind] in [order], of [genre] when
  /// given, in the languages shown: [gridPageLength] works at most. Read
  /// again after each import, and as the matching brings what it finds.
  GridPageProvider._({
    required GridPageFamily super.from,
    required (CatalogKind, Genre?, WorkOrder, int) super.argument,
  }) : super(
         retry: null,
         name: r'gridPageProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$gridPageHash();

  @override
  String toString() {
    return r'gridPageProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<CatalogTitle>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<CatalogTitle>> create(Ref ref) {
    final argument = this.argument as (CatalogKind, Genre?, WorkOrder, int);
    return gridPage(ref, argument.$1, argument.$2, argument.$3, argument.$4);
  }

  @override
  bool operator ==(Object other) {
    return other is GridPageProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$gridPageHash() => r'e5ff368ac8fe20bb64c17f81a2c3a8365d26b4b6';

/// The page [page] of the works of [kind] in [order], of [genre] when
/// given, in the languages shown: [gridPageLength] works at most. Read
/// again after each import, and as the matching brings what it finds.

final class GridPageFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<CatalogTitle>>,
          (CatalogKind, Genre?, WorkOrder, int)
        > {
  GridPageFamily._()
    : super(
        retry: null,
        name: r'gridPageProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The page [page] of the works of [kind] in [order], of [genre] when
  /// given, in the languages shown: [gridPageLength] works at most. Read
  /// again after each import, and as the matching brings what it finds.

  GridPageProvider call(
    CatalogKind kind,
    Genre? genre,
    WorkOrder order,
    int page,
  ) => GridPageProvider._(argument: (kind, genre, order, page), from: this);

  @override
  String toString() => r'gridPageProvider';
}

/// The order of the grid of [genre] of [kind], « Populaires » first: each
/// genre keeps its own while the app runs.

@ProviderFor(GridOrder)
final gridOrderProvider = GridOrderFamily._();

/// The order of the grid of [genre] of [kind], « Populaires » first: each
/// genre keeps its own while the app runs.
final class GridOrderProvider extends $NotifierProvider<GridOrder, WorkOrder> {
  /// The order of the grid of [genre] of [kind], « Populaires » first: each
  /// genre keeps its own while the app runs.
  GridOrderProvider._({
    required GridOrderFamily super.from,
    required (CatalogKind, Genre) super.argument,
  }) : super(
         retry: null,
         name: r'gridOrderProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$gridOrderHash();

  @override
  String toString() {
    return r'gridOrderProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  GridOrder create() => GridOrder();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkOrder value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkOrder>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GridOrderProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$gridOrderHash() => r'914036aa721ff4ce1bfb9a91c654b24f7d927d6b';

/// The order of the grid of [genre] of [kind], « Populaires » first: each
/// genre keeps its own while the app runs.

final class GridOrderFamily extends $Family
    with
        $ClassFamilyOverride<
          GridOrder,
          WorkOrder,
          WorkOrder,
          WorkOrder,
          (CatalogKind, Genre)
        > {
  GridOrderFamily._()
    : super(
        retry: null,
        name: r'gridOrderProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// The order of the grid of [genre] of [kind], « Populaires » first: each
  /// genre keeps its own while the app runs.

  GridOrderProvider call(CatalogKind kind, Genre genre) =>
      GridOrderProvider._(argument: (kind, genre), from: this);

  @override
  String toString() => r'gridOrderProvider';
}

/// The order of the grid of [genre] of [kind], « Populaires » first: each
/// genre keeps its own while the app runs.

abstract class _$GridOrder extends $Notifier<WorkOrder> {
  late final _$args = ref.$arg as (CatalogKind, Genre);
  CatalogKind get kind => _$args.$1;
  Genre get genre => _$args.$2;

  WorkOrder build(CatalogKind kind, Genre genre);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<WorkOrder, WorkOrder>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<WorkOrder, WorkOrder>,
              WorkOrder,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}

/// The works of « Ma liste », of [kind] when given, the last added first.

@ProviderFor(myListTitles)
final myListTitlesProvider = MyListTitlesFamily._();

/// The works of « Ma liste », of [kind] when given, the last added first.

final class MyListTitlesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RowTitle>>,
          List<RowTitle>,
          FutureOr<List<RowTitle>>
        >
    with $FutureModifier<List<RowTitle>>, $FutureProvider<List<RowTitle>> {
  /// The works of « Ma liste », of [kind] when given, the last added first.
  MyListTitlesProvider._({
    required MyListTitlesFamily super.from,
    required CatalogKind? super.argument,
  }) : super(
         retry: null,
         name: r'myListTitlesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$myListTitlesHash();

  @override
  String toString() {
    return r'myListTitlesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<RowTitle>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<RowTitle>> create(Ref ref) {
    final argument = this.argument as CatalogKind?;
    return myListTitles(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MyListTitlesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$myListTitlesHash() => r'3d2a149927bc434ba2481ca5ca00ab83ee61ad47';

/// The works of « Ma liste », of [kind] when given, the last added first.

final class MyListTitlesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<RowTitle>>, CatalogKind?> {
  MyListTitlesFamily._()
    : super(
        retry: null,
        name: r'myListTitlesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The works of « Ma liste », of [kind] when given, the last added first.

  MyListTitlesProvider call(CatalogKind? kind) =>
      MyListTitlesProvider._(argument: kind, from: this);

  @override
  String toString() => r'myListTitlesProvider';
}

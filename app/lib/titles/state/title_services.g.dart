// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'title_services.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the pages of the movies and the series show, through the cache.

@ProviderFor(titlePages)
final titlePagesProvider = TitlePagesProvider._();

/// What the pages of the movies and the series show, through the cache.

final class TitlePagesProvider
    extends
        $FunctionalProvider<
          AsyncValue<TitlePages>,
          TitlePages,
          FutureOr<TitlePages>
        >
    with $FutureModifier<TitlePages>, $FutureProvider<TitlePages> {
  /// What the pages of the movies and the series show, through the cache.
  TitlePagesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'titlePagesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$titlePagesHash();

  @$internal
  @override
  $FutureProviderElement<TitlePages> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<TitlePages> create(Ref ref) {
    return titlePages(ref);
  }
}

String _$titlePagesHash() => r'97596e4b3aeb976af64de9dac4f2394cb82d23ec';

/// The ratings of IMDb and of the press, through what the device keeps.

@ProviderFor(titleRatings)
final titleRatingsProvider = TitleRatingsProvider._();

/// The ratings of IMDb and of the press, through what the device keeps.

final class TitleRatingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<TitleRatings>,
          TitleRatings,
          FutureOr<TitleRatings>
        >
    with $FutureModifier<TitleRatings>, $FutureProvider<TitleRatings> {
  /// The ratings of IMDb and of the press, through what the device keeps.
  TitleRatingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'titleRatingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$titleRatingsHash();

  @$internal
  @override
  $FutureProviderElement<TitleRatings> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<TitleRatings> create(Ref ref) {
    return titleRatings(ref);
  }
}

String _$titleRatingsHash() => r'6892263ab0b7dadc7224c8f4f76543481ecbaaff';

/// The client of the source of the movies and the series: its pages and
/// what plays its videos. Null before a subscription is added.

@ProviderFor(titleClient)
final titleClientProvider = TitleClientProvider._();

/// The client of the source of the movies and the series: its pages and
/// what plays its videos. Null before a subscription is added.

final class TitleClientProvider
    extends
        $FunctionalProvider<
          AsyncValue<SubscriptionClient?>,
          SubscriptionClient?,
          FutureOr<SubscriptionClient?>
        >
    with
        $FutureModifier<SubscriptionClient?>,
        $FutureProvider<SubscriptionClient?> {
  /// The client of the source of the movies and the series: its pages and
  /// what plays its videos. Null before a subscription is added.
  TitleClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'titleClientProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$titleClientHash();

  @$internal
  @override
  $FutureProviderElement<SubscriptionClient?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SubscriptionClient?> create(Ref ref) {
    return titleClient(ref);
  }
}

String _$titleClientHash() => r'313e0520a592deb2f694aefc08ec019fb54a38e7';

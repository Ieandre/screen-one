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

String _$titlePagesHash() => r'5be6e0ef4631fa21cbd9c3f6cd1fcc8e5d0b6f7a';

/// The client of the source of the movies and the series: its pages and
/// the addresses of its videos. Null before a subscription is added.

@ProviderFor(titleClient)
final titleClientProvider = TitleClientProvider._();

/// The client of the source of the movies and the series: its pages and
/// the addresses of its videos. Null before a subscription is added.

final class TitleClientProvider
    extends
        $FunctionalProvider<
          AsyncValue<XtreamClient?>,
          XtreamClient?,
          FutureOr<XtreamClient?>
        >
    with $FutureModifier<XtreamClient?>, $FutureProvider<XtreamClient?> {
  /// The client of the source of the movies and the series: its pages and
  /// the addresses of its videos. Null before a subscription is added.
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
  $FutureProviderElement<XtreamClient?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<XtreamClient?> create(Ref ref) {
    return titleClient(ref);
  }
}

String _$titleClientHash() => r'19a7a8f68f076b9b686ca6d6b3a986ad13f8cc9e';

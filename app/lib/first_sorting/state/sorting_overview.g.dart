// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sorting_overview.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the sorting did with the list of the subscription kept, once its
/// channels are sorted: null until then, or without an Xtream
/// subscription.

@ProviderFor(sortingOverview)
final sortingOverviewProvider = SortingOverviewProvider._();

/// What the sorting did with the list of the subscription kept, once its
/// channels are sorted: null until then, or without an Xtream
/// subscription.

final class SortingOverviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<SortingOverview?>,
          SortingOverview?,
          FutureOr<SortingOverview?>
        >
    with $FutureModifier<SortingOverview?>, $FutureProvider<SortingOverview?> {
  /// What the sorting did with the list of the subscription kept, once its
  /// channels are sorted: null until then, or without an Xtream
  /// subscription.
  SortingOverviewProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sortingOverviewProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sortingOverviewHash();

  @$internal
  @override
  $FutureProviderElement<SortingOverview?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SortingOverview?> create(Ref ref) {
    return sortingOverview(ref);
  }
}

String _$sortingOverviewHash() => r'e33b2c47b5c7c7a2090330ede837ce0ce5670d5b';

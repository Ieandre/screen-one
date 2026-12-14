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

String _$sortingOverviewHash() => r'4136f36eb318c16e48bf8ea46417eb72169785f5';

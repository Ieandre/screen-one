// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_session.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The search of what the device holds, on an isolate of its own, started
/// the first time the search is shown.

@ProviderFor(searchBackend)
final searchBackendProvider = SearchBackendProvider._();

/// The search of what the device holds, on an isolate of its own, started
/// the first time the search is shown.

final class SearchBackendProvider
    extends
        $FunctionalProvider<
          AsyncValue<SearchBackend>,
          SearchBackend,
          FutureOr<SearchBackend>
        >
    with $FutureModifier<SearchBackend>, $FutureProvider<SearchBackend> {
  /// The search of what the device holds, on an isolate of its own, started
  /// the first time the search is shown.
  SearchBackendProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchBackendProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchBackendHash();

  @$internal
  @override
  $FutureProviderElement<SearchBackend> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SearchBackend> create(Ref ref) {
    return searchBackend(ref);
  }
}

String _$searchBackendHash() => r'6ad38281f0d83c4ea9c0bae35a7e35b196703db0';

/// The search of the actors and directors.

@ProviderFor(peopleSearch)
final peopleSearchProvider = PeopleSearchProvider._();

/// The search of the actors and directors.

final class PeopleSearchProvider
    extends
        $FunctionalProvider<
          AsyncValue<PeopleSearch>,
          PeopleSearch,
          FutureOr<PeopleSearch>
        >
    with $FutureModifier<PeopleSearch>, $FutureProvider<PeopleSearch> {
  /// The search of the actors and directors.
  PeopleSearchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'peopleSearchProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$peopleSearchHash();

  @$internal
  @override
  $FutureProviderElement<PeopleSearch> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PeopleSearch> create(Ref ref) {
    return peopleSearch(ref);
  }
}

String _$peopleSearchHash() => r'815cc9100bcb535780ff0d5c49ae6af5e29fe298';

/// « Recherches récentes », the last first.

@ProviderFor(recentSearches)
final recentSearchesProvider = RecentSearchesProvider._();

/// « Recherches récentes », the last first.

final class RecentSearchesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RecentSearch>>,
          List<RecentSearch>,
          FutureOr<List<RecentSearch>>
        >
    with
        $FutureModifier<List<RecentSearch>>,
        $FutureProvider<List<RecentSearch>> {
  /// « Recherches récentes », the last first.
  RecentSearchesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentSearchesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentSearchesHash();

  @$internal
  @override
  $FutureProviderElement<List<RecentSearch>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<RecentSearch>> create(Ref ref) {
    return recentSearches(ref);
  }
}

String _$recentSearchesHash() => r'ea248f0856926b524663082a50979b1877da31b0';

/// « Tendances », before anything is typed: the trends of the week that
/// the catalog holds, a movie then a series.

@ProviderFor(searchTrends)
final searchTrendsProvider = SearchTrendsProvider._();

/// « Tendances », before anything is typed: the trends of the week that
/// the catalog holds, a movie then a series.

final class SearchTrendsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RowTitle>>,
          List<RowTitle>,
          FutureOr<List<RowTitle>>
        >
    with $FutureModifier<List<RowTitle>>, $FutureProvider<List<RowTitle>> {
  /// « Tendances », before anything is typed: the trends of the week that
  /// the catalog holds, a movie then a series.
  SearchTrendsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchTrendsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchTrendsHash();

  @$internal
  @override
  $FutureProviderElement<List<RowTitle>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<RowTitle>> create(Ref ref) {
    return searchTrends(ref);
  }
}

String _$searchTrendsHash() => r'effba89bc75931e29e3286203cfa3bdf162ff39c';

/// Where the search was opened from. From the TV guide, it starts over, the
/// live channels come before the films and series, and Back goes back to the
/// guide.

@ProviderFor(SearchOpening)
final searchOpeningProvider = SearchOpeningProvider._();

/// Where the search was opened from. From the TV guide, it starts over, the
/// live channels come before the films and series, and Back goes back to the
/// guide.
final class SearchOpeningProvider
    extends $NotifierProvider<SearchOpening, SearchOpened> {
  /// Where the search was opened from. From the TV guide, it starts over, the
  /// live channels come before the films and series, and Back goes back to the
  /// guide.
  SearchOpeningProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchOpeningProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchOpeningHash();

  @$internal
  @override
  SearchOpening create() => SearchOpening();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SearchOpened value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SearchOpened>(value),
    );
  }
}

String _$searchOpeningHash() => r'deaca5d8e1f32f2e8930dcacaf2d3c0576c046a5';

/// Where the search was opened from. From the TV guide, it starts over, the
/// live channels come before the films and series, and Back goes back to the
/// guide.

abstract class _$SearchOpening extends $Notifier<SearchOpened> {
  SearchOpened build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SearchOpened, SearchOpened>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SearchOpened, SearchOpened>,
              SearchOpened,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The search, while the app runs: what was typed, and what it found.
///
/// The device is searched at each letter; the people, on the metadata
/// source, once typing pauses. A search overtaken by a later one is
/// dropped.

@ProviderFor(SearchSession)
final searchSessionProvider = SearchSessionProvider._();

/// The search, while the app runs: what was typed, and what it found.
///
/// The device is searched at each letter; the people, on the metadata
/// source, once typing pauses. A search overtaken by a later one is
/// dropped.
final class SearchSessionProvider
    extends $NotifierProvider<SearchSession, SearchResults> {
  /// The search, while the app runs: what was typed, and what it found.
  ///
  /// The device is searched at each letter; the people, on the metadata
  /// source, once typing pauses. A search overtaken by a later one is
  /// dropped.
  SearchSessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchSessionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchSessionHash();

  @$internal
  @override
  SearchSession create() => SearchSession();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SearchResults value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SearchResults>(value),
    );
  }
}

String _$searchSessionHash() => r'9c0811b8e920ba9db914d339959c059a5dc1e9af';

/// The search, while the app runs: what was typed, and what it found.
///
/// The device is searched at each letter; the people, on the metadata
/// source, once typing pauses. A search overtaken by a later one is
/// dropped.

abstract class _$SearchSession extends $Notifier<SearchResults> {
  SearchResults build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SearchResults, SearchResults>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SearchResults, SearchResults>,
              SearchResults,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

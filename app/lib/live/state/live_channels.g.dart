// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_channels.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The subscription whose channels the screens show; null without one.

@ProviderFor(liveSource)
final liveSourceProvider = LiveSourceProvider._();

/// The subscription whose channels the screens show; null without one.

final class LiveSourceProvider
    extends
        $FunctionalProvider<
          AsyncValue<XtreamSource?>,
          XtreamSource?,
          FutureOr<XtreamSource?>
        >
    with $FutureModifier<XtreamSource?>, $FutureProvider<XtreamSource?> {
  /// The subscription whose channels the screens show; null without one.
  LiveSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveSourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveSourceHash();

  @$internal
  @override
  $FutureProviderElement<XtreamSource?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<XtreamSource?> create(Ref ref) {
    return liveSource(ref);
  }
}

String _$liveSourceHash() => r'7473dc5760839a67a8066c80b89a8fadbf3b5653';

/// The countries and regions the viewer shows: a channel of another one
/// is foreign, and the banner says its country. Before a choice, the
/// country of the device and International.

@ProviderFor(liveCountries)
final liveCountriesProvider = LiveCountriesProvider._();

/// The countries and regions the viewer shows: a channel of another one
/// is foreign, and the banner says its country. Before a choice, the
/// country of the device and International.

final class LiveCountriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          FutureOr<Set<String>>
        >
    with $FutureModifier<Set<String>>, $FutureProvider<Set<String>> {
  /// The countries and regions the viewer shows: a channel of another one
  /// is foreign, and the banner says its country. Before a choice, the
  /// country of the device and International.
  LiveCountriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveCountriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveCountriesHash();

  @$internal
  @override
  $FutureProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Set<String>> create(Ref ref) {
    return liveCountries(ref);
  }
}

String _$liveCountriesHash() => r'46f12ff82427237f69bf000b68e405786307cdd6';

/// The channels of each country and region of the subscription, adult
/// channels left out.

@ProviderFor(liveCountryCounts)
final liveCountryCountsProvider = LiveCountryCountsProvider._();

/// The channels of each country and region of the subscription, adult
/// channels left out.

final class LiveCountryCountsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, int>>,
          Map<String, int>,
          FutureOr<Map<String, int>>
        >
    with $FutureModifier<Map<String, int>>, $FutureProvider<Map<String, int>> {
  /// The channels of each country and region of the subscription, adult
  /// channels left out.
  LiveCountryCountsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveCountryCountsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveCountryCountsHash();

  @$internal
  @override
  $FutureProviderElement<Map<String, int>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, int>> create(Ref ref) {
    return liveCountryCounts(ref);
  }
}

String _$liveCountryCountsHash() => r'e60ab25574aea01be60222ee716b69f88e7d1f36';

/// The countries the viewer shows that the subscription has, in the order
/// of the first sorting: the suggested ones first, then those with the
/// most channels.

@ProviderFor(shownCountries)
final shownCountriesProvider = ShownCountriesProvider._();

/// The countries the viewer shows that the subscription has, in the order
/// of the first sorting: the suggested ones first, then those with the
/// most channels.

final class ShownCountriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  /// The countries the viewer shows that the subscription has, in the order
  /// of the first sorting: the suggested ones first, then those with the
  /// most channels.
  ShownCountriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shownCountriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shownCountriesHash();

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    return shownCountries(ref);
  }
}

String _$shownCountriesHash() => r'2c8813d2133adc530f362ef4cec8510c5849b524';

/// The country the guide visits, if any (`GuideTV.dc.html`): the genres
/// and the provider's lists show only its channels until the visit ends.
/// Nothing is kept: the countries shown stay as they are.

@ProviderFor(CountryVisit)
final countryVisitProvider = CountryVisitProvider._();

/// The country the guide visits, if any (`GuideTV.dc.html`): the genres
/// and the provider's lists show only its channels until the visit ends.
/// Nothing is kept: the countries shown stay as they are.
final class CountryVisitProvider
    extends $NotifierProvider<CountryVisit, String?> {
  /// The country the guide visits, if any (`GuideTV.dc.html`): the genres
  /// and the provider's lists show only its channels until the visit ends.
  /// Nothing is kept: the countries shown stay as they are.
  CountryVisitProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'countryVisitProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$countryVisitHash();

  @$internal
  @override
  CountryVisit create() => CountryVisit();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$countryVisitHash() => r'ea883db13054b4960d57fbf90b7234b46055bd0a';

/// The country the guide visits, if any (`GuideTV.dc.html`): the genres
/// and the provider's lists show only its channels until the visit ends.
/// Nothing is kept: the countries shown stay as they are.

abstract class _$CountryVisit extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The countries whose channels the genres and the provider's lists hold:
/// the country visited, or those the viewer shows.

@ProviderFor(browsedCountries)
final browsedCountriesProvider = BrowsedCountriesProvider._();

/// The countries whose channels the genres and the provider's lists hold:
/// the country visited, or those the viewer shows.

final class BrowsedCountriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          FutureOr<Set<String>>
        >
    with $FutureModifier<Set<String>>, $FutureProvider<Set<String>> {
  /// The countries whose channels the genres and the provider's lists hold:
  /// the country visited, or those the viewer shows.
  BrowsedCountriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'browsedCountriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$browsedCountriesHash();

  @$internal
  @override
  $FutureProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Set<String>> create(Ref ref) {
    return browsedCountries(ref);
  }
}

String _$browsedCountriesHash() => r'5c8c3370126affa991fb29c5a17c263908ed579a';

/// The provider's lists that hold channels of the countries browsed, in
/// the provider's order.
///
/// A child's profile up to 10 has none: they mix every genre.

@ProviderFor(providerCategories)
final providerCategoriesProvider = ProviderCategoriesProvider._();

/// The provider's lists that hold channels of the countries browsed, in
/// the provider's order.
///
/// A child's profile up to 10 has none: they mix every genre.

final class ProviderCategoriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ProviderCategory>>,
          List<ProviderCategory>,
          FutureOr<List<ProviderCategory>>
        >
    with
        $FutureModifier<List<ProviderCategory>>,
        $FutureProvider<List<ProviderCategory>> {
  /// The provider's lists that hold channels of the countries browsed, in
  /// the provider's order.
  ///
  /// A child's profile up to 10 has none: they mix every genre.
  ProviderCategoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'providerCategoriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$providerCategoriesHash();

  @$internal
  @override
  $FutureProviderElement<List<ProviderCategory>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ProviderCategory>> create(Ref ref) {
    return providerCategories(ref);
  }
}

String _$providerCategoriesHash() =>
    r'f8eac2a738a164caa2079f6e430b38633441704d';

/// The number of each channel of « Mes chaînes », by the key of the
/// channel.

@ProviderFor(myNumbers)
final myNumbersProvider = MyNumbersProvider._();

/// The number of each channel of « Mes chaînes », by the key of the
/// channel.

final class MyNumbersProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, int>>,
          Map<String, int>,
          FutureOr<Map<String, int>>
        >
    with $FutureModifier<Map<String, int>>, $FutureProvider<Map<String, int>> {
  /// The number of each channel of « Mes chaînes », by the key of the
  /// channel.
  MyNumbersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myNumbersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myNumbersHash();

  @$internal
  @override
  $FutureProviderElement<Map<String, int>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, int>> create(Ref ref) {
    return myNumbers(ref);
  }
}

String _$myNumbersHash() => r'e1ea05e66bc515ec7a675c033a875b1d1110f631';

/// The channels of [genre] in the countries browsed, in the provider's
/// order.

@ProviderFor(genreChannels)
final genreChannelsProvider = GenreChannelsFamily._();

/// The channels of [genre] in the countries browsed, in the provider's
/// order.

final class GenreChannelsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SortedChannel>>,
          List<SortedChannel>,
          FutureOr<List<SortedChannel>>
        >
    with
        $FutureModifier<List<SortedChannel>>,
        $FutureProvider<List<SortedChannel>> {
  /// The channels of [genre] in the countries browsed, in the provider's
  /// order.
  GenreChannelsProvider._({
    required GenreChannelsFamily super.from,
    required ChannelGenre super.argument,
  }) : super(
         retry: null,
         name: r'genreChannelsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$genreChannelsHash();

  @override
  String toString() {
    return r'genreChannelsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<SortedChannel>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<SortedChannel>> create(Ref ref) {
    final argument = this.argument as ChannelGenre;
    return genreChannels(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GenreChannelsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$genreChannelsHash() => r'0079cf6f78f690955a22505f4411c989e2b818cb';

/// The channels of [genre] in the countries browsed, in the provider's
/// order.

final class GenreChannelsFamily extends $Family
    with
        $FunctionalFamilyOverride<FutureOr<List<SortedChannel>>, ChannelGenre> {
  GenreChannelsFamily._()
    : super(
        retry: null,
        name: r'genreChannelsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The channels of [genre] in the countries browsed, in the provider's
  /// order.

  GenreChannelsProvider call(ChannelGenre genre) =>
      GenreChannelsProvider._(argument: genre, from: this);

  @override
  String toString() => r'genreChannelsProvider';
}

/// The channels of [list], in its order: by number for « Mes chaînes »,
/// the last watched first for « Récentes », the provider's order for a
/// genre and a list of the provider. A channel the list keeps that the
/// source no longer has is left out, and those the profile watching does
/// not see.

@ProviderFor(liveChannels)
final liveChannelsProvider = LiveChannelsFamily._();

/// The channels of [list], in its order: by number for « Mes chaînes »,
/// the last watched first for « Récentes », the provider's order for a
/// genre and a list of the provider. A channel the list keeps that the
/// source no longer has is left out, and those the profile watching does
/// not see.

final class LiveChannelsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LiveChannel>>,
          List<LiveChannel>,
          FutureOr<List<LiveChannel>>
        >
    with
        $FutureModifier<List<LiveChannel>>,
        $FutureProvider<List<LiveChannel>> {
  /// The channels of [list], in its order: by number for « Mes chaînes »,
  /// the last watched first for « Récentes », the provider's order for a
  /// genre and a list of the provider. A channel the list keeps that the
  /// source no longer has is left out, and those the profile watching does
  /// not see.
  LiveChannelsProvider._({
    required LiveChannelsFamily super.from,
    required LiveList super.argument,
  }) : super(
         retry: null,
         name: r'liveChannelsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$liveChannelsHash();

  @override
  String toString() {
    return r'liveChannelsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<LiveChannel>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<LiveChannel>> create(Ref ref) {
    final argument = this.argument as LiveList;
    return liveChannels(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LiveChannelsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$liveChannelsHash() => r'ae74c4cff5279c5e4680a7f5c69fa6c9c4add95c';

/// The channels of [list], in its order: by number for « Mes chaînes »,
/// the last watched first for « Récentes », the provider's order for a
/// genre and a list of the provider. A channel the list keeps that the
/// source no longer has is left out, and those the profile watching does
/// not see.

final class LiveChannelsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<LiveChannel>>, LiveList> {
  LiveChannelsFamily._()
    : super(
        retry: null,
        name: r'liveChannelsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The channels of [list], in its order: by number for « Mes chaînes »,
  /// the last watched first for « Récentes », the provider's order for a
  /// genre and a list of the provider. A channel the list keeps that the
  /// source no longer has is left out, and those the profile watching does
  /// not see.

  LiveChannelsProvider call(LiveList list) =>
      LiveChannelsProvider._(argument: list, from: this);

  @override
  String toString() => r'liveChannelsProvider';
}

/// The channels of [list], before those the profile does not see are left
/// out (`liveChannels`).

@ProviderFor(_listedChannels)
final _listedChannelsProvider = _ListedChannelsFamily._();

/// The channels of [list], before those the profile does not see are left
/// out (`liveChannels`).

final class _ListedChannelsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LiveChannel>>,
          List<LiveChannel>,
          FutureOr<List<LiveChannel>>
        >
    with
        $FutureModifier<List<LiveChannel>>,
        $FutureProvider<List<LiveChannel>> {
  /// The channels of [list], before those the profile does not see are left
  /// out (`liveChannels`).
  _ListedChannelsProvider._({
    required _ListedChannelsFamily super.from,
    required LiveList super.argument,
  }) : super(
         retry: null,
         name: r'_listedChannelsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$_listedChannelsHash();

  @override
  String toString() {
    return r'_listedChannelsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<LiveChannel>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<LiveChannel>> create(Ref ref) {
    final argument = this.argument as LiveList;
    return _listedChannels(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is _ListedChannelsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$_listedChannelsHash() => r'7dc21c206e017b748ecc2829924fa23814facd9f';

/// The channels of [list], before those the profile does not see are left
/// out (`liveChannels`).

final class _ListedChannelsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<LiveChannel>>, LiveList> {
  _ListedChannelsFamily._()
    : super(
        retry: null,
        name: r'_listedChannelsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The channels of [list], before those the profile does not see are left
  /// out (`liveChannels`).

  _ListedChannelsProvider call(LiveList list) =>
      _ListedChannelsProvider._(argument: list, from: this);

  @override
  String toString() => r'_listedChannelsProvider';
}

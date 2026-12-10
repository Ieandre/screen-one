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

String _$liveSourceHash() => r'2db4e0e7934c4376b447c8be7db23c66a284f4a1';

/// The countries and regions the viewer shows: a channel of another one
/// is foreign, and the banner says its country.

@ProviderFor(liveCountries)
final liveCountriesProvider = LiveCountriesProvider._();

/// The countries and regions the viewer shows: a channel of another one
/// is foreign, and the banner says its country.

final class LiveCountriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          FutureOr<Set<String>>
        >
    with $FutureModifier<Set<String>>, $FutureProvider<Set<String>> {
  /// The countries and regions the viewer shows: a channel of another one
  /// is foreign, and the banner says its country.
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

String _$liveCountriesHash() => r'76e5a84777db7a533e739afabeb402998db1bc15';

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

/// The channels of [genre] in the countries shown, in the provider's
/// order.

@ProviderFor(genreChannels)
final genreChannelsProvider = GenreChannelsFamily._();

/// The channels of [genre] in the countries shown, in the provider's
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
  /// The channels of [genre] in the countries shown, in the provider's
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

String _$genreChannelsHash() => r'fd29541e048f57615dfdcfb8d9d867bad8a5c5b2';

/// The channels of [genre] in the countries shown, in the provider's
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

  /// The channels of [genre] in the countries shown, in the provider's
  /// order.

  GenreChannelsProvider call(ChannelGenre genre) =>
      GenreChannelsProvider._(argument: genre, from: this);

  @override
  String toString() => r'genreChannelsProvider';
}

/// The channels of [list], in its order: by number for « Mes chaînes »,
/// the last watched first for « Récentes », the provider's order for a
/// genre. A channel the list keeps that the source no longer has is left
/// out.

@ProviderFor(liveChannels)
final liveChannelsProvider = LiveChannelsFamily._();

/// The channels of [list], in its order: by number for « Mes chaînes »,
/// the last watched first for « Récentes », the provider's order for a
/// genre. A channel the list keeps that the source no longer has is left
/// out.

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
  /// genre. A channel the list keeps that the source no longer has is left
  /// out.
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

String _$liveChannelsHash() => r'6d09bda112e66ac39c7bd12bb1dd27fb9c82485d';

/// The channels of [list], in its order: by number for « Mes chaînes »,
/// the last watched first for « Récentes », the provider's order for a
/// genre. A channel the list keeps that the source no longer has is left
/// out.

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
  /// genre. A channel the list keeps that the source no longer has is left
  /// out.

  LiveChannelsProvider call(LiveList list) =>
      LiveChannelsProvider._(argument: list, from: this);

  @override
  String toString() => r'liveChannelsProvider';
}

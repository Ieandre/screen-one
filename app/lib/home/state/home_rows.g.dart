// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_rows.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The titles of the row [row] of the home, in the languages shown: those
/// of a row [dealtRow] deals, the row takes its own among them. Read again
/// after each import, and as the matching brings pictures.

@ProviderFor(homeRow)
final homeRowProvider = HomeRowFamily._();

/// The titles of the row [row] of the home, in the languages shown: those
/// of a row [dealtRow] deals, the row takes its own among them. Read again
/// after each import, and as the matching brings pictures.

final class HomeRowProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RowTitle>>,
          List<RowTitle>,
          FutureOr<List<RowTitle>>
        >
    with $FutureModifier<List<RowTitle>>, $FutureProvider<List<RowTitle>> {
  /// The titles of the row [row] of the home, in the languages shown: those
  /// of a row [dealtRow] deals, the row takes its own among them. Read again
  /// after each import, and as the matching brings pictures.
  HomeRowProvider._({
    required HomeRowFamily super.from,
    required HomeRow super.argument,
  }) : super(
         retry: null,
         name: r'homeRowProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$homeRowHash();

  @override
  String toString() {
    return r'homeRowProvider'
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
    final argument = this.argument as HomeRow;
    return homeRow(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is HomeRowProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$homeRowHash() => r'74c741e9ecd47bb83317b3dbdcc374c7759705f8';

/// The titles of the row [row] of the home, in the languages shown: those
/// of a row [dealtRow] deals, the row takes its own among them. Read again
/// after each import, and as the matching brings pictures.

final class HomeRowFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<RowTitle>>, HomeRow> {
  HomeRowFamily._()
    : super(
        retry: null,
        name: r'homeRowProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The titles of the row [row] of the home, in the languages shown: those
  /// of a row [dealtRow] deals, the row takes its own among them. Read again
  /// after each import, and as the matching brings pictures.

  HomeRowProvider call(HomeRow row) =>
      HomeRowProvider._(argument: row, from: this);

  @override
  String toString() => r'homeRowProvider';
}

/// The row « Parce que vous avez regardé… »: the titles of the catalog that
/// the metadata source recommends after the last work watched that has
/// [becauseLeast] of them at least, in its order and in the languages
/// shown, without the works watched lately. Null when none has.

@ProviderFor(homeBecause)
final homeBecauseProvider = HomeBecauseProvider._();

/// The row « Parce que vous avez regardé… »: the titles of the catalog that
/// the metadata source recommends after the last work watched that has
/// [becauseLeast] of them at least, in its order and in the languages
/// shown, without the works watched lately. Null when none has.

final class HomeBecauseProvider
    extends
        $FunctionalProvider<
          AsyncValue<HomeBecause?>,
          HomeBecause?,
          FutureOr<HomeBecause?>
        >
    with $FutureModifier<HomeBecause?>, $FutureProvider<HomeBecause?> {
  /// The row « Parce que vous avez regardé… »: the titles of the catalog that
  /// the metadata source recommends after the last work watched that has
  /// [becauseLeast] of them at least, in its order and in the languages
  /// shown, without the works watched lately. Null when none has.
  HomeBecauseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeBecauseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeBecauseHash();

  @$internal
  @override
  $FutureProviderElement<HomeBecause?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<HomeBecause?> create(Ref ref) {
    return homeBecause(ref);
  }
}

String _$homeBecauseHash() => r'8777b3eaa5b80a0dd2f1b92c4ce332558925e6db';

/// The theme of the day on the home ([homeThemes]): the first one, from
/// that of the day, with [themeLeast] titles at least. Null when none has.

@ProviderFor(homeTheme)
final homeThemeProvider = HomeThemeProvider._();

/// The theme of the day on the home ([homeThemes]): the first one, from
/// that of the day, with [themeLeast] titles at least. Null when none has.

final class HomeThemeProvider
    extends
        $FunctionalProvider<
          AsyncValue<HomeTheme?>,
          HomeTheme?,
          FutureOr<HomeTheme?>
        >
    with $FutureModifier<HomeTheme?>, $FutureProvider<HomeTheme?> {
  /// The theme of the day on the home ([homeThemes]): the first one, from
  /// that of the day, with [themeLeast] titles at least. Null when none has.
  HomeThemeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeThemeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeThemeHash();

  @$internal
  @override
  $FutureProviderElement<HomeTheme?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<HomeTheme?> create(Ref ref) {
    return homeTheme(ref);
  }
}

String _$homeThemeHash() => r'57527a5e2ea796e6eedd21399123373762a4a709';

/// « En direct »: the channels the profile watched lately, else those of
/// « Mes chaînes » by number; [catalogRowLength] at most.

@ProviderFor(homeChannels)
final homeChannelsProvider = HomeChannelsProvider._();

/// « En direct »: the channels the profile watched lately, else those of
/// « Mes chaînes » by number; [catalogRowLength] at most.

final class HomeChannelsProvider
    extends
        $FunctionalProvider<
          AsyncValue<HomeChannels>,
          HomeChannels,
          FutureOr<HomeChannels>
        >
    with $FutureModifier<HomeChannels>, $FutureProvider<HomeChannels> {
  /// « En direct »: the channels the profile watched lately, else those of
  /// « Mes chaînes » by number; [catalogRowLength] at most.
  HomeChannelsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeChannelsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeChannelsHash();

  @$internal
  @override
  $FutureProviderElement<HomeChannels> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<HomeChannels> create(Ref ref) {
    return homeChannels(ref);
  }
}

String _$homeChannelsHash() => r'e8537a586272302e77fc1182746f205fa4092a5e';

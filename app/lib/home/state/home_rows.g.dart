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

String _$homeRowHash() => r'8cfb07ff0399108cc847bdb3acb814855a308737';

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

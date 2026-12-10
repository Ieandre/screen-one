// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'guide_grid.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The programmes of [channel] from [from] to [until], in order, each
/// with its end; none when the guide has none.

@ProviderFor(guideRow)
final guideRowProvider = GuideRowFamily._();

/// The programmes of [channel] from [from] to [until], in order, each
/// with its end; none when the guide has none.

final class GuideRowProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TimedProgram>>,
          List<TimedProgram>,
          FutureOr<List<TimedProgram>>
        >
    with
        $FutureModifier<List<TimedProgram>>,
        $FutureProvider<List<TimedProgram>> {
  /// The programmes of [channel] from [from] to [until], in order, each
  /// with its end; none when the guide has none.
  GuideRowProvider._({
    required GuideRowFamily super.from,
    required (SortedChannel, DateTime, DateTime) super.argument,
  }) : super(
         retry: null,
         name: r'guideRowProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$guideRowHash();

  @override
  String toString() {
    return r'guideRowProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<TimedProgram>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<TimedProgram>> create(Ref ref) {
    final argument = this.argument as (SortedChannel, DateTime, DateTime);
    return guideRow(ref, argument.$1, argument.$2, argument.$3);
  }

  @override
  bool operator ==(Object other) {
    return other is GuideRowProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$guideRowHash() => r'29654d32758c736ad1897f1783d6f267b58cbc7e';

/// The programmes of [channel] from [from] to [until], in order, each
/// with its end; none when the guide has none.

final class GuideRowFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<TimedProgram>>,
          (SortedChannel, DateTime, DateTime)
        > {
  GuideRowFamily._()
    : super(
        retry: null,
        name: r'guideRowProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The programmes of [channel] from [from] to [until], in order, each
  /// with its end; none when the guide has none.

  GuideRowProvider call(SortedChannel channel, DateTime from, DateTime until) =>
      GuideRowProvider._(argument: (channel, from, until), from: this);

  @override
  String toString() => r'guideRowProvider';
}

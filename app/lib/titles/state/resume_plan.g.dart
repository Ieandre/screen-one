// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resume_plan.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What plays the work [work] of [kind] from where it was left, as the main
/// button of its page does, from another screen: a movie, or a series from
/// the episode that resumes. What was finished plays again from its start.
///
/// Null when it cannot be played from there: it left the catalog, or the
/// provider does not give its episodes. Its page says more.

@ProviderFor(resumePlan)
final resumePlanProvider = ResumePlanFamily._();

/// What plays the work [work] of [kind] from where it was left, as the main
/// button of its page does, from another screen: a movie, or a series from
/// the episode that resumes. What was finished plays again from its start.
///
/// Null when it cannot be played from there: it left the catalog, or the
/// provider does not give its episodes. Its page says more.

final class ResumePlanProvider
    extends
        $FunctionalProvider<
          AsyncValue<PlaybackPlan?>,
          PlaybackPlan?,
          FutureOr<PlaybackPlan?>
        >
    with $FutureModifier<PlaybackPlan?>, $FutureProvider<PlaybackPlan?> {
  /// What plays the work [work] of [kind] from where it was left, as the main
  /// button of its page does, from another screen: a movie, or a series from
  /// the episode that resumes. What was finished plays again from its start.
  ///
  /// Null when it cannot be played from there: it left the catalog, or the
  /// provider does not give its episodes. Its page says more.
  ResumePlanProvider._({
    required ResumePlanFamily super.from,
    required (CatalogKind, WorkKey) super.argument,
  }) : super(
         retry: null,
         name: r'resumePlanProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$resumePlanHash();

  @override
  String toString() {
    return r'resumePlanProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<PlaybackPlan?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PlaybackPlan?> create(Ref ref) {
    final argument = this.argument as (CatalogKind, WorkKey);
    return resumePlan(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is ResumePlanProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$resumePlanHash() => r'4fb91f19f6e497f4e7a9d9f0f5677362e65ecc54';

/// What plays the work [work] of [kind] from where it was left, as the main
/// button of its page does, from another screen: a movie, or a series from
/// the episode that resumes. What was finished plays again from its start.
///
/// Null when it cannot be played from there: it left the catalog, or the
/// provider does not give its episodes. Its page says more.

final class ResumePlanFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<PlaybackPlan?>,
          (CatalogKind, WorkKey)
        > {
  ResumePlanFamily._()
    : super(
        retry: null,
        name: r'resumePlanProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What plays the work [work] of [kind] from where it was left, as the main
  /// button of its page does, from another screen: a movie, or a series from
  /// the episode that resumes. What was finished plays again from its start.
  ///
  /// Null when it cannot be played from there: it left the catalog, or the
  /// provider does not give its episodes. Its page says more.

  ResumePlanProvider call(CatalogKind kind, WorkKey work) =>
      ResumePlanProvider._(argument: (kind, work), from: this);

  @override
  String toString() => r'resumePlanProvider';
}

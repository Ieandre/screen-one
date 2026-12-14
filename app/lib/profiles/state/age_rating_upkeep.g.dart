// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'age_rating_upkeep.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Keeps the age ratings of the titles while the app runs, as long as the
/// device has a child's profile: the titles matched with the metadata
/// source, the most popular first, a few each second. A child's profile
/// sees only the titles rated for its age (DECISIONS.md, point 8).

@ProviderFor(AgeRatingUpkeep)
final ageRatingUpkeepProvider = AgeRatingUpkeepProvider._();

/// Keeps the age ratings of the titles while the app runs, as long as the
/// device has a child's profile: the titles matched with the metadata
/// source, the most popular first, a few each second. A child's profile
/// sees only the titles rated for its age (DECISIONS.md, point 8).
final class AgeRatingUpkeepProvider
    extends $NotifierProvider<AgeRatingUpkeep, bool> {
  /// Keeps the age ratings of the titles while the app runs, as long as the
  /// device has a child's profile: the titles matched with the metadata
  /// source, the most popular first, a few each second. A child's profile
  /// sees only the titles rated for its age (DECISIONS.md, point 8).
  AgeRatingUpkeepProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ageRatingUpkeepProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ageRatingUpkeepHash();

  @$internal
  @override
  AgeRatingUpkeep create() => AgeRatingUpkeep();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$ageRatingUpkeepHash() => r'92b6f6b1ec90b69be71e66081ba55eba7f49d662';

/// Keeps the age ratings of the titles while the app runs, as long as the
/// device has a child's profile: the titles matched with the metadata
/// source, the most popular first, a few each second. A child's profile
/// sees only the titles rated for its age (DECISIONS.md, point 8).

abstract class _$AgeRatingUpkeep extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

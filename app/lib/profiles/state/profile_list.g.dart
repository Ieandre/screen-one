// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_list.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The profiles of the device, the first created first.

@ProviderFor(ProfileList)
final profileListProvider = ProfileListProvider._();

/// The profiles of the device, the first created first.
final class ProfileListProvider
    extends $AsyncNotifierProvider<ProfileList, List<Profile>> {
  /// The profiles of the device, the first created first.
  ProfileListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profileListProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profileListHash();

  @$internal
  @override
  ProfileList create() => ProfileList();
}

String _$profileListHash() => r'2355c41ff20f527674a7d739c234c468d67f2980';

/// The profiles of the device, the first created first.

abstract class _$ProfileList extends $AsyncNotifier<List<Profile>> {
  FutureOr<List<Profile>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Profile>>, List<Profile>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Profile>>, List<Profile>>,
              AsyncValue<List<Profile>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The profile watching (`watchingOf`); null before the first one is
/// made.

@ProviderFor(currentProfile)
final currentProfileProvider = CurrentProfileProvider._();

/// The profile watching (`watchingOf`); null before the first one is
/// made.

final class CurrentProfileProvider
    extends
        $FunctionalProvider<AsyncValue<Profile?>, Profile?, FutureOr<Profile?>>
    with $FutureModifier<Profile?>, $FutureProvider<Profile?> {
  /// The profile watching (`watchingOf`); null before the first one is
  /// made.
  CurrentProfileProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentProfileProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentProfileHash();

  @$internal
  @override
  $FutureProviderElement<Profile?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Profile?> create(Ref ref) {
    return currentProfile(ref);
  }
}

String _$currentProfileHash() => r'f903b6b7bedd9918b7460e0efab187e699265b21';

/// The id of the profile watching, under which what each profile keeps is
/// kept: its progress, « Ma liste », its choices and « Récentes ».
///
/// The app makes the first profile before any of it is kept: « Plus tard »
/// at the first launch, or the opening of the app when there is none
/// (`startScreen`). Throws a [StateError] before.

@ProviderFor(currentProfileId)
final currentProfileIdProvider = CurrentProfileIdProvider._();

/// The id of the profile watching, under which what each profile keeps is
/// kept: its progress, « Ma liste », its choices and « Récentes ».
///
/// The app makes the first profile before any of it is kept: « Plus tard »
/// at the first launch, or the opening of the app when there is none
/// (`startScreen`). Throws a [StateError] before.

final class CurrentProfileIdProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProfileId>,
          ProfileId,
          FutureOr<ProfileId>
        >
    with $FutureModifier<ProfileId>, $FutureProvider<ProfileId> {
  /// The id of the profile watching, under which what each profile keeps is
  /// kept: its progress, « Ma liste », its choices and « Récentes ».
  ///
  /// The app makes the first profile before any of it is kept: « Plus tard »
  /// at the first launch, or the opening of the app when there is none
  /// (`startScreen`). Throws a [StateError] before.
  CurrentProfileIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentProfileIdProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentProfileIdHash();

  @$internal
  @override
  $FutureProviderElement<ProfileId> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<ProfileId> create(Ref ref) {
    return currentProfileId(ref);
  }
}

String _$currentProfileIdHash() => r'8d2bb9e853fb256702b769d7b7884ebf4352409a';

/// The age limit of the profile watching: [KidLimit.none] for a grown-up's.

@ProviderFor(currentKidLimit)
final currentKidLimitProvider = CurrentKidLimitProvider._();

/// The age limit of the profile watching: [KidLimit.none] for a grown-up's.

final class CurrentKidLimitProvider
    extends
        $FunctionalProvider<AsyncValue<KidLimit>, KidLimit, FutureOr<KidLimit>>
    with $FutureModifier<KidLimit>, $FutureProvider<KidLimit> {
  /// The age limit of the profile watching: [KidLimit.none] for a grown-up's.
  CurrentKidLimitProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentKidLimitProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentKidLimitHash();

  @$internal
  @override
  $FutureProviderElement<KidLimit> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<KidLimit> create(Ref ref) {
    return currentKidLimit(ref);
  }
}

String _$currentKidLimitHash() => r'90f1d719a242929c90529721516261af1dd7ee77';

/// The titles the profile watching may see: those rated for its age in
/// the country of the ratings, for a child's profile; null for a
/// grown-up's, who sees them all (DECISIONS.md, point 8).

@ProviderFor(ageLimit)
final ageLimitProvider = AgeLimitProvider._();

/// The titles the profile watching may see: those rated for its age in
/// the country of the ratings, for a child's profile; null for a
/// grown-up's, who sees them all (DECISIONS.md, point 8).

final class AgeLimitProvider
    extends
        $FunctionalProvider<
          AsyncValue<AgeLimit?>,
          AgeLimit?,
          FutureOr<AgeLimit?>
        >
    with $FutureModifier<AgeLimit?>, $FutureProvider<AgeLimit?> {
  /// The titles the profile watching may see: those rated for its age in
  /// the country of the ratings, for a child's profile; null for a
  /// grown-up's, who sees them all (DECISIONS.md, point 8).
  AgeLimitProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ageLimitProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ageLimitHash();

  @$internal
  @override
  $FutureProviderElement<AgeLimit?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<AgeLimit?> create(Ref ref) {
    return ageLimit(ref);
  }
}

String _$ageLimitHash() => r'83e331e7f2f0887758052b3672e9bcbd6f5c848b';

/// Where the parental code is kept, encrypted. Tests keep it in memory.

@ProviderFor(parentalVault)
final parentalVaultProvider = ParentalVaultProvider._();

/// Where the parental code is kept, encrypted. Tests keep it in memory.

final class ParentalVaultProvider
    extends $FunctionalProvider<ParentalVault, ParentalVault, ParentalVault>
    with $Provider<ParentalVault> {
  /// Where the parental code is kept, encrypted. Tests keep it in memory.
  ParentalVaultProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'parentalVaultProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$parentalVaultHash();

  @$internal
  @override
  $ProviderElement<ParentalVault> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ParentalVault create(Ref ref) {
    return parentalVault(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ParentalVault value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ParentalVault>(value),
    );
  }
}

String _$parentalVaultHash() => r'47fdd31cf8b9a0e212128c0b5d63af997429ca49';

/// The parental code: whether one was made. One code for the whole device.

@ProviderFor(ParentalCode)
final parentalCodeProvider = ParentalCodeProvider._();

/// The parental code: whether one was made. One code for the whole device.
final class ParentalCodeProvider
    extends $AsyncNotifierProvider<ParentalCode, bool> {
  /// The parental code: whether one was made. One code for the whole device.
  ParentalCodeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'parentalCodeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$parentalCodeHash();

  @$internal
  @override
  ParentalCode create() => ParentalCode();
}

String _$parentalCodeHash() => r'5b74d121dc6a7b380be2253b0ae25ca23ae9a53b';

/// The parental code: whether one was made. One code for the whole device.

abstract class _$ParentalCode extends $AsyncNotifier<bool> {
  FutureOr<bool> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether the contents for adults show, but on a child's profile: hidden
/// until the parental code shows them.

@ProviderFor(AdultContent)
final adultContentProvider = AdultContentProvider._();

/// Whether the contents for adults show, but on a child's profile: hidden
/// until the parental code shows them.
final class AdultContentProvider
    extends $AsyncNotifierProvider<AdultContent, bool> {
  /// Whether the contents for adults show, but on a child's profile: hidden
  /// until the parental code shows them.
  AdultContentProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adultContentProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adultContentHash();

  @$internal
  @override
  AdultContent create() => AdultContent();
}

String _$adultContentHash() => r'18f3fa2a8b144dfbdc3060a8a6747e68e235ae32';

/// Whether the contents for adults show, but on a child's profile: hidden
/// until the parental code shows them.

abstract class _$AdultContent extends $AsyncNotifier<bool> {
  FutureOr<bool> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The live channels the profile watching sees: a child's profile never
/// sees those for adults, and up to 10 only those of Jeunesse.

@ProviderFor(channelAccess)
final channelAccessProvider = ChannelAccessProvider._();

/// The live channels the profile watching sees: a child's profile never
/// sees those for adults, and up to 10 only those of Jeunesse.

final class ChannelAccessProvider
    extends
        $FunctionalProvider<
          AsyncValue<ChannelAccess>,
          ChannelAccess,
          FutureOr<ChannelAccess>
        >
    with $FutureModifier<ChannelAccess>, $FutureProvider<ChannelAccess> {
  /// The live channels the profile watching sees: a child's profile never
  /// sees those for adults, and up to 10 only those of Jeunesse.
  ChannelAccessProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'channelAccessProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$channelAccessHash();

  @$internal
  @override
  $FutureProviderElement<ChannelAccess> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ChannelAccess> create(Ref ref) {
    return channelAccess(ref);
  }
}

String _$channelAccessHash() => r'c50cf2ba0e981373a4f9dd7ff787d7c0654247c4';

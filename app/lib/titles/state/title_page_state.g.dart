// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'title_page_state.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The work [work] of [kind], with what was kept of its metadata; null when
/// it left the catalog, before a subscription is added, or when it is not
/// rated for the age of a child's profile.

@ProviderFor(titleWork)
final titleWorkProvider = TitleWorkFamily._();

/// The work [work] of [kind], with what was kept of its metadata; null when
/// it left the catalog, before a subscription is added, or when it is not
/// rated for the age of a child's profile.

final class TitleWorkProvider
    extends
        $FunctionalProvider<
          AsyncValue<CatalogTitle?>,
          CatalogTitle?,
          FutureOr<CatalogTitle?>
        >
    with $FutureModifier<CatalogTitle?>, $FutureProvider<CatalogTitle?> {
  /// The work [work] of [kind], with what was kept of its metadata; null when
  /// it left the catalog, before a subscription is added, or when it is not
  /// rated for the age of a child's profile.
  TitleWorkProvider._({
    required TitleWorkFamily super.from,
    required (CatalogKind, WorkKey) super.argument,
  }) : super(
         retry: null,
         name: r'titleWorkProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$titleWorkHash();

  @override
  String toString() {
    return r'titleWorkProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<CatalogTitle?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<CatalogTitle?> create(Ref ref) {
    final argument = this.argument as (CatalogKind, WorkKey);
    return titleWork(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is TitleWorkProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$titleWorkHash() => r'32c00440217e5ec9151e409ce8c41adc3b1c56f3';

/// The work [work] of [kind], with what was kept of its metadata; null when
/// it left the catalog, before a subscription is added, or when it is not
/// rated for the age of a child's profile.

final class TitleWorkFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<CatalogTitle?>,
          (CatalogKind, WorkKey)
        > {
  TitleWorkFamily._()
    : super(
        retry: null,
        name: r'titleWorkProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The work [work] of [kind], with what was kept of its metadata; null when
  /// it left the catalog, before a subscription is added, or when it is not
  /// rated for the age of a child's profile.

  TitleWorkProvider call(CatalogKind kind, WorkKey work) =>
      TitleWorkProvider._(argument: (kind, work), from: this);

  @override
  String toString() => r'titleWorkProvider';
}

/// The version of the work [work] chosen by the user, by its provider
/// identifier; null when none was chosen.

@ProviderFor(TitleVersion)
final titleVersionProvider = TitleVersionFamily._();

/// The version of the work [work] chosen by the user, by its provider
/// identifier; null when none was chosen.
final class TitleVersionProvider
    extends $AsyncNotifierProvider<TitleVersion, int?> {
  /// The version of the work [work] chosen by the user, by its provider
  /// identifier; null when none was chosen.
  TitleVersionProvider._({
    required TitleVersionFamily super.from,
    required (CatalogKind, WorkKey) super.argument,
  }) : super(
         retry: null,
         name: r'titleVersionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$titleVersionHash();

  @override
  String toString() {
    return r'titleVersionProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  TitleVersion create() => TitleVersion();

  @override
  bool operator ==(Object other) {
    return other is TitleVersionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$titleVersionHash() => r'ed84cd95438640912419df34e7c3d4a01d19117c';

/// The version of the work [work] chosen by the user, by its provider
/// identifier; null when none was chosen.

final class TitleVersionFamily extends $Family
    with
        $ClassFamilyOverride<
          TitleVersion,
          AsyncValue<int?>,
          int?,
          FutureOr<int?>,
          (CatalogKind, WorkKey)
        > {
  TitleVersionFamily._()
    : super(
        retry: null,
        name: r'titleVersionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The version of the work [work] chosen by the user, by its provider
  /// identifier; null when none was chosen.

  TitleVersionProvider call(CatalogKind kind, WorkKey work) =>
      TitleVersionProvider._(argument: (kind, work), from: this);

  @override
  String toString() => r'titleVersionProvider';
}

/// The version of the work [work] chosen by the user, by its provider
/// identifier; null when none was chosen.

abstract class _$TitleVersion extends $AsyncNotifier<int?> {
  late final _$args = ref.$arg as (CatalogKind, WorkKey);
  CatalogKind get kind => _$args.$1;
  WorkKey get work => _$args.$2;

  FutureOr<int?> build(CatalogKind kind, WorkKey work);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<int?>, int?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<int?>, int?>,
              AsyncValue<int?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}

/// The version of the work [work] shown and played: the one chosen, else
/// the one recommended in the language of the interface. Null until the
/// work and the choice kept are read.

@ProviderFor(titleShownVersion)
final titleShownVersionProvider = TitleShownVersionFamily._();

/// The version of the work [work] shown and played: the one chosen, else
/// the one recommended in the language of the interface. Null until the
/// work and the choice kept are read.

final class TitleShownVersionProvider
    extends $FunctionalProvider<WorkVersion?, WorkVersion?, WorkVersion?>
    with $Provider<WorkVersion?> {
  /// The version of the work [work] shown and played: the one chosen, else
  /// the one recommended in the language of the interface. Null until the
  /// work and the choice kept are read.
  TitleShownVersionProvider._({
    required TitleShownVersionFamily super.from,
    required (CatalogKind, WorkKey) super.argument,
  }) : super(
         retry: null,
         name: r'titleShownVersionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$titleShownVersionHash();

  @override
  String toString() {
    return r'titleShownVersionProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<WorkVersion?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WorkVersion? create(Ref ref) {
    final argument = this.argument as (CatalogKind, WorkKey);
    return titleShownVersion(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkVersion? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkVersion?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TitleShownVersionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$titleShownVersionHash() => r'06d47959417250d0aeef61b5ce488c3c26fcdfd4';

/// The version of the work [work] shown and played: the one chosen, else
/// the one recommended in the language of the interface. Null until the
/// work and the choice kept are read.

final class TitleShownVersionFamily extends $Family
    with $FunctionalFamilyOverride<WorkVersion?, (CatalogKind, WorkKey)> {
  TitleShownVersionFamily._()
    : super(
        retry: null,
        name: r'titleShownVersionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The version of the work [work] shown and played: the one chosen, else
  /// the one recommended in the language of the interface. Null until the
  /// work and the choice kept are read.

  TitleShownVersionProvider call(CatalogKind kind, WorkKey work) =>
      TitleShownVersionProvider._(argument: (kind, work), from: this);

  @override
  String toString() => r'titleShownVersionProvider';
}

/// The provider's page of the movie [streamId]: its details, its sound and
/// its picture. Null when the provider cannot give it: the page shows what
/// is known without it.

@ProviderFor(titleMovieInfo)
final titleMovieInfoProvider = TitleMovieInfoFamily._();

/// The provider's page of the movie [streamId]: its details, its sound and
/// its picture. Null when the provider cannot give it: the page shows what
/// is known without it.

final class TitleMovieInfoProvider
    extends
        $FunctionalProvider<
          AsyncValue<MovieInfo?>,
          MovieInfo?,
          FutureOr<MovieInfo?>
        >
    with $FutureModifier<MovieInfo?>, $FutureProvider<MovieInfo?> {
  /// The provider's page of the movie [streamId]: its details, its sound and
  /// its picture. Null when the provider cannot give it: the page shows what
  /// is known without it.
  TitleMovieInfoProvider._({
    required TitleMovieInfoFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'titleMovieInfoProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$titleMovieInfoHash();

  @override
  String toString() {
    return r'titleMovieInfoProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<MovieInfo?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<MovieInfo?> create(Ref ref) {
    final argument = this.argument as int;
    return titleMovieInfo(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TitleMovieInfoProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$titleMovieInfoHash() => r'8900cf0a5aaf78ab641e9ae3bfd5eddf79c91a4e';

/// The provider's page of the movie [streamId]: its details, its sound and
/// its picture. Null when the provider cannot give it: the page shows what
/// is known without it.

final class TitleMovieInfoFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<MovieInfo?>, int> {
  TitleMovieInfoFamily._()
    : super(
        retry: null,
        name: r'titleMovieInfoProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The provider's page of the movie [streamId]: its details, its sound and
  /// its picture. Null when the provider cannot give it: the page shows what
  /// is known without it.

  TitleMovieInfoProvider call(int streamId) =>
      TitleMovieInfoProvider._(argument: streamId, from: this);

  @override
  String toString() => r'titleMovieInfoProvider';
}

/// The provider's page of the series [seriesId]: its seasons and its
/// episodes. Null when the provider cannot give it.

@ProviderFor(titleSeriesInfo)
final titleSeriesInfoProvider = TitleSeriesInfoFamily._();

/// The provider's page of the series [seriesId]: its seasons and its
/// episodes. Null when the provider cannot give it.

final class TitleSeriesInfoProvider
    extends
        $FunctionalProvider<
          AsyncValue<SeriesInfo?>,
          SeriesInfo?,
          FutureOr<SeriesInfo?>
        >
    with $FutureModifier<SeriesInfo?>, $FutureProvider<SeriesInfo?> {
  /// The provider's page of the series [seriesId]: its seasons and its
  /// episodes. Null when the provider cannot give it.
  TitleSeriesInfoProvider._({
    required TitleSeriesInfoFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'titleSeriesInfoProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$titleSeriesInfoHash();

  @override
  String toString() {
    return r'titleSeriesInfoProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<SeriesInfo?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SeriesInfo?> create(Ref ref) {
    final argument = this.argument as int;
    return titleSeriesInfo(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TitleSeriesInfoProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$titleSeriesInfoHash() => r'bd7eb3ecc79803ee1d724c7a816ea786d025d979';

/// The provider's page of the series [seriesId]: its seasons and its
/// episodes. Null when the provider cannot give it.

final class TitleSeriesInfoFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<SeriesInfo?>, int> {
  TitleSeriesInfoFamily._()
    : super(
        retry: null,
        name: r'titleSeriesInfoProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The provider's page of the series [seriesId]: its seasons and its
  /// episodes. Null when the provider cannot give it.

  TitleSeriesInfoProvider call(int seriesId) =>
      TitleSeriesInfoProvider._(argument: seriesId, from: this);

  @override
  String toString() => r'titleSeriesInfoProvider';
}

/// The episodes of the version of the series [work] shown, in order; empty
/// until its page is read, or when the provider cannot give it.

@ProviderFor(titleEpisodes)
final titleEpisodesProvider = TitleEpisodesFamily._();

/// The episodes of the version of the series [work] shown, in order; empty
/// until its page is read, or when the provider cannot give it.

final class TitleEpisodesProvider
    extends
        $FunctionalProvider<
          List<ProviderEpisode>,
          List<ProviderEpisode>,
          List<ProviderEpisode>
        >
    with $Provider<List<ProviderEpisode>> {
  /// The episodes of the version of the series [work] shown, in order; empty
  /// until its page is read, or when the provider cannot give it.
  TitleEpisodesProvider._({
    required TitleEpisodesFamily super.from,
    required WorkKey super.argument,
  }) : super(
         retry: null,
         name: r'titleEpisodesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$titleEpisodesHash();

  @override
  String toString() {
    return r'titleEpisodesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<ProviderEpisode>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<ProviderEpisode> create(Ref ref) {
    final argument = this.argument as WorkKey;
    return titleEpisodes(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<ProviderEpisode> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<ProviderEpisode>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TitleEpisodesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$titleEpisodesHash() => r'98e9241d60c5761d2223a5675bc0f16ef963a0d6';

/// The episodes of the version of the series [work] shown, in order; empty
/// until its page is read, or when the provider cannot give it.

final class TitleEpisodesFamily extends $Family
    with $FunctionalFamilyOverride<List<ProviderEpisode>, WorkKey> {
  TitleEpisodesFamily._()
    : super(
        retry: null,
        name: r'titleEpisodesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The episodes of the version of the series [work] shown, in order; empty
  /// until its page is read, or when the provider cannot give it.

  TitleEpisodesProvider call(WorkKey work) =>
      TitleEpisodesProvider._(argument: work, from: this);

  @override
  String toString() => r'titleEpisodesProvider';
}

/// The identifier of the work [work] on the metadata source, when the page
/// can trust one:
/// - the one the user chose (« Corriger la fiche ») above all;
/// - else the one the provider's page gives: that of the movie, or that of
///   the series its first episode gives, once the metadata source confirms
///   it is the same work. It is kept as a match of the provider;
/// - else the one the matching kept, when it is sure enough. A work whose
///   turn has not come is matched at once.
///
/// A page may show several works, under the names the provider gives the
/// title: the identifier of a version, and a correction made while it is
/// shown, are about the work that holds it, which leaves the page when it
/// proves to be another title.
///
/// Null otherwise: the page shows the provider's information.

@ProviderFor(TitleMetadataId)
final titleMetadataIdProvider = TitleMetadataIdFamily._();

/// The identifier of the work [work] on the metadata source, when the page
/// can trust one:
/// - the one the user chose (« Corriger la fiche ») above all;
/// - else the one the provider's page gives: that of the movie, or that of
///   the series its first episode gives, once the metadata source confirms
///   it is the same work. It is kept as a match of the provider;
/// - else the one the matching kept, when it is sure enough. A work whose
///   turn has not come is matched at once.
///
/// A page may show several works, under the names the provider gives the
/// title: the identifier of a version, and a correction made while it is
/// shown, are about the work that holds it, which leaves the page when it
/// proves to be another title.
///
/// Null otherwise: the page shows the provider's information.
final class TitleMetadataIdProvider
    extends $AsyncNotifierProvider<TitleMetadataId, int?> {
  /// The identifier of the work [work] on the metadata source, when the page
  /// can trust one:
  /// - the one the user chose (« Corriger la fiche ») above all;
  /// - else the one the provider's page gives: that of the movie, or that of
  ///   the series its first episode gives, once the metadata source confirms
  ///   it is the same work. It is kept as a match of the provider;
  /// - else the one the matching kept, when it is sure enough. A work whose
  ///   turn has not come is matched at once.
  ///
  /// A page may show several works, under the names the provider gives the
  /// title: the identifier of a version, and a correction made while it is
  /// shown, are about the work that holds it, which leaves the page when it
  /// proves to be another title.
  ///
  /// Null otherwise: the page shows the provider's information.
  TitleMetadataIdProvider._({
    required TitleMetadataIdFamily super.from,
    required (CatalogKind, WorkKey) super.argument,
  }) : super(
         retry: null,
         name: r'titleMetadataIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$titleMetadataIdHash();

  @override
  String toString() {
    return r'titleMetadataIdProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  TitleMetadataId create() => TitleMetadataId();

  @override
  bool operator ==(Object other) {
    return other is TitleMetadataIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$titleMetadataIdHash() => r'24bb624f405f9e6f73adc4b21d266ddacd7cbd0b';

/// The identifier of the work [work] on the metadata source, when the page
/// can trust one:
/// - the one the user chose (« Corriger la fiche ») above all;
/// - else the one the provider's page gives: that of the movie, or that of
///   the series its first episode gives, once the metadata source confirms
///   it is the same work. It is kept as a match of the provider;
/// - else the one the matching kept, when it is sure enough. A work whose
///   turn has not come is matched at once.
///
/// A page may show several works, under the names the provider gives the
/// title: the identifier of a version, and a correction made while it is
/// shown, are about the work that holds it, which leaves the page when it
/// proves to be another title.
///
/// Null otherwise: the page shows the provider's information.

final class TitleMetadataIdFamily extends $Family
    with
        $ClassFamilyOverride<
          TitleMetadataId,
          AsyncValue<int?>,
          int?,
          FutureOr<int?>,
          (CatalogKind, WorkKey)
        > {
  TitleMetadataIdFamily._()
    : super(
        retry: null,
        name: r'titleMetadataIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The identifier of the work [work] on the metadata source, when the page
  /// can trust one:
  /// - the one the user chose (« Corriger la fiche ») above all;
  /// - else the one the provider's page gives: that of the movie, or that of
  ///   the series its first episode gives, once the metadata source confirms
  ///   it is the same work. It is kept as a match of the provider;
  /// - else the one the matching kept, when it is sure enough. A work whose
  ///   turn has not come is matched at once.
  ///
  /// A page may show several works, under the names the provider gives the
  /// title: the identifier of a version, and a correction made while it is
  /// shown, are about the work that holds it, which leaves the page when it
  /// proves to be another title.
  ///
  /// Null otherwise: the page shows the provider's information.

  TitleMetadataIdProvider call(CatalogKind kind, WorkKey work) =>
      TitleMetadataIdProvider._(argument: (kind, work), from: this);

  @override
  String toString() => r'titleMetadataIdProvider';
}

/// The identifier of the work [work] on the metadata source, when the page
/// can trust one:
/// - the one the user chose (« Corriger la fiche ») above all;
/// - else the one the provider's page gives: that of the movie, or that of
///   the series its first episode gives, once the metadata source confirms
///   it is the same work. It is kept as a match of the provider;
/// - else the one the matching kept, when it is sure enough. A work whose
///   turn has not come is matched at once.
///
/// A page may show several works, under the names the provider gives the
/// title: the identifier of a version, and a correction made while it is
/// shown, are about the work that holds it, which leaves the page when it
/// proves to be another title.
///
/// Null otherwise: the page shows the provider's information.

abstract class _$TitleMetadataId extends $AsyncNotifier<int?> {
  late final _$args = ref.$arg as (CatalogKind, WorkKey);
  CatalogKind get kind => _$args.$1;
  WorkKey get work => _$args.$2;

  FutureOr<int?> build(CatalogKind kind, WorkKey work);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<int?>, int?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<int?>, int?>,
              AsyncValue<int?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}

/// The details of the work [work] on the metadata source; null when it is
/// not matched, or when they cannot be had.
///
/// Its summary is kept too, for the rows of the catalog to show it.

@ProviderFor(titleDetails)
final titleDetailsProvider = TitleDetailsFamily._();

/// The details of the work [work] on the metadata source; null when it is
/// not matched, or when they cannot be had.
///
/// Its summary is kept too, for the rows of the catalog to show it.

final class TitleDetailsProvider
    extends
        $FunctionalProvider<
          AsyncValue<TitleDetails?>,
          TitleDetails?,
          FutureOr<TitleDetails?>
        >
    with $FutureModifier<TitleDetails?>, $FutureProvider<TitleDetails?> {
  /// The details of the work [work] on the metadata source; null when it is
  /// not matched, or when they cannot be had.
  ///
  /// Its summary is kept too, for the rows of the catalog to show it.
  TitleDetailsProvider._({
    required TitleDetailsFamily super.from,
    required (CatalogKind, WorkKey) super.argument,
  }) : super(
         retry: null,
         name: r'titleDetailsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$titleDetailsHash();

  @override
  String toString() {
    return r'titleDetailsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<TitleDetails?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<TitleDetails?> create(Ref ref) {
    final argument = this.argument as (CatalogKind, WorkKey);
    return titleDetails(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is TitleDetailsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$titleDetailsHash() => r'1dc25d3f1189c284971228c5121ad7cd378e5479';

/// The details of the work [work] on the metadata source; null when it is
/// not matched, or when they cannot be had.
///
/// Its summary is kept too, for the rows of the catalog to show it.

final class TitleDetailsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<TitleDetails?>,
          (CatalogKind, WorkKey)
        > {
  TitleDetailsFamily._()
    : super(
        retry: null,
        name: r'titleDetailsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The details of the work [work] on the metadata source; null when it is
  /// not matched, or when they cannot be had.
  ///
  /// Its summary is kept too, for the rows of the catalog to show it.

  TitleDetailsProvider call(CatalogKind kind, WorkKey work) =>
      TitleDetailsProvider._(argument: (kind, work), from: this);

  @override
  String toString() => r'titleDetailsProvider';
}

/// The rating of IMDb of the work [work]; null when it is not matched, or
/// when it has none.

@ProviderFor(titleImdbRating)
final titleImdbRatingProvider = TitleImdbRatingFamily._();

/// The rating of IMDb of the work [work]; null when it is not matched, or
/// when it has none.

final class TitleImdbRatingProvider
    extends
        $FunctionalProvider<
          AsyncValue<ImdbRating?>,
          ImdbRating?,
          FutureOr<ImdbRating?>
        >
    with $FutureModifier<ImdbRating?>, $FutureProvider<ImdbRating?> {
  /// The rating of IMDb of the work [work]; null when it is not matched, or
  /// when it has none.
  TitleImdbRatingProvider._({
    required TitleImdbRatingFamily super.from,
    required (CatalogKind, WorkKey) super.argument,
  }) : super(
         retry: null,
         name: r'titleImdbRatingProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$titleImdbRatingHash();

  @override
  String toString() {
    return r'titleImdbRatingProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<ImdbRating?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ImdbRating?> create(Ref ref) {
    final argument = this.argument as (CatalogKind, WorkKey);
    return titleImdbRating(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is TitleImdbRatingProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$titleImdbRatingHash() => r'ab6a750f0f0b70be88a044142946a5d366b17a84';

/// The rating of IMDb of the work [work]; null when it is not matched, or
/// when it has none.

final class TitleImdbRatingFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<ImdbRating?>,
          (CatalogKind, WorkKey)
        > {
  TitleImdbRatingFamily._()
    : super(
        retry: null,
        name: r'titleImdbRatingProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The rating of IMDb of the work [work]; null when it is not matched, or
  /// when it has none.

  TitleImdbRatingProvider call(CatalogKind kind, WorkKey work) =>
      TitleImdbRatingProvider._(argument: (kind, work), from: this);

  @override
  String toString() => r'titleImdbRatingProvider';
}

/// The ratings of the press of the work [work]; none when it is not
/// matched, or when they cannot be had.

@ProviderFor(titlePressRatings)
final titlePressRatingsProvider = TitlePressRatingsFamily._();

/// The ratings of the press of the work [work]; none when it is not
/// matched, or when they cannot be had.

final class TitlePressRatingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<PressRatings>,
          PressRatings,
          FutureOr<PressRatings>
        >
    with $FutureModifier<PressRatings>, $FutureProvider<PressRatings> {
  /// The ratings of the press of the work [work]; none when it is not
  /// matched, or when they cannot be had.
  TitlePressRatingsProvider._({
    required TitlePressRatingsFamily super.from,
    required (CatalogKind, WorkKey) super.argument,
  }) : super(
         retry: null,
         name: r'titlePressRatingsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$titlePressRatingsHash();

  @override
  String toString() {
    return r'titlePressRatingsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<PressRatings> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PressRatings> create(Ref ref) {
    final argument = this.argument as (CatalogKind, WorkKey);
    return titlePressRatings(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is TitlePressRatingsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$titlePressRatingsHash() => r'c4e89854949875c633f655a90cf59a437d7d9eba';

/// The ratings of the press of the work [work]; none when it is not
/// matched, or when they cannot be had.

final class TitlePressRatingsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<PressRatings>,
          (CatalogKind, WorkKey)
        > {
  TitlePressRatingsFamily._()
    : super(
        retry: null,
        name: r'titlePressRatingsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The ratings of the press of the work [work]; none when it is not
  /// matched, or when they cannot be had.

  TitlePressRatingsProvider call(CatalogKind kind, WorkKey work) =>
      TitlePressRatingsProvider._(argument: (kind, work), from: this);

  @override
  String toString() => r'titlePressRatingsProvider';
}

/// The episodes of the season [season] of the series [work] on the
/// metadata source: their stills, titles and summaries. Null when the
/// series is not matched, or when they cannot be had.

@ProviderFor(titleSeason)
final titleSeasonProvider = TitleSeasonFamily._();

/// The episodes of the season [season] of the series [work] on the
/// metadata source: their stills, titles and summaries. Null when the
/// series is not matched, or when they cannot be had.

final class TitleSeasonProvider
    extends
        $FunctionalProvider<
          AsyncValue<SeasonDetails?>,
          SeasonDetails?,
          FutureOr<SeasonDetails?>
        >
    with $FutureModifier<SeasonDetails?>, $FutureProvider<SeasonDetails?> {
  /// The episodes of the season [season] of the series [work] on the
  /// metadata source: their stills, titles and summaries. Null when the
  /// series is not matched, or when they cannot be had.
  TitleSeasonProvider._({
    required TitleSeasonFamily super.from,
    required (WorkKey, int) super.argument,
  }) : super(
         retry: null,
         name: r'titleSeasonProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$titleSeasonHash();

  @override
  String toString() {
    return r'titleSeasonProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<SeasonDetails?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SeasonDetails?> create(Ref ref) {
    final argument = this.argument as (WorkKey, int);
    return titleSeason(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is TitleSeasonProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$titleSeasonHash() => r'3b700d5dc0f5caaffcc1926aa7a4855a807d8ed9';

/// The episodes of the season [season] of the series [work] on the
/// metadata source: their stills, titles and summaries. Null when the
/// series is not matched, or when they cannot be had.

final class TitleSeasonFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<SeasonDetails?>, (WorkKey, int)> {
  TitleSeasonFamily._()
    : super(
        retry: null,
        name: r'titleSeasonProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The episodes of the season [season] of the series [work] on the
  /// metadata source: their stills, titles and summaries. Null when the
  /// series is not matched, or when they cannot be had.

  TitleSeasonProvider call(WorkKey work, int season) =>
      TitleSeasonProvider._(argument: (work, season), from: this);

  @override
  String toString() => r'titleSeasonProvider';
}

/// How far the work [work] was watched: the movie, or each episode.

@ProviderFor(TitleProgress)
final titleProgressProvider = TitleProgressFamily._();

/// How far the work [work] was watched: the movie, or each episode.
final class TitleProgressProvider
    extends $AsyncNotifierProvider<TitleProgress, List<WatchProgress>> {
  /// How far the work [work] was watched: the movie, or each episode.
  TitleProgressProvider._({
    required TitleProgressFamily super.from,
    required (CatalogKind, WorkKey) super.argument,
  }) : super(
         retry: null,
         name: r'titleProgressProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$titleProgressHash();

  @override
  String toString() {
    return r'titleProgressProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  TitleProgress create() => TitleProgress();

  @override
  bool operator ==(Object other) {
    return other is TitleProgressProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$titleProgressHash() => r'586f1e323b79a145e7b316a33fe42c6afe700204';

/// How far the work [work] was watched: the movie, or each episode.

final class TitleProgressFamily extends $Family
    with
        $ClassFamilyOverride<
          TitleProgress,
          AsyncValue<List<WatchProgress>>,
          List<WatchProgress>,
          FutureOr<List<WatchProgress>>,
          (CatalogKind, WorkKey)
        > {
  TitleProgressFamily._()
    : super(
        retry: null,
        name: r'titleProgressProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// How far the work [work] was watched: the movie, or each episode.

  TitleProgressProvider call(CatalogKind kind, WorkKey work) =>
      TitleProgressProvider._(argument: (kind, work), from: this);

  @override
  String toString() => r'titleProgressProvider';
}

/// How far the work [work] was watched: the movie, or each episode.

abstract class _$TitleProgress extends $AsyncNotifier<List<WatchProgress>> {
  late final _$args = ref.$arg as (CatalogKind, WorkKey);
  CatalogKind get kind => _$args.$1;
  WorkKey get work => _$args.$2;

  FutureOr<List<WatchProgress>> build(CatalogKind kind, WorkKey work);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<WatchProgress>>, List<WatchProgress>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<WatchProgress>>, List<WatchProgress>>,
              AsyncValue<List<WatchProgress>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}

/// Whether the work [work] is in « Ma liste ».

@ProviderFor(TitleInMyList)
final titleInMyListProvider = TitleInMyListFamily._();

/// Whether the work [work] is in « Ma liste ».
final class TitleInMyListProvider
    extends $AsyncNotifierProvider<TitleInMyList, bool> {
  /// Whether the work [work] is in « Ma liste ».
  TitleInMyListProvider._({
    required TitleInMyListFamily super.from,
    required (CatalogKind, WorkKey) super.argument,
  }) : super(
         retry: null,
         name: r'titleInMyListProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$titleInMyListHash();

  @override
  String toString() {
    return r'titleInMyListProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  TitleInMyList create() => TitleInMyList();

  @override
  bool operator ==(Object other) {
    return other is TitleInMyListProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$titleInMyListHash() => r'57d34775a798fad718529fd1f576c84c6bdf3eca';

/// Whether the work [work] is in « Ma liste ».

final class TitleInMyListFamily extends $Family
    with
        $ClassFamilyOverride<
          TitleInMyList,
          AsyncValue<bool>,
          bool,
          FutureOr<bool>,
          (CatalogKind, WorkKey)
        > {
  TitleInMyListFamily._()
    : super(
        retry: null,
        name: r'titleInMyListProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Whether the work [work] is in « Ma liste ».

  TitleInMyListProvider call(CatalogKind kind, WorkKey work) =>
      TitleInMyListProvider._(argument: (kind, work), from: this);

  @override
  String toString() => r'titleInMyListProvider';
}

/// Whether the work [work] is in « Ma liste ».

abstract class _$TitleInMyList extends $AsyncNotifier<bool> {
  late final _$args = ref.$arg as (CatalogKind, WorkKey);
  CatalogKind get kind => _$args.$1;
  WorkKey get work => _$args.$2;

  FutureOr<bool> build(CatalogKind kind, WorkKey work);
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
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}

/// The titles of the catalog like the movie [work]: those the metadata
/// source recommends that the catalog holds (title or original title, years
/// one apart at most), in its order.

@ProviderFor(titleSimilar)
final titleSimilarProvider = TitleSimilarFamily._();

/// The titles of the catalog like the movie [work]: those the metadata
/// source recommends that the catalog holds (title or original title, years
/// one apart at most), in its order.

final class TitleSimilarProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CatalogTitle>>,
          List<CatalogTitle>,
          FutureOr<List<CatalogTitle>>
        >
    with
        $FutureModifier<List<CatalogTitle>>,
        $FutureProvider<List<CatalogTitle>> {
  /// The titles of the catalog like the movie [work]: those the metadata
  /// source recommends that the catalog holds (title or original title, years
  /// one apart at most), in its order.
  TitleSimilarProvider._({
    required TitleSimilarFamily super.from,
    required WorkKey super.argument,
  }) : super(
         retry: null,
         name: r'titleSimilarProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$titleSimilarHash();

  @override
  String toString() {
    return r'titleSimilarProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<CatalogTitle>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<CatalogTitle>> create(Ref ref) {
    final argument = this.argument as WorkKey;
    return titleSimilar(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TitleSimilarProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$titleSimilarHash() => r'26a45171497c26b2c2a90733f7eadd5b65ea2cbb';

/// The titles of the catalog like the movie [work]: those the metadata
/// source recommends that the catalog holds (title or original title, years
/// one apart at most), in its order.

final class TitleSimilarFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<CatalogTitle>>, WorkKey> {
  TitleSimilarFamily._()
    : super(
        retry: null,
        name: r'titleSimilarProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The titles of the catalog like the movie [work]: those the metadata
  /// source recommends that the catalog holds (title or original title, years
  /// one apart at most), in its order.

  TitleSimilarProvider call(WorkKey work) =>
      TitleSimilarProvider._(argument: work, from: this);

  @override
  String toString() => r'titleSimilarProvider';
}

/// The titles of the metadata source that the work [work] may be, for
/// « Corriger la fiche »: the results of a search of its title and year
/// (without the year when that finds nothing), the most likely first.

@ProviderFor(titleCandidates)
final titleCandidatesProvider = TitleCandidatesFamily._();

/// The titles of the metadata source that the work [work] may be, for
/// « Corriger la fiche »: the results of a search of its title and year
/// (without the year when that finds nothing), the most likely first.

final class TitleCandidatesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TitleSummary>>,
          List<TitleSummary>,
          FutureOr<List<TitleSummary>>
        >
    with
        $FutureModifier<List<TitleSummary>>,
        $FutureProvider<List<TitleSummary>> {
  /// The titles of the metadata source that the work [work] may be, for
  /// « Corriger la fiche »: the results of a search of its title and year
  /// (without the year when that finds nothing), the most likely first.
  TitleCandidatesProvider._({
    required TitleCandidatesFamily super.from,
    required (CatalogKind, WorkKey) super.argument,
  }) : super(
         retry: null,
         name: r'titleCandidatesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$titleCandidatesHash();

  @override
  String toString() {
    return r'titleCandidatesProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<TitleSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<TitleSummary>> create(Ref ref) {
    final argument = this.argument as (CatalogKind, WorkKey);
    return titleCandidates(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is TitleCandidatesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$titleCandidatesHash() => r'0ed17101283b902674dd354c020709b1a2d838e7';

/// The titles of the metadata source that the work [work] may be, for
/// « Corriger la fiche »: the results of a search of its title and year
/// (without the year when that finds nothing), the most likely first.

final class TitleCandidatesFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<TitleSummary>>,
          (CatalogKind, WorkKey)
        > {
  TitleCandidatesFamily._()
    : super(
        retry: null,
        name: r'titleCandidatesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The titles of the metadata source that the work [work] may be, for
  /// « Corriger la fiche »: the results of a search of its title and year
  /// (without the year when that finds nothing), the most likely first.

  TitleCandidatesProvider call(CatalogKind kind, WorkKey work) =>
      TitleCandidatesProvider._(argument: (kind, work), from: this);

  @override
  String toString() => r'titleCandidatesProvider';
}

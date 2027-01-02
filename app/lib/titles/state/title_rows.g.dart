// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'title_rows.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The details of the title [id] of [kind] on the metadata source, through
/// the cache, for the banner of the title selected: its logo, its genres,
/// its length. Null when they cannot be had.

@ProviderFor(showcaseDetails)
final showcaseDetailsProvider = ShowcaseDetailsFamily._();

/// The details of the title [id] of [kind] on the metadata source, through
/// the cache, for the banner of the title selected: its logo, its genres,
/// its length. Null when they cannot be had.

final class ShowcaseDetailsProvider
    extends
        $FunctionalProvider<
          AsyncValue<TitleDetails?>,
          TitleDetails?,
          FutureOr<TitleDetails?>
        >
    with $FutureModifier<TitleDetails?>, $FutureProvider<TitleDetails?> {
  /// The details of the title [id] of [kind] on the metadata source, through
  /// the cache, for the banner of the title selected: its logo, its genres,
  /// its length. Null when they cannot be had.
  ShowcaseDetailsProvider._({
    required ShowcaseDetailsFamily super.from,
    required (CatalogKind, int) super.argument,
  }) : super(
         retry: null,
         name: r'showcaseDetailsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$showcaseDetailsHash();

  @override
  String toString() {
    return r'showcaseDetailsProvider'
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
    final argument = this.argument as (CatalogKind, int);
    return showcaseDetails(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is ShowcaseDetailsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$showcaseDetailsHash() => r'2be83148413efaef385ba9ad3d67c3427cc6f35b';

/// The details of the title [id] of [kind] on the metadata source, through
/// the cache, for the banner of the title selected: its logo, its genres,
/// its length. Null when they cannot be had.

final class ShowcaseDetailsFamily extends $Family
    with
        $FunctionalFamilyOverride<FutureOr<TitleDetails?>, (CatalogKind, int)> {
  ShowcaseDetailsFamily._()
    : super(
        retry: null,
        name: r'showcaseDetailsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The details of the title [id] of [kind] on the metadata source, through
  /// the cache, for the banner of the title selected: its logo, its genres,
  /// its length. Null when they cannot be had.

  ShowcaseDetailsProvider call(CatalogKind kind, int id) =>
      ShowcaseDetailsProvider._(argument: (kind, id), from: this);

  @override
  String toString() => r'showcaseDetailsProvider';
}

/// The logo of the title [id] of [kind], when its details were kept: the
/// cards of the rows show it without asking the network. It is read again
/// as soon as they are kept, whoever asked them.

@ProviderFor(keptLogo)
final keptLogoProvider = KeptLogoFamily._();

/// The logo of the title [id] of [kind], when its details were kept: the
/// cards of the rows show it without asking the network. It is read again
/// as soon as they are kept, whoever asked them.

final class KeptLogoProvider
    extends
        $FunctionalProvider<AsyncValue<KeptLogo>, KeptLogo, FutureOr<KeptLogo>>
    with $FutureModifier<KeptLogo>, $FutureProvider<KeptLogo> {
  /// The logo of the title [id] of [kind], when its details were kept: the
  /// cards of the rows show it without asking the network. It is read again
  /// as soon as they are kept, whoever asked them.
  KeptLogoProvider._({
    required KeptLogoFamily super.from,
    required (CatalogKind, int) super.argument,
  }) : super(
         retry: null,
         name: r'keptLogoProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$keptLogoHash();

  @override
  String toString() {
    return r'keptLogoProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<KeptLogo> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<KeptLogo> create(Ref ref) {
    final argument = this.argument as (CatalogKind, int);
    return keptLogo(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is KeptLogoProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$keptLogoHash() => r'ccdd21f84244dedc21a401b5fdc3765185a7253e';

/// The logo of the title [id] of [kind], when its details were kept: the
/// cards of the rows show it without asking the network. It is read again
/// as soon as they are kept, whoever asked them.

final class KeptLogoFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<KeptLogo>, (CatalogKind, int)> {
  KeptLogoFamily._()
    : super(
        retry: null,
        name: r'keptLogoProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The logo of the title [id] of [kind], when its details were kept: the
  /// cards of the rows show it without asking the network. It is read again
  /// as soon as they are kept, whoever asked them.

  KeptLogoProvider call(CatalogKind kind, int id) =>
      KeptLogoProvider._(argument: (kind, id), from: this);

  @override
  String toString() => r'keptLogoProvider';
}

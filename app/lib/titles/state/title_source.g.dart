// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'title_source.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The source whose movies and series are shown: the subscription kept.
/// Null before one is added.

@ProviderFor(titleSource)
final titleSourceProvider = TitleSourceProvider._();

/// The source whose movies and series are shown: the subscription kept.
/// Null before one is added.

final class TitleSourceProvider
    extends
        $FunctionalProvider<
          AsyncValue<XtreamSource?>,
          XtreamSource?,
          FutureOr<XtreamSource?>
        >
    with $FutureModifier<XtreamSource?>, $FutureProvider<XtreamSource?> {
  /// The source whose movies and series are shown: the subscription kept.
  /// Null before one is added.
  TitleSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'titleSourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$titleSourceHash();

  @$internal
  @override
  $FutureProviderElement<XtreamSource?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<XtreamSource?> create(Ref ref) {
    return titleSource(ref);
  }
}

String _$titleSourceHash() => r'e35c94b27665262595c86f8c76e76ace824f68c1';

/// The language of the interface, as the app speaks it: the one chosen, or
/// the device's own when the app speaks it.

@ProviderFor(interfaceLocale)
final interfaceLocaleProvider = InterfaceLocaleProvider._();

/// The language of the interface, as the app speaks it: the one chosen, or
/// the device's own when the app speaks it.

final class InterfaceLocaleProvider
    extends $FunctionalProvider<Locale, Locale, Locale>
    with $Provider<Locale> {
  /// The language of the interface, as the app speaks it: the one chosen, or
  /// the device's own when the app speaks it.
  InterfaceLocaleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'interfaceLocaleProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$interfaceLocaleHash();

  @$internal
  @override
  $ProviderElement<Locale> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Locale create(Ref ref) {
    return interfaceLocale(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Locale value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Locale>(value),
    );
  }
}

String _$interfaceLocaleHash() => r'87df325769a4539a21a58d2b3633aebd918ae197';

/// The language whose versions are shown, and whose tracks are chosen
/// first: the one of the interface (ISO 639-1).

@ProviderFor(titleLanguage)
final titleLanguageProvider = TitleLanguageProvider._();

/// The language whose versions are shown, and whose tracks are chosen
/// first: the one of the interface (ISO 639-1).

final class TitleLanguageProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// The language whose versions are shown, and whose tracks are chosen
  /// first: the one of the interface (ISO 639-1).
  TitleLanguageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'titleLanguageProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$titleLanguageHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return titleLanguage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$titleLanguageHash() => r'9608f152fc0ce6ffdfc3f7579f3fa4423dcacae6';

/// The language of the texts and pictures asked of the metadata source:
/// the one of the interface, with the country of the device when it speaks
/// it, for the certifications.

@ProviderFor(metadataLanguage)
final metadataLanguageProvider = MetadataLanguageProvider._();

/// The language of the texts and pictures asked of the metadata source:
/// the one of the interface, with the country of the device when it speaks
/// it, for the certifications.

final class MetadataLanguageProvider
    extends
        $FunctionalProvider<
          MetadataLanguage,
          MetadataLanguage,
          MetadataLanguage
        >
    with $Provider<MetadataLanguage> {
  /// The language of the texts and pictures asked of the metadata source:
  /// the one of the interface, with the country of the device when it speaks
  /// it, for the certifications.
  MetadataLanguageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'metadataLanguageProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$metadataLanguageHash();

  @$internal
  @override
  $ProviderElement<MetadataLanguage> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MetadataLanguage create(Ref ref) {
    return metadataLanguage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MetadataLanguage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MetadataLanguage>(value),
    );
  }
}

String _$metadataLanguageHash() => r'2f0c54cd2b961fa0d48d41a758d3ff4eb06fbedd';

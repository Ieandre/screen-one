// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'title_source.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The source whose movies and series are shown: the subscription in use.
/// Null before one is added; read again after each import.

@ProviderFor(titleSource)
final titleSourceProvider = TitleSourceProvider._();

/// The source whose movies and series are shown: the subscription in use.
/// Null before one is added; read again after each import.

final class TitleSourceProvider
    extends
        $FunctionalProvider<
          AsyncValue<XtreamSource?>,
          XtreamSource?,
          FutureOr<XtreamSource?>
        >
    with $FutureModifier<XtreamSource?>, $FutureProvider<XtreamSource?> {
  /// The source whose movies and series are shown: the subscription in use.
  /// Null before one is added; read again after each import.
  TitleSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'titleSourceProvider',
        isAutoDispose: false,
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

String _$titleSourceHash() => r'a8f18a4f9898b7c3b8fa0cf5e9d88a228a412a70';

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
        isAutoDispose: false,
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

String _$interfaceLocaleHash() => r'72b4f79e951b39dc1361c6daf0bde227b6f1ebd3';

/// The language of the interface (ISO 639-1): the texts and pictures of
/// the metadata source are in it.

@ProviderFor(titleLanguage)
final titleLanguageProvider = TitleLanguageProvider._();

/// The language of the interface (ISO 639-1): the texts and pictures of
/// the metadata source are in it.

final class TitleLanguageProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// The language of the interface (ISO 639-1): the texts and pictures of
  /// the metadata source are in it.
  TitleLanguageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'titleLanguageProvider',
        isAutoDispose: false,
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

String _$titleLanguageHash() => r'967f788c3cb5325ddaa0dbdc9821fcbf3564435f';

/// The language of the viewer (ISO 639-1), whose tracks are chosen first:
/// the device's own when the interface cannot speak it but the sound and
/// the subtitles can (Spanish on a device in Spanish), else the language
/// of the interface.

@ProviderFor(viewerLanguage)
final viewerLanguageProvider = ViewerLanguageProvider._();

/// The language of the viewer (ISO 639-1), whose tracks are chosen first:
/// the device's own when the interface cannot speak it but the sound and
/// the subtitles can (Spanish on a device in Spanish), else the language
/// of the interface.

final class ViewerLanguageProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// The language of the viewer (ISO 639-1), whose tracks are chosen first:
  /// the device's own when the interface cannot speak it but the sound and
  /// the subtitles can (Spanish on a device in Spanish), else the language
  /// of the interface.
  ViewerLanguageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'viewerLanguageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$viewerLanguageHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return viewerLanguage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$viewerLanguageHash() => r'bce97eac4ce2c5d7ae7b8590a098bc0624c1ecaa';

/// The language whose movies and series are shown, and whose versions are
/// recommended (ISO 639-1): the language of the sound chosen in the
/// settings, else the one of the viewer (DECISIONS.md, point 8, « Au-delà
/// de la France »).

@ProviderFor(preferredLanguage)
final preferredLanguageProvider = PreferredLanguageProvider._();

/// The language whose movies and series are shown, and whose versions are
/// recommended (ISO 639-1): the language of the sound chosen in the
/// settings, else the one of the viewer (DECISIONS.md, point 8, « Au-delà
/// de la France »).

final class PreferredLanguageProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// The language whose movies and series are shown, and whose versions are
  /// recommended (ISO 639-1): the language of the sound chosen in the
  /// settings, else the one of the viewer (DECISIONS.md, point 8, « Au-delà
  /// de la France »).
  PreferredLanguageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'preferredLanguageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$preferredLanguageHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return preferredLanguage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$preferredLanguageHash() => r'de885b7da1432ac5882caada8851040f76c8d193';

/// How the version of a title is recommended (see `recommendedVersion`).

@ProviderFor(versionChoice)
final versionChoiceProvider = VersionChoiceProvider._();

/// How the version of a title is recommended (see `recommendedVersion`).

final class VersionChoiceProvider
    extends $FunctionalProvider<VersionChoice, VersionChoice, VersionChoice>
    with $Provider<VersionChoice> {
  /// How the version of a title is recommended (see `recommendedVersion`).
  VersionChoiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'versionChoiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$versionChoiceHash();

  @$internal
  @override
  $ProviderElement<VersionChoice> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  VersionChoice create(Ref ref) {
    return versionChoice(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VersionChoice value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VersionChoice>(value),
    );
  }
}

String _$versionChoiceHash() => r'6304db7dcc7a9008c280eed4a5bc61528c7c4ce6';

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
        isAutoDispose: false,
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

String _$metadataLanguageHash() => r'f135c6ce0a39bdf469e9b5e4369f9bcde9c12816';

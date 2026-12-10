// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_import.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Imports the catalogs into the database of the device, away from the
/// interface. Tests import nothing.

@ProviderFor(catalogImporter)
final catalogImporterProvider = CatalogImporterProvider._();

/// Imports the catalogs into the database of the device, away from the
/// interface. Tests import nothing.

final class CatalogImporterProvider
    extends
        $FunctionalProvider<
          AsyncValue<CatalogImporter>,
          CatalogImporter,
          FutureOr<CatalogImporter>
        >
    with $FutureModifier<CatalogImporter>, $FutureProvider<CatalogImporter> {
  /// Imports the catalogs into the database of the device, away from the
  /// interface. Tests import nothing.
  CatalogImporterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogImporterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogImporterHash();

  @$internal
  @override
  $FutureProviderElement<CatalogImporter> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<CatalogImporter> create(Ref ref) {
    return catalogImporter(ref);
  }
}

String _$catalogImporterHash() => r'c2e1145a4d53beb26abed201c167d920098c1d63';

/// The import of the catalog of a subscription, while it runs and once it
/// ended; null before. One import at a time.

@ProviderFor(CatalogImport)
final catalogImportProvider = CatalogImportProvider._();

/// The import of the catalog of a subscription, while it runs and once it
/// ended; null before. One import at a time.
final class CatalogImportProvider
    extends $NotifierProvider<CatalogImport, ImportProgress?> {
  /// The import of the catalog of a subscription, while it runs and once it
  /// ended; null before. One import at a time.
  CatalogImportProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogImportProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogImportHash();

  @$internal
  @override
  CatalogImport create() => CatalogImport();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ImportProgress? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ImportProgress?>(value),
    );
  }
}

String _$catalogImportHash() => r'9c66eac1ea1c9bb3123c8924360f9c07fbc1e479';

/// The import of the catalog of a subscription, while it runs and once it
/// ended; null before. One import at a time.

abstract class _$CatalogImport extends $Notifier<ImportProgress?> {
  ImportProgress? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ImportProgress?, ImportProgress?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ImportProgress?, ImportProgress?>,
              ImportProgress?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

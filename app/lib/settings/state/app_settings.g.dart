// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Where the settings of the device are kept. Tests keep them in memory.

@ProviderFor(settingsRepository)
final settingsRepositoryProvider = SettingsRepositoryProvider._();

/// Where the settings of the device are kept. Tests keep them in memory.

final class SettingsRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<SettingsRepository>,
          SettingsRepository,
          FutureOr<SettingsRepository>
        >
    with
        $FutureModifier<SettingsRepository>,
        $FutureProvider<SettingsRepository> {
  /// Where the settings of the device are kept. Tests keep them in memory.
  SettingsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<SettingsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SettingsRepository> create(Ref ref) {
    return settingsRepository(ref);
  }
}

String _$settingsRepositoryHash() =>
    r'b62db34cacb001f7a1d1e2c755ddbc81026142ef';

/// Erases what the device stores for a deleted subscription.

@ProviderFor(sourceEraser)
final sourceEraserProvider = SourceEraserProvider._();

/// Erases what the device stores for a deleted subscription.

final class SourceEraserProvider
    extends
        $FunctionalProvider<
          AsyncValue<SourceEraser>,
          SourceEraser,
          FutureOr<SourceEraser>
        >
    with $FutureModifier<SourceEraser>, $FutureProvider<SourceEraser> {
  /// Erases what the device stores for a deleted subscription.
  SourceEraserProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sourceEraserProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sourceEraserHash();

  @$internal
  @override
  $FutureProviderElement<SourceEraser> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SourceEraser> create(Ref ref) {
    return sourceEraser(ref);
  }
}

String _$sourceEraserHash() => r'b76c2244c3e842c0b75fb633ccf8a09e5847f27f';

/// Where the user's own key of TMDB is kept, encrypted. Tests keep it in
/// memory.

@ProviderFor(apiKeyVault)
final apiKeyVaultProvider = ApiKeyVaultProvider._();

/// Where the user's own key of TMDB is kept, encrypted. Tests keep it in
/// memory.

final class ApiKeyVaultProvider
    extends $FunctionalProvider<ApiKeyVault, ApiKeyVault, ApiKeyVault>
    with $Provider<ApiKeyVault> {
  /// Where the user's own key of TMDB is kept, encrypted. Tests keep it in
  /// memory.
  ApiKeyVaultProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'apiKeyVaultProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$apiKeyVaultHash();

  @$internal
  @override
  $ProviderElement<ApiKeyVault> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ApiKeyVault create(Ref ref) {
    return apiKeyVault(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ApiKeyVault value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ApiKeyVault>(value),
    );
  }
}

String _$apiKeyVaultHash() => r'f652736fe624ecaa37586a913a035222664433c8';

/// The settings of the device (Paramètres): read once, at the opening, then
/// as they change. Their defaults while they cannot be read.

@ProviderFor(AppSettings)
final appSettingsProvider = AppSettingsProvider._();

/// The settings of the device (Paramètres): read once, at the opening, then
/// as they change. Their defaults while they cannot be read.
final class AppSettingsProvider
    extends $AsyncNotifierProvider<AppSettings, DeviceSettings> {
  /// The settings of the device (Paramètres): read once, at the opening, then
  /// as they change. Their defaults while they cannot be read.
  AppSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appSettingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appSettingsHash();

  @$internal
  @override
  AppSettings create() => AppSettings();
}

String _$appSettingsHash() => r'ee3b383187b2e11afc7c14c6e3a52b7f0ef8ae38';

/// The settings of the device (Paramètres): read once, at the opening, then
/// as they change. Their defaults while they cannot be read.

abstract class _$AppSettings extends $AsyncNotifier<DeviceSettings> {
  FutureOr<DeviceSettings> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<DeviceSettings>, DeviceSettings>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<DeviceSettings>, DeviceSettings>,
              AsyncValue<DeviceSettings>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

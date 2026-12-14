// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_language.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The language of the app: the device's own, until one is chosen, in
/// « Bienvenue » or in the settings. The device keeps it.

@ProviderFor(AppLanguage)
final appLanguageProvider = AppLanguageProvider._();

/// The language of the app: the device's own, until one is chosen, in
/// « Bienvenue » or in the settings. The device keeps it.
final class AppLanguageProvider
    extends $NotifierProvider<AppLanguage, Locale?> {
  /// The language of the app: the device's own, until one is chosen, in
  /// « Bienvenue » or in the settings. The device keeps it.
  AppLanguageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLanguageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLanguageHash();

  @$internal
  @override
  AppLanguage create() => AppLanguage();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Locale? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Locale?>(value),
    );
  }
}

String _$appLanguageHash() => r'e9b154b0f7db30079fd3945c1bb6e34f03a01f84';

/// The language of the app: the device's own, until one is chosen, in
/// « Bienvenue » or in the settings. The device keeps it.

abstract class _$AppLanguage extends $Notifier<Locale?> {
  Locale? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Locale?, Locale?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Locale?, Locale?>,
              Locale?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

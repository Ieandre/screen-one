// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'own_api_key.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The user's own key of TMDB, used in place of the app's (« Ma propre clé
/// TMDB »); null when none is kept, or when it cannot be read.

@ProviderFor(OwnApiKey)
final ownApiKeyProvider = OwnApiKeyProvider._();

/// The user's own key of TMDB, used in place of the app's (« Ma propre clé
/// TMDB »); null when none is kept, or when it cannot be read.
final class OwnApiKeyProvider
    extends $AsyncNotifierProvider<OwnApiKey, String?> {
  /// The user's own key of TMDB, used in place of the app's (« Ma propre clé
  /// TMDB »); null when none is kept, or when it cannot be read.
  OwnApiKeyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ownApiKeyProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ownApiKeyHash();

  @$internal
  @override
  OwnApiKey create() => OwnApiKey();
}

String _$ownApiKeyHash() => r'cf77c17f102f8b571dd245fdf622ee2ab8666045';

/// The user's own key of TMDB, used in place of the app's (« Ma propre clé
/// TMDB »); null when none is kept, or when it cannot be read.

abstract class _$OwnApiKey extends $AsyncNotifier<String?> {
  FutureOr<String?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<String?>, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<String?>, String?>,
              AsyncValue<String?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

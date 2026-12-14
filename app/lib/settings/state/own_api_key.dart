import 'package:logging/logging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'own_api_key.g.dart';

final _log = Logger('OwnApiKey');

/// Whether [key] has the form of a key of the TMDB API (v3): 32 digits and
/// letters from a to f.
bool looksLikeApiKey(String key) => _apiKey.hasMatch(key);

final _apiKey = RegExp(r'^[0-9a-f]{32}$');

/// The user's own key of TMDB, used in place of the app's (« Ma propre clé
/// TMDB »); null when none is kept, or when it cannot be read.
@Riverpod(keepAlive: true)
class OwnApiKey extends _$OwnApiKey {
  @override
  Future<String?> build() async {
    try {
      return await ref.watch(apiKeyVaultProvider).read();
    } on VaultFailure catch (failure) {
      // The app's key is used meanwhile; the key can be typed again.
      _log.warning('The own key of TMDB could not be read: $failure');
      return null;
    }
  }

  /// Uses [key] from now on, or the app's key again when null.
  ///
  /// Throws [VaultFailure.unwritable] when it cannot be kept.
  Future<void> keep(String? key) async {
    await ref.read(apiKeyVaultProvider).keep(key);
    state = AsyncData(key);
  }
}

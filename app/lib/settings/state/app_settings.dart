import 'package:logging/logging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/settings/data/secure_api_key_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';

part 'app_settings.g.dart';

final _log = Logger('AppSettings');

/// Where the settings of the device are kept. Tests keep them in memory.
@Riverpod(keepAlive: true)
Future<SettingsRepository> settingsRepository(Ref ref) async =>
    SettingsStore(await ref.watch(localDatabaseProvider.future));

/// Erases what the device stores for a deleted subscription.
@Riverpod(keepAlive: true)
Future<SourceEraser> sourceEraser(Ref ref) async =>
    SourceDataEraser(await ref.watch(localDatabaseProvider.future));

/// Where the user's own key of TMDB is kept, encrypted. Tests keep it in
/// memory.
@Riverpod(keepAlive: true)
ApiKeyVault apiKeyVault(Ref ref) => const SecureApiKeyVault();

/// The settings of the device (Paramètres): read once, at the opening, then
/// as they change. Their defaults while they cannot be read.
@Riverpod(keepAlive: true)
class AppSettings extends _$AppSettings {
  @override
  Future<DeviceSettings> build() async {
    final redactor = ref.read(redactorProvider);
    try {
      final repository = await ref.watch(settingsRepositoryProvider.future);
      return DeviceSettings.fromEntries(await repository.read());
    } on Exception catch (error, stack) {
      final said = redactor.redact('The settings could not be read: $error');
      _log.severe(said, null, stack);
      return const DeviceSettings();
    }
  }

  /// Changes the settings with [edit], at once, and keeps what changed.
  Future<void> change(
    DeviceSettings Function(DeviceSettings settings) edit,
  ) async {
    final before = state.value ?? await future;
    final after = edit(before);
    final changes = before.changesTo(after);
    if (changes.isEmpty) return;
    state = AsyncData(after);
    final redactor = ref.read(redactorProvider);
    final at = ref.read(clockProvider).now();
    try {
      final repository = await ref.read(settingsRepositoryProvider.future);
      await repository.write(changes, at: at);
    } on Exception catch (error, stack) {
      // They hold until the app closes; the next launch reads what was
      // kept before.
      final said = redactor.redact('The settings could not be kept: $error');
      _log.severe(said, null, stack);
    }
  }
}

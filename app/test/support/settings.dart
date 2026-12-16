import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one/settings/state/device_region.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// The settings of the device, kept in memory, with when each changed.
final class MemorySettings implements SettingsRepository {
  /// Settings that hold [values] already.
  new([Map<String, String> values = const {}]) : values = {...values};

  /// What they hold, by key.
  final Map<String, String> values;

  /// When each key was last changed.
  final Map<String, DateTime> changedAt = {};

  /// What [read] and [write] throw, if anything.
  Exception? failure;

  @override
  Future<Map<String, String>> read() async {
    if (failure case final failure?) throw failure;
    return {...values};
  }

  @override
  Future<void> write(
    Map<String, String?> changes, {
    required DateTime at,
  }) async {
    if (failure case final failure?) throw failure;
    for (final MapEntry(:key, :value) in changes.entries) {
      if (value == null) {
        values.remove(key);
      } else {
        values[key] = value;
      }
      changedAt[key] = at;
    }
  }
}

/// The user's own key of TMDB, kept in memory, or failing as told.
final class MemoryKeyVault implements ApiKeyVault {
  /// A vault holding [key].
  new([this.key]);

  /// The key kept.
  String? key;

  /// What [read] throws, if anything.
  VaultFailure? readFailure;

  /// What [keep] throws, if anything.
  VaultFailure? writeFailure;

  @override
  Future<String?> read() async {
    if (readFailure case final failure?) throw failure;
    return key;
  }

  @override
  Future<void> keep(String? key) async {
    if (writeFailure case final failure?) throw failure;
    this.key = key;
  }
}

/// Erases nothing: it notes what it was asked to erase.
final class RecordingEraser implements SourceEraser {
  /// The sources erased, in order.
  final List<SourceId> erased = [];

  @override
  Future<void> erase(SourceId source) async => erased.add(source);
}

/// A device set to French, in France: the reference box.
const DeviceRegion frenchDevice = (language: 'fr', country: 'FR');

/// The settings kept in [settings], the own key in [keys], and what is
/// erased noted by [eraser], in place of the device's, on a device set to
/// [region]: [frenchDevice] unless told.
List<Override> settingsOverrides({
  MemorySettings? settings,
  MemoryKeyVault? keys,
  RecordingEraser? eraser,
  DeviceRegion region = frenchDevice,
}) => [
  deviceRegionProvider.overrideWithValue(region),
  settingsRepositoryProvider.overrideWith(
    (ref) async => settings ?? MemorySettings(),
  ),
  apiKeyVaultProvider.overrideWithValue(keys ?? MemoryKeyVault()),
  sourceEraserProvider.overrideWith((ref) async => eraser ?? RecordingEraser()),
];

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:logging/logging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_sorting/state/home_country.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one/settings/state/device_region.dart';
import 'package:screen_one/subscriptions/data/catalog_importer.dart';
import 'package:screen_one/subscriptions/state/active_subscription.dart';
import 'package:screen_one_core/screen_one_core.dart';

export 'package:screen_one/subscriptions/data/catalog_importer.dart'
    show ImportPart;

part 'catalog_import.g.dart';

final _log = Logger('CatalogImport');

/// Imports the catalogs into the database of the device, away from the
/// interface. Tests import nothing.
@Riverpod(keepAlive: true)
Future<CatalogImporter> catalogImporter(Ref ref) async =>
    IsolateCatalogImporter(
      await ref.watch(databaseFileProvider.future),
      references: () async =>
          (await rootBundle.load(referencesAsset)).buffer.asUint8List(),
      home: homeCountryOf(ref.watch(deviceRegionProvider)),
    );

/// The iptv-org database of channels, reduced, that the app carries.
const referencesAsset = 'assets/references/channels.json.gz';

/// Where a part of the catalog stands, while it is imported.
enum PartState {
  /// Not begun yet.
  next,

  /// Being imported.
  running,

  /// In the database.
  ready,

  /// Not received this time.
  failed,
}

/// Where the import of a catalog stands.
@immutable
final class ImportProgress {
  /// The import of [parts], each where it stands, with how many [channels]
  /// arrived once they are ready.
  const new(this.parts, {this.channels});

  /// An import of [importing], about to begin: the other parts are already
  /// in the database.
  factory starting(Set<ImportPart> importing) => ImportProgress({
    for (final part in ImportPart.values)
      part: importing.contains(part) ? PartState.next : PartState.ready,
  });

  /// Where each part stands.
  final Map<ImportPart, PartState> parts;

  /// How many channels arrived, once they are ready.
  final int? channels;

  /// Whether every part is in the database, or failed.
  bool get ended => parts.values.every(
    (state) => state == PartState.ready || state == PartState.failed,
  );

  /// The progress once [news] is known.
  ImportProgress told(ImportNews news) => switch (news) {
    PartBegun(:final part) => _with(part, PartState.running),
    PartReady(part: ImportPart.channels, :final count) => ImportProgress({
      ...parts,
      ImportPart.channels: PartState.ready,
    }, channels: count),
    PartReady(:final part) => _with(part, PartState.ready),
    PartFailed(:final part) => _with(part, PartState.failed),
  };

  /// The progress once the import stopped: what was not ready failed.
  ImportProgress stopped() => ImportProgress({
    for (final MapEntry(key: part, value: state) in parts.entries)
      part: state == PartState.ready ? state : PartState.failed,
  }, channels: channels);

  ImportProgress _with(ImportPart part, PartState state) =>
      ImportProgress({...parts, part: state}, channels: channels);

  @override
  bool operator ==(Object other) =>
      other is ImportProgress &&
      other.channels == channels &&
      mapEquals(other.parts, parts);

  @override
  int get hashCode => Object.hash(
    channels,
    Object.hashAll([for (final part in ImportPart.values) parts[part]]),
  );
}

/// The parts of the catalog that are not all in the database: all of them,
/// when the channels are not.
Set<ImportPart> missingParts(Map<CatalogKind, DateTime> imported) {
  if (!imported.containsKey(CatalogKind.live)) return {...ImportPart.values};
  return {
    if (!imported.containsKey(CatalogKind.movie)) ImportPart.movies,
    if (!imported.containsKey(CatalogKind.series)) ImportPart.series,
  };
}

/// The hour of the night, on the device, from which a catalog is due for
/// its update (`DECISIONS.md`, point 6: « mise à jour automatique, chaque
/// nuit »).
const updateHour = 4;

/// How often the app looks, while it runs, whether a catalog is due.
const updateCheckEvery = Duration(hours: 1);

/// Whether a catalog imported at [importedAt] is due for its update at
/// [now]: the last [updateHour] on the device came after it. The app may be
/// closed then: the update comes at the next opening.
bool updateDue(DateTime importedAt, DateTime now) {
  final local = now.toLocal();
  final today = DateTime(local.year, local.month, local.day, updateHour);
  final night = today.isAfter(local)
      ? DateTime(local.year, local.month, local.day - 1, updateHour)
      : today;
  return importedAt.isBefore(night);
}

/// The import of the catalog of a subscription, while it runs and once it
/// ended; null before. One import at a time.
@Riverpod(keepAlive: true)
class CatalogImport extends _$CatalogImport {
  Timer? _checks;

  /// The subscriptions imported again since the app was launched, for
  /// [CatalogUpdate.everyLaunch].
  final _updatedThisLaunch = <SourceId>{};

  /// The import that runs, if any.
  Completer<void>? _running;

  /// Completes once no import runs: what a deleted subscription leaves is
  /// erased after its import.
  Future<void> idle() => _running?.future ?? Future.value();

  @override
  ImportProgress? build() {
    ref.onDispose(() => _checks?.cancel());
    return null;
  }

  /// Imports [parts] of the catalog of [subscription], unless an import
  /// runs already. Ends with the import, and tells whether it ran.
  Future<bool> start(
    XtreamSubscription subscription, {
    Set<ImportPart> parts = const {...ImportPart.values},
  }) async {
    if (state case final progress? when !progress.ended) return false;
    state = ImportProgress.starting(parts);
    final running = _running = Completer<void>();
    // Hidden from the logs of this isolate too.
    final source = subscription.source;
    final redactor = ref.read(redactorProvider)
      ..addSecret(source.username)
      ..addSecret(source.password);
    for (final server in source.servers) {
      redactor.addSecret(server.host);
    }
    try {
      final importer = await ref.read(catalogImporterProvider.future);
      await for (final news in importer.run(subscription, parts: parts)) {
        state = state!.told(news);
      }
    } on Object catch (error, stack) {
      // Not a part the provider did not give: the database, or the device.
      _log.severe(redactor.redact('The import stopped: $error'), null, stack);
      state = state!.stopped();
    } finally {
      _running = null;
      running.complete();
    }
    // What reads the catalogs reads them again, the first import included.
    _changed();
    return true;
  }

  /// Keeps the catalog of the subscription in use up to date while the app
  /// runs: imports what is missing, when [resuming], then looks now and
  /// every [updateCheckEvery] whether it is due ([update]). What reads the
  /// catalogs reads them again after each import ([CatalogRevision]).
  Future<void> keepUpToDate({required bool resuming}) async {
    if (_checks != null) return;
    _checks = Timer.periodic(updateCheckEvery, (_) => unawaited(update()));
    if (resuming) await resume();
    await update();
  }

  void _changed() {
    if (ref.mounted) ref.read(catalogRevisionProvider.notifier).changed();
  }

  /// Imports what is missing of the catalog of the subscription in use:
  /// the app was closed during its first import. Tells whether it
  /// imported.
  Future<bool> resume() => _withKept((subscription, imported) async {
    final missing = missingParts(imported);
    // One import at a time: the next one at the next launch.
    return missing.isNotEmpty && await start(subscription, parts: missing);
  });

  /// Imports again the whole catalog of the subscription in use, when it
  /// is due: as the settings say ([CatalogUpdate]), once a night went by
  /// since its channels were imported ([updateDue]) by default. Tells
  /// whether it imported.
  ///
  /// The import replaces what it receives, and keeps the rest: what the
  /// user chose stays, as « Mes chaînes » and the countries shown.
  Future<bool> update() => _withKept((subscription, imported) async {
    final channels = imported[CatalogKind.live];
    if (channels == null) return false;
    final settings = await ref.read(appSettingsProvider.future);
    final due = switch (settings.updateOf(subscription.id)) {
      CatalogUpdate.nightly => updateDue(
        channels,
        ref.read(clockProvider).now(),
      ),
      CatalogUpdate.everyLaunch => !_updatedThisLaunch.contains(
        subscription.id,
      ),
      CatalogUpdate.onDemand => false,
    };
    return due && await _startOnce(subscription);
  });

  /// Imports again the whole catalog of the subscription in use, now:
  /// « Mettre à jour maintenant ». Tells whether it imported; not while
  /// another import runs.
  Future<bool> updateNow() =>
      _withKept((subscription, imported) => _startOnce(subscription));

  Future<bool> _startOnce(XtreamSubscription subscription) {
    _updatedThisLaunch.add(subscription.id);
    return start(subscription);
  }

  /// Gives [visit] the Xtream subscription in use, with when each part of
  /// its catalog was imported. Tells whether it imported.
  Future<bool> _withKept(
    Future<bool> Function(
      XtreamSubscription subscription,
      Map<CatalogKind, DateTime> imported,
    )
    visit,
  ) async {
    final redactor = ref.read(redactorProvider);
    try {
      final active = await ref.read(activeSubscriptionProvider.future);
      if (active is! XtreamSubscription) return false;
      final catalog = await ref.read(catalogRepositoryProvider.future);
      return await visit(active, await catalog.importedAt(active.id));
    } on VaultFailure catch (failure) {
      // The opening of the app deals with it: « Bienvenue » again.
      _log.warning('The subscriptions could not be read: $failure');
    } on Exception catch (error, stack) {
      // The database could not be opened: tried again at the next check,
      // or the next launch.
      _log.severe(
        redactor.redact('The catalog could not be read: $error'),
        null,
        stack,
      );
    }
    return false;
  }
}

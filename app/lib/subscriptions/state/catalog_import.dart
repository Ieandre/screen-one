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
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sources/screen_one_sources.dart';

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
      places: ref.watch(videoPlaceVaultProvider),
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
  /// arrived once they are ready; the database had nothing of those
  /// [awaited] when it began.
  const new(this.parts, {this.channels, this.awaited = const {}});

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

  /// The parts the database had nothing of when the import began: until
  /// they come, the screens have nothing to show of them.
  final Set<ImportPart> awaited;

  /// Whether [part] is on its way, and nothing of it is there yet.
  bool awaits(ImportPart part) =>
      awaited.contains(part) &&
      (parts[part] == PartState.next || parts[part] == PartState.running);

  /// Whether [part] did not come, and nothing of it is there.
  bool lacks(ImportPart part) =>
      awaited.contains(part) && parts[part] == PartState.failed;

  /// The parts that did not come.
  Set<ImportPart> get failed => {
    for (final MapEntry(key: part, value: state) in parts.entries)
      if (state == PartState.failed) part,
  };

  /// Whether every part is in the database, or failed.
  bool get ended => parts.values.every(
    (state) => state == PartState.ready || state == PartState.failed,
  );

  /// The progress once [news] is known.
  ImportProgress told(ImportNews news) => switch (news) {
    PartBegun(:final part) => _with(part, PartState.running),
    PartReady(part: ImportPart.channels, :final count) => ImportProgress(
      {...parts, ImportPart.channels: PartState.ready},
      channels: count,
      awaited: awaited,
    ),
    PartReady(:final part) => _with(part, PartState.ready),
    PartFailed(:final part) => _with(part, PartState.failed),
  };

  /// The progress once the import stopped: what was not ready failed.
  ImportProgress stopped() => ImportProgress(
    {
      for (final MapEntry(key: part, value: state) in parts.entries)
        part: state == PartState.ready ? state : PartState.failed,
    },
    channels: channels,
    awaited: awaited,
  );

  /// The progress once [parts] are to be imported again.
  ImportProgress again(Set<ImportPart> parts) => ImportProgress(
    {...this.parts, for (final part in parts) part: PartState.next},
    channels: channels,
    awaited: awaited,
  );

  /// The progress once it is known that the database has nothing of
  /// [awaited].
  ImportProgress awaiting(Set<ImportPart> awaited) =>
      ImportProgress(parts, channels: channels, awaited: awaited);

  ImportProgress _with(ImportPart part, PartState state) => ImportProgress(
    {...parts, part: state},
    channels: channels,
    awaited: awaited,
  );

  @override
  bool operator ==(Object other) =>
      other is ImportProgress &&
      other.channels == channels &&
      setEquals(other.awaited, awaited) &&
      mapEquals(other.parts, parts);

  @override
  int get hashCode => Object.hash(
    channels,
    Object.hashAllUnordered(awaited),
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

/// The parts among [importing] that the database has nothing of, given when
/// each kind was [imported]. The guide comes with the first channels.
Set<ImportPart> awaitedParts(
  Set<ImportPart> importing,
  Map<CatalogKind, DateTime> imported,
) => {
  for (final part in importing)
    if (!imported.containsKey(switch (part) {
      ImportPart.channels || ImportPart.guide => CatalogKind.live,
      ImportPart.movies => CatalogKind.movie,
      ImportPart.series => CatalogKind.series,
    }))
      part,
};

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

  /// The subscription last asked for: the one the progress is about.
  Subscription? _asked;

  /// Counts what was asked: an import asked before the last one tells its
  /// progress no longer, and one still waiting for its turn is given up.
  var _turn = 0;

  /// Parts that failed wait for the end of this import, to be asked again.
  var _retrying = false;

  /// Completes once no import runs: what a deleted subscription leaves is
  /// erased after its import.
  Future<void> idle() async {
    while (_running != null) {
      await _running!.future;
    }
  }

  @override
  ImportProgress? build() {
    ref.onDispose(() => _checks?.cancel());
    return null;
  }

  /// Imports [parts] of the catalog of [subscription]. Ends with the
  /// import, and tells whether it ran.
  ///
  /// One import at a time: nothing more when this subscription is being
  /// imported already; after the import of another one, whose progress is
  /// told no longer.
  Future<bool> start(
    Subscription subscription, {
    Set<ImportPart> parts = const {...ImportPart.values},
  }) async {
    final busy = _running != null;
    if (busy && (_asked?.hasSourceOf(subscription) ?? false)) return false;
    final turn = ++_turn;
    _asked = subscription;
    _retrying = false;
    state = ImportProgress.starting(parts);
    if (busy) {
      await idle();
      if (!ref.mounted || turn != _turn) return false;
      final kept = await _isKept(subscription.id);
      if (!ref.mounted || turn != _turn) return false;
      if (!kept) {
        state = state!.stopped();
        return false;
      }
    }
    await _import(subscription, parts, turn);
    return true;
  }

  /// Imports again the parts that did not come, once the import that runs,
  /// if any, is over: « Réessayer ». The guide comes again with the
  /// channels. Tells whether it imported.
  Future<bool> retry() async {
    final subscription = _asked;
    final failed = state?.failed ?? const {};
    if (subscription == null || failed.isEmpty) return false;
    final parts = {
      ...failed,
      if (failed.contains(ImportPart.channels)) ImportPart.guide,
    };
    final turn = _turn;
    _retrying = true;
    state = state!.again(parts);
    await idle();
    if (!ref.mounted || turn != _turn) return false;
    _retrying = false;
    state = state!.again(parts);
    await _import(subscription, parts, turn);
    return true;
  }

  Future<void> _import(
    Subscription subscription,
    Set<ImportPart> parts,
    int turn,
  ) async {
    final running = _running = Completer<void>();
    void tell(ImportProgress Function(ImportProgress progress) change) {
      if (ref.mounted && turn == _turn) state = change(state!);
    }

    // Hidden from the logs of this isolate too.
    final redactor = ref.read(redactorProvider);
    switch (subscription) {
      case XtreamSubscription(:final source):
        redactor
          ..addSecret(source.username)
          ..addSecret(source.password);
        for (final server in source.servers) {
          redactor.addSecret(server.host);
        }
      case PlaylistSubscription(:final source):
        for (final link in [...source.playlists, ...source.guides]) {
          addLinkSecrets(redactor, link);
        }
    }
    // Whether what came last shows already.
    var shown = false;
    try {
      final catalog = await ref.read(catalogRepositoryProvider.future);
      final awaited = awaitedParts(
        parts,
        await catalog.importedAt(subscription.id),
      );
      tell((progress) => progress.awaiting(awaited));
      final importer = await ref.read(catalogImporterProvider.future);
      await for (final news in importer.run(subscription, parts: parts)) {
        tell((progress) => progress.told(news));
        // What the screens had nothing of shows as soon as it is there,
        // without waiting for the other parts; the guide comes last.
        if (news case PartReady(:final part)) {
          shown = part != ImportPart.guide && awaited.contains(part);
          if (shown) _changed();
        }
      }
    } on Object catch (error, stack) {
      // Not a part the provider did not give: the database, or the device.
      _log.severe(redactor.redact('The import stopped: $error'), null, stack);
    } finally {
      // What it did not tell of did not come, unless it is asked again.
      if (!_retrying) {
        tell((progress) => progress.ended ? progress : progress.stopped());
      }
      _running = null;
      running.complete();
    }
    // What reads the catalogs reads them again, the first import included.
    if (!shown) _changed();
  }

  Future<bool> _isKept(SourceId id) async {
    try {
      final kept = await ref.read(keptSubscriptionsProvider.future);
      return kept.any((it) => it.id == id);
    } on VaultFailure catch (failure) {
      _log.warning('The subscriptions could not be read: $failure');
      return false;
    }
  }

  /// Keeps the catalog of the subscription in use up to date while the app
  /// runs: imports what is missing, when [resuming], then looks now and
  /// every [updateCheckEvery] whether it is due ([update]). What reads the
  /// catalogs reads them again after each import ([CatalogRevision]).
  Future<void> keepUpToDate({required bool resuming}) async {
    if (_checks != null) return;
    _checks = Timer.periodic(updateCheckEvery, (_) => unawaited(_look()));
    if (resuming) await resume();
    await update();
  }

  /// Channels that never came are asked again; else the update, when due.
  Future<void> _look() async {
    final imported = await _withKept(
      (subscription, imported) async =>
          !imported.containsKey(CatalogKind.live) && await start(subscription),
    );
    if (!imported) await update();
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

  Future<bool> _startOnce(Subscription subscription) {
    _updatedThisLaunch.add(subscription.id);
    return start(subscription);
  }

  /// Gives [visit] the subscription in use, with when each part of
  /// its catalog was imported. Tells whether it imported.
  Future<bool> _withKept(
    Future<bool> Function(
      Subscription subscription,
      Map<CatalogKind, DateTime> imported,
    )
    visit,
  ) async {
    final redactor = ref.read(redactorProvider);
    try {
      final active = await ref.read(activeSubscriptionProvider.future);
      if (active == null) return false;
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

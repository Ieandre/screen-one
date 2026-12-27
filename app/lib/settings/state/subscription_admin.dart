import 'dart:async';

import 'package:logging/logging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one/subscriptions/state/active_subscription.dart';
import 'package:screen_one/subscriptions/state/catalog_import.dart';
import 'package:screen_one_account/screen_one_account.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'subscription_admin.g.dart';

final _log = Logger('SubscriptionAdmin');

/// What the settings change in the subscriptions kept (Paramètres ›
/// Abonnements). A change that cannot be kept throws
/// [VaultFailure.unwritable], and nothing changes.
@Riverpod(keepAlive: true)
class SubscriptionAdmin extends _$SubscriptionAdmin {
  @override
  void build() {}

  /// Uses the subscription [id]: the screens show its channels, movies and
  /// series at once. What is missing of its catalog is imported in the
  /// background, else it is updated when due.
  Future<void> use(SourceId id) async {
    await ref
        .read(appSettingsProvider.notifier)
        .change((settings) => settings.copyWith(activeSource: id));
    unawaited(_refresh());
  }

  /// Deletes the subscription [id], with what the device stores for it:
  /// its catalog, its TV guide, its channels, and what was watched and
  /// chosen with it. Another one is used, if any is left. Tells how many
  /// are left.
  Future<int> delete(SourceId id) async {
    await ref.read(keptSubscriptionsProvider.notifier).forget(id);
    await ref
        .read(appSettingsProvider.notifier)
        .change(
          (settings) => settings.copyWith(
            activeSource: settings.activeSource == id
                ? null
                : settings.activeSource,
            updates: {...settings.updates}..remove(id),
            setups: {...settings.setups}..remove(id),
          ),
        );
    // In the background: its import, if one runs, ends first.
    unawaited(erase(id));
    final left = await ref.read(keptSubscriptionsProvider.future);
    if (left.isNotEmpty) unawaited(_refresh());
    return left.length;
  }

  /// Adds [server] to the backup servers of the subscription [id], after
  /// the others.
  Future<void> addBackup(SourceId id, Uri server) => _edit(
    id,
    xtream: (source) => source.servers.contains(server)
        ? source
        : source.copyWith(servers: [...source.servers, server]),
    playlist: (source) => source.playlists.contains(server)
        ? source
        : source.copyWith(playlists: [...source.playlists, server]),
  );

  /// Takes [server] out of the backup servers of the subscription [id]. The
  /// main server stays.
  Future<void> removeBackup(SourceId id, Uri server) => _edit(
    id,
    xtream: (source) => source.copyWith(
      servers: [
        source.servers.first,
        ...source.servers.skip(1).where((it) => it != server),
      ],
    ),
    playlist: (source) => source.copyWith(
      playlists: [
        source.playlists.first,
        ...source.playlists.skip(1).where((it) => it != server),
      ],
    ),
  );

  /// Sends [userAgent] to the provider of the subscription [id], or the
  /// app's own when null.
  Future<void> setUserAgent(SourceId id, String? userAgent) => _edit(
    id,
    xtream: (source) => source.copyWith(userAgent: userAgent),
    playlist: (source) => source.copyWith(userAgent: userAgent),
  );

  /// Reads the TV guide of the subscription [id] at [guides], or the
  /// provider's own when empty. The next update reads it.
  Future<void> setGuides(SourceId id, List<Uri> guides) => _edit(
    id,
    xtream: (source) => source.copyWith(guides: guides),
    playlist: (source) => source.copyWith(guides: guides),
  );

  Future<void> _edit(
    SourceId id, {
    required XtreamSource Function(XtreamSource source) xtream,
    required PlaylistSource Function(PlaylistSource source) playlist,
  }) async {
    final kept = await ref.read(keptSubscriptionsProvider.future);
    final before = kept.where((it) => it.id == id).firstOrNull;
    if (before == null) return;
    final now = ref.read(clockProvider).now();
    final after = switch (before) {
      XtreamSubscription(:final source) => Subscription.xtream(
        xtream(source),
        modifiedAt: now,
      ),
      PlaylistSubscription(:final source) => Subscription.playlist(
        playlist(source),
        modifiedAt: now,
      ),
    };
    if (after.hasSourceOf(before)) return;
    await ref.read(keptSubscriptionsProvider.notifier).keep(after);
  }

  Future<void> _refresh() async {
    final import = ref.read(catalogImportProvider.notifier);
    if (!await import.resume()) await import.update();
  }

  /// Does what another device of the account did: its subscriptions are
  /// those of this one too.
  Future<void> follow(SubscriptionChanges changes) async {
    final before = await ref.read(activeSubscriptionProvider.future);
    final kept = ref.read(keptSubscriptionsProvider.notifier);
    for (final subscription in changes.kept) {
      await kept.keep(subscription);
    }
    SourceId? now(SourceId? id) =>
        changes.joined[id] ?? (changes.forgotten.contains(id) ? null : id);
    await ref
        .read(appSettingsProvider.notifier)
        .change(
          (settings) => settings.copyWith(
            activeSource: now(settings.activeSource),
            updates: {
              for (final MapEntry(:key, :value) in settings.updates.entries)
                ?now(key): value,
            },
            setups: {
              for (final MapEntry(:key, :value) in settings.setups.entries)
                ?now(key): value,
            },
          ),
        );
    for (final id in changes.joined.keys) {
      await kept.forget(id);
      // What was watched with it is already under its other id.
      unawaited(erase(id));
    }
    for (final id in changes.forgotten) {
      await kept.forget(id);
      await erase(id);
    }
    final after = await ref.read(activeSubscriptionProvider.future);
    if (after == null) return;
    if (before != null && before.id == after.id) {
      if (before.hasSourceOf(after)) return;
      unawaited(ref.read(catalogImportProvider.notifier).start(after));
    } else {
      unawaited(_refresh());
    }
  }

  /// Erases what the device stores for the subscription [id], once its
  /// import, if one runs, is over.
  Future<void> erase(SourceId id) async {
    try {
      await ref.read(catalogImportProvider.notifier).idle();
      final eraser = await ref.read(sourceEraserProvider.future);
      await eraser.erase(id);
    } on Exception catch (error, stack) {
      // What is left takes room, but shows nowhere: no subscription has
      // this id any more.
      _log.severe(
        ref
            .read(redactorProvider)
            .redact('A deleted subscription could not be erased: $error'),
        null,
        stack,
      );
    }
    if (ref.mounted) ref.read(catalogRevisionProvider.notifier).changed();
  }
}

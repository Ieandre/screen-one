import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';

/// « Récentes » of a profile, for each source, kept in the local database.
final class RecentChannelsStore implements RecentChannelsRepository {
  /// The lists of [profile] kept in [_database].
  const new(this._database, {required this.profile});

  final ScreenOneDatabase _database;

  /// The profile whose lists they are.
  final ProfileId profile;

  $RecentChannelsTable get _channels => _database.recentChannels;

  @override
  Future<List<RecentChannel>> recent(SourceId source) async {
    final rows =
        await (_database.select(_channels)
              ..where(
                (c) =>
                    c.profileId.equals(profile.value) &
                    c.sourceId.equals(source.value),
              )
              ..orderBy([
                (c) => OrderingTerm.desc(c.modifiedAt),
                (c) => OrderingTerm.asc(c.channel),
              ])
              ..limit(recentChannelsKept))
            .get();
    return [
      for (final row in rows)
        (
          channel: row.channel,
          list: row.list,
          watchedAt: fromSeconds(row.modifiedAt)!,
        ),
    ];
  }

  @override
  Future<void> watched(
    SourceId source,
    String channel, {
    required String list,
    required DateTime at,
  }) => _database.transaction(() async {
    await _database
        .into(_channels)
        .insertOnConflictUpdate(
          RecentChannelsCompanion.insert(
            profileId: profile.value,
            sourceId: source.value,
            channel: channel,
            list: list,
            modifiedAt: toSeconds(at)!,
          ),
        );
    // Beyond the last ones, a channel is no longer recent.
    final kept = await recent(source);
    await (_database.delete(_channels)..where(
          (c) =>
              c.profileId.equals(profile.value) &
              c.sourceId.equals(source.value) &
              c.channel.isNotIn([for (final row in kept) row.channel]),
        ))
        .go();
  });
}

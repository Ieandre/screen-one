import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';

/// How many videos are read at once: SQLite limits the variables of a query.
const _idsAtOnce = 500;

/// The videos of the playlists, in the local database.
final class PlaylistVideoStore implements PlaylistVideoRepository {
  /// Reads the videos of [_database].
  const new(this._database);

  final ScreenOneDatabase _database;

  @override
  Future<Map<int, VideoSpot>> spots(
    SourceId source,
    CatalogKind kind,
    Iterable<int> ids,
  ) async {
    final key = await _database.sourceKey(source);
    if (key == null) return const {};
    final table = _database.playlistVideos;
    final wanted = ids.toList();
    return {
      for (var start = 0; start < wanted.length; start += _idsAtOnce)
        for (final row
            in await (_database.select(table)..where(
                  (video) =>
                      video.source.equals(key) &
                      video.kind.equalsValue(kind) &
                      video.itemId.isIn(wanted.skip(start).take(_idsAtOnce)),
                ))
                .get())
          row.itemId: (place: row.place, file: row.file),
    };
  }

  @override
  Future<List<ProviderEpisode>> episodes(SourceId source, int seriesId) async {
    final key = await _database.sourceKey(source);
    if (key == null) return const [];
    final rows =
        await (_database.select(_database.playlistVideos)
              ..where(
                (video) =>
                    video.source.equals(key) & video.seriesId.equals(seriesId),
              )
              ..orderBy([
                (video) => OrderingTerm.asc(video.season),
                (video) => OrderingTerm.asc(video.number),
                (video) => OrderingTerm.asc(video.itemId),
              ]))
            .get();
    return [
      for (final row in rows)
        if ((row.season, row.number) case (final season?, final number?))
          ProviderEpisode(
            id: row.itemId,
            season: season,
            number: number,
            title: row.title,
            extension: switch (row.file.lastIndexOf('.')) {
              -1 => null,
              final dot => row.file.substring(dot + 1),
            },
            picture: uriOf(row.picture),
          ),
    ];
  }
}

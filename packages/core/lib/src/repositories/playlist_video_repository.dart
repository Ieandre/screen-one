import 'package:screen_one_core/src/catalog/catalog_entries.dart';
import 'package:screen_one_core/src/catalog/listed_video.dart';
import 'package:screen_one_core/src/catalog/provider_details.dart';
import 'package:screen_one_core/src/sources/xtream_source.dart';

/// The videos of the playlists, as stored on the device: a playlist gives an
/// address for each, where an API makes them from an identifier.
abstract interface class PlaylistVideoRepository {
  /// Where the videos [ids] of [kind] are. Those the playlist no longer has
  /// are missing. For [CatalogKind.series], the identifiers are those of
  /// episodes.
  Future<Map<int, VideoSpot>> spots(
    SourceId source,
    CatalogKind kind,
    Iterable<int> ids,
  );

  /// The episodes of the series [seriesId], by season then by number.
  Future<List<ProviderEpisode>> episodes(SourceId source, int seriesId);
}

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:screen_one_core/src/catalog/catalog_entries.dart';
import 'package:screen_one_core/src/catalog/provider_details.dart';

part 'listed_video.freezed.dart';

/// Where a video of a playlist is: the number of its place, and the name of
/// its file there (empty when the place says it all).
typedef VideoSpot = ({int place, String file});

/// A video of a playlist, ready to be stored: what it is, and where.
@freezed
sealed class ListedVideo with _$ListedVideo {
  /// A live channel.
  const factory channel(LiveEntry entry, VideoSpot spot) = ListedChannel;

  /// A movie.
  const factory movie(MovieEntry entry, VideoSpot spot) = ListedMovie;

  /// An episode of the series [seriesId].
  const factory episode(int seriesId, ProviderEpisode episode, VideoSpot spot) =
      ListedEpisode;
}

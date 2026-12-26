import 'package:screen_one_core/src/metadata/episode_segments.dart';

/// The source of the segments of the episodes (TheIntroDB, DECISIONS.md,
/// point 5), behind an interface: it can be replaced without touching the
/// rest of the app.
abstract interface class SegmentService {
  /// The segments of the episode [episode] of the season [season] of the
  /// series [seriesId], numbered as the metadata source does; empty when
  /// nobody timed it. [duration] is the length of the video played: the
  /// cut closest to it is chosen.
  ///
  /// Throws a `MetadataFailure` when the source cannot answer.
  Future<EpisodeSegments> episode(
    int seriesId, {
    required int season,
    required int episode,
    required Duration duration,
  });
}

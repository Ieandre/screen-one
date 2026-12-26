import 'package:freezed_annotation/freezed_annotation.dart';

part 'episode_segments.freezed.dart';

/// What the player offers to skip.
enum SkipKind {
  /// What happened in the episodes before.
  recap,

  /// The opening titles.
  intro,
}

/// A part of an episode the viewer may skip.
@freezed
abstract class SkipSegment with _$SkipSegment {
  /// The part of [kind], from [start] to [end].
  const factory({
    required SkipKind kind,
    required Duration start,
    required Duration end,
  }) = _SkipSegment;
}

/// Where the parts of an episode are, as viewers timed them.
@freezed
abstract class EpisodeSegments with _$EpisodeSegments {
  /// Creates the segments of an episode.
  const factory({
    /// The length of the video they were timed on: another cut of the
    /// episode does not match them. Null when it is not known.
    Duration? duration,

    /// What can be skipped, in the order of the episode.
    @Default(<SkipSegment>[]) List<SkipSegment> skips,

    /// Where the end credits start.
    Duration? credits,
  }) = _EpisodeSegments;
}

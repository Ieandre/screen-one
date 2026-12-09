import 'package:screen_one_core/src/guide/guide_items.dart';
import 'package:screen_one_core/src/sources/xtream_source.dart';

/// What the stored TV guide of a source covers.
typedef GuideCoverage = ({
  /// When the guide was stored.
  DateTime importedAt,

  /// Number of programs.
  int programs,

  /// Start of the first program; null when there is none.
  DateTime? from,

  /// End of the last program; null when there is none.
  DateTime? until,
});

/// The TV guide of the sources, as stored on the device.
///
/// Channels are named by their guide identifier, the `guideId` of their
/// catalog entries. Identifiers are compared without case: guides and
/// playlists do not always write them alike.
///
/// A guide holds hundreds of thousands of programs: it is always read for a
/// few channels at a time, the ones on screen (DECISIONS.md, point 9).
abstract interface class GuideRepository {
  /// The programs of each channel of [channelIds] that are on at some time
  /// between [from] and [until], by order of start.
  ///
  /// Every channel asked for is in the result, with no program when the
  /// guide has none for it.
  Future<Map<String, List<GuideProgram>>> programs(
    SourceId source,
    Iterable<String> channelIds, {
    required DateTime from,
    required DateTime until,
  });

  /// For each channel of [channelIds], the program on at [at], if any,
  /// then the [next] ones after it.
  ///
  /// Every channel asked for is in the result, with no program when the
  /// guide has none for it.
  Future<Map<String, List<GuideProgram>>> onNow(
    SourceId source,
    Iterable<String> channelIds, {
    required DateTime at,
    int next = 2,
  });

  /// What the stored guide of [source] covers; null when it has none.
  Future<GuideCoverage?> coverage(SourceId source);
}

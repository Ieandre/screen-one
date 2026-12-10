import 'package:screen_one_core/src/sources/xtream_source.dart';

/// How many channels « Récentes » keeps for a source.
const recentChannelsKept = 12;

/// A channel watched lately: its key (`ChannelKey`), the list it was
/// played from, as the screens name it, and when.
typedef RecentChannel = ({String channel, String list, DateTime watchedAt});

/// The channels watched lately, for each source: « Récentes » in the TV
/// guide, and the channel it opens on (DECISIONS.md, point 6).
///
/// The list is personal data: each channel keeps when it was last watched,
/// under the identifier of its source (DECISIONS.md, point 7).
abstract interface class RecentChannelsRepository {
  /// The channels of [source] watched lately, the last one first: the
  /// [recentChannelsKept] last ones.
  Future<List<RecentChannel>> recent(SourceId source);

  /// Notes that the channel of [source] whose key is [channel] was played
  /// at [at], from the list [list]. Only the [recentChannelsKept] last
  /// ones are kept.
  Future<void> watched(
    SourceId source,
    String channel, {
    required String list,
    required DateTime at,
  });
}

import 'package:screen_one_core/src/sources/xtream_source.dart';

/// « Mes chaînes », for each source: the channels to zap through, numbered
/// as on a TV box (DECISIONS.md, point 8).
///
/// Channels are named by their key (`ChannelKey`). The list is personal
/// data: each channel keeps when it was last numbered or removed, under
/// the identifier of its source (DECISIONS.md, point 7).
abstract interface class MyChannelsRepository {
  /// The number of each channel of « Mes chaînes » for [source], by the
  /// key of the channel; null before the user set them.
  Future<Map<String, int>?> numbers(SourceId source);

  /// Sets « Mes chaînes » for [source] to [numbers], by the key of each
  /// channel, and no other channel, as set [at].
  Future<void> keep(
    SourceId source,
    Map<String, int> numbers, {
    required DateTime at,
  });
}

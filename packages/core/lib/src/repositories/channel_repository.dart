import 'package:screen_one_core/src/channels/sorted_channel.dart';
import 'package:screen_one_core/src/sources/xtream_source.dart';

/// What a sorting did with the provider's entries, in numbers.
typedef SortingFigures = ({
  /// The provider's entries.
  int entries,

  /// The provider's categories that hold entries.
  int categories,

  /// Decorations listed as channels, left out.
  int separators,

  /// Entries that are not channels, left out.
  int junk,

  /// Channels whose names differed by a typo, gathered.
  int typos,
});

/// The live channels of the sources, once sorted, as stored on the device.
abstract interface class ChannelRepository {
  /// A page of the channels of [source], in the provider's order.
  Future<List<SortedChannel>> channels(
    SourceId source, {
    int offset = 0,
    int limit = 100,
  });

  /// How many channels each country or region of [source] has, adult
  /// channels left out.
  Future<Map<String, int>> countries(SourceId source);

  /// How many channels each genre of [source] has.
  Future<Map<ChannelGenre, int>> genres(SourceId source);

  /// What the last sorting of [source] did, and when; null before the
  /// first one.
  Future<({DateTime sortedAt, SortingFigures figures})?> lastSorting(
    SourceId source,
  );
}

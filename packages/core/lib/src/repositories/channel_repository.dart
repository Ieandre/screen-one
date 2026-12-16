import 'package:screen_one_core/src/channels/sorted_channel.dart';
import 'package:screen_one_core/src/channels/sorting_example.dart';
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

/// A category of the provider's live channels (« Listes du fournisseur »):
/// its `id` and `name` as the provider gives them, the `channels` it holds
/// once sorted, and its `entries` in the provider's list.
typedef ProviderCategory = ({
  String id,
  String name,
  int channels,
  int entries,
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

  /// How many channels each genre of [source] has; only those of
  /// [countries], when given.
  Future<Map<ChannelGenre, int>> genres(
    SourceId source, {
    Set<String>? countries,
  });

  /// The channels of [genre] in [countries] of [source], in the provider's
  /// order.
  Future<List<SortedChannel>> channelsOfGenre(
    SourceId source,
    ChannelGenre genre, {
    required Set<String> countries,
  });

  /// What the last sorting of [source] did, and when; null before the
  /// first one.
  Future<({DateTime sortedAt, SortingFigures figures})?> lastSorting(
    SourceId source,
  );

  /// Examples of what the last sorting of [source] did, on entries of the
  /// provider's list; none before the first one.
  Future<List<SortingExample>> examples(SourceId source);

  /// How many channels of [source] announce a match that starts from
  /// [from] to [to], [to] left out.
  Future<int> countMatches(
    SourceId source, {
    required DateTime from,
    required DateTime to,
  });

  /// The channels of [source] in [country] with a number in that country
  /// (the TNT in France), by that number.
  Future<List<SortedChannel>> numberedChannels(SourceId source, String country);

  /// The channels of [source] in [country] named as in [names], in the
  /// order of [names]; a name the source lacks is left out.
  Future<List<SortedChannel>> channelsNamed(
    SourceId source, {
    required String country,
    required List<String> names,
  });

  /// The channels of [source] whose key (`ChannelKey`) is in [keys], by
  /// their key; a key the source lacks is left out.
  Future<Map<String, SortedChannel>> channelsWithKeys(
    SourceId source,
    Iterable<String> keys,
  );

  /// The provider's categories of live channels of [source] that hold
  /// channels of [countries], in the provider's order, with the channels
  /// of [countries] they hold; adult channels left out, unless [adults].
  Future<List<ProviderCategory>> providerCategories(
    SourceId source, {
    required Set<String> countries,
    bool adults = false,
  });

  /// The channels of [countries] in the provider's category [categoryId] of
  /// [source], in the provider's order; adult channels left out, unless
  /// [adults].
  Future<List<SortedChannel>> channelsOfCategory(
    SourceId source,
    String categoryId, {
    required Set<String> countries,
    bool adults = false,
  });
}

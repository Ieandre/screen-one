import 'package:freezed_annotation/freezed_annotation.dart';

part 'sorted_channel.freezed.dart';

/// The genres of live channels, in the order the screens show them.
///
/// Stored by name: values can be added or reordered, never renamed.
enum ChannelGenre {
  /// General channels.
  general,

  /// News.
  news,

  /// Sports.
  sports,

  /// Movies.
  movies,

  /// Series.
  series,

  /// Kids.
  kids,

  /// Documentaries.
  documentaries,

  /// Music.
  music,

  /// Entertainment.
  entertainment,

  /// Regional and local channels.
  regional,

  /// Event channels: a match or a show on some days, nothing in between.
  events,

  /// Channels that loop on one show or one kind of film, day and night.
  nonStop,

  /// Channels the sorting could not place.
  other,

  /// Adult channels, hidden behind the parental code.
  adult,
}

/// The picture quality of a version of a channel, best first.
///
/// Stored by name: values can be added or reordered, never renamed.
enum ChannelQuality {
  /// 4K, also written UHD.
  uhd,

  /// Full HD, 1080 lines.
  fullHd,

  /// HD, 720 lines.
  hd,

  /// HEVC (H.265), whatever the definition.
  hevc,

  /// Standard definition.
  sd,

  /// The provider does not say.
  unknown,
}

/// The names of the subgroups that are words, not brands: the screens
/// translate them.
///
/// Stored by name: values can be added or reordered, never renamed.
enum SubgroupName {
  /// Football events.
  football,

  /// Sports events from Latin America.
  latinSports,

  /// Sports events from Asia.
  asianSports,

  /// Events of several sports.
  multisport,

  /// The Olympic Games.
  olympics,

  /// Formula 1 and MotoGP.
  formula1AndMotoGp,

  /// Christmas channels.
  christmas,

  /// Religious channels.
  religious,

  /// The French overseas departments and territories.
  overseas,

  /// Local channels.
  local,

  /// Channels that loop on a series.
  series,
}

/// A subgroup of a genre, such as Sports › beIN SPORTS.
@freezed
sealed class ChannelSubgroup with _$ChannelSubgroup {
  /// A brand, shown as it is written.
  const factory brand(String name) = BrandSubgroup;

  /// A subgroup that the screens name in the language of the app.
  const factory named(SubgroupName name) = NamedSubgroup;
}

/// One of the provider's streams of a channel.
@freezed
abstract class ChannelVersion with _$ChannelVersion {
  /// Creates a version.
  const factory({
    /// The provider's stream.
    required int streamId,
    required ChannelQuality quality,

    /// Whether the provider marks it as a backup.
    @Default(false) bool backup,
  }) = _ChannelVersion;
}

/// A match or a show that an event channel announces in its name.
@freezed
abstract class ChannelEvent with _$ChannelEvent {
  /// Creates an event.
  const factory({
    /// The title, such as « Lens – Lille ».
    required String title,

    /// The competition, such as « Ligue 1 », if the name gives it.
    String? competition,

    /// When it starts, if the name gives it.
    DateTime? start,

    /// When it is expected to end, from the start and the sport.
    DateTime? end,
  }) = _ChannelEvent;
}

/// A live channel once sorted: the provider's entries of one channel,
/// gathered under a clean name, with a country and a genre.
@freezed
abstract class SortedChannel with _$SortedChannel {
  /// Creates a sorted channel.
  const factory({
    /// The clean name, such as « TF1 » for « FR| TF1 FHD ᴿᴬᵂ ».
    required String name,

    /// The country or region: an ISO 3166 code, or one of the regions
    /// that the sorting reads in the provider's categories (`INT`, `ARB`…).
    required String country,
    required ChannelGenre genre,

    /// The versions, the one to play first at the head.
    required List<ChannelVersion> versions,
    ChannelSubgroup? subgroup,

    /// The provider's categories where the channel appears.
    @Default(<String>[]) List<String> categoryIds,

    /// Identifiers of the channel in the TV guide.
    @Default(<String>[]) List<String> guideIds,

    /// Number in its country: on the TNT in France, in the official
    /// numbering where the country has one, else in the usual order.
    int? countryNumber,

    /// The provider's channel number.
    int? providerNumber,
    Uri? logo,

    /// The match or show that the channel announces.
    ChannelEvent? event,

    /// Whether it is the feed of a French channel for the French West
    /// Indies: the screens add the region to its name.
    @Default(false) bool caribbeanFeed,
  }) = _SortedChannel;
}

/// What names a channel from one import to the next.
extension ChannelKey on SortedChannel {
  /// Its country and its clean name, which the sorting gives once to a
  /// channel: they outlive the provider's streams, which may change. The
  /// feed for the French West Indies is a channel of its own.
  String get key => [country, name, if (caribbeanFeed) 'caribbean'].join('/');
}

/// The qualities that a channel offers, as the screens show them.
extension ChannelQualities on SortedChannel {
  /// The qualities of the versions, best first. An unknown quality is left
  /// out when another one is known.
  List<ChannelQuality> get qualities {
    final found = {for (final version in versions) version.quality};
    if (found.length > 1) found.remove(ChannelQuality.unknown);
    return found.toList()..sort((a, b) => a.index.compareTo(b.index));
  }

  /// Whether a version is a backup.
  bool get hasBackup => versions.any((version) => version.backup);
}

import 'package:intl/intl.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// What the app says of a sorted channel: its genre, its versions, the
/// match it announces.
extension ChannelText on AppLocalizations {
  /// The name of [genre]: « Généralistes ».
  String genreName(ChannelGenre genre) => switch (genre) {
    ChannelGenre.general => genreGeneral,
    ChannelGenre.news => genreNews,
    ChannelGenre.sports => genreSports,
    ChannelGenre.movies => genreMovies,
    ChannelGenre.series => genreSeries,
    ChannelGenre.kids => genreKids,
    ChannelGenre.documentaries => genreDocumentaries,
    ChannelGenre.music => genreMusic,
    ChannelGenre.entertainment => genreEntertainment,
    ChannelGenre.regional => genreRegional,
    ChannelGenre.events => genreEvents,
    ChannelGenre.nonStop => genreNonStop,
    ChannelGenre.other => genreOther,
    ChannelGenre.adult => genreAdult,
  };

  /// The name of [subgroup]: its brand, « Canal+ Sport », or « Football ».
  String subgroupName(ChannelSubgroup subgroup) => switch (subgroup) {
    BrandSubgroup(:final name) => name,
    NamedSubgroup(:final name) => switch (name) {
      SubgroupName.football => subgroupFootball,
      SubgroupName.latinSports => subgroupLatinSports,
      SubgroupName.asianSports => subgroupAsianSports,
      SubgroupName.multisport => subgroupMultisport,
      SubgroupName.olympics => subgroupOlympics,
      SubgroupName.formula1AndMotoGp => subgroupFormula1AndMotoGp,
      SubgroupName.christmas => subgroupChristmas,
      SubgroupName.religious => subgroupReligious,
      SubgroupName.overseas => subgroupOverseas,
      SubgroupName.local => subgroupLocal,
      SubgroupName.series => subgroupSeries,
    },
  };

  /// Where [channel] is: « Sport › Canal+ Sport ».
  String channelPath(SortedChannel channel) => switch (channel.subgroup) {
    null => genreName(channel.genre),
    final subgroup => genrePath(
      genreName(channel.genre),
      subgroupName(subgroup),
    ),
  };

  /// The name of [quality]: « FHD ».
  String qualityName(ChannelQuality quality) => switch (quality) {
    ChannelQuality.uhd => qualityUhd,
    ChannelQuality.fullHd => qualityFullHd,
    ChannelQuality.hd => qualityHd,
    ChannelQuality.hevc => qualityHevc,
    ChannelQuality.sd => qualitySd,
    ChannelQuality.unknown => qualityUnknown,
  };

  /// The versions of [channel], best first, then its backups:
  /// « 4K  ·  FHD  ·  Secours ».
  String versionsOf(SortedChannel channel) => [
    for (final quality in channel.qualities) qualityName(quality),
    if (channel.hasBackup) qualityBackup,
  ].join('  ·  ');

  /// The match [channel] announces, at the time of the device: « Ligue 1
  /// · Lens – Lille · 21:00 ». Null if it announces none.
  String? matchOf(SortedChannel channel) {
    final event = channel.event;
    if (event == null) return null;
    final start = event.start;
    final time = start == null
        ? null
        : DateFormat.Hm(localeName).format(start.toLocal());
    final competition = event.competition;
    return switch ((competition, time)) {
      (final competition?, final time?) => exampleEvent(
        competition,
        event.title,
        time,
      ),
      (null, final time?) => exampleEventNoCompetition(event.title, time),
      (final competition?, null) => exampleEventNoTime(
        competition,
        event.title,
      ),
      (null, null) => event.title,
    };
  }
}

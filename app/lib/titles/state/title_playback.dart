import 'package:screen_one/player/state/playback_plan.dart';
import 'package:screen_one/titles/state/title_logic.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';

/// What plays the movie [work] of [source], named [title]: one item, that
/// [request] plays.
///
/// [metadataId] is the movie in the metadata source, if it is matched.
/// [info] is the provider's page of the version, if read; [fromStart] plays
/// it from its start, whatever was watched.
PlaybackPlan moviePlan({
  required MediaRequest request,
  required SourceId source,
  required Work work,
  required String title,
  required String language,
  MovieInfo? info,
  String? overview,
  Uri? picture,
  int? metadataId,
  Uri? logo,
  Duration? duration,
  bool fromStart = false,
}) => PlaybackPlan(
  source: source,
  kind: CatalogKind.movie,
  work: work.key,
  language: language,
  metadataId: metadataId,
  logo: logo,
  fromStart: fromStart,
  items: [
    PlayItem(
      key: WatchKey(kind: CatalogKind.movie, work: work.key),
      request: request,
      title: title,
      overview: overview,
      picture: picture,
      duration: duration ?? info?.duration,
    ),
  ],
);

/// What plays the series [work], named [title]: each of its [episodes] (in
/// order) that [requests] plays, by identifier, from the one at [start].
/// Null when nothing plays that one.
///
/// [details] are the episodes the metadata source describes, by season and
/// number: their titles, summaries and stills come first. [metadataId] is
/// the series there.
PlaybackPlan? seriesPlan({
  required Map<int, MediaRequest> requests,
  required SourceId source,
  required Work work,
  required List<ProviderEpisode> episodes,
  required int start,
  required String title,
  required String language,
  Map<(int, int), EpisodeDetails> details = const {},
  int? metadataId,
  Uri? logo,
  bool fromStart = false,
}) {
  if (!requests.containsKey(episodes[start].id)) return null;
  return PlaybackPlan(
    source: source,
    kind: CatalogKind.series,
    work: work.key,
    language: language,
    metadataId: metadataId,
    logo: logo,
    start: episodes
        .take(start)
        .where((episode) => requests.containsKey(episode.id))
        .length,
    fromStart: fromStart,
    items: [
      for (final episode in episodes)
        if ((requests[episode.id], details[(episode.season, episode.number)])
            case (final request?, final described))
          PlayItem(
            key: episodeKey(work.key, episode),
            request: request,
            title: title,
            season: episode.season,
            episode: episode.number,
            episodeTitle: described?.title ?? episodeTitleOf(episode.title),
            overview: described?.overview ?? episode.plot,
            picture: described?.still ?? episode.picture,
            duration: episode.duration ?? described?.runtime,
          ),
    ],
  );
}

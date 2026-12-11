import 'package:screen_one/player/state/playback_plan.dart';
import 'package:screen_one/titles/state/title_logic.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';
import 'package:screen_one_sources/screen_one_sources.dart';

/// What the player is asked for a video of [source] at [address]: never
/// live, with the user agent of the source.
MediaRequest titleRequest(XtreamSource source, Uri address) => MediaRequest(
  address,
  userAgent: source.userAgent ?? XtreamClient.defaultUserAgent,
);

/// What plays the movie [work] in its [version], named [title]: one item.
///
/// [info] is the provider's page of the version, if read; [fromStart] plays
/// it from its start, whatever was watched.
PlaybackPlan moviePlan({
  required XtreamClient client,
  required XtreamSource source,
  required Work work,
  required WorkVersion version,
  required String title,
  required String language,
  MovieInfo? info,
  String? overview,
  Uri? picture,
  Uri? logo,
  Duration? duration,
  bool fromStart = false,
}) => PlaybackPlan(
  source: source.id,
  kind: CatalogKind.movie,
  work: work.key,
  language: language,
  logo: logo,
  fromStart: fromStart,
  items: [
    PlayItem(
      key: WatchKey(kind: CatalogKind.movie, work: work.key),
      request: titleRequest(
        source,
        client.movieUrl(
          MovieEntry(
            streamId: version.id,
            name: title,
            containerExtension: version.extension ?? info?.extension,
          ),
        ),
      ),
      title: title,
      overview: overview,
      picture: picture,
      duration: duration ?? info?.duration,
    ),
  ],
);

/// What plays the series [work], named [title]: each of its [episodes] (in
/// order), from the one at [start].
///
/// [details] are the episodes the metadata source describes, by season and
/// number: their titles, summaries and stills come first.
PlaybackPlan seriesPlan({
  required XtreamClient client,
  required XtreamSource source,
  required Work work,
  required List<ProviderEpisode> episodes,
  required int start,
  required String title,
  required String language,
  Map<(int, int), EpisodeDetails> details = const {},
  Uri? logo,
  bool fromStart = false,
}) => PlaybackPlan(
  source: source.id,
  kind: CatalogKind.series,
  work: work.key,
  language: language,
  logo: logo,
  start: start,
  fromStart: fromStart,
  items: [
    for (final episode in episodes)
      if (details[(episode.season, episode.number)] case final described)
        PlayItem(
          key: episodeKey(work.key, episode),
          request: titleRequest(source, client.episodeUrl(episode)),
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

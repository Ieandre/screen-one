import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/player/state/playback_plan.dart';
import 'package:screen_one/titles/state/title_logic.dart';
import 'package:screen_one/titles/state/title_page_state.dart';
import 'package:screen_one/titles/state/title_playback.dart';
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one/titles/state/title_services.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'resume_plan.g.dart';

/// How long the playback waits for what the metadata source says of a
/// title: it plays as well without.
const metadataPatience = Duration(seconds: 2);

/// What plays the work [work] of [kind] from where it was left, as the main
/// button of its page does, from another screen: a movie, or a series from
/// the episode that resumes. What was finished plays again from its start.
///
/// Null when it cannot be played from there: it left the catalog, or the
/// provider does not give its episodes. Its page says more.
@riverpod
Future<PlaybackPlan?> resumePlan(
  Ref ref,
  CatalogKind kind,
  WorkKey work,
) async {
  final language = ref.watch(viewerLanguageProvider);
  final metadata = ref.watch(metadataLanguageProvider);
  final how = ref.watch(versionChoiceProvider);
  final source = await ref.watch(titleSourceProvider.future);
  final client = await ref.watch(titleClientProvider.future);
  final title = await ref.watch(titleWorkProvider(kind, work).future);
  if (source == null || client == null || title == null) return null;
  final versions = title.work.versions;
  if (versions.isEmpty) return null;
  final version = shownVersion(
    versions,
    await ref.watch(titleVersionProvider(kind, work).future),
    how,
  );
  final kept = await ref.watch(titleProgressProvider(kind, work).future);
  final id = title.metadata?.id;
  final details = id == null
      ? null
      : await _soon(ref.watch(showcaseDetailsProvider(kind, id).future));
  final summary = details?.summary ?? title.metadata;
  final name = summary?.title ?? title.work.title;
  if (kind != CatalogKind.series) {
    // The page of the provider only tells the kind of file, when the
    // catalog does not.
    final info = version.extension == null
        ? await ref.watch(titleMovieInfoProvider(version.id).future)
        : null;
    final request = await client.movie(
      version.id,
      extension: version.extension ?? info?.extension,
    );
    if (request == null) return null;
    return moviePlan(
      request: request,
      source: source.id,
      work: title.work,
      title: name,
      language: language,
      info: info,
      overview: summary?.overview ?? title.work.plot,
      picture: summary?.backdrop ?? title.work.backdrop,
      metadataId: id,
      logo: details?.logo,
      duration: details?.runtime,
      fromStart: kept.any((progress) => progress.finished),
    );
  }
  final info = await ref.watch(titleSeriesInfoProvider(version.id).future);
  final episodes = info == null
      ? const <ProviderEpisode>[]
      : episodesInOrder(info);
  if (episodes.isEmpty) return null;
  final start = resumeEpisode(episodes, kept);
  final episode = episodes[start];
  final season = episode.season;
  final pages = await ref.watch(titlePagesProvider.future);
  final described = id == null
      ? null
      : await _soon(pages.season(id, season, metadata));
  return seriesPlan(
    requests: await client.episodes(episodes),
    source: source.id,
    work: title.work,
    episodes: episodes,
    start: start,
    title: name,
    language: language,
    details: {
      for (final one in described?.episodes ?? const <EpisodeDetails>[])
        (season, one.number): one,
    },
    metadataId: id,
    logo: details?.logo,
    fromStart: progressOf(progressByEpisode(kept), episode)?.finished ?? false,
  );
}

/// What [read] gives, or null when it takes longer than [metadataPatience].
Future<T?> _soon<T>(Future<T?> read) =>
    read.timeout(metadataPatience, onTimeout: () => null);

import 'package:screen_one/titles/data/title_pages.dart';
import 'package:screen_one/titles/state/title_logic.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// The episode the series [work] goes on with, once the last one watched is
/// finished: `next` is null when it ends the series. Null when the episodes
/// of the series are not known.
///
/// They come from the page of the version shown, or of another one, as it
/// was kept: rows are read often, and never wait for the provider. [chosen]
/// is the version the user chose, by its provider identifier; [how] says
/// which one is recommended else.
Future<({WatchKey? next})?> afterLastEpisode(
  Work work, {
  required SourceId source,
  required WatchRepository watched,
  required int? chosen,
  required VersionChoice how,
  required TitlePages pages,
}) async {
  final versions = work.versions;
  if (versions.isEmpty) return null;
  final shown = shownVersion(versions, chosen, how);
  for (final version in [shown, ...versions.where((one) => one != shown)]) {
    final episodes = await pages.keptEpisodes(source, version.id);
    if (episodes == null) continue;
    final next = episodeAfterLast(
      placesInOrder(episodes),
      await watched.ofWork(source, CatalogKind.series, work.key),
    );
    if (next == null) return (next: null);
    final (season, episode) = next;
    return (
      next: WatchKey(
        kind: CatalogKind.series,
        work: work.key,
        season: season,
        episode: episode,
      ),
    );
  }
  return null;
}

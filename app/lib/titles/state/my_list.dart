import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/titles/state/catalog_rows.dart';
import 'package:screen_one/titles/state/next_episode.dart';
import 'package:screen_one/titles/state/title_logic.dart';
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one/titles/state/title_services.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one/titles/state/title_upkeep.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'my_list.g.dart';

/// The parts of « Ma liste », in their order.
enum MyListPart {
  /// « À continuer »: started, or a series with an episode left.
  started,

  /// « À voir »: not started.
  toWatch,

  /// « Déjà vus »: finished.
  watched,
}

/// A title of « Ma liste », and where it stands.
@immutable
final class MyListTitle {
  /// The title [row], added at [addedAt].
  const new(this.row, {required this.part, required this.addedAt});

  /// The title, and where it resumes.
  final RowTitle row;

  /// The part of the list it is in.
  final MyListPart part;

  /// When it was added: it takes its place back when it is put back.
  final DateTime addedAt;

  /// The work.
  Work get work => row.work;

  /// What tells it from the others.
  (CatalogKind, WorkKey) get id => (work.kind, work.key);
}

/// How the screen « Ma liste » shows its titles, by how many it holds.
enum MyListLayoutKind {
  /// Up to [fileMost] titles: a single file of large posters.
  file(0),

  /// Up to [allMost] titles: a wall that shows them all at once.
  wall(5),

  /// More: a wall of smaller posters, that scrolls.
  largeWall(6);

  new(this.columns);

  /// The posters on a line of the wall; 0 for the file.
  final int columns;

  /// The most titles of the single file.
  static const fileMost = 6;

  /// The most titles of the wall that shows them all at once.
  static const allMost = 10;

  /// How [count] titles are shown.
  static MyListLayoutKind of(int count) => count <= fileMost
      ? file
      : count <= allMost
      ? wall
      : largeWall;
}

/// How many of the works watched last « Ma liste » looks through, to know
/// where its titles stand.
const int myListWatchedLooked = 1000;

/// The titles of « Ma liste »: those to go on with, then those to watch,
/// then those seen already; in each part, the last added first.
@riverpod
class MyList extends _$MyList {
  @override
  Future<List<MyListTitle>> build() async {
    ref
      ..watch(catalogRevisionProvider)
      ..watch(titleRevisionProvider);
    final source = (await ref.watch(titleSourceProvider.future))?.id;
    if (source == null) return const [];
    final metadata = ref.watch(metadataLanguageProvider);
    final how = ref.watch(versionChoiceProvider);
    final works = await ref.watch(workRepositoryProvider.future);
    final list = await ref.watch(myListRepositoryProvider.future);
    final watched = await ref.watch(watchRepositoryProvider.future);
    final choices = await ref.watch(titleChoiceRepositoryProvider.future);
    final pages = await ref.watch(titlePagesProvider.future);
    final ages = await ref.watch(ageLimitProvider.future);
    final added = {
      for (final entry in await list.entries(source))
        (entry.kind, entry.work): entry.addedAt,
    };
    if (added.isEmpty) return const [];
    final last = {
      for (final progress in await watched.latest(
        source,
        limit: myListWatchedLooked,
      ))
        (progress.key.kind, progress.key.work): progress,
    };

    Future<MyListTitle> standing(CatalogTitle title) async {
      final id = (title.work.kind, title.work.key);
      MyListTitle inPart(MyListPart part, RowTitle row) =>
          MyListTitle(row, part: part, addedAt: added[id]!);
      final progress = last[id];
      if (progress == null || !watchedAtAll(progress)) {
        return inPart(MyListPart.toWatch, RowTitle(title));
      }
      if (!progress.finished) {
        return inPart(MyListPart.started, RowTitle(title, progress: progress));
      }
      if (title.work.kind != CatalogKind.series) {
        return inPart(MyListPart.watched, RowTitle(title));
      }
      final after = await afterLastEpisode(
        title.work,
        source: source,
        watched: watched,
        chosen: (await choices.choice(
          source,
          CatalogKind.series,
          title.work.key,
        ))?.version,
        how: how,
        pages: pages,
      );
      // Its episodes are not known: most likely, some are left.
      return inPart(
        after != null && after.next == null
            ? MyListPart.watched
            : MyListPart.started,
        RowTitle(title, next: after?.next),
      );
    }

    final titles = [
      for (final title in await titlesInOrder(
        works,
        source,
        added.keys.toList(),
        metadata: metadata,
        ages: ages,
      ))
        await standing(title),
    ];
    return [
      for (final part in MyListPart.values)
        ...titles.where((title) => title.part == part),
    ];
  }

  /// Takes [title] off the list. The screen keeps showing it, until
  /// [forget].
  Future<void> remove(MyListTitle title) async {
    final source = await ref.read(titleSourceProvider.future);
    if (source == null) return;
    final list = await ref.read(myListRepositoryProvider.future);
    await list.remove(
      source.id,
      title.work.kind,
      title.work.key,
      at: ref.read(clockProvider).now(),
    );
  }

  /// Puts [title] back where it was.
  Future<void> putBack(MyListTitle title) async {
    final source = await ref.read(titleSourceProvider.future);
    if (source == null) return;
    final list = await ref.read(myListRepositoryProvider.future);
    await list.add(
      source.id,
      title.work.kind,
      title.work.key,
      at: title.addedAt,
    );
  }

  /// No longer shows [title], taken off the list.
  void forget(MyListTitle title) {
    final titles = state.value;
    if (titles == null) return;
    state = AsyncData([
      for (final one in titles)
        if (one.id != title.id) one,
    ]);
  }
}

/// The posters shown beside « Ma liste est vide »: three popular movies of
/// the catalog; none when fewer are known.
@riverpod
Future<List<Uri>> myListEmptyPosters(Ref ref) async {
  const fan = 3;
  final popular = await ref.watch(
    gridPageProvider(CatalogKind.movie, null, WorkOrder.popular, 0).future,
  );
  final posters = [for (final title in popular) ?RowTitle(title).poster]
      .take(fan)
      .toList();
  return posters.length < fan ? const [] : posters;
}

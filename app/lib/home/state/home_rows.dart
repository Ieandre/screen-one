import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/titles/state/catalog_rows.dart';
import 'package:screen_one/titles/state/title_logic.dart';
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one/titles/state/title_upkeep.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'home_rows.g.dart';

/// The rows of the home (`DirectionB.dc.html`), from the top. A row with
/// nothing to show is left out.
enum HomeRow {
  /// « À la une ce soir »: the trends of the week of the metadata source
  /// that the catalog holds, a movie then a series.
  tonight,

  /// « Reprendre la lecture »: the movies and episodes started and not
  /// finished, the last watched first.
  resume,

  /// « Nouveautés films »: the movies last added to the catalog.
  newMovies,

  /// « Nouveautés séries »: the series last added to the catalog.
  newSeries,

  /// « Ma liste »: the works added with + on their page, the last added
  /// first.
  myList,

  /// « Séries à dévorer »: the best rated series of the catalog, with
  /// enough votes.
  binge,
}

/// How many titles « Ma liste » shows on the home; the other rows show
/// [catalogRowLength].
const int myListLength = 40;

/// The titles of the row [row] of the home, in the languages shown. Read
/// again after each import, and as the matching brings pictures.
@riverpod
Future<List<RowTitle>> homeRow(Ref ref, HomeRow row) async {
  switch (row) {
    case HomeRow.tonight:
      final movies = ref.watch(
        trendingTitlesProvider(CatalogKind.movie).future,
      );
      final series = ref.watch(
        trendingTitlesProvider(CatalogKind.series).future,
      );
      return alternate([await movies, await series])
          .take(catalogRowLength)
          .toList();
    case HomeRow.resume:
      ref
        ..watch(catalogRevisionProvider)
        ..watch(titleRevisionProvider);
      final source = (await ref.watch(titleSourceProvider.future))?.id;
      if (source == null) return const [];
      final metadata = ref.watch(metadataLanguageProvider);
      final works = await ref.watch(workRepositoryProvider.future);
      final watched = await ref.watch(watchRepositoryProvider.future);
      final ages = await ref.watch(ageLimitProvider.future);
      final started = [
        for (final progress in await watched.latest(source, limit: 40))
          if (resumable(progress)) progress,
      ].take(catalogRowLength);
      final at = {
        for (final progress in started)
          (progress.key.kind, progress.key.work): progress,
      };
      return [
        for (final title in await titlesInOrder(
          works,
          source,
          at.keys.toList(),
          metadata: metadata,
          ages: ages,
        ))
          RowTitle(title, progress: at[(title.work.kind, title.work.key)]),
      ];
    case HomeRow.newMovies:
      return await ref.watch(newestTitlesProvider(CatalogKind.movie).future);
    case HomeRow.newSeries:
      return await ref.watch(newestTitlesProvider(CatalogKind.series).future);
    case HomeRow.myList:
      final list = await ref.watch(myListTitlesProvider(null).future);
      return list.take(myListLength).toList();
    case HomeRow.binge:
      final best = await ref.watch(
        gridPageProvider(CatalogKind.series, null, WorkOrder.rating, 0).future,
      );
      return [
        for (final title in withoutRepeats(
          best,
          (title) => title,
        ).take(catalogRowLength))
          if ((title.metadata?.voteCount ?? 0) >= minimumVotes) RowTitle(title),
      ];
  }
}

/// The items of [lists] taken in turn: the first of each, then the second
/// of each, and so on.
List<T> alternate<T>(List<List<T>> lists) => [
  for (var index = 0; lists.any((list) => index < list.length); index++)
    for (final list in lists)
      if (index < list.length) list[index],
];

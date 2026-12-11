import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/titles/state/title_logic.dart';
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one/titles/state/title_services.dart';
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

/// How many titles a row of the home shows; « Ma liste » shows
/// [myListLength].
const int homeRowLength = 20;

/// See [homeRowLength].
const int myListLength = 40;

/// The titles of the row [row] of the home, in the languages shown. Read
/// again after each import, and as the matching brings pictures.
@riverpod
Future<List<RowTitle>> homeRow(Ref ref, HomeRow row) async {
  ref
    ..watch(catalogRevisionProvider)
    ..watch(titleRevisionProvider);
  final source = (await ref.watch(titleSourceProvider.future))?.id;
  if (source == null) return const [];
  final metadata = ref.watch(metadataLanguageProvider);
  final works = await ref.watch(workRepositoryProvider.future);
  Future<Set<String>> languages(CatalogKind kind) =>
      ref.watch(shownLanguagesProvider(kind).future);

  Future<List<RowTitle>> newest(CatalogKind kind) async => [
    for (final title in await works.titles(
      source,
      kind,
      languages: await languages(kind),
      metadata: metadata,
      limit: homeRowLength,
    ))
      RowTitle(title),
  ];

  switch (row) {
    case HomeRow.tonight:
      final pages = await ref.watch(titlePagesProvider.future);
      final matcher = await ref.watch(titleMatcherProvider.future);
      final found = <List<CatalogTitle>>[];
      for (final kind in [CatalogKind.movie, CatalogKind.series]) {
        found.add(
          await matcher.findTrends(
            source,
            kind,
            await pages.trending(kind, metadata),
            languages: await languages(kind),
            language: metadata,
          ),
        );
      }
      return [
        for (final title in alternate(found).take(homeRowLength))
          RowTitle(title),
      ];
    case HomeRow.resume:
      final watched = await ref.watch(watchRepositoryProvider.future);
      final started = [
        for (final progress in await watched.latest(source, limit: 40))
          if (resumable(progress)) progress,
      ].take(homeRowLength);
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
        ))
          RowTitle(title, progress: at[(title.work.kind, title.work.key)]),
      ];
    case HomeRow.newMovies:
      return await newest(CatalogKind.movie);
    case HomeRow.newSeries:
      return await newest(CatalogKind.series);
    case HomeRow.myList:
      final list = await ref.watch(myListRepositoryProvider.future);
      final entries = (await list.entries(source)).take(myListLength);
      return [
        for (final title in await titlesInOrder(works, source, [
          for (final entry in entries) (entry.kind, entry.work),
        ], metadata: metadata))
          RowTitle(title),
      ];
    case HomeRow.binge:
      final best = await works.titles(
        source,
        CatalogKind.series,
        languages: await languages(CatalogKind.series),
        metadata: metadata,
        order: WorkOrder.rating,
        limit: homeRowLength,
      );
      return [
        for (final title in best)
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

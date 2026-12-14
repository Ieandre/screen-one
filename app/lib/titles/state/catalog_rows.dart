import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one/titles/state/title_services.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one/titles/state/title_upkeep.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'catalog_rows.g.dart';

/// How many titles a row of the pages Films and Séries, or of the home,
/// shows.
const int catalogRowLength = 20;

/// How many titles of a grid are read at a time: six lines of eight.
const int gridPageLength = 48;

/// [titles] without the repeats of a title of the metadata source: the
/// provider may list a movie twice, under two names that both match it.
/// The first one is kept; the works without a match are all kept.
List<T> withoutRepeats<T>(
  Iterable<T> titles,
  CatalogTitle Function(T title) of,
) {
  final seen = <int>{};
  return [
    for (final title in titles)
      if (switch (of(title).metadata) {
        null => true,
        final metadata => seen.add(metadata.id),
      })
        title,
  ];
}

/// The genres the page of [kind] shows in rows, after the trends and the
/// newest (DECISIONS.md, point 6). For the series, science fiction holds
/// the fantasy too: the metadata source gives them together.
List<Genre> catalogGenres(CatalogKind kind) => switch (kind) {
  CatalogKind.movie => const [
    Genre.action,
    Genre.comedy,
    Genre.scienceFiction,
    Genre.animation,
  ],
  CatalogKind.series => const [Genre.drama, Genre.crime, Genre.scienceFiction],
  CatalogKind.live => const [],
};

/// The trends of the week of [kind] on the metadata source that the
/// catalog holds, in the languages shown: « Tendances de la semaine ».
@riverpod
Future<List<RowTitle>> trendingTitles(Ref ref, CatalogKind kind) async {
  ref
    ..watch(catalogRevisionProvider)
    ..watch(titleRevisionProvider);
  final source = (await ref.watch(titleSourceProvider.future))?.id;
  if (source == null) return const [];
  final metadata = ref.watch(metadataLanguageProvider);
  final pages = await ref.watch(titlePagesProvider.future);
  final matcher = await ref.watch(titleMatcherProvider.future);
  final ages = await ref.watch(ageLimitProvider.future);
  var found = await matcher.findTrends(
    source,
    kind,
    await pages.trending(kind, metadata),
    languages: await ref.watch(shownLanguagesProvider(kind).future),
    language: metadata,
  );
  // For a child's profile, those rated for its age: found first, as
  // finding them matches them.
  if (ages != null) {
    found = await titlesInOrder(
      await ref.watch(workRepositoryProvider.future),
      source,
      [for (final title in found) (kind, title.work.key)],
      metadata: metadata,
      ages: ages,
    );
  }
  return [for (final title in found.take(catalogRowLength)) RowTitle(title)];
}

/// The works of [kind] last added to the catalog, in the languages shown:
/// « Nouveautés ».
@riverpod
Future<List<RowTitle>> newestTitles(Ref ref, CatalogKind kind) async {
  final page = await ref.watch(
    gridPageProvider(kind, null, WorkOrder.added, 0).future,
  );
  return [
    for (final title in withoutRepeats(
      page,
      (title) => title,
    ).take(catalogRowLength))
      RowTitle(title),
  ];
}

/// The page [page] of the works of [kind] in [order], of [genre] when
/// given, in the languages shown: [gridPageLength] works at most. Read
/// again after each import, and as the matching brings what it finds.
@riverpod
Future<List<CatalogTitle>> gridPage(
  Ref ref,
  CatalogKind kind,
  Genre? genre,
  WorkOrder order,
  int page,
) async {
  ref
    ..watch(catalogRevisionProvider)
    ..watch(titleRevisionProvider);
  final source = (await ref.watch(titleSourceProvider.future))?.id;
  if (source == null) return const [];
  final metadata = ref.watch(metadataLanguageProvider);
  final works = await ref.watch(workRepositoryProvider.future);
  return await works.titles(
    source,
    kind,
    languages: await ref.watch(shownLanguagesProvider(kind).future),
    metadata: metadata,
    ages: await ref.watch(ageLimitProvider.future),
    order: order,
    genre: genre,
    offset: page * gridPageLength,
    limit: gridPageLength,
  );
}

/// The order of the grid of [genre] of [kind], « Populaires » first: each
/// genre keeps its own while the app runs.
@Riverpod(keepAlive: true)
class GridOrder extends _$GridOrder {
  @override
  WorkOrder build(CatalogKind kind, Genre genre) => WorkOrder.popular;

  /// Sorts the grid in [order]: the grid is read again only if it changes.
  void sortBy(WorkOrder order) {
    if (order != state) state = order;
  }
}

/// The works of « Ma liste », of [kind] when given, the last added first.
@riverpod
Future<List<RowTitle>> myListTitles(Ref ref, CatalogKind? kind) async {
  ref
    ..watch(catalogRevisionProvider)
    ..watch(titleRevisionProvider);
  final source = (await ref.watch(titleSourceProvider.future))?.id;
  if (source == null) return const [];
  final metadata = ref.watch(metadataLanguageProvider);
  final works = await ref.watch(workRepositoryProvider.future);
  final list = await ref.watch(myListRepositoryProvider.future);
  final ages = await ref.watch(ageLimitProvider.future);
  final entries = await list.entries(source, kind: kind);
  return [
    for (final title in await titlesInOrder(
      works,
      source,
      [for (final entry in entries) (entry.kind, entry.work)],
      metadata: metadata,
      ages: ages,
    ))
      RowTitle(title),
  ];
}

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/titles/data/title_pages.dart';
import 'package:screen_one/titles/state/catalog_rows.dart';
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
  /// finished, the last watched first. A series whose last episode watched
  /// was finished goes on with the next one, until its last.
  resume,

  /// « En direct »: the channels the profile watched lately, else those of
  /// « Mes chaînes », with what they show now ([homeChannels]). It shows
  /// channels, no titles.
  live,

  /// « Parce que vous avez regardé… »: the titles of the catalog the
  /// metadata source recommends after a title watched lately
  /// ([homeBecause]).
  because,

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

  /// A theme of Films or Séries, another each day ([homeTheme]).
  theme,
}

/// How many titles « Ma liste » shows on the home; the other rows show
/// [catalogRowLength].
const int myListLength = 40;

/// Whether the titles of [row] are dealt with those of the other rows
/// ([RowDealer]): a title in one row only, none recorded in a theatre.
/// The rows of the profile keep all theirs.
bool dealtRow(HomeRow row) => switch (row) {
  HomeRow.resume || HomeRow.live || HomeRow.myList => false,
  _ => true,
};

/// How many titles [row] needs, once dealt, to show.
int homeRowLeast(HomeRow row) => switch (row) {
  HomeRow.because => becauseLeast,
  HomeRow.theme => themeLeast,
  _ => 1,
};

/// The titles of the row [row] of the home, in the languages shown: those
/// of a row [dealtRow] deals, the row takes its own among them. Read again
/// after each import, and as the matching brings pictures.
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
      return alternate([await movies, await series]);
    case HomeRow.resume:
      ref
        ..watch(catalogRevisionProvider)
        ..watch(titleRevisionProvider);
      final source = (await ref.watch(titleSourceProvider.future))?.id;
      if (source == null) return const [];
      final metadata = ref.watch(metadataLanguageProvider);
      final how = ref.watch(versionChoiceProvider);
      final works = await ref.watch(workRepositoryProvider.future);
      final watched = await ref.watch(watchRepositoryProvider.future);
      final choices = await ref.watch(titleChoiceRepositoryProvider.future);
      final pages = await ref.watch(titlePagesProvider.future);
      final ages = await ref.watch(ageLimitProvider.future);
      final last = {
        for (final progress in await watched.latest(
          source,
          limit: TitlePages.rememberedSeries,
        ))
          if (resumable(progress) ||
              (progress.finished && progress.key.kind == CatalogKind.series))
            (progress.key.kind, progress.key.work): progress,
      };
      final row = <RowTitle>[];
      for (final title in await titlesInOrder(
        works,
        source,
        last.keys.toList(),
        metadata: metadata,
        ages: ages,
      )) {
        if (row.length == catalogRowLength) break;
        final progress = last[(title.work.kind, title.work.key)];
        if (resumable(progress)) {
          row.add(RowTitle(title, progress: progress));
          continue;
        }
        final next = await _nextEpisode(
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
        if (next != null) row.add(RowTitle(title, next: next));
      }
      return row;
    case HomeRow.live:
      return const [];
    case HomeRow.because:
      return (await ref.watch(homeBecauseProvider.future))?.titles ?? const [];
    case HomeRow.theme:
      return (await ref.watch(homeThemeProvider.future))?.titles ?? const [];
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
        for (final title in best)
          if ((title.metadata?.voteCount ?? 0) >= minimumVotes) RowTitle(title),
      ];
  }
}

/// How many titles « Parce que vous avez regardé… » needs to show: with
/// fewer, it follows a title watched before.
const int becauseLeast = 5;

/// How many of the works watched last « Parce que vous avez regardé… »
/// looks at, the last first.
const int becauseLooked = 5;

/// « Parce que vous avez regardé » a title, and the titles like it.
typedef HomeBecause = ({String watched, List<RowTitle> titles});

/// The row « Parce que vous avez regardé… »: the titles of the catalog that
/// the metadata source recommends after the last work watched that has
/// [becauseLeast] of them at least, in its order and in the languages
/// shown, without the works watched lately. Null when none has.
@riverpod
Future<HomeBecause?> homeBecause(Ref ref) async {
  ref
    ..watch(catalogRevisionProvider)
    ..watch(titleRevisionProvider);
  final source = (await ref.watch(titleSourceProvider.future))?.id;
  if (source == null) return null;
  final metadata = ref.watch(metadataLanguageProvider);
  final ages = await ref.watch(ageLimitProvider.future);
  final works = await ref.watch(workRepositoryProvider.future);
  final watched = await ref.watch(watchRepositoryProvider.future);
  final pages = await ref.watch(titlePagesProvider.future);
  final last = {
    for (final progress in await watched.latest(source, limit: becauseLooked))
      (progress.key.kind, progress.key.work),
  };
  for (final title in await titlesInOrder(
    works,
    source,
    last.toList(),
    metadata: metadata,
    ages: ages,
  )) {
    final id = title.metadata?.id;
    if (id == null) continue;
    final kind = title.work.kind;
    final details = await pages.details(kind, id, metadata);
    final like = await titlesNamed(
      works,
      source,
      kind,
      details?.recommendations ?? const [],
      languages: await ref.watch(shownLanguagesProvider(kind).future),
      metadata: metadata,
      leftOut: {
        for (final (watchedKind, key) in last)
          if (watchedKind == kind) key,
      },
      ages: ages,
    );
    if (like.length < becauseLeast) continue;
    return (
      watched: RowTitle(title).name,
      titles: [for (final title in like) RowTitle(title)],
    );
  }
  return null;
}

/// The themes of the home, one each day in turn: a movie, then a series.
const List<(CatalogKind, CatalogTheme)> homeThemes = [
  (CatalogKind.movie, CatalogTheme.classics),
  (CatalogKind.series, CatalogTheme.korean),
  (CatalogKind.movie, CatalogTheme.gems),
  (CatalogKind.series, CatalogTheme.anime),
  (CatalogKind.movie, CatalogTheme.decade),
  (CatalogKind.series, CatalogTheme.classics),
  (CatalogKind.movie, CatalogTheme.french),
  (CatalogKind.series, CatalogTheme.gems),
  (CatalogKind.movie, CatalogTheme.uhd),
  (CatalogKind.series, CatalogTheme.french),
];

/// A theme of a kind of works, and the titles it may take.
typedef HomeTheme = ({
  CatalogKind kind,
  CatalogTheme theme,
  List<RowTitle> titles,
});

/// The theme of the day on the home ([homeThemes]): the first one, from
/// that of the day, with [themeLeast] titles at least. Null when none has.
@riverpod
Future<HomeTheme?> homeTheme(Ref ref) async {
  final day = dayOf(ref.watch(clockProvider).now());
  for (var turn = 0; turn < homeThemes.length; turn++) {
    final (kind, theme) = homeThemes[(day + turn) % homeThemes.length];
    final titles = await ref.watch(themeTitlesProvider(kind, theme).future);
    if (titles.length >= themeLeast) {
      return (kind: kind, theme: theme, titles: titles);
    }
  }
  return null;
}

/// The channels of « En direct », and the list it zaps through.
typedef HomeChannels = ({LiveList list, List<LiveChannel> channels});

/// « En direct »: the channels the profile watched lately, else those of
/// « Mes chaînes » by number; [catalogRowLength] at most.
@riverpod
Future<HomeChannels> homeChannels(Ref ref) async {
  const recent = RecentList();
  final watched = await ref.watch(liveChannelsProvider(recent).future);
  if (watched.isNotEmpty) {
    return (list: recent, channels: watched.take(catalogRowLength).toList());
  }
  const mine = MineList();
  final numbered = await ref.watch(liveChannelsProvider(mine).future);
  return (list: mine, channels: numbered.take(catalogRowLength).toList());
}

/// The episode the series [work] goes on with, after its last episode
/// finished, as the page of the version shown lists them, else the page of
/// another version: only pages kept are read, the home does not wait for
/// the network. Null when the series ends there, or when none of its pages
/// was kept.
Future<WatchKey?> _nextEpisode(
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
    if (next == null) return null;
    final (season, episode) = next;
    return WatchKey(
      kind: CatalogKind.series,
      work: work.key,
      season: season,
      episode: episode,
    );
  }
  return null;
}

/// The items of [lists] taken in turn: the first of each, then the second
/// of each, and so on.
List<T> alternate<T>(List<List<T>> lists) => [
  for (var index = 0; lists.any((list) => index < list.length); index++)
    for (final list in lists)
      if (index < list.length) list[index],
];

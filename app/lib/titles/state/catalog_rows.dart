import 'dart:math';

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

/// Whether every version of [work] was recorded in a theatre (« CAM »,
/// « TS »): the rows leave it out, its grid and its page keep it.
bool onlyFromTheatre(Work work) =>
    work.versions.isNotEmpty &&
    work.versions.every(
      (version) => version.tags.recording != RecordingQuality.normal,
    );

/// Deals the titles of the rows of a page, from the top: a title shows in
/// the first row it falls in only, and a work recorded in a theatre in
/// none (DECISIONS.md, point 8). A new dealer for each build of the page.
final class RowDealer {
  final _dealt = <Object>{};

  /// The titles of the next row among [candidates], in their order: at
  /// most [length], none of a row above. None when fewer than [least]
  /// are left: the row would look empty.
  List<RowTitle> deal(
    Iterable<RowTitle> candidates, {
    int length = catalogRowLength,
    int least = 1,
  }) {
    final row = <RowTitle>[];
    final taken = <Object>{};
    for (final title in candidates) {
      if (row.length == length) break;
      if (onlyFromTheatre(title.work)) continue;
      final id = _identity(title);
      if (_dealt.contains(id) || !taken.add(id)) continue;
      row.add(title);
    }
    if (row.length < least) return const [];
    _dealt.addAll(taken);
    return row;
  }

  /// What tells a title apart: its title on the metadata source, as the
  /// provider may list a movie twice under two names; else its work.
  static Object _identity(RowTitle title) => switch (title.title.metadata) {
    final metadata? => (title.work.kind, metadata.id),
    null => (title.work.kind, title.work.key),
  };
}

/// A row of the page Films or Séries.
sealed class CatalogRow {
  const new();
}

/// « Tendances de la semaine ».
final class TrendsRow extends CatalogRow {
  /// The row of the trends.
  const new();
}

/// « Nouveautés ».
final class NewestRow extends CatalogRow {
  /// The row of the newest.
  const new();
}

/// The row of a genre, the most popular first, ending with « Tout voir ».
final class GenreRow extends CatalogRow {
  /// The row of [genre].
  const new(this.genre);

  /// Its genre.
  final Genre genre;
}

/// The row of a theme, chosen among what the device keeps of the works.
final class ThemeRow extends CatalogRow {
  /// The row of [theme].
  const new(this.theme);

  /// Its theme.
  final CatalogTheme theme;
}

/// The rows of the page of [kind], from the top (DECISIONS.md, point 8):
/// the genres and the themes in turn, for a page that changes from one
/// row to the next. For the series, science fiction holds the fantasy too:
/// the metadata source gives them together.
List<CatalogRow> catalogRows(CatalogKind kind) => switch (kind) {
  CatalogKind.movie => const [
    TrendsRow(),
    NewestRow(),
    GenreRow(Genre.action),
    ThemeRow(CatalogTheme.classics),
    GenreRow(Genre.comedy),
    ThemeRow(CatalogTheme.french),
    GenreRow(Genre.thriller),
    ThemeRow(CatalogTheme.gems),
    GenreRow(Genre.scienceFiction),
    ThemeRow(CatalogTheme.decade),
    GenreRow(Genre.animation),
    GenreRow(Genre.horror),
    ThemeRow(CatalogTheme.uhd),
  ],
  CatalogKind.series => const [
    TrendsRow(),
    NewestRow(),
    GenreRow(Genre.drama),
    ThemeRow(CatalogTheme.classics),
    GenreRow(Genre.crime),
    ThemeRow(CatalogTheme.korean),
    GenreRow(Genre.comedy),
    ThemeRow(CatalogTheme.anime),
    GenreRow(Genre.scienceFiction),
    ThemeRow(CatalogTheme.french),
    GenreRow(Genre.mystery),
    ThemeRow(CatalogTheme.gems),
  ],
  CatalogKind.live => const [],
};

/// A row of the pages Films and Séries chosen among what the device keeps
/// of the works: their rating, its votes, their original language, their
/// release, their versions.
enum CatalogTheme {
  /// « Les incontournables »: the best rated of the most rated, others each
  /// day.
  classics,

  /// « Pépites à découvrir »: well rated, little known, others each day.
  gems,

  /// « Cinéma français », « Séries françaises »: first made in French.
  french,

  /// « Séries coréennes ».
  korean,

  /// « Anime »: the Japanese animation.
  anime,

  /// « Les années 90 »: a decade, another each day.
  decade,

  /// « En 4K »: the works with a version in 4K.
  uhd,
}

/// How many works of its order a theme looks at, at most: those its
/// filter keeps among them make its row. More would take long on a weak
/// device, for a theme few works fit.
const int themeScope = 2000;

/// How many works a theme of the day is drawn from.
const int themePool = 96;

/// The fewest titles a theme shows: fewer would make a poor row.
const int themeLeast = 10;

/// The fewest votes of a classic: a movie, a series.
const (int, int) classicVotes = (2000, 500);

/// The votes of a gem, little known: from, to; for a movie, a series.
const ((int, int), (int, int)) gemVotes = ((100, 1500), (50, 400));

/// The lowest rating of a gem, out of 10.
const double gemRating = 7;

/// The decades of [CatalogTheme.decade], one each day.
const List<int> themeDecades = [1980, 1990, 2000];

/// How the works of [theme] of [kind] are read on the day [day] (days
/// since 2000-01-01, as [dayOf] counts): their order, their genre and
/// their filter, and whether the row is drawn among them each day.
({WorkOrder order, Genre? genre, WorkFilter filter, bool drawn}) themeQuery(
  CatalogTheme theme,
  CatalogKind kind,
  int day,
) {
  final movie = kind == CatalogKind.movie;
  const scope = WorkFilter(among: themeScope);
  return switch (theme) {
    CatalogTheme.classics => (
      order: WorkOrder.rating,
      genre: null,
      filter: scope.copyWith(
        minVotes: movie ? classicVotes.$1 : classicVotes.$2,
      ),
      drawn: true,
    ),
    CatalogTheme.gems => (
      order: WorkOrder.rating,
      genre: null,
      filter: scope.copyWith(
        minRating: gemRating,
        minVotes: movie ? gemVotes.$1.$1 : gemVotes.$2.$1,
        maxVotes: movie ? gemVotes.$1.$2 : gemVotes.$2.$2,
        // Concerts, shows and reports are no gems to watch.
        withoutGenres: const {
          Genre.documentary,
          Genre.music,
          Genre.reality,
          Genre.talk,
          Genre.news,
        },
      ),
      drawn: true,
    ),
    CatalogTheme.french => (
      order: WorkOrder.popular,
      genre: null,
      filter: scope.copyWith(originalLanguages: const {'fr'}),
      drawn: false,
    ),
    CatalogTheme.korean => (
      order: WorkOrder.popular,
      genre: null,
      filter: scope.copyWith(originalLanguages: const {'ko'}),
      drawn: false,
    ),
    CatalogTheme.anime => (
      order: WorkOrder.popular,
      genre: Genre.animation,
      filter: scope.copyWith(originalLanguages: const {'ja'}),
      drawn: false,
    ),
    CatalogTheme.decade => (
      order: WorkOrder.popular,
      genre: null,
      filter: scope.copyWith(
        releasedFrom: DateTime.utc(decadeOn(day)),
        releasedBefore: DateTime.utc(decadeOn(day) + 10),
      ),
      drawn: false,
    ),
    CatalogTheme.uhd => (
      order: WorkOrder.popular,
      genre: null,
      filter: scope.copyWith(uhd: true),
      drawn: false,
    ),
  };
}

/// The day of [time], counted from 2000-01-01: the themes of the day
/// change with it.
int dayOf(DateTime time) => DateTime.utc(
  time.year,
  time.month,
  time.day,
).difference(DateTime.utc(2000)).inDays;

/// The first year of the decade of [CatalogTheme.decade] on the day [day].
int decadeOn(int day) => themeDecades[day % themeDecades.length];

/// [titles] in the order of the day [day] for the theme [theme]: the same
/// all day long, another the next day.
List<T> drawnOn<T>(int day, CatalogTheme theme, List<T> titles) =>
    [...titles]
      ..shuffle(Random(day * CatalogTheme.values.length + theme.index));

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
  return [for (final title in found) RowTitle(title)];
}

/// How many years back a movie may have come out to be among the newest:
/// the provider also adds old movies, or adds them again.
const int newestYears = 2;

/// The works of [kind] last added to the catalog, in the languages shown:
/// « Nouveautés ». A movie released more than [newestYears] years before
/// this one is not new; one whose year is not known may be.
@riverpod
Future<List<RowTitle>> newestTitles(Ref ref, CatalogKind kind) async {
  final page = await ref.watch(
    gridPageProvider(kind, null, WorkOrder.added, 0).future,
  );
  final oldest = ref.watch(clockProvider).now().year - newestYears;
  return [
    for (final title in page)
      if (kind != CatalogKind.movie ||
          (title.metadata?.releaseDate?.year ?? title.work.year ?? oldest) >=
              oldest)
        RowTitle(title),
  ];
}

/// The works of [kind] that may make the row of [theme] (themeQuery), in
/// the languages shown: the row takes its titles among them, after the
/// rows above took theirs.
@riverpod
Future<List<RowTitle>> themeTitles(
  Ref ref,
  CatalogKind kind,
  CatalogTheme theme,
) async {
  ref
    ..watch(catalogRevisionProvider)
    ..watch(titleRevisionProvider);
  final source = (await ref.watch(titleSourceProvider.future))?.id;
  if (source == null) return const [];
  final day = dayOf(ref.watch(clockProvider).now());
  final query = themeQuery(theme, kind, day);
  final works = await ref.watch(workRepositoryProvider.future);
  final found = await works.titles(
    source,
    kind,
    languages: await ref.watch(shownLanguagesProvider(kind).future),
    metadata: ref.watch(metadataLanguageProvider),
    order: query.order,
    genre: query.genre,
    filter: query.filter,
    limit: query.drawn ? themePool : gridPageLength,
    ages: await ref.watch(ageLimitProvider.future),
  );
  final titles = [for (final title in found) RowTitle(title)];
  return query.drawn ? drawnOn(day, theme, titles) : titles;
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

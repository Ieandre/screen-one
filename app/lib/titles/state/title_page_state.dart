import 'dart:async';

import 'package:logging/logging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/titles/data/title_matching.dart';
import 'package:screen_one/titles/state/title_logic.dart';
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one/titles/state/title_services.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one/titles/state/title_upkeep.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';

part 'title_page_state.g.dart';

final _log = Logger('TitlePage');

/// The work [work] of [kind], with what was kept of its metadata; null when
/// it left the catalog, before a subscription is added, or when it is not
/// rated for the age of a child's profile.
@riverpod
Future<CatalogTitle?> titleWork(Ref ref, CatalogKind kind, WorkKey work) async {
  final language = ref.watch(metadataLanguageProvider);
  final source = await ref.watch(titleSourceProvider.future);
  if (source == null) return null;
  final works = await ref.watch(workRepositoryProvider.future);
  final titles = await works.titlesOf(
    source.id,
    kind,
    [work],
    metadata: language,
    ages: await ref.watch(ageLimitProvider.future),
  );
  return titles.firstOrNull;
}

/// The version of the work [work] chosen by the user, by its provider
/// identifier; null when none was chosen.
@riverpod
class TitleVersion extends _$TitleVersion {
  @override
  Future<int?> build(CatalogKind kind, WorkKey work) async {
    final source = await ref.watch(titleSourceProvider.future);
    if (source == null) return null;
    final choices = await ref.watch(titleChoiceRepositoryProvider.future);
    return (await choices.choice(source.id, kind, work))?.version;
  }

  /// Chooses the version [version] (its provider identifier) and keeps the
  /// choice.
  Future<void> choose(int version) async {
    final source = await ref.read(titleSourceProvider.future);
    if (source == null) return;
    state = AsyncData(version);
    final choices = await ref.read(titleChoiceRepositoryProvider.future);
    await choices.chooseVersion(
      source.id,
      kind,
      work,
      version,
      at: ref.read(clockProvider).now(),
    );
  }
}

/// The version of the work [work] shown and played: the one chosen, else
/// the one recommended in the language of the interface. Null until the
/// work and the choice kept are read.
@riverpod
WorkVersion? titleShownVersion(Ref ref, CatalogKind kind, WorkKey work) {
  final title = ref.watch(titleWorkProvider(kind, work)).value;
  final choice = ref.watch(titleVersionProvider(kind, work));
  if (title == null || (choice.isLoading && !choice.hasValue)) return null;
  final versions = title.work.versions;
  if (versions.isEmpty) return null;
  return shownVersion(versions, choice.value, ref.watch(versionChoiceProvider));
}

/// The provider's page of the movie [streamId]: its details, its sound and
/// its picture. Null when the provider cannot give it: the page shows what
/// is known without it.
@riverpod
Future<MovieInfo?> titleMovieInfo(Ref ref, int streamId) async {
  final source = await ref.watch(titleSourceProvider.future);
  final client = await ref.watch(titleClientProvider.future);
  final pages = await ref.watch(titlePagesProvider.future);
  if (source == null || client == null) return null;
  try {
    return await pages.movie(client, source.id, streamId);
  } on SourceFailure catch (failure) {
    _log.warning('The provider gave no page of the movie: $failure');
    return null;
  }
}

/// The provider's page of the series [seriesId]: its seasons and its
/// episodes. Null when the provider cannot give it.
@riverpod
Future<SeriesInfo?> titleSeriesInfo(Ref ref, int seriesId) async {
  final source = await ref.watch(titleSourceProvider.future);
  final client = await ref.watch(titleClientProvider.future);
  final pages = await ref.watch(titlePagesProvider.future);
  if (source == null || client == null) return null;
  try {
    return await pages.series(client, source.id, seriesId);
  } on SourceFailure catch (failure) {
    _log.warning('The provider gave no page of the series: $failure');
    return null;
  }
}

/// The episodes of the version of the series [work] shown, in order; empty
/// until its page is read, or when the provider cannot give it.
@riverpod
List<ProviderEpisode> titleEpisodes(Ref ref, WorkKey work) {
  final version = ref.watch(
    titleShownVersionProvider(CatalogKind.series, work),
  );
  if (version == null) return const [];
  final series = ref.watch(titleSeriesInfoProvider(version.id)).value;
  return series == null ? const [] : episodesInOrder(series);
}

/// How long the page waits for a work to be matched before it shows what the
/// provider says of it.
const matchPatience = Duration(seconds: 4);

/// The identifier of the work [work] on the metadata source, when the page
/// can trust one:
/// - the one the user chose (« Corriger la fiche ») above all;
/// - else the one the provider's page gives: that of the movie, or that of
///   the series its first episode gives, once the metadata source confirms
///   it is the same work. It is kept as a match of the provider;
/// - else the one the matching kept, when it is sure enough. A work whose
///   turn has not come is matched at once.
///
/// A page may show several works, under the names the provider gives the
/// title: the identifier of a version, and a correction made while it is
/// shown, are about the work that holds it, which leaves the page when it
/// proves to be another title.
///
/// Null otherwise: the page shows the provider's information.
@riverpod
class TitleMetadataId extends _$TitleMetadataId {
  @override
  Future<int?> build(CatalogKind kind, WorkKey work) async {
    final version = ref.watch(titleShownVersionProvider(kind, work));
    final offered = version == null
        ? null
        : switch (kind) {
            CatalogKind.series =>
              ref
                  .watch(titleEpisodesProvider(work))
                  .map((episode) => episode.tmdbId)
                  .nonNulls
                  .firstOrNull,
            _ => ref.watch(titleMovieInfoProvider(version.id)).value?.tmdbId,
          };
    final language = ref.watch(metadataLanguageProvider);
    final clock = ref.watch(clockProvider);
    final source = await ref.watch(titleSourceProvider.future);
    if (source == null) return null;
    final cache = await ref.watch(metadataCacheProvider.future);
    final works = await ref.watch(workRepositoryProvider.future);
    final matcher = await ref.watch(titleMatcherProvider.future);
    if (version != null && offered != null) {
      final held = await works.holding(source.id, kind, work, version.id);
      final kept = await cache.match(source.id, kind, held);
      final known =
          kept?.method == MatchMethod.manual ||
          (kept?.method == MatchMethod.provider && kept?.metadataId == offered);
      if (!known &&
          (kind != CatalogKind.series ||
              kept?.metadataId == offered ||
              await _sameSeries(ref, work, offered, language))) {
        await cache.saveMatch(
          source.id,
          kind,
          held,
          WorkMatch(
            method: MatchMethod.provider,
            confidence: 1,
            matchedAt: clock.now(),
            metadataId: offered,
          ),
        );
        _pageChanged();
      }
    }
    var kept = await cache.match(source.id, kind, work);
    if (kept == null) {
      final end = await matcher
          .matchFirst(source.id, kind, [work], language: language)
          .timeout(matchPatience, onTimeout: () => MatchingEnd.unreachable);
      if (end == MatchingEnd.done) {
        kept = await cache.match(source.id, kind, work);
        _pageChanged();
      }
    }
    if (kept?.method == MatchMethod.manual) return kept?.metadataId;
    if (kept == null || kept.confidence < minimumMatchConfidence) return null;
    return kept.metadataId;
  }

  /// The page may show other works than before.
  void _pageChanged() {
    if (ref.mounted) ref.invalidate(titleWorkProvider(kind, work));
  }

  /// Keeps the choice of the user (« Corriger la fiche »): the title
  /// [chosen] of the metadata source, or none, to keep the provider's
  /// information. It is never replaced by another match.
  ///
  /// Gives the work corrected, the one that holds the version shown: it has
  /// a page of its own when the others are another title.
  Future<WorkKey> correct(TitleSummary? chosen) async {
    final version = ref.read(titleShownVersionProvider(kind, work));
    final source = await ref.read(titleSourceProvider.future);
    if (source == null) return work;
    final works = await ref.read(workRepositoryProvider.future);
    final corrected = version == null
        ? work
        : await works.holding(source.id, kind, work, version.id);
    final cache = await ref.read(metadataCacheProvider.future);
    final now = ref.read(clockProvider).now();
    if (chosen != null) {
      await cache.saveSummaries(
        [chosen],
        ref.read(metadataLanguageProvider),
        at: now,
      );
    }
    await cache.saveMatch(
      source.id,
      kind,
      corrected,
      WorkMatch(
        method: MatchMethod.manual,
        confidence: 1,
        matchedAt: now,
        metadataId: chosen?.id,
      ),
    );
    if (corrected == work) state = AsyncData(chosen?.id);
    ref.invalidate(titleWorkProvider(kind, work));
    return corrected;
  }
}

/// Whether the series [id] of the metadata source is the work [work]: the
/// identifier an episode gives may be that of the episode itself.
Future<bool> _sameSeries(
  Ref ref,
  WorkKey work,
  int id,
  MetadataLanguage language,
) async {
  final title = await ref.read(
    titleWorkProvider(CatalogKind.series, work).future,
  );
  if (title == null) return false;
  final pages = await ref.read(titlePagesProvider.future);
  final details = await pages.details(CatalogKind.series, id, language);
  return details != null && sameWork(title.work, details.summary);
}

/// The details of the work [work] on the metadata source; null when it is
/// not matched, or when they cannot be had.
///
/// Its summary is kept too, for the rows of the catalog to show it.
@riverpod
Future<TitleDetails?> titleDetails(
  Ref ref,
  CatalogKind kind,
  WorkKey work,
) async {
  final language = ref.watch(metadataLanguageProvider);
  final clock = ref.watch(clockProvider);
  final id = await ref.watch(titleMetadataIdProvider(kind, work).future);
  if (id == null) return null;
  final pages = await ref.watch(titlePagesProvider.future);
  final details = await pages.details(kind, id, language);
  if (details == null) return null;
  final kept = await ref.watch(titleWorkProvider(kind, work).future);
  if (kept?.metadata != details.summary) {
    final cache = await ref.watch(metadataCacheProvider.future);
    await cache.saveSummaries([details.summary], language, at: clock.now());
  }
  return details;
}

/// The rating of IMDb of the work [work]; null when it is not matched, or
/// when it has none.
@riverpod
Future<ImdbRating?> titleImdbRating(
  Ref ref,
  CatalogKind kind,
  WorkKey work,
) async {
  final id = await ref.watch(titleMetadataIdProvider(kind, work).future);
  if (id == null) return null;
  final ratings = await ref.watch(titleRatingsProvider.future);
  return await ratings.imdb(kind, id, work);
}

/// How long a page stays open before the ratings of the press are asked:
/// leafing through the titles asks nothing.
const Duration pressRatingsDelay = Duration(milliseconds: 600);

/// The ratings of the press of the work [work]; none when it is not
/// matched, or when they cannot be had.
@riverpod
Future<PressRatings> titlePressRatings(
  Ref ref,
  CatalogKind kind,
  WorkKey work,
) async {
  final id = await ref.watch(titleMetadataIdProvider(kind, work).future);
  if (id == null) return const PressRatings();
  final ratings = await ref.watch(titleRatingsProvider.future);
  final kept = await ratings.keptPress(kind, id);
  if (kept != null) return kept;
  final stayed = Completer<bool>();
  final timer = Timer(pressRatingsDelay, () => stayed.complete(true));
  ref.onDispose(() {
    if (!timer.isActive) return;
    timer.cancel();
    stayed.complete(false);
  });
  if (!await stayed.future) return const PressRatings();
  return await ratings.askPress(kind, id);
}

/// The episodes of the season [season] of the series [work] on the
/// metadata source: their stills, titles and summaries. Null when the
/// series is not matched, or when they cannot be had.
@riverpod
Future<SeasonDetails?> titleSeason(Ref ref, WorkKey work, int season) async {
  final language = ref.watch(metadataLanguageProvider);
  final id = await ref.watch(
    titleMetadataIdProvider(CatalogKind.series, work).future,
  );
  if (id == null) return null;
  final pages = await ref.watch(titlePagesProvider.future);
  return await pages.season(id, season, language);
}

/// How far the work [work] was watched: the movie, or each episode.
@riverpod
class TitleProgress extends _$TitleProgress {
  @override
  Future<List<WatchProgress>> build(CatalogKind kind, WorkKey work) async {
    final source = await ref.watch(titleSourceProvider.future);
    if (source == null) return const [];
    final watched = await ref.watch(watchRepositoryProvider.future);
    return await watched.ofWork(source.id, kind, work);
  }

  /// Marks [lengths] as watched: each movie or episode by its key, with how
  /// long it lasts when known.
  Future<void> markWatched(Map<WatchKey, Duration?> lengths) async {
    final source = await ref.read(titleSourceProvider.future);
    if (source == null) return;
    final watched = await ref.read(watchRepositoryProvider.future);
    final now = ref.read(clockProvider).now();
    for (final MapEntry(:key, :value) in lengths.entries) {
      final length = value ?? Duration.zero;
      await watched.save(
        source.id,
        WatchProgress(
          key: key,
          position: length,
          duration: length,
          finished: true,
          modifiedAt: now,
        ),
      );
    }
    ref.invalidateSelf();
  }
}

/// Whether the work [work] is in « Ma liste ».
@riverpod
class TitleInMyList extends _$TitleInMyList {
  @override
  Future<bool> build(CatalogKind kind, WorkKey work) async {
    final source = await ref.watch(titleSourceProvider.future);
    if (source == null) return false;
    final list = await ref.watch(myListRepositoryProvider.future);
    return await list.contains(source.id, kind, work);
  }

  /// Adds the work to the list, or removes it; says whether it is in it.
  Future<bool> toggle() async {
    final added = !(state.value ?? false);
    final source = await ref.read(titleSourceProvider.future);
    if (source == null) return !added;
    state = AsyncData(added);
    final list = await ref.read(myListRepositoryProvider.future);
    final now = ref.read(clockProvider).now();
    if (added) {
      await list.add(source.id, kind, work, at: now);
    } else {
      await list.remove(source.id, kind, work, at: now);
    }
    return added;
  }
}

/// The titles of the catalog like the movie [work]: those the metadata
/// source recommends that the catalog holds (title or original title, years
/// one apart at most), in its order.
@riverpod
Future<List<CatalogTitle>> titleSimilar(Ref ref, WorkKey work) async {
  final language = ref.watch(metadataLanguageProvider);
  final details = await ref.watch(
    titleDetailsProvider(CatalogKind.movie, work).future,
  );
  final recommended = details?.recommendations ?? const <TitleSummary>[];
  if (recommended.isEmpty) return const [];
  final source = await ref.watch(titleSourceProvider.future);
  if (source == null) return const [];
  return await titlesNamed(
    await ref.watch(workRepositoryProvider.future),
    source.id,
    CatalogKind.movie,
    recommended,
    languages: const {},
    metadata: language,
    leftOut: {work},
    ages: await ref.watch(ageLimitProvider.future),
  );
}

/// The titles of the metadata source that the work [work] may be, for
/// « Corriger la fiche »: the results of a search of its title and year
/// (without the year when that finds nothing), the most likely first.
@riverpod
Future<List<TitleSummary>> titleCandidates(
  Ref ref,
  CatalogKind kind,
  WorkKey work,
) async {
  final language = ref.watch(metadataLanguageProvider);
  final service = ref.watch(metadataServiceProvider);
  final title = await ref.watch(titleWorkProvider(kind, work).future);
  if (title == null || !service.isAvailable) return const [];
  final name = title.work.title;
  try {
    var found = await service.search(
      kind,
      name,
      language: language,
      year: title.work.year,
    );
    if (found.isEmpty && title.work.year != null) {
      found = await service.search(kind, name, language: language);
    }
    final best = bestMatch(title.work, found)?.candidate;
    return [
      ?best,
      for (final candidate in found)
        if (candidate.id != best?.id) candidate,
    ];
  } on MetadataFailure catch (failure) {
    _log.warning('The metadata source could not be searched: $failure');
    return const [];
  }
}

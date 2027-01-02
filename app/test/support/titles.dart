import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/pictures/data/picture_cache.dart';
import 'package:screen_one/player/state/playback_plan.dart';
import 'package:screen_one/subscriptions/data/subscription_client.dart';
import 'package:screen_one/titles/state/title_services.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one/titles/ui/title_page.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';
import 'package:screen_one_sources/screen_one_sources.dart';

import 'profiles.dart';

/// The source of the tests: an invented server.
final Subscription titleSubscription = Subscription.xtream(
  titleSource,
  modifiedAt: DateTime.utc(2026, 12, 9),
);

/// The source of [titleSubscription].
final XtreamSource titleSource = XtreamSource(
  id: const SourceId('test'),
  servers: [Uri.parse('http://tv.example.net:8080')],
  username: 'alice',
  password: 's3cret',
);

/// The language of the tests.
const french = MetadataLanguage(language: 'fr', country: 'FR');

/// The time of the tests.
final DateTime titleNow = DateTime.utc(2026, 12, 11, 20);

/// A movie of the catalog, in three versions: 4K HDR dubbed in French,
/// subtitled in French, and filmed in a cinema.
const Work voyage = Work(
  key: WorkKey('le grand voyage|2024'),
  kind: CatalogKind.movie,
  title: 'Le Grand Voyage',
  titleKey: 'le grand voyage',
  year: 2024,
  languages: {'fr'},
  versions: [
    WorkVersion(
      id: 501,
      tags: VersionTags(language: 'fr', uhd: true, hdr: true),
      extension: 'mkv',
    ),
    WorkVersion(
      id: 502,
      tags: VersionTags(
        language: 'fr',
        audio: AudioVersion.subtitled,
        subtitles: 'fr',
      ),
      extension: 'mp4',
    ),
    WorkVersion(
      id: 503,
      tags: VersionTags(language: 'fr', recording: RecordingQuality.camera),
    ),
  ],
);

/// Another movie of the catalog, that the metadata source finds like
/// [voyage].
const Work route = Work(
  key: WorkKey('la route|2023'),
  kind: CatalogKind.movie,
  title: 'La Route',
  titleKey: 'la route',
  year: 2023,
  languages: {'fr'},
  versions: [WorkVersion(id: 601, tags: VersionTags(language: 'fr'))],
);

/// A series of the catalog: two seasons, in one version.
const Work neighbours = Work(
  key: WorkKey('les voisins|2025'),
  kind: CatalogKind.series,
  title: 'Les Voisins',
  titleKey: 'les voisins',
  year: 2025,
  languages: {'fr'},
  versions: [WorkVersion(id: 70, tags: VersionTags(language: 'fr'))],
);

/// The provider's page of the 4K version of [voyage].
const MovieInfo voyageInfo = MovieInfo(
  streamId: 501,
  tmdbId: 1001,
  title: 'FR| Le Grand Voyage - 2024',
  plot: 'Deux amis traversent le pays.',
  duration: Duration(hours: 2, minutes: 16),
  director: 'Jeanne Martin',
  cast: 'Paul Durand, Léa Petit',
  genres: ['Action', 'Aventure'],
  certification: '12+',
  extension: 'mkv',
  media: MediaDetails(
    width: 3840,
    height: 2160,
    videoCodec: 'hevc',
    audioCodec: 'eac3',
    audioChannels: 6,
    bitrate: 15400,
  ),
);

/// An episode of [neighbours].
ProviderEpisode neighboursEpisode(int season, int number) => ProviderEpisode(
  id: 9000 + season * 100 + number,
  season: season,
  number: number,
  title: 'FR| Les Voisins - S0${season}E0$number - Épisode $number',
  extension: 'mp4',
  duration: const Duration(minutes: 45),
  plot: 'Le résumé du fournisseur.',
  // The identifier of the episode itself, not that of the series.
  tmdbId: 7000 + season * 100 + number,
);

/// The provider's page of [neighbours]: three episodes, then two.
final SeriesInfo neighboursInfo = SeriesInfo(
  seriesId: 70,
  title: 'FR| Les Voisins',
  plot: 'Une rue, des voisins.',
  cast: 'Anne Blanc, Hugo Noir',
  genres: const ['Comédie'],
  episodes: [
    for (final (season, count) in [(1, 3), (2, 2)])
      for (var number = 1; number <= count; number++)
        neighboursEpisode(season, number),
  ],
);

/// What the metadata source says of [voyage].
final TitleDetails voyageDetails = TitleDetails(
  summary: TitleSummary(
    id: 1001,
    kind: CatalogKind.movie,
    title: 'Le Grand Voyage',
    originalTitle: 'The Long Journey',
    releaseDate: DateTime.utc(2024, 7, 17),
    overview: 'Deux amis, une voiture, et tout le pays à traverser.',
    voteAverage: 8.04,
    voteCount: 5903,
    popularity: 40,
    genres: const {Genre.adventure, Genre.drama},
  ),
  tagline: 'Partir, enfin.',
  runtime: const Duration(hours: 2, minutes: 16),
  certification: '12',
  cast: const [
    CastMember(name: 'Paul Durand', character: 'Marc'),
    CastMember(name: 'Léa Petit', character: 'Julie'),
  ],
  directors: const ['Jeanne Martin'],
  recommendations: [
    TitleSummary(
      id: 2002,
      kind: CatalogKind.movie,
      title: 'La Route',
      releaseDate: DateTime.utc(2023, 3, 8),
    ),
    TitleSummary(
      id: 2003,
      kind: CatalogKind.movie,
      title: 'Pas dans le catalogue',
      releaseDate: DateTime.utc(2022, 3, 8),
    ),
  ],
);

/// What the metadata source says of [route].
final TitleDetails routeDetails = TitleDetails(
  summary: TitleSummary(
    id: 2002,
    kind: CatalogKind.movie,
    title: 'La Route',
    releaseDate: DateTime.utc(2023, 3, 8),
    overview: 'Une route sans fin.',
  ),
);

/// What the metadata source says of [neighbours].
final TitleDetails neighboursDetails = TitleDetails(
  summary: TitleSummary(
    id: 3003,
    kind: CatalogKind.series,
    title: 'Les Voisins',
    releaseDate: DateTime.utc(2025, 1, 8),
    overview: 'Une rue où tout le monde se connaît.',
    voteAverage: 7.2,
    voteCount: 420,
    genres: const {Genre.comedy, Genre.drama},
  ),
  certification: '12',
  directors: const ['Claire Vert'],
  cast: const [CastMember(name: 'Anne Blanc', character: 'Anne')],
  seasons: const [
    SeasonSummary(number: 1, episodeCount: 3),
    SeasonSummary(number: 2, episodeCount: 2),
  ],
);

/// The first season of [neighbours], on the metadata source.
const SeasonDetails neighboursSeason = SeasonDetails(
  number: 1,
  episodes: [
    EpisodeDetails(season: 1, number: 1, title: 'L’Arrivée'),
    EpisodeDetails(
      season: 1,
      number: 2,
      title: 'La Fête',
      overview: 'Une fête de quartier tourne mal.',
    ),
    EpisodeDetails(season: 1, number: 3, title: 'Le Départ'),
  ],
);

/// The catalog, in memory.
final class MemoryWorks implements WorkRepository {
  /// A catalog of [works], whose kept metadata is in [cache].
  new(this.works, this.cache);

  /// The works.
  final List<Work> works;

  /// Where the matches and the summaries are kept.
  final MemoryMetadataCache cache;

  /// The age ratings of the titles, by kind, identifier and country.
  final ratings = <(CatalogKind, int, String), int>{};

  /// The work that holds a version, when it is not the one of the page.
  final held = <int, WorkKey>{};

  /// Whether [work] is rated for [ages], when given.
  bool _rated(Work work, AgeLimit? ages) {
    if (ages == null) return true;
    final id = cache.matches[(work.kind, work.key)]?.metadataId;
    final age = id == null ? null : ratings[(work.kind, id, ages.country)];
    return age != null && age <= ages.maxAge;
  }

  CatalogTitle _title(Work work, MetadataLanguage language) {
    final id = cache.matches[(work.kind, work.key)]?.metadataId;
    return CatalogTitle(
      work: work,
      metadata: id == null
          ? null
          : cache.summaries[(work.kind, id, language.language)],
    );
  }

  @override
  Future<List<CatalogTitle>> titlesOf(
    SourceId source,
    CatalogKind kind,
    List<WorkKey> keys, {
    required MetadataLanguage metadata,
    AgeLimit? ages,
  }) async => [
    for (final key in keys)
      for (final work in works)
        if (work.kind == kind && work.key == key && _rated(work, ages))
          _title(work, metadata),
  ];

  @override
  Future<List<CatalogTitle>> titled(
    SourceId source,
    CatalogKind kind,
    Set<String> titleKeys, {
    required Set<String> languages,
    required MetadataLanguage metadata,
    AgeLimit? ages,
  }) async => [
    for (final work in works)
      if (work.kind == kind &&
          titleKeys.contains(work.titleKey) &&
          _rated(work, ages))
        _title(work, metadata),
  ];

  @override
  Future<void> replace(SourceId source, CatalogKind kind, List<Work> works) =>
      throw UnimplementedError();

  @override
  Future<List<CatalogTitle>> titles(
    SourceId source,
    CatalogKind kind, {
    required Set<String> languages,
    required MetadataLanguage metadata,
    WorkOrder order = WorkOrder.added,
    Genre? genre,
    WorkFilter filter = const WorkFilter(),
    AgeLimit? ages,
    int offset = 0,
    int limit = 40,
  }) async {
    final found = [
      for (final work in works)
        if (work.kind == kind &&
            (languages.isEmpty || work.languages.any(languages.contains)) &&
            _rated(work, ages))
          _title(work, metadata),
    ];
    bool hasGenre(CatalogTitle title, Genre genre) =>
        title.work.genres.contains(genre) ||
        (title.metadata?.genres.contains(genre) ?? false);
    final shown = [
      for (final title in found)
        if ((genre == null || hasGenre(title, genre)) &&
            _kept(title, filter) &&
            !filter.withoutGenres.any((genre) => hasGenre(title, genre)))
          title,
    ];
    int compare(CatalogTitle a, CatalogTitle b) => switch (order) {
      WorkOrder.added => (b.work.addedAt ?? DateTime(0)).compareTo(
        a.work.addedAt ?? DateTime(0),
      ),
      WorkOrder.popular => (b.metadata?.popularity ?? -1).compareTo(
        a.metadata?.popularity ?? -1,
      ),
      WorkOrder.released => (b.work.year ?? 0).compareTo(a.work.year ?? 0),
      WorkOrder.rating => _rating(b).compareTo(_rating(a)),
      WorkOrder.title => a.work.titleKey.compareTo(b.work.titleKey),
    };
    // Stable, as the database is: the order of the catalog breaks ties.
    final ranked = shown.indexed.toList()
      ..sort((a, b) {
        final by = compare(a.$2, b.$2);
        return by != 0 ? by : a.$1.compareTo(b.$1);
      });
    return [for (final (_, title) in ranked.skip(offset).take(limit)) title];
  }

  /// Whether [filter] keeps [title], but its genres left out and its
  /// scope: the catalogs of the tests are small.
  static bool _kept(CatalogTitle title, WorkFilter filter) {
    final summary = title.metadata;
    final languages = filter.originalLanguages;
    if (languages.isNotEmpty &&
        !languages.contains(summary?.originalLanguage)) {
      return false;
    }
    final votes = summary?.voteCount;
    if (filter.minVotes case final least? when votes == null || votes < least) {
      return false;
    }
    if (filter.maxVotes case final most? when votes == null || votes > most) {
      return false;
    }
    final rating = summary?.voteAverage;
    if (filter.minRating case final least?
        when rating == null || rating < least) {
      return false;
    }
    final year = summary?.releaseDate?.year ?? title.work.year;
    if (filter.releasedFrom case final from?
        when year == null || year < from.year) {
      return false;
    }
    if (filter.releasedBefore case final before?
        when year == null || year >= before.year) {
      return false;
    }
    return !filter.uhd ||
        title.work.versions.any((version) => version.tags.uhd);
  }

  static double _rating(CatalogTitle title) {
    final summary = title.metadata;
    if (summary == null || summary.voteCount < 50) return -1;
    return summary.voteAverage ?? -1;
  }

  @override
  Future<List<Work>> unmatched(
    SourceId source,
    CatalogKind kind, {
    required Set<String> languages,
    int limit = 50,
  }) => throw UnimplementedError();

  @override
  Future<List<Work>> unmatchedAmong(
    SourceId source,
    CatalogKind kind,
    List<WorkKey> keys,
  ) async => [
    for (final work in works)
      if (work.kind == kind &&
          keys.contains(work.key) &&
          !cache.matches.containsKey((kind, work.key)))
        work,
  ];

  @override
  Future<WorkKey> holding(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    int version,
  ) async => held[version] ?? work;
}

/// What the device keeps of the metadata, in memory.
final class MemoryMetadataCache implements MetadataCache {
  /// The matches, by work.
  final matches = <(CatalogKind, WorkKey), WorkMatch>{};

  /// The summaries, by kind, identifier and language.
  final summaries = <(CatalogKind, int, String), TitleSummary>{};

  /// The texts kept.
  final texts = <String, CachedText>{};

  /// Keeps [info] as the provider's page of the movie, read at [at].
  void keepMovie(MovieInfo info, DateTime at) =>
      texts['provider|test|movie|${info.streamId}'] = CachedText(
        text: jsonEncode(info.toJson()),
        savedAt: at,
      );

  /// Keeps [info] as the provider's page of the series, read at [at].
  void keepSeries(SeriesInfo info, DateTime at) =>
      texts['provider|test|series|${info.seriesId}'] = CachedText(
        text: jsonEncode(info.toJson()),
        savedAt: at,
      );

  @override
  Future<WorkMatch?> match(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
  ) async => matches[(kind, work)];

  @override
  Future<void> saveMatch(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    WorkMatch match,
  ) async {
    final kept = matches[(kind, work)];
    if (kept?.method == MatchMethod.manual &&
        match.method != MatchMethod.manual) {
      return;
    }
    matches[(kind, work)] = match;
  }

  @override
  Future<void> saveSummaries(
    List<TitleSummary> titles,
    MetadataLanguage language, {
    required DateTime at,
  }) async {
    for (final title in titles) {
      summaries[(title.kind, title.id, language.language)] = title;
    }
  }

  @override
  Future<TitleSummary?> summary(
    CatalogKind kind,
    int id,
    MetadataLanguage language,
  ) async => summaries[(kind, id, language.language)];

  @override
  Future<CachedText?> read(String key) async => texts[key];

  @override
  Future<void> write(String key, String text, {required DateTime at}) async =>
      texts[key] = CachedText(text: text, savedAt: at);
}

/// What was watched, in memory.
final class MemoryWatch implements WatchRepository {
  /// The progress kept, by key.
  final kept = <WatchKey, WatchProgress>{};

  @override
  Future<void> save(SourceId source, WatchProgress progress) async =>
      kept[progress.key] = progress;

  @override
  Future<WatchProgress?> progress(SourceId source, WatchKey key) async =>
      kept[key];

  @override
  Future<List<WatchProgress>> ofWork(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
  ) async => [
    for (final progress in kept.values)
      if (progress.key.kind == kind && progress.key.work == work) progress,
  ];

  @override
  Future<List<WatchProgress>> latest(SourceId source, {int limit = 20}) async {
    final last = <(CatalogKind, WorkKey), WatchProgress>{};
    for (final progress in kept.values) {
      final work = (progress.key.kind, progress.key.work);
      final before = last[work];
      if (before == null || progress.modifiedAt.isAfter(before.modifiedAt)) {
        last[work] = progress;
      }
    }
    return (last.values.toList()
          ..sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt)))
        .take(limit)
        .toList();
  }
}

/// « Ma liste », in memory.
final class MemoryMyList implements MyListRepository {
  /// The works in the list, in the order they were added.
  final works = <(CatalogKind, WorkKey)>{};

  /// When they were: one minute after the other, unless told.
  final _addedAt = <(CatalogKind, WorkKey), DateTime>{};
  var _minutes = 0;

  @override
  Future<void> add(
    SourceId source,
    CatalogKind kind,
    WorkKey work, {
    required DateTime at,
  }) async {
    works.add((kind, work));
    _addedAt[(kind, work)] = at;
  }

  @override
  Future<void> remove(
    SourceId source,
    CatalogKind kind,
    WorkKey work, {
    required DateTime at,
  }) async {
    works.remove((kind, work));
    _addedAt.remove((kind, work));
  }

  @override
  Future<bool> contains(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
  ) async => works.contains((kind, work));

  @override
  Future<List<MyListEntry>> entries(
    SourceId source, {
    CatalogKind? kind,
  }) async => [
    for (final work in works)
      if (kind == null || work.$1 == kind)
        (
          kind: work.$1,
          work: work.$2,
          addedAt: _addedAt.putIfAbsent(
            work,
            () => titleNow.add(Duration(minutes: _minutes++)),
          ),
        ),
  ]..sort((a, b) => b.addedAt.compareTo(a.addedAt));
}

/// The choices of versions, in memory.
final class MemoryChoices implements TitleChoiceRepository {
  /// The version chosen, by work.
  final versions = <(CatalogKind, WorkKey), int>{};

  @override
  Future<TitleChoice?> choice(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
  ) async => switch (versions[(kind, work)]) {
    final version? => TitleChoice(modifiedAt: titleNow, version: version),
    null => null,
  };

  @override
  Future<void> chooseVersion(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    int version, {
    required DateTime at,
  }) async => versions[(kind, work)] = version;

  @override
  Future<void> delaySubtitles(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    Duration delay, {
    required DateTime at,
  }) => throw UnimplementedError();

  @override
  Future<void> chooseOnlineSubtitles(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    OnlineSubtitleChoice? subtitles, {
    required DateTime at,
  }) => throw UnimplementedError();
}

/// The metadata source, invented: it knows [details], [seasons], and
/// answers searches with [found].
final class FakeMetadata implements MetadataService {
  /// The details, by kind and identifier.
  final known = <(CatalogKind, int), TitleDetails>{};

  /// The seasons, by series and number.
  final seasons = <(int, int), SeasonDetails>{};

  /// What every search finds.
  List<TitleSummary> found = const [];

  /// The trends of the week, by kind.
  final trends = <CatalogKind, List<TitleSummary>>{};

  /// The searches asked: the title and the year.
  final searches = <(String, int?)>[];

  /// The people every search of people finds.
  List<PersonSummary> people = const [];

  /// The titles of each person, by their identifier.
  final credited = <int, List<PersonCredit>>{};

  /// The searches of people asked.
  final peopleAsked = <String>[];

  /// The age ratings, by kind, identifier and country.
  final certifications = <(CatalogKind, int, String), String>{};

  /// The age ratings asked: the kind, the identifier and the country.
  final certificationsAsked = <(CatalogKind, int, String)>[];

  /// What asking for an age rating fails with, if anything.
  MetadataFailure? certificationFailure;

  @override
  bool get isAvailable => true;

  @override
  Future<List<PersonSummary>> searchPeople(
    String name, {
    required MetadataLanguage language,
  }) async {
    peopleAsked.add(name);
    return people;
  }

  @override
  Future<List<PersonCredit>> credits(
    int personId, {
    required MetadataLanguage language,
  }) async => credited[personId] ?? const [];

  @override
  Future<String?> certification(
    CatalogKind kind,
    int id, {
    required String country,
  }) async {
    certificationsAsked.add((kind, id, country));
    if (certificationFailure case final failure?) throw failure;
    return certifications[(kind, id, country)];
  }

  /// The numbers on IMDb, by kind and identifier.
  final imdbIds = <(CatalogKind, int), int>{};

  /// The numbers on IMDb asked.
  final imdbIdsAsked = <(CatalogKind, int)>[];

  /// What asking for a number on IMDb fails with, if anything.
  MetadataFailure? imdbFailure;

  @override
  Future<int?> imdbId(CatalogKind kind, int id) async {
    imdbIdsAsked.add((kind, id));
    if (imdbFailure case final failure?) throw failure;
    return imdbIds[(kind, id)];
  }

  /// The titles whose details were asked.
  final detailsAsked = <(CatalogKind, int)>[];

  /// What the details wait for before they come, if anything.
  Future<void>? detailsAfter;

  @override
  Future<TitleDetails> details(
    CatalogKind kind,
    int id, {
    required MetadataLanguage language,
  }) async {
    detailsAsked.add((kind, id));
    await detailsAfter;
    return known[(kind, id)] ?? (throw const MetadataFailure.notFound());
  }

  @override
  Future<SeasonDetails> season(
    int seriesId,
    int season, {
    required MetadataLanguage language,
  }) async => switch (seasons[(seriesId, season)]) {
    final details? => details,
    null => throw const MetadataFailure.notFound(),
  };

  @override
  Future<List<TitleSummary>> search(
    CatalogKind kind,
    String title, {
    required MetadataLanguage language,
    int? year,
  }) async {
    searches.add((title, year));
    return found;
  }

  @override
  Future<List<TitleSummary>> trending(
    CatalogKind kind, {
    required MetadataLanguage language,
    int page = 1,
  }) async => page == 1 ? trends[kind] ?? const [] : const [];
}

/// The ratings of IMDb, invented.
final class FakeImdb implements ImdbRatingService {
  /// The ratings of the file, by number.
  final known = <int, ImdbRating>{};

  /// When the file was downloaded; null before the first time.
  DateTime? downloaded = titleNow;

  /// How many times it was downloaded.
  int downloads = 0;

  /// What downloading fails with, if anything.
  MetadataFailure? failure;

  @override
  Future<DateTime?> downloadedAt() async => downloaded;

  @override
  Future<void> download() async {
    downloads++;
    if (failure case final failure?) throw failure;
    downloaded = titleNow;
  }

  @override
  Future<Map<int, ImdbRating>> ratings(Set<int> ids) async => {
    for (final id in ids) id: ?known[id],
  };
}

/// The ratings of the press, invented.
final class FakePress implements PressRatingService {
  /// The ratings, by kind and identifier.
  final known = <(CatalogKind, int), PressRatings>{};

  /// The titles asked.
  final asked = <(CatalogKind, int)>[];

  /// What it fails with, if anything.
  MetadataFailure? failure;

  @override
  Future<PressRatings> ratings(CatalogKind kind, int id) async {
    asked.add((kind, id));
    if (failure case final failure?) throw failure;
    return known[(kind, id)] ?? const PressRatings();
  }
}

/// What the device keeps of IMDb, in memory.
final class MemoryImdbRatings implements ImdbRatingRepository {
  /// The titles kept, by kind and identifier.
  final kept = <(CatalogKind, int), ImdbTitle>{};

  /// The titles of the catalog still to find, the most popular first.
  final toFind = <ImdbTitle>[];

  /// How many times titles were saved.
  int saves = 0;

  @override
  Future<({int? imdb, ImdbRating? rating})?> of(
    CatalogKind kind,
    int id,
  ) async => switch (kept[(kind, id)]) {
    final title? => (imdb: title.imdb, rating: title.rating),
    null => null,
  };

  @override
  Future<void> save(List<ImdbTitle> titles, {required DateTime at}) async {
    saves++;
    for (final title in titles) {
      kept[(title.kind, title.id)] = title;
      toFind.removeWhere((it) => it.kind == title.kind && it.id == title.id);
    }
  }

  @override
  Future<({List<ImdbTitle> titles, WorkKey? reached})> unlinked(
    SourceId source,
    CatalogKind kind, {
    required Set<String> languages,
    required DateTime retryBefore,
    WorkKey? after,
    int among = 200,
  }) async {
    final titles = [
      for (final title in toFind)
        if (title.kind == kind) title,
    ];
    return (titles: titles, reached: titles.lastOrNull?.work);
  }

  @override
  Future<List<ImdbTitle>> linked(
    SourceId source, {
    ImdbTitle? after,
    int limit = 500,
  }) async {
    final all = [
      for (final title in kept.values)
        if (title.imdb != null) title,
    ];
    return all.skip(after == null ? 0 : all.indexOf(after) + 1).toList();
  }
}

/// A server that never answers.
final class Unreachable implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => Future.error(
    DioException.connectionError(requestOptions: options, reason: 'refused'),
  );

  @override
  void close({bool force = false}) {}
}

/// Everything the pages of the titles read, invented.
final class TitleWorld {
  /// The catalog holds [works]; the provider's pages are kept for
  /// [voyage] and [neighbours].
  new({List<Work>? works, bool providerPages = true}) {
    this.works = MemoryWorks(works ?? [voyage, route, neighbours], cache);
    metadata.known
      ..[(CatalogKind.movie, 1001)] = voyageDetails
      ..[(CatalogKind.movie, 2002)] = routeDetails
      ..[(CatalogKind.series, 3003)] = neighboursDetails;
    // The series was found by the matching of the catalog: its episodes
    // only give their own identifiers.
    cache.matches[(CatalogKind.series, neighbours.key)] = WorkMatch(
      method: MatchMethod.search,
      confidence: 0.9,
      matchedAt: titleNow,
      metadataId: 3003,
    );
    metadata.seasons[(3003, 1)] = neighboursSeason;
    if (providerPages) {
      cache
        ..keepMovie(voyageInfo, titleNow)
        ..keepSeries(neighboursInfo, titleNow);
    }
  }

  /// The time.
  final clock = ManualClock(titleNow);

  /// Where the metadata is kept.
  final cache = MemoryMetadataCache();

  /// The catalog.
  late final MemoryWorks works;

  /// What was watched.
  final watched = MemoryWatch();

  /// « Ma liste ».
  final myList = MemoryMyList();

  /// The versions chosen.
  final choices = MemoryChoices();

  /// The metadata source.
  final metadata = FakeMetadata();

  /// The ratings of IMDb.
  final imdb = FakeImdb();

  /// What is kept of them.
  final imdbRatings = MemoryImdbRatings();

  /// The ratings of the press.
  final press = FakePress();

  /// The client of the provider: it never reaches it.
  late final XtreamClient client = XtreamClient(
    source: titleSource,
    redactor: Redactor(),
    clock: clock,
    dio: Dio()..httpClientAdapter = Unreachable(),
  );

  /// The same, as the app asks it.
  late final SubscriptionClient titleClient = XtreamSubscriptionClient.over(
    titleSource,
    client,
  );

  /// Keeps what was watched of the episode or the movie [key].
  void watch(
    WatchKey key, {
    required Duration position,
    Duration duration = const Duration(minutes: 45),
    bool finished = false,
    int minutesAgo = 0,
  }) => watched.kept[key] = WatchProgress(
    key: key,
    position: position,
    duration: duration,
    finished: finished,
    modifiedAt: titleNow.subtract(Duration(minutes: minutesAgo)),
  );

  /// The overrides that make the app read this world.
  List<Override> get overrides => [
    clockProvider.overrideWithValue(clock),
    titleSourceProvider.overrideWith((ref) async => titleSubscription),
    titleClientProvider.overrideWith((ref) async => titleClient),
    workRepositoryProvider.overrideWith((ref) async => works),
    metadataCacheProvider.overrideWith((ref) async => cache),
    watchRepositoryProvider.overrideWith((ref) async => watched),
    myListRepositoryProvider.overrideWith((ref) async => myList),
    titleChoiceRepositoryProvider.overrideWith((ref) async => choices),
    metadataServiceProvider.overrideWithValue(metadata),
    imdbRatingServiceProvider.overrideWith((ref) async => imdb),
    imdbRatingRepositoryProvider.overrideWith((ref) async => imdbRatings),
    pressRatingServiceProvider.overrideWithValue(press),
    pictureCacheProvider.overrideWith(
      (ref) => Completer<PictureCache>().future,
    ),
    titleLanguageProvider.overrideWithValue('fr'),
    metadataLanguageProvider.overrideWithValue(french),
  ];
}

/// Where the tests start, before a page of a title is opened.
const ValueKey<String> startKey = ValueKey('start');

/// What stands for the player.
const ValueKey<String> playerKey = ValueKey('player');

/// Shows the page of the work [work] of [kind] in [world], opened from an
/// empty screen; the router is returned.
Future<GoRouter> showTitle(
  WidgetTester tester,
  TitleWorld world, {
  required CatalogKind kind,
  required WorkKey work,
  List<Override> overrides = const [],
}) async {
  addTearDown(world.client.close);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) =>
            const Focus(autofocus: true, child: SizedBox.expand(key: startKey)),
      ),
      GoRoute(
        path: titlePath,
        builder: (context, state) => titlePageOf(state.uri),
      ),
      GoRoute(
        path: playerPath,
        builder: (context, state) => const GoesBack(
          child: Focus(autofocus: true, child: SizedBox.expand(key: playerKey)),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [...world.overrides, ...profiled(), ...overrides],
      child: WidgetsApp.router(
        routerConfig: router,
        locale: const Locale('fr'),
        color: ScreenOneColors.background,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        textStyle: ScreenOneText.body,
        builder: (context, screens) => Effects(
          level: EffectsLevel.light,
          child: DesignCanvas(
            child: PointerWatch(
              child: GlassBackdrop(
                background: const ColoredBox(color: ScreenOneColors.background),
                child: screens ?? const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  unawaited(router.push(titleLocation(kind, work)));
  await tester.pumpAndSettle();
  return router;
}

/// Presses [key] on the remote, and waits for the page to settle.
Future<void> press(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  int times = 1,
}) async {
  for (var i = 0; i < times; i++) {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }
}

/// The plan the player was given.
PlaybackPlan? plannedIn(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(WidgetsApp)))
        .read(playerQueueProvider);

/// A movie of the catalog, in French lists, with one version [id].
Work movieWork(
  String title, {
  int? year,
  int id = 1,
  int added = 1,
  CatalogKind kind = CatalogKind.movie,
  Uri? backdrop,
}) {
  final key = title.toLowerCase();
  return Work(
    key: WorkKey('$key|${year ?? ''}'),
    kind: kind,
    title: title,
    titleKey: key,
    year: year,
    addedAt: DateTime.utc(2026, 1, added),
    languages: const {'fr'},
    poster: Uri.parse('https://pictures.example/$key.jpg'),
    backdrop: backdrop,
    versions: [
      WorkVersion(
        id: id,
        tags: const VersionTags(language: 'fr'),
        extension: 'mkv',
      ),
    ],
  );
}

/// What the metadata source says of the title [id].
TitleSummary titleSummary(
  int id,
  String title, {
  CatalogKind kind = CatalogKind.movie,
  int? year,
  String? originalTitle,
  double popularity = 10,
  double? vote,
  int votes = 0,
}) => TitleSummary(
  id: id,
  kind: kind,
  title: title,
  originalTitle: originalTitle,
  releaseDate: year == null ? null : DateTime.utc(year, 6),
  popularity: popularity,
  voteAverage: vote,
  voteCount: votes,
  backdrop: Uri.parse('https://metadata.example/$id.jpg'),
  overview: 'Le résumé de $title.',
);

/// A metadata source that answers what it is given, and says what it was
/// asked: for the matching of the catalog.
final class ScriptedMetadata implements MetadataService {
  /// A source that answers [searches] by title, then without a year
  /// [withoutYear], [detailsById], and [trends].
  new({
    this.searches = const {},
    this.withoutYear = const {},
    this.detailsById = const {},
    this.trends = const {},
    this.available = true,
  });

  /// The results of a search by title, with the year.
  final Map<String, List<TitleSummary>> searches;

  /// The results of a search by title, without the year.
  final Map<String, List<TitleSummary>> withoutYear;

  /// The details, by identifier.
  final Map<int, TitleDetails> detailsById;

  /// The trends, by kind.
  final Map<CatalogKind, List<TitleSummary>> trends;

  /// Whether it can be asked.
  bool available;

  /// What it fails with, once, if set.
  MetadataFailure? failure;

  /// What it was asked, in words.
  final asked = <String>[];

  void _ask(String request) {
    asked.add(request);
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
  }

  @override
  Future<String?> certification(
    CatalogKind kind,
    int id, {
    required String country,
  }) async => null;

  @override
  Future<int?> imdbId(CatalogKind kind, int id) async => null;

  @override
  bool get isAvailable => available;

  @override
  Future<List<PersonSummary>> searchPeople(
    String name, {
    required MetadataLanguage language,
  }) async {
    _ask('people $name');
    return const [];
  }

  @override
  Future<List<PersonCredit>> credits(
    int personId, {
    required MetadataLanguage language,
  }) async {
    _ask('credits $personId');
    return const [];
  }

  @override
  Future<List<TitleSummary>> search(
    CatalogKind kind,
    String title, {
    required MetadataLanguage language,
    int? year,
  }) async {
    _ask('search $title ${year ?? '-'}');
    return (year == null ? withoutYear[title] : searches[title]) ?? const [];
  }

  @override
  Future<TitleDetails> details(
    CatalogKind kind,
    int id, {
    required MetadataLanguage language,
  }) async {
    _ask('details $id');
    return detailsById[id] ?? (throw const MetadataFailure.notFound());
  }

  @override
  Future<SeasonDetails> season(
    int seriesId,
    int season, {
    required MetadataLanguage language,
  }) async {
    _ask('season $seriesId $season');
    return SeasonDetails(number: season);
  }

  @override
  Future<List<TitleSummary>> trending(
    CatalogKind kind, {
    required MetadataLanguage language,
    int page = 1,
  }) async {
    _ask('trending ${kind.name} $page');
    return page == 1 ? trends[kind] ?? const [] : const [];
  }
}

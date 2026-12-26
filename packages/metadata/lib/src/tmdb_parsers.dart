import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_metadata/src/tmdb_genres.dart';
import 'package:screen_one_metadata/src/tmdb_images.dart';
import 'package:screen_one_metadata/src/tmdb_json.dart';

final _log = Logger('TmdbMetadataService');

/// How many members of the cast a page shows at most.
const castSize = 15;

/// The type of release of a movie in theaters, at TMDB.
const _theatrical = 3;

/// The order of a member of the cast without one: after any real order.
const int _unordered = 1 << 30;

/// The job of a director in the crew of a movie, at TMDB.
const _director = 'Director';

/// The name of [kind] in the paths and the lists of TMDB.
String tmdbType(CatalogKind kind) => switch (kind) {
  CatalogKind.movie => 'movie',
  CatalogKind.series => 'tv',
  CatalogKind.live => throw ArgumentError.value(
    kind,
    'kind',
    'TMDB has movies and series only',
  ),
};

/// Reads a movie or a series ([kind]) of TMDB: an entry of a list, or the
/// details themselves. Returns null without an id or a title.
TitleSummary? parseSummary(Map<String, Object?> json, CatalogKind kind) {
  final movie = kind == CatalogKind.movie;
  final id = readInt(json['id']);
  final originalTitle = readText(
    json[movie ? 'original_title' : 'original_name'],
  );
  final title = readText(json[movie ? 'title' : 'name']) ?? originalTitle;
  if (id == null || title == null) return null;
  final votes = readInt(json['vote_count']) ?? 0;
  return TitleSummary(
    id: id,
    kind: kind,
    title: title,
    originalTitle: originalTitle,
    originalLanguage: readText(json['original_language']),
    releaseDate: readDate(json[movie ? 'release_date' : 'first_air_date']),
    overview: readText(json['overview']),
    genres: _genres(json, kind),
    // TMDB writes 0 for a title nobody rated: no rating, rather than 0.
    voteAverage: votes > 0 ? readDouble(json['vote_average']) : null,
    voteCount: votes > 0 ? votes : 0,
    popularity: readDouble(json['popularity']) ?? 0,
    poster: tmdbImage(json['poster_path'], TmdbImageSize.poster),
    backdrop: tmdbImage(json['backdrop_path'], TmdbImageSize.backdrop),
  );
}

/// Reads the `results` of a list of movies or series ([kind]): a search,
/// the trending titles.
///
/// Throws [MetadataUnreadable] when [json] has no results. Entries without
/// an id or a title are left out, and so are those for adults or of another
/// kind.
List<TitleSummary> parseTitleList(
  Map<String, Object?> json,
  CatalogKind kind,
  String what,
) {
  final results = json['results'];
  if (results is! List) {
    throw MetadataFailure.unreadable('$what: the answer has no results.');
  }
  return _titles(results, kind, what);
}

/// Reads the details of a movie or a series ([kind]), asked with its
/// credits (of all its seasons for a series), images, age ratings and
/// recommendations, in [language].
///
/// Throws [MetadataUnreadable] when they have no id or no title.
TitleDetails parseDetails(
  Map<String, Object?> json,
  CatalogKind kind,
  MetadataLanguage language,
) {
  final summary = parseSummary(json, kind);
  if (summary == null) {
    throw MetadataFailure.unreadable(
      'The details of a ${kind.name} have no id or no title.',
    );
  }
  final movie = kind == CatalogKind.movie;
  final images = readObject(json['images']);
  final credits = readObject(json[movie ? 'credits' : 'aggregate_credits']);
  return TitleDetails(
    summary: summary.copyWith(
      poster: choosePoster(
        json['poster_path'],
        images['posters'],
        language.language,
      ),
      backdrop: chooseBackdrop(json['backdrop_path'], images['backdrops']),
    ),
    tagline: readText(json['tagline']),
    runtime: movie ? readMinutes(json['runtime']) : _episodeRuntime(json),
    certification: movie
        ? _movieCertification(json, language.country)
        : _seriesCertification(json, language.country),
    logo: chooseLogo(images['logos'], language.language),
    cast: _cast(credits['cast']),
    directors: movie
        ? _names(
            readObjects(credits['crew'])
                .where((person) => readText(person['job']) == _director),
          )
        : _names(readObjects(json['created_by'])),
    recommendations: _titles(
      readObject(json['recommendations'])['results'],
      kind,
      'recommendations',
    ),
    seasons: movie ? const [] : _seasons(json['seasons']),
  );
}

/// Reads the age rating in [country] of a movie (its `release_dates`) or of
/// a series (its `content_ratings`), asked alone.
String? parseCertification(
  Map<String, Object?> json,
  CatalogKind kind,
  String country,
) => kind == CatalogKind.movie
    ? _movieCertification({'release_dates': json}, country)
    : _seriesCertification({'content_ratings': json}, country);

final _imdbId = RegExp(r'^tt(\d{1,9})$');

/// Reads the number of a title on IMDb from its external identifiers.
int? parseImdbId(Map<String, Object?> json) {
  final match = _imdbId.firstMatch(readText(json['imdb_id']) ?? '');
  return match == null ? null : int.parse(match[1]!);
}

/// Reads the episodes of season [season] of a series.
///
/// Throws [MetadataUnreadable] when the answer has no list of episodes.
/// Episodes without a number are left out.
SeasonDetails parseSeason(Map<String, Object?> json, int season) {
  final episodes = json['episodes'];
  if (episodes is! List) {
    throw const MetadataFailure.unreadable(
      'The season has no list of episodes.',
    );
  }
  final number = readInt(json['season_number']) ?? season;
  return SeasonDetails(
    number: number,
    episodes: _readAll(episodes, 'episodes', (json) {
      final episode = readInt(json['episode_number']);
      if (episode == null) return null;
      return EpisodeDetails(
        season: readInt(json['season_number']) ?? number,
        number: episode,
        title: readText(json['name']),
        overview: readText(json['overview']),
        runtime: readMinutes(json['runtime']),
        airDate: readDate(json['air_date']),
        still: tmdbImage(json['still_path'], TmdbImageSize.still),
      );
    }),
  );
}

/// Reads the objects of [list] with [read], leaving out those it cannot
/// read, and logs how many were left out.
List<T> _readAll<T>(
  Object? list,
  String what,
  T? Function(Map<String, Object?> json) read,
) {
  final items = <T>[];
  var skipped = 0;
  for (final value in list is List ? list : const <Object?>[]) {
    final item = value is Map<String, Object?> ? read(value) : null;
    if (item == null) {
      skipped++;
    } else {
      items.add(item);
    }
  }
  if (skipped > 0) {
    _log.warning('$what: $skipped entries skipped (unreadable).');
  }
  return items;
}

/// Reads the movies or series ([kind]) of a list, leaving out silently those
/// for adults and those of another kind.
List<TitleSummary> _titles(Object? list, CatalogKind kind, String what) {
  final type = tmdbType(kind);
  return _readAll(
    [
      if (list is List)
        for (final json in list)
          if (json is! Map<String, Object?> ||
              (json['adult'] != true &&
                  (readText(json['media_type']) ?? type) == type))
            json,
    ],
    what,
    (json) => parseSummary(json, kind),
  );
}

/// The genres of a title: `genre_ids` in a list, `genres` in the details.
Set<Genre> _genres(Map<String, Object?> json, CatalogKind kind) {
  final ids = [
    if (json['genre_ids'] case final List<Object?> list)
      ...list.map(readInt).nonNulls,
    for (final genre in readObjects(json['genres'])) ?readInt(genre['id']),
  ];
  return {for (final id in ids) ...genresOf(kind, id)};
}

/// The usual length of an episode: TMDB has stopped filling
/// `episode_run_time` for most series, so the length of the last episode
/// aired stands in for it.
Duration? _episodeRuntime(Map<String, Object?> json) {
  if (json['episode_run_time'] case final List<Object?> lengths) {
    for (final length in lengths) {
      if (readMinutes(length) case final runtime?) return runtime;
    }
  }
  return readMinutes(readObject(json['last_episode_to_air'])['runtime']);
}

/// The entry of [country] in the `results` of [ratings].
Map<String, Object?>? _ofCountry(Object? ratings, String country) =>
    readObjects(readObject(ratings)['results'])
        .where(
          (entry) =>
              readText(entry['iso_3166_1'])?.toUpperCase() ==
              country.toUpperCase(),
        )
        .firstOrNull;

/// The age rating of a movie in [country]: the one of its release in
/// theaters, else the first one given.
String? _movieCertification(Map<String, Object?> json, String country) {
  String? first;
  final releases = _ofCountry(json['release_dates'], country)?['release_dates'];
  for (final release in readObjects(releases)) {
    final certification = readText(release['certification']);
    if (certification == null) continue;
    if (readInt(release['type']) == _theatrical) return certification;
    first ??= certification;
  }
  return first;
}

/// The age rating of a series in [country].
String? _seriesCertification(Map<String, Object?> json, String country) =>
    readText(_ofCountry(json['content_ratings'], country)?['rating']);

/// The first [castSize] members of the cast, in the order of the credits.
///
/// Reads the `credits` of a movie, where each member plays a `character`,
/// and the `aggregate_credits` of a series, the cast of all its seasons,
/// where each member has `roles`: the character of the first one is kept.
/// Members without an order come after the others, those in the most
/// episodes first.
List<CastMember> _cast(Object? cast) {
  final people =
      [
        for (final (index, json) in readObjects(cast).indexed)
          if (readText(json['name']) case final name?)
            (
              order: readInt(json['order']) ?? _unordered,
              episodes: readInt(json['total_episode_count']) ?? 0,
              index: index,
              member: CastMember(
                name: name,
                character:
                    readText(json['character']) ??
                    readText(
                      readObjects(json['roles']).firstOrNull?['character'],
                    ),
                photo: tmdbImage(json['profile_path'], TmdbImageSize.profile),
              ),
            ),
      ]..sort((a, b) {
        if (a.order != b.order) return a.order.compareTo(b.order);
        if (a.episodes != b.episodes) return b.episodes.compareTo(a.episodes);
        return a.index.compareTo(b.index);
      });
  return [for (final person in people.take(castSize)) person.member];
}

/// The names of [people], each once, in order.
List<String> _names(Iterable<Map<String, Object?>> people) =>
    {for (final person in people) ?readText(person['name'])}.toList();

/// The seasons of a series, the specials (0) included.
List<SeasonSummary> _seasons(Object? seasons) =>
    _readAll(seasons, 'seasons', (json) {
      final number = readInt(json['season_number']);
      if (number == null || number < 0) return null;
      return SeasonSummary(
        number: number,
        name: readText(json['name']),
        episodeCount: readInt(json['episode_count']) ?? 0,
        airDate: readDate(json['air_date']),
        poster: tmdbImage(json['poster_path'], TmdbImageSize.poster),
      );
    });

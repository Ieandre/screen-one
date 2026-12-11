// Readers of the detailed pages of Xtream Codes: `get_vod_info` for a movie,
// `get_series_info` for a series.
//
// They are lenient: a field missing, empty or unreadable is left out, never
// an error. Of the addresses, only pictures (`http` and `https`) are kept, as
// the provider gives them: `direct_source` and the like are never read, as
// they may carry credentials.

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sources/src/xtream/xtream_values.dart';
import 'package:xml/xml.dart';

/// Reads the answer of `get_vod_info`, the detailed page of the movie
/// [streamId].
///
/// An answer with nothing usable (`null`, `[]`, `{}`, or an `info` written
/// `[]`) gives a [MovieInfo] with only [streamId].
MovieInfo readMovieInfo(Object? json, {required int streamId}) {
  final answer = _object(json);
  final info = _object(answer?['info']) ?? const <String, Object?>{};
  final data = _object(answer?['movie_data']) ?? const <String, Object?>{};
  return MovieInfo(
    streamId: streamId,
    tmdbId: _positiveInt(info['tmdb_id']),
    title: _text(info['name']) ?? _text(data['name']),
    originalTitle: _text(info['o_name']),
    plot: _text(info['plot']) ?? _text(info['description']),
    duration: _duration(info) ?? _minutes(info['episode_run_time']),
    releaseDate:
        readDate(info['releasedate']) ??
        readDate(info['releaseDate']) ??
        readDate(info['release_date']),
    director: _text(info['director']),
    cast: _text(info['cast']) ?? _text(info['actors']),
    genres: _genres(info['genre']),
    certification:
        _certification(info['mpaa_rating']) ?? _certification(info['age']),
    poster: _picture(info['cover_big']) ?? _picture(info['movie_image']),
    backdrop: _picture(info['backdrop_path']),
    extension: _extension(data['container_extension']),
    media: _media(info),
  );
}

/// Reads the answer of `get_series_info`, the detailed page of the series
/// [seriesId]: its seasons and its episodes.
///
/// - `episodes` may be an object of lists keyed by season, a list of lists
///   (when the provider numbered the seasons from 0), or empty.
/// - Episodes without a usable id are skipped, and so are the repeats of an
///   id. The others are sorted by season, then by number.
/// - An answer with nothing usable gives a [SeriesInfo] with only
///   [seriesId].
SeriesInfo readSeriesInfo(Object? json, {required int seriesId}) {
  final answer = _object(json);
  final info = _object(answer?['info']) ?? const <String, Object?>{};
  return SeriesInfo(
    seriesId: seriesId,
    title: _text(info['name']),
    plot: _text(info['plot']) ?? _text(info['description']),
    cast: _text(info['cast']) ?? _text(info['actors']),
    director: _text(info['director']),
    genres: _genres(info['genre']),
    releaseDate:
        readDate(info['releaseDate']) ??
        readDate(info['release_date']) ??
        readDate(info['releasedate']),
    poster: _picture(info['cover']) ?? _picture(info['cover_big']),
    backdrop: _picture(info['backdrop_path']),
    episodeRuntime: _minutes(info['episode_run_time']),
    seasons: _seasons(answer?['seasons']),
    episodes: _episodes(answer?['episodes']),
  );
}

List<ProviderSeason> _seasons(Object? value) {
  final seasons = <int, ProviderSeason>{};
  for (final item in _items(value)) {
    final json = _object(item);
    final number = _count(json?['season_number']);
    if (json == null || number == null) continue;
    seasons.putIfAbsent(
      number,
      () => ProviderSeason(
        number: number,
        name: _text(json['name']),
        overview: _text(json['overview']),
        poster: _picture(json['cover_big']) ?? _picture(json['cover']),
        airDate: readDate(json['air_date']),
      ),
    );
  }
  return [for (final number in seasons.keys.toList()..sort()) seasons[number]!];
}

List<ProviderEpisode> _episodes(Object? value) {
  final episodes = <int, ProviderEpisode>{};
  for (final (groupSeason, group) in _episodeGroups(value)) {
    for (final (index, item) in _items(group).indexed) {
      final json = _object(item);
      final id = _positiveInt(json?['id']);
      if (json == null || id == null || episodes.containsKey(id)) continue;
      final info = _object(json['info']) ?? const <String, Object?>{};
      episodes[id] = ProviderEpisode(
        id: id,
        season:
            _count(json['season']) ??
            _count(info['season']) ??
            groupSeason ??
            1,
        number: _count(json['episode_num']) ?? index + 1,
        title: _text(json['title']),
        extension: _extension(json['container_extension']),
        duration: _duration(info),
        plot: _text(info['plot']) ?? _text(info['overview']),
        picture: _picture(info['movie_image']) ?? _picture(info['cover_big']),
        tmdbId: _positiveInt(info['tmdb_id']),
        releaseDate:
            readDate(info['releasedate']) ?? readDate(info['air_date']),
        addedAt: readEpochSeconds(json['added']),
        media: _media(info),
      );
    }
  }
  return episodes.values.toList()..sort(_byPlace);
}

/// The groups of episodes of `episodes`, with the season their place stands
/// for: the key of an object, the rank of a list counted from 1. Each
/// episode says its own season most of the time: the group is a fallback.
Iterable<(int?, Object?)> _episodeGroups(Object? value) sync* {
  if (value is Map) {
    for (final MapEntry(:key, value: group) in value.entries) {
      yield (_count(key), group);
    }
  } else if (value is List) {
    for (final (index, group) in value.indexed) {
      yield (index + 1, group);
    }
  }
}

int _byPlace(ProviderEpisode a, ProviderEpisode b) {
  final bySeason = a.season.compareTo(b.season);
  if (bySeason != 0) return bySeason;
  final byNumber = a.number.compareTo(b.number);
  return byNumber != 0 ? byNumber : a.id.compareTo(b.id);
}

/// What the provider read of the file with ffprobe: `video`, `audio` and
/// `bitrate` of an `info` object.
MediaDetails _media(Map<String, Object?> info) {
  final video = _object(info['video']) ?? const <String, Object?>{};
  final audio = _object(info['audio']) ?? const <String, Object?>{};
  return MediaDetails(
    width: _positiveInt(video['width']),
    height: _positiveInt(video['height']),
    videoCodec: readString(video['codec_name'])?.toLowerCase(),
    audioCodec: readString(audio['codec_name'])?.toLowerCase(),
    audioChannels: _positiveInt(audio['channels']),
    audioLanguage: _language(_object(audio['tags'])?['language']),
    bitrate: _positiveInt(info['bitrate']),
  );
}

final _languageCode = RegExp(r'^[a-z]{2,3}$');

/// Reads an ISO 639 code. `und` ("undetermined") says nothing.
String? _language(Object? value) {
  final code = readString(value)?.toLowerCase();
  if (code == null || code == 'und' || !_languageCode.hasMatch(code)) {
    return null;
  }
  return code;
}

final _extensionPattern = RegExp(r'^[A-Za-z0-9]{1,10}$');

/// Reads a file extension (`mkv`, `mp4`…). It goes into the address of the
/// video: anything but letters and digits is refused.
String? _extension(Object? value) {
  final text = readString(value);
  if (text == null) return null;
  final extension = text.startsWith('.') ? text.substring(1) : text;
  return _extensionPattern.hasMatch(extension) ? extension : null;
}

/// Reads an age rating. These servers write `0` when they have none.
String? _certification(Object? value) {
  final text = _text(value);
  return text == '0' ? null : text;
}

final _clockTime = RegExp(r'^(\d{1,3}):([0-5]?\d):([0-5]?\d)$');

/// How long a file lasts: `duration_secs`, else `duration` written
/// `HH:MM:SS`. Zero means unknown on these servers.
Duration? _duration(Map<String, Object?> info) {
  final seconds = readDouble(info['duration_secs']);
  if (seconds != null && seconds >= 1) {
    return Duration(seconds: seconds.round());
  }
  final match = _clockTime.firstMatch(readString(info['duration']) ?? '');
  if (match == null) return null;
  final duration = Duration(
    hours: int.parse(match[1]!),
    minutes: int.parse(match[2]!),
    seconds: int.parse(match[3]!),
  );
  return duration > Duration.zero ? duration : null;
}

/// Reads a length in minutes, such as `episode_run_time`.
Duration? _minutes(Object? value) {
  final minutes = readDouble(value);
  if (minutes == null || minutes < 1) return null;
  return Duration(seconds: (minutes * 60).round());
}

final _genreSeparators = RegExp('[,/]');

/// Reads the names of the genres, written `Action, Aventure`,
/// `Sci-Fi/Fantasy` or as a list. Repeats are left out.
List<String> _genres(Object? value) {
  final names = <String, String>{};
  for (final item in value is List ? value : [value]) {
    final text = _text(item);
    if (text == null) continue;
    for (final part in text.split(_genreSeparators)) {
      final name = part.trim();
      if (name.isNotEmpty) names.putIfAbsent(name.toLowerCase(), () => name);
    }
  }
  return names.values.toList();
}

const _entities = XmlDefaultEntityMapping.html();

/// Reads a text, trimmed, with its HTML entities decoded (`&amp;` becomes
/// `&`). A list of texts is joined with commas.
String? _text(Object? value) {
  final text = value is List
      ? value.map(readString).nonNulls.join(', ')
      : readString(value);
  return text == null ? null : readString(_entities.decode(text));
}

/// Reads a picture: the first `http` or `https` address of a text or of a
/// list of texts.
Uri? _picture(Object? value) => value is List
    ? value.map(readWebUri).nonNulls.firstOrNull
    : readWebUri(value);

/// Reads an integer above zero: these servers write `0` for "unknown".
int? _positiveInt(Object? value) {
  final number = readInt(value);
  return number != null && number > 0 ? number : null;
}

/// Reads a season or an episode number, counted from 0.
int? _count(Object? value) {
  final number = readInt(value);
  return number != null && number >= 0 ? number : null;
}

/// Reads a JSON object. These servers write `[]` for an empty one.
Map<String, Object?>? _object(Object? value) =>
    value is Map<String, Object?> ? value : null;

/// The values of a JSON list, or of a JSON object: PHP writes a list as an
/// object when its keys do not count from 0.
Iterable<Object?> _items(Object? value) => switch (value) {
  List() => value,
  Map() => value.values,
  _ => const <Object?>[],
};

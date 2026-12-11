// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_details.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MediaDetails _$MediaDetailsFromJson(Map<String, dynamic> json) =>
    _MediaDetails(
      width: (json['width'] as num?)?.toInt(),
      height: (json['height'] as num?)?.toInt(),
      videoCodec: json['videoCodec'] as String?,
      audioCodec: json['audioCodec'] as String?,
      audioChannels: (json['audioChannels'] as num?)?.toInt(),
      audioLanguage: json['audioLanguage'] as String?,
      bitrate: (json['bitrate'] as num?)?.toInt(),
    );

Map<String, dynamic> _$MediaDetailsToJson(_MediaDetails instance) =>
    <String, dynamic>{
      'width': ?instance.width,
      'height': ?instance.height,
      'videoCodec': ?instance.videoCodec,
      'audioCodec': ?instance.audioCodec,
      'audioChannels': ?instance.audioChannels,
      'audioLanguage': ?instance.audioLanguage,
      'bitrate': ?instance.bitrate,
    };

_MovieInfo _$MovieInfoFromJson(Map<String, dynamic> json) => _MovieInfo(
  streamId: (json['streamId'] as num).toInt(),
  tmdbId: (json['tmdbId'] as num?)?.toInt(),
  title: json['title'] as String?,
  originalTitle: json['originalTitle'] as String?,
  plot: json['plot'] as String?,
  duration: json['duration'] == null
      ? null
      : Duration(microseconds: (json['duration'] as num).toInt()),
  releaseDate: json['releaseDate'] == null
      ? null
      : DateTime.parse(json['releaseDate'] as String),
  director: json['director'] as String?,
  cast: json['cast'] as String?,
  genres:
      (json['genres'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  certification: json['certification'] as String?,
  poster: json['poster'] == null ? null : Uri.parse(json['poster'] as String),
  backdrop: json['backdrop'] == null
      ? null
      : Uri.parse(json['backdrop'] as String),
  extension: json['extension'] as String?,
  media: json['media'] == null
      ? const MediaDetails()
      : MediaDetails.fromJson(json['media'] as Map<String, dynamic>),
);

Map<String, dynamic> _$MovieInfoToJson(_MovieInfo instance) =>
    <String, dynamic>{
      'streamId': instance.streamId,
      'tmdbId': ?instance.tmdbId,
      'title': ?instance.title,
      'originalTitle': ?instance.originalTitle,
      'plot': ?instance.plot,
      'duration': ?instance.duration?.inMicroseconds,
      'releaseDate': ?instance.releaseDate?.toIso8601String(),
      'director': ?instance.director,
      'cast': ?instance.cast,
      'genres': instance.genres,
      'certification': ?instance.certification,
      'poster': ?instance.poster?.toString(),
      'backdrop': ?instance.backdrop?.toString(),
      'extension': ?instance.extension,
      'media': instance.media.toJson(),
    };

_ProviderEpisode _$ProviderEpisodeFromJson(Map<String, dynamic> json) =>
    _ProviderEpisode(
      id: (json['id'] as num).toInt(),
      season: (json['season'] as num).toInt(),
      number: (json['number'] as num).toInt(),
      title: json['title'] as String?,
      extension: json['extension'] as String?,
      duration: json['duration'] == null
          ? null
          : Duration(microseconds: (json['duration'] as num).toInt()),
      plot: json['plot'] as String?,
      picture: json['picture'] == null
          ? null
          : Uri.parse(json['picture'] as String),
      tmdbId: (json['tmdbId'] as num?)?.toInt(),
      releaseDate: json['releaseDate'] == null
          ? null
          : DateTime.parse(json['releaseDate'] as String),
      addedAt: json['addedAt'] == null
          ? null
          : DateTime.parse(json['addedAt'] as String),
      media: json['media'] == null
          ? const MediaDetails()
          : MediaDetails.fromJson(json['media'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ProviderEpisodeToJson(_ProviderEpisode instance) =>
    <String, dynamic>{
      'id': instance.id,
      'season': instance.season,
      'number': instance.number,
      'title': ?instance.title,
      'extension': ?instance.extension,
      'duration': ?instance.duration?.inMicroseconds,
      'plot': ?instance.plot,
      'picture': ?instance.picture?.toString(),
      'tmdbId': ?instance.tmdbId,
      'releaseDate': ?instance.releaseDate?.toIso8601String(),
      'addedAt': ?instance.addedAt?.toIso8601String(),
      'media': instance.media.toJson(),
    };

_ProviderSeason _$ProviderSeasonFromJson(Map<String, dynamic> json) =>
    _ProviderSeason(
      number: (json['number'] as num).toInt(),
      name: json['name'] as String?,
      overview: json['overview'] as String?,
      poster: json['poster'] == null
          ? null
          : Uri.parse(json['poster'] as String),
      airDate: json['airDate'] == null
          ? null
          : DateTime.parse(json['airDate'] as String),
    );

Map<String, dynamic> _$ProviderSeasonToJson(_ProviderSeason instance) =>
    <String, dynamic>{
      'number': instance.number,
      'name': ?instance.name,
      'overview': ?instance.overview,
      'poster': ?instance.poster?.toString(),
      'airDate': ?instance.airDate?.toIso8601String(),
    };

_SeriesInfo _$SeriesInfoFromJson(Map<String, dynamic> json) => _SeriesInfo(
  seriesId: (json['seriesId'] as num).toInt(),
  title: json['title'] as String?,
  plot: json['plot'] as String?,
  cast: json['cast'] as String?,
  director: json['director'] as String?,
  genres:
      (json['genres'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  releaseDate: json['releaseDate'] == null
      ? null
      : DateTime.parse(json['releaseDate'] as String),
  poster: json['poster'] == null ? null : Uri.parse(json['poster'] as String),
  backdrop: json['backdrop'] == null
      ? null
      : Uri.parse(json['backdrop'] as String),
  episodeRuntime: json['episodeRuntime'] == null
      ? null
      : Duration(microseconds: (json['episodeRuntime'] as num).toInt()),
  seasons:
      (json['seasons'] as List<dynamic>?)
          ?.map((e) => ProviderSeason.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ProviderSeason>[],
  episodes:
      (json['episodes'] as List<dynamic>?)
          ?.map((e) => ProviderEpisode.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ProviderEpisode>[],
);

Map<String, dynamic> _$SeriesInfoToJson(_SeriesInfo instance) =>
    <String, dynamic>{
      'seriesId': instance.seriesId,
      'title': ?instance.title,
      'plot': ?instance.plot,
      'cast': ?instance.cast,
      'director': ?instance.director,
      'genres': instance.genres,
      'releaseDate': ?instance.releaseDate?.toIso8601String(),
      'poster': ?instance.poster?.toString(),
      'backdrop': ?instance.backdrop?.toString(),
      'episodeRuntime': ?instance.episodeRuntime?.inMicroseconds,
      'seasons': instance.seasons.map((e) => e.toJson()).toList(),
      'episodes': instance.episodes.map((e) => e.toJson()).toList(),
    };

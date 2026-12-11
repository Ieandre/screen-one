// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'title_metadata.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MetadataLanguage _$MetadataLanguageFromJson(Map<String, dynamic> json) =>
    _MetadataLanguage(
      language: json['language'] as String,
      country: json['country'] as String,
    );

Map<String, dynamic> _$MetadataLanguageToJson(_MetadataLanguage instance) =>
    <String, dynamic>{
      'language': instance.language,
      'country': instance.country,
    };

_TitleSummary _$TitleSummaryFromJson(Map<String, dynamic> json) =>
    _TitleSummary(
      id: (json['id'] as num).toInt(),
      kind: $enumDecode(_$CatalogKindEnumMap, json['kind']),
      title: json['title'] as String,
      originalTitle: json['originalTitle'] as String?,
      originalLanguage: json['originalLanguage'] as String?,
      releaseDate: json['releaseDate'] == null
          ? null
          : DateTime.parse(json['releaseDate'] as String),
      overview: json['overview'] as String?,
      genres:
          (json['genres'] as List<dynamic>?)
              ?.map((e) => $enumDecode(_$GenreEnumMap, e))
              .toSet() ??
          const <Genre>{},
      voteAverage: (json['voteAverage'] as num?)?.toDouble(),
      voteCount: (json['voteCount'] as num?)?.toInt() ?? 0,
      popularity: (json['popularity'] as num?)?.toDouble() ?? 0,
      poster: json['poster'] == null
          ? null
          : Uri.parse(json['poster'] as String),
      backdrop: json['backdrop'] == null
          ? null
          : Uri.parse(json['backdrop'] as String),
    );

Map<String, dynamic> _$TitleSummaryToJson(_TitleSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$CatalogKindEnumMap[instance.kind]!,
      'title': instance.title,
      'originalTitle': ?instance.originalTitle,
      'originalLanguage': ?instance.originalLanguage,
      'releaseDate': ?instance.releaseDate?.toIso8601String(),
      'overview': ?instance.overview,
      'genres': instance.genres.map((e) => _$GenreEnumMap[e]!).toList(),
      'voteAverage': ?instance.voteAverage,
      'voteCount': instance.voteCount,
      'popularity': instance.popularity,
      'poster': ?instance.poster?.toString(),
      'backdrop': ?instance.backdrop?.toString(),
    };

const _$CatalogKindEnumMap = {
  CatalogKind.live: 'live',
  CatalogKind.movie: 'movie',
  CatalogKind.series: 'series',
};

const _$GenreEnumMap = {
  Genre.action: 'action',
  Genre.adventure: 'adventure',
  Genre.animation: 'animation',
  Genre.comedy: 'comedy',
  Genre.crime: 'crime',
  Genre.documentary: 'documentary',
  Genre.drama: 'drama',
  Genre.family: 'family',
  Genre.fantasy: 'fantasy',
  Genre.history: 'history',
  Genre.horror: 'horror',
  Genre.kids: 'kids',
  Genre.music: 'music',
  Genre.mystery: 'mystery',
  Genre.news: 'news',
  Genre.reality: 'reality',
  Genre.romance: 'romance',
  Genre.scienceFiction: 'scienceFiction',
  Genre.soap: 'soap',
  Genre.talk: 'talk',
  Genre.thriller: 'thriller',
  Genre.tvMovie: 'tvMovie',
  Genre.war: 'war',
  Genre.western: 'western',
};

_CastMember _$CastMemberFromJson(Map<String, dynamic> json) => _CastMember(
  name: json['name'] as String,
  character: json['character'] as String?,
  photo: json['photo'] == null ? null : Uri.parse(json['photo'] as String),
);

Map<String, dynamic> _$CastMemberToJson(_CastMember instance) =>
    <String, dynamic>{
      'name': instance.name,
      'character': ?instance.character,
      'photo': ?instance.photo?.toString(),
    };

_SeasonSummary _$SeasonSummaryFromJson(Map<String, dynamic> json) =>
    _SeasonSummary(
      number: (json['number'] as num).toInt(),
      name: json['name'] as String?,
      episodeCount: (json['episodeCount'] as num?)?.toInt() ?? 0,
      airDate: json['airDate'] == null
          ? null
          : DateTime.parse(json['airDate'] as String),
      poster: json['poster'] == null
          ? null
          : Uri.parse(json['poster'] as String),
    );

Map<String, dynamic> _$SeasonSummaryToJson(_SeasonSummary instance) =>
    <String, dynamic>{
      'number': instance.number,
      'name': ?instance.name,
      'episodeCount': instance.episodeCount,
      'airDate': ?instance.airDate?.toIso8601String(),
      'poster': ?instance.poster?.toString(),
    };

_TitleDetails _$TitleDetailsFromJson(Map<String, dynamic> json) =>
    _TitleDetails(
      summary: TitleSummary.fromJson(json['summary'] as Map<String, dynamic>),
      tagline: json['tagline'] as String?,
      runtime: json['runtime'] == null
          ? null
          : Duration(microseconds: (json['runtime'] as num).toInt()),
      certification: json['certification'] as String?,
      logo: json['logo'] == null ? null : Uri.parse(json['logo'] as String),
      genreNames:
          (json['genreNames'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      cast:
          (json['cast'] as List<dynamic>?)
              ?.map((e) => CastMember.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <CastMember>[],
      directors:
          (json['directors'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      recommendations:
          (json['recommendations'] as List<dynamic>?)
              ?.map((e) => TitleSummary.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <TitleSummary>[],
      seasons:
          (json['seasons'] as List<dynamic>?)
              ?.map((e) => SeasonSummary.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <SeasonSummary>[],
    );

Map<String, dynamic> _$TitleDetailsToJson(
  _TitleDetails instance,
) => <String, dynamic>{
  'summary': instance.summary.toJson(),
  'tagline': ?instance.tagline,
  'runtime': ?instance.runtime?.inMicroseconds,
  'certification': ?instance.certification,
  'logo': ?instance.logo?.toString(),
  'genreNames': instance.genreNames,
  'cast': instance.cast.map((e) => e.toJson()).toList(),
  'directors': instance.directors,
  'recommendations': instance.recommendations.map((e) => e.toJson()).toList(),
  'seasons': instance.seasons.map((e) => e.toJson()).toList(),
};

_EpisodeDetails _$EpisodeDetailsFromJson(Map<String, dynamic> json) =>
    _EpisodeDetails(
      season: (json['season'] as num).toInt(),
      number: (json['number'] as num).toInt(),
      title: json['title'] as String?,
      overview: json['overview'] as String?,
      runtime: json['runtime'] == null
          ? null
          : Duration(microseconds: (json['runtime'] as num).toInt()),
      airDate: json['airDate'] == null
          ? null
          : DateTime.parse(json['airDate'] as String),
      still: json['still'] == null ? null : Uri.parse(json['still'] as String),
    );

Map<String, dynamic> _$EpisodeDetailsToJson(_EpisodeDetails instance) =>
    <String, dynamic>{
      'season': instance.season,
      'number': instance.number,
      'title': ?instance.title,
      'overview': ?instance.overview,
      'runtime': ?instance.runtime?.inMicroseconds,
      'airDate': ?instance.airDate?.toIso8601String(),
      'still': ?instance.still?.toString(),
    };

_SeasonDetails _$SeasonDetailsFromJson(Map<String, dynamic> json) =>
    _SeasonDetails(
      number: (json['number'] as num).toInt(),
      episodes:
          (json['episodes'] as List<dynamic>?)
              ?.map((e) => EpisodeDetails.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <EpisodeDetails>[],
    );

Map<String, dynamic> _$SeasonDetailsToJson(_SeasonDetails instance) =>
    <String, dynamic>{
      'number': instance.number,
      'episodes': instance.episodes.map((e) => e.toJson()).toList(),
    };

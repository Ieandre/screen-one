// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'provider_details.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MediaDetails {

/// Width of the picture, in pixels.
 int? get width;/// Height of the picture, in pixels.
 int? get height;/// Codec of the picture (`h264`, `hevc`…).
 String? get videoCodec;/// Codec of the sound (`aac`, `eac3`…).
 String? get audioCodec;/// Number of channels of the sound.
 int? get audioChannels;/// ISO 639 code of the language of the sound, when the file says it.
 String? get audioLanguage;/// Bit rate of the whole file, in kilobits per second.
 int? get bitrate;
/// Create a copy of MediaDetails
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaDetailsCopyWith<MediaDetails> get copyWith => _$MediaDetailsCopyWithImpl<MediaDetails>(this as MediaDetails, _$identity);

  /// Serializes this MediaDetails to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MediaDetails;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaDetails&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.videoCodec, _this.videoCodec) || other.videoCodec == _this.videoCodec)&&(identical(other.audioCodec, _this.audioCodec) || other.audioCodec == _this.audioCodec)&&(identical(other.audioChannels, _this.audioChannels) || other.audioChannels == _this.audioChannels)&&(identical(other.audioLanguage, _this.audioLanguage) || other.audioLanguage == _this.audioLanguage)&&(identical(other.bitrate, _this.bitrate) || other.bitrate == _this.bitrate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MediaDetails;
  return Object.hash(runtimeType,_this.width,_this.height,_this.videoCodec,_this.audioCodec,_this.audioChannels,_this.audioLanguage,_this.bitrate);
}

@override
String toString() {
  final _this = this as MediaDetails;
  return 'MediaDetails(width: ${_this.width}, height: ${_this.height}, videoCodec: ${_this.videoCodec}, audioCodec: ${_this.audioCodec}, audioChannels: ${_this.audioChannels}, audioLanguage: ${_this.audioLanguage}, bitrate: ${_this.bitrate})';
}


}

/// @nodoc
abstract mixin class $MediaDetailsCopyWith<$Res>  {
  factory $MediaDetailsCopyWith(MediaDetails value, $Res Function(MediaDetails) _then) = _$MediaDetailsCopyWithImpl;
@useResult
$Res call({
 int? width, int? height, String? videoCodec, String? audioCodec, int? audioChannels, String? audioLanguage, int? bitrate
});




}
/// @nodoc
class _$MediaDetailsCopyWithImpl<$Res>
    implements $MediaDetailsCopyWith<$Res> {
  _$MediaDetailsCopyWithImpl(this._self, this._then);

  final MediaDetails _self;
  final $Res Function(MediaDetails) _then;

/// Create a copy of MediaDetails
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? width = freezed,Object? height = freezed,Object? videoCodec = freezed,Object? audioCodec = freezed,Object? audioChannels = freezed,Object? audioLanguage = freezed,Object? bitrate = freezed,}) {
  return _then(MediaDetails(
width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int?,videoCodec: freezed == videoCodec ? _self.videoCodec : videoCodec // ignore: cast_nullable_to_non_nullable
as String?,audioCodec: freezed == audioCodec ? _self.audioCodec : audioCodec // ignore: cast_nullable_to_non_nullable
as String?,audioChannels: freezed == audioChannels ? _self.audioChannels : audioChannels // ignore: cast_nullable_to_non_nullable
as int?,audioLanguage: freezed == audioLanguage ? _self.audioLanguage : audioLanguage // ignore: cast_nullable_to_non_nullable
as String?,bitrate: freezed == bitrate ? _self.bitrate : bitrate // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _MediaDetails implements MediaDetails {
  const _MediaDetails({this.width, this.height, this.videoCodec, this.audioCodec, this.audioChannels, this.audioLanguage, this.bitrate});
  factory _MediaDetails.fromJson(Map<String, dynamic> json) => _$MediaDetailsFromJson(json);

/// Width of the picture, in pixels.
@override final  int? width;
/// Height of the picture, in pixels.
@override final  int? height;
/// Codec of the picture (`h264`, `hevc`…).
@override final  String? videoCodec;
/// Codec of the sound (`aac`, `eac3`…).
@override final  String? audioCodec;
/// Number of channels of the sound.
@override final  int? audioChannels;
/// ISO 639 code of the language of the sound, when the file says it.
@override final  String? audioLanguage;
/// Bit rate of the whole file, in kilobits per second.
@override final  int? bitrate;

/// Create a copy of MediaDetails
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MediaDetailsCopyWith<_MediaDetails> get copyWith => __$MediaDetailsCopyWithImpl<_MediaDetails>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MediaDetailsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MediaDetails&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.videoCodec, videoCodec) || other.videoCodec == videoCodec)&&(identical(other.audioCodec, audioCodec) || other.audioCodec == audioCodec)&&(identical(other.audioChannels, audioChannels) || other.audioChannels == audioChannels)&&(identical(other.audioLanguage, audioLanguage) || other.audioLanguage == audioLanguage)&&(identical(other.bitrate, bitrate) || other.bitrate == bitrate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,width,height,videoCodec,audioCodec,audioChannels,audioLanguage,bitrate);
}

@override
String toString() {
    return 'MediaDetails(width: $width, height: $height, videoCodec: $videoCodec, audioCodec: $audioCodec, audioChannels: $audioChannels, audioLanguage: $audioLanguage, bitrate: $bitrate)';
}


}

/// @nodoc
abstract mixin class _$MediaDetailsCopyWith<$Res> implements $MediaDetailsCopyWith<$Res> {
  factory _$MediaDetailsCopyWith(_MediaDetails value, $Res Function(_MediaDetails) _then) = __$MediaDetailsCopyWithImpl;
@override @useResult
$Res call({
 int? width, int? height, String? videoCodec, String? audioCodec, int? audioChannels, String? audioLanguage, int? bitrate
});




}
/// @nodoc
class __$MediaDetailsCopyWithImpl<$Res>
    implements _$MediaDetailsCopyWith<$Res> {
  __$MediaDetailsCopyWithImpl(this._self, this._then);

  final _MediaDetails _self;
  final $Res Function(_MediaDetails) _then;

/// Create a copy of MediaDetails
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? width = freezed,Object? height = freezed,Object? videoCodec = freezed,Object? audioCodec = freezed,Object? audioChannels = freezed,Object? audioLanguage = freezed,Object? bitrate = freezed,}) {
  return _then(_MediaDetails(
width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int?,videoCodec: freezed == videoCodec ? _self.videoCodec : videoCodec // ignore: cast_nullable_to_non_nullable
as String?,audioCodec: freezed == audioCodec ? _self.audioCodec : audioCodec // ignore: cast_nullable_to_non_nullable
as String?,audioChannels: freezed == audioChannels ? _self.audioChannels : audioChannels // ignore: cast_nullable_to_non_nullable
as int?,audioLanguage: freezed == audioLanguage ? _self.audioLanguage : audioLanguage // ignore: cast_nullable_to_non_nullable
as String?,bitrate: freezed == bitrate ? _self.bitrate : bitrate // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$MovieInfo {

/// The provider's stream identifier.
 int get streamId;/// The TMDB identifier, when the provider gives it: it makes the match
/// with the metadata exact (DECISIONS.md, point 6).
 int? get tmdbId;/// The provider's title.
 String? get title;/// The original title.
 String? get originalTitle;/// The summary.
 String? get plot;/// How long it lasts.
 Duration? get duration;/// When it came out.
 DateTime? get releaseDate;/// Who directed it, as the provider writes it.
 String? get director;/// The cast, as the provider writes it.
 String? get cast;/// The names of its genres.
 List<String> get genres;/// The age rating, as the provider writes it.
 String? get certification;/// The poster.
 Uri? get poster;/// A wide picture.
 Uri? get backdrop;/// The file extension (`mkv`, `mp4`…).
 String? get extension;/// The picture and the sound of the file.
 MediaDetails get media;
/// Create a copy of MovieInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MovieInfoCopyWith<MovieInfo> get copyWith => _$MovieInfoCopyWithImpl<MovieInfo>(this as MovieInfo, _$identity);

  /// Serializes this MovieInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MovieInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MovieInfo&&(identical(other.streamId, _this.streamId) || other.streamId == _this.streamId)&&(identical(other.tmdbId, _this.tmdbId) || other.tmdbId == _this.tmdbId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.originalTitle, _this.originalTitle) || other.originalTitle == _this.originalTitle)&&(identical(other.plot, _this.plot) || other.plot == _this.plot)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.releaseDate, _this.releaseDate) || other.releaseDate == _this.releaseDate)&&(identical(other.director, _this.director) || other.director == _this.director)&&(identical(other.cast, _this.cast) || other.cast == _this.cast)&&const DeepCollectionEquality().equals(other.genres, _this.genres)&&(identical(other.certification, _this.certification) || other.certification == _this.certification)&&(identical(other.poster, _this.poster) || other.poster == _this.poster)&&(identical(other.backdrop, _this.backdrop) || other.backdrop == _this.backdrop)&&(identical(other.extension, _this.extension) || other.extension == _this.extension)&&(identical(other.media, _this.media) || other.media == _this.media));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MovieInfo;
  return Object.hash(runtimeType,_this.streamId,_this.tmdbId,_this.title,_this.originalTitle,_this.plot,_this.duration,_this.releaseDate,_this.director,_this.cast,const DeepCollectionEquality().hash(_this.genres),_this.certification,_this.poster,_this.backdrop,_this.extension,_this.media);
}

@override
String toString() {
  final _this = this as MovieInfo;
  return 'MovieInfo(streamId: ${_this.streamId}, tmdbId: ${_this.tmdbId}, title: ${_this.title}, originalTitle: ${_this.originalTitle}, plot: ${_this.plot}, duration: ${_this.duration}, releaseDate: ${_this.releaseDate}, director: ${_this.director}, cast: ${_this.cast}, genres: ${_this.genres}, certification: ${_this.certification}, poster: ${_this.poster}, backdrop: ${_this.backdrop}, extension: ${_this.extension}, media: ${_this.media})';
}


}

/// @nodoc
abstract mixin class $MovieInfoCopyWith<$Res>  {
  factory $MovieInfoCopyWith(MovieInfo value, $Res Function(MovieInfo) _then) = _$MovieInfoCopyWithImpl;
@useResult
$Res call({
 int streamId, int? tmdbId, String? title, String? originalTitle, String? plot, Duration? duration, DateTime? releaseDate, String? director, String? cast, List<String> genres, String? certification, Uri? poster, Uri? backdrop, String? extension, MediaDetails media
});


$MediaDetailsCopyWith<$Res> get media;

}
/// @nodoc
class _$MovieInfoCopyWithImpl<$Res>
    implements $MovieInfoCopyWith<$Res> {
  _$MovieInfoCopyWithImpl(this._self, this._then);

  final MovieInfo _self;
  final $Res Function(MovieInfo) _then;

/// Create a copy of MovieInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? streamId = null,Object? tmdbId = freezed,Object? title = freezed,Object? originalTitle = freezed,Object? plot = freezed,Object? duration = freezed,Object? releaseDate = freezed,Object? director = freezed,Object? cast = freezed,Object? genres = null,Object? certification = freezed,Object? poster = freezed,Object? backdrop = freezed,Object? extension = freezed,Object? media = null,}) {
  return _then(MovieInfo(
streamId: null == streamId ? _self.streamId : streamId // ignore: cast_nullable_to_non_nullable
as int,tmdbId: freezed == tmdbId ? _self.tmdbId : tmdbId // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,originalTitle: freezed == originalTitle ? _self.originalTitle : originalTitle // ignore: cast_nullable_to_non_nullable
as String?,plot: freezed == plot ? _self.plot : plot // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,releaseDate: freezed == releaseDate ? _self.releaseDate : releaseDate // ignore: cast_nullable_to_non_nullable
as DateTime?,director: freezed == director ? _self.director : director // ignore: cast_nullable_to_non_nullable
as String?,cast: freezed == cast ? _self.cast : cast // ignore: cast_nullable_to_non_nullable
as String?,genres: null == genres ? _self.genres : genres // ignore: cast_nullable_to_non_nullable
as List<String>,certification: freezed == certification ? _self.certification : certification // ignore: cast_nullable_to_non_nullable
as String?,poster: freezed == poster ? _self.poster : poster // ignore: cast_nullable_to_non_nullable
as Uri?,backdrop: freezed == backdrop ? _self.backdrop : backdrop // ignore: cast_nullable_to_non_nullable
as Uri?,extension: freezed == extension ? _self.extension : extension // ignore: cast_nullable_to_non_nullable
as String?,media: null == media ? _self.media : media // ignore: cast_nullable_to_non_nullable
as MediaDetails,
  ));
}
/// Create a copy of MovieInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaDetailsCopyWith<$Res> get media {
  
  return $MediaDetailsCopyWith<$Res>(_self.media, (value) {
    return _then(_self.copyWith(media: value));
  });
}
}



/// @nodoc
@JsonSerializable()

class _MovieInfo implements MovieInfo {
  const _MovieInfo({required this.streamId, this.tmdbId, this.title, this.originalTitle, this.plot, this.duration, this.releaseDate, this.director, this.cast,  List<String> genres = const <String>[], this.certification, this.poster, this.backdrop, this.extension, this.media = const MediaDetails()}): _genres = genres;
  factory _MovieInfo.fromJson(Map<String, dynamic> json) => _$MovieInfoFromJson(json);

/// The provider's stream identifier.
@override final  int streamId;
/// The TMDB identifier, when the provider gives it: it makes the match
/// with the metadata exact (DECISIONS.md, point 6).
@override final  int? tmdbId;
/// The provider's title.
@override final  String? title;
/// The original title.
@override final  String? originalTitle;
/// The summary.
@override final  String? plot;
/// How long it lasts.
@override final  Duration? duration;
/// When it came out.
@override final  DateTime? releaseDate;
/// Who directed it, as the provider writes it.
@override final  String? director;
/// The cast, as the provider writes it.
@override final  String? cast;
/// The names of its genres.
 final  List<String> _genres;
/// The names of its genres.
@override@JsonKey() List<String> get genres {
  if (_genres is EqualUnmodifiableListView) return _genres;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_genres);
}

/// The age rating, as the provider writes it.
@override final  String? certification;
/// The poster.
@override final  Uri? poster;
/// A wide picture.
@override final  Uri? backdrop;
/// The file extension (`mkv`, `mp4`…).
@override final  String? extension;
/// The picture and the sound of the file.
@override@JsonKey() final  MediaDetails media;

/// Create a copy of MovieInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MovieInfoCopyWith<_MovieInfo> get copyWith => __$MovieInfoCopyWithImpl<_MovieInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MovieInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MovieInfo&&(identical(other.streamId, streamId) || other.streamId == streamId)&&(identical(other.tmdbId, tmdbId) || other.tmdbId == tmdbId)&&(identical(other.title, title) || other.title == title)&&(identical(other.originalTitle, originalTitle) || other.originalTitle == originalTitle)&&(identical(other.plot, plot) || other.plot == plot)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.releaseDate, releaseDate) || other.releaseDate == releaseDate)&&(identical(other.director, director) || other.director == director)&&(identical(other.cast, cast) || other.cast == cast)&&const DeepCollectionEquality().equals(other.genres, _genres)&&(identical(other.certification, certification) || other.certification == certification)&&(identical(other.poster, poster) || other.poster == poster)&&(identical(other.backdrop, backdrop) || other.backdrop == backdrop)&&(identical(other.extension, extension) || other.extension == extension)&&(identical(other.media, media) || other.media == media));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,streamId,tmdbId,title,originalTitle,plot,duration,releaseDate,director,cast,const DeepCollectionEquality().hash(_genres),certification,poster,backdrop,extension,media);
}

@override
String toString() {
    return 'MovieInfo(streamId: $streamId, tmdbId: $tmdbId, title: $title, originalTitle: $originalTitle, plot: $plot, duration: $duration, releaseDate: $releaseDate, director: $director, cast: $cast, genres: $genres, certification: $certification, poster: $poster, backdrop: $backdrop, extension: $extension, media: $media)';
}


}

/// @nodoc
abstract mixin class _$MovieInfoCopyWith<$Res> implements $MovieInfoCopyWith<$Res> {
  factory _$MovieInfoCopyWith(_MovieInfo value, $Res Function(_MovieInfo) _then) = __$MovieInfoCopyWithImpl;
@override @useResult
$Res call({
 int streamId, int? tmdbId, String? title, String? originalTitle, String? plot, Duration? duration, DateTime? releaseDate, String? director, String? cast, List<String> genres, String? certification, Uri? poster, Uri? backdrop, String? extension, MediaDetails media
});


@override $MediaDetailsCopyWith<$Res> get media;

}
/// @nodoc
class __$MovieInfoCopyWithImpl<$Res>
    implements _$MovieInfoCopyWith<$Res> {
  __$MovieInfoCopyWithImpl(this._self, this._then);

  final _MovieInfo _self;
  final $Res Function(_MovieInfo) _then;

/// Create a copy of MovieInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? streamId = null,Object? tmdbId = freezed,Object? title = freezed,Object? originalTitle = freezed,Object? plot = freezed,Object? duration = freezed,Object? releaseDate = freezed,Object? director = freezed,Object? cast = freezed,Object? genres = null,Object? certification = freezed,Object? poster = freezed,Object? backdrop = freezed,Object? extension = freezed,Object? media = null,}) {
  return _then(_MovieInfo(
streamId: null == streamId ? _self.streamId : streamId // ignore: cast_nullable_to_non_nullable
as int,tmdbId: freezed == tmdbId ? _self.tmdbId : tmdbId // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,originalTitle: freezed == originalTitle ? _self.originalTitle : originalTitle // ignore: cast_nullable_to_non_nullable
as String?,plot: freezed == plot ? _self.plot : plot // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,releaseDate: freezed == releaseDate ? _self.releaseDate : releaseDate // ignore: cast_nullable_to_non_nullable
as DateTime?,director: freezed == director ? _self.director : director // ignore: cast_nullable_to_non_nullable
as String?,cast: freezed == cast ? _self.cast : cast // ignore: cast_nullable_to_non_nullable
as String?,genres: null == genres ? _self._genres : genres // ignore: cast_nullable_to_non_nullable
as List<String>,certification: freezed == certification ? _self.certification : certification // ignore: cast_nullable_to_non_nullable
as String?,poster: freezed == poster ? _self.poster : poster // ignore: cast_nullable_to_non_nullable
as Uri?,backdrop: freezed == backdrop ? _self.backdrop : backdrop // ignore: cast_nullable_to_non_nullable
as Uri?,extension: freezed == extension ? _self.extension : extension // ignore: cast_nullable_to_non_nullable
as String?,media: null == media ? _self.media : media // ignore: cast_nullable_to_non_nullable
as MediaDetails,
  ));
}

/// Create a copy of MovieInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaDetailsCopyWith<$Res> get media {
  
  return $MediaDetailsCopyWith<$Res>(_self.media, (value) {
    return _then(_self.copyWith(media: value));
  });
}
}


/// @nodoc
mixin _$ProviderEpisode {

/// The provider's stream identifier of the episode.
 int get id;/// The number of its season.
 int get season;/// Its number in the season.
 int get number;/// Its title, as the provider writes it.
 String? get title;/// The file extension (`mkv`, `mp4`…).
 String? get extension;/// How long it lasts.
 Duration? get duration;/// Its summary.
 String? get plot;/// A picture of the episode.
 Uri? get picture;/// The TMDB identifier of the episode, when the provider gives it.
 int? get tmdbId;/// When it first aired.
 DateTime? get releaseDate;/// When the provider added it.
 DateTime? get addedAt;/// The picture and the sound of the file.
 MediaDetails get media;
/// Create a copy of ProviderEpisode
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProviderEpisodeCopyWith<ProviderEpisode> get copyWith => _$ProviderEpisodeCopyWithImpl<ProviderEpisode>(this as ProviderEpisode, _$identity);

  /// Serializes this ProviderEpisode to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProviderEpisode;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProviderEpisode&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.season, _this.season) || other.season == _this.season)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.extension, _this.extension) || other.extension == _this.extension)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.plot, _this.plot) || other.plot == _this.plot)&&(identical(other.picture, _this.picture) || other.picture == _this.picture)&&(identical(other.tmdbId, _this.tmdbId) || other.tmdbId == _this.tmdbId)&&(identical(other.releaseDate, _this.releaseDate) || other.releaseDate == _this.releaseDate)&&(identical(other.addedAt, _this.addedAt) || other.addedAt == _this.addedAt)&&(identical(other.media, _this.media) || other.media == _this.media));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProviderEpisode;
  return Object.hash(runtimeType,_this.id,_this.season,_this.number,_this.title,_this.extension,_this.duration,_this.plot,_this.picture,_this.tmdbId,_this.releaseDate,_this.addedAt,_this.media);
}

@override
String toString() {
  final _this = this as ProviderEpisode;
  return 'ProviderEpisode(id: ${_this.id}, season: ${_this.season}, number: ${_this.number}, title: ${_this.title}, extension: ${_this.extension}, duration: ${_this.duration}, plot: ${_this.plot}, picture: ${_this.picture}, tmdbId: ${_this.tmdbId}, releaseDate: ${_this.releaseDate}, addedAt: ${_this.addedAt}, media: ${_this.media})';
}


}

/// @nodoc
abstract mixin class $ProviderEpisodeCopyWith<$Res>  {
  factory $ProviderEpisodeCopyWith(ProviderEpisode value, $Res Function(ProviderEpisode) _then) = _$ProviderEpisodeCopyWithImpl;
@useResult
$Res call({
 int id, int season, int number, String? title, String? extension, Duration? duration, String? plot, Uri? picture, int? tmdbId, DateTime? releaseDate, DateTime? addedAt, MediaDetails media
});


$MediaDetailsCopyWith<$Res> get media;

}
/// @nodoc
class _$ProviderEpisodeCopyWithImpl<$Res>
    implements $ProviderEpisodeCopyWith<$Res> {
  _$ProviderEpisodeCopyWithImpl(this._self, this._then);

  final ProviderEpisode _self;
  final $Res Function(ProviderEpisode) _then;

/// Create a copy of ProviderEpisode
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? season = null,Object? number = null,Object? title = freezed,Object? extension = freezed,Object? duration = freezed,Object? plot = freezed,Object? picture = freezed,Object? tmdbId = freezed,Object? releaseDate = freezed,Object? addedAt = freezed,Object? media = null,}) {
  return _then(ProviderEpisode(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,extension: freezed == extension ? _self.extension : extension // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,plot: freezed == plot ? _self.plot : plot // ignore: cast_nullable_to_non_nullable
as String?,picture: freezed == picture ? _self.picture : picture // ignore: cast_nullable_to_non_nullable
as Uri?,tmdbId: freezed == tmdbId ? _self.tmdbId : tmdbId // ignore: cast_nullable_to_non_nullable
as int?,releaseDate: freezed == releaseDate ? _self.releaseDate : releaseDate // ignore: cast_nullable_to_non_nullable
as DateTime?,addedAt: freezed == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,media: null == media ? _self.media : media // ignore: cast_nullable_to_non_nullable
as MediaDetails,
  ));
}
/// Create a copy of ProviderEpisode
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaDetailsCopyWith<$Res> get media {
  
  return $MediaDetailsCopyWith<$Res>(_self.media, (value) {
    return _then(_self.copyWith(media: value));
  });
}
}



/// @nodoc
@JsonSerializable()

class _ProviderEpisode implements ProviderEpisode {
  const _ProviderEpisode({required this.id, required this.season, required this.number, this.title, this.extension, this.duration, this.plot, this.picture, this.tmdbId, this.releaseDate, this.addedAt, this.media = const MediaDetails()});
  factory _ProviderEpisode.fromJson(Map<String, dynamic> json) => _$ProviderEpisodeFromJson(json);

/// The provider's stream identifier of the episode.
@override final  int id;
/// The number of its season.
@override final  int season;
/// Its number in the season.
@override final  int number;
/// Its title, as the provider writes it.
@override final  String? title;
/// The file extension (`mkv`, `mp4`…).
@override final  String? extension;
/// How long it lasts.
@override final  Duration? duration;
/// Its summary.
@override final  String? plot;
/// A picture of the episode.
@override final  Uri? picture;
/// The TMDB identifier of the episode, when the provider gives it.
@override final  int? tmdbId;
/// When it first aired.
@override final  DateTime? releaseDate;
/// When the provider added it.
@override final  DateTime? addedAt;
/// The picture and the sound of the file.
@override@JsonKey() final  MediaDetails media;

/// Create a copy of ProviderEpisode
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProviderEpisodeCopyWith<_ProviderEpisode> get copyWith => __$ProviderEpisodeCopyWithImpl<_ProviderEpisode>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProviderEpisodeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProviderEpisode&&(identical(other.id, id) || other.id == id)&&(identical(other.season, season) || other.season == season)&&(identical(other.number, number) || other.number == number)&&(identical(other.title, title) || other.title == title)&&(identical(other.extension, extension) || other.extension == extension)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.plot, plot) || other.plot == plot)&&(identical(other.picture, picture) || other.picture == picture)&&(identical(other.tmdbId, tmdbId) || other.tmdbId == tmdbId)&&(identical(other.releaseDate, releaseDate) || other.releaseDate == releaseDate)&&(identical(other.addedAt, addedAt) || other.addedAt == addedAt)&&(identical(other.media, media) || other.media == media));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,season,number,title,extension,duration,plot,picture,tmdbId,releaseDate,addedAt,media);
}

@override
String toString() {
    return 'ProviderEpisode(id: $id, season: $season, number: $number, title: $title, extension: $extension, duration: $duration, plot: $plot, picture: $picture, tmdbId: $tmdbId, releaseDate: $releaseDate, addedAt: $addedAt, media: $media)';
}


}

/// @nodoc
abstract mixin class _$ProviderEpisodeCopyWith<$Res> implements $ProviderEpisodeCopyWith<$Res> {
  factory _$ProviderEpisodeCopyWith(_ProviderEpisode value, $Res Function(_ProviderEpisode) _then) = __$ProviderEpisodeCopyWithImpl;
@override @useResult
$Res call({
 int id, int season, int number, String? title, String? extension, Duration? duration, String? plot, Uri? picture, int? tmdbId, DateTime? releaseDate, DateTime? addedAt, MediaDetails media
});


@override $MediaDetailsCopyWith<$Res> get media;

}
/// @nodoc
class __$ProviderEpisodeCopyWithImpl<$Res>
    implements _$ProviderEpisodeCopyWith<$Res> {
  __$ProviderEpisodeCopyWithImpl(this._self, this._then);

  final _ProviderEpisode _self;
  final $Res Function(_ProviderEpisode) _then;

/// Create a copy of ProviderEpisode
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? season = null,Object? number = null,Object? title = freezed,Object? extension = freezed,Object? duration = freezed,Object? plot = freezed,Object? picture = freezed,Object? tmdbId = freezed,Object? releaseDate = freezed,Object? addedAt = freezed,Object? media = null,}) {
  return _then(_ProviderEpisode(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,extension: freezed == extension ? _self.extension : extension // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,plot: freezed == plot ? _self.plot : plot // ignore: cast_nullable_to_non_nullable
as String?,picture: freezed == picture ? _self.picture : picture // ignore: cast_nullable_to_non_nullable
as Uri?,tmdbId: freezed == tmdbId ? _self.tmdbId : tmdbId // ignore: cast_nullable_to_non_nullable
as int?,releaseDate: freezed == releaseDate ? _self.releaseDate : releaseDate // ignore: cast_nullable_to_non_nullable
as DateTime?,addedAt: freezed == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,media: null == media ? _self.media : media // ignore: cast_nullable_to_non_nullable
as MediaDetails,
  ));
}

/// Create a copy of ProviderEpisode
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaDetailsCopyWith<$Res> get media {
  
  return $MediaDetailsCopyWith<$Res>(_self.media, (value) {
    return _then(_self.copyWith(media: value));
  });
}
}


/// @nodoc
mixin _$ProviderSeason {

/// Its number.
 int get number;/// Its name, as the provider writes it.
 String? get name;/// Its summary.
 String? get overview;/// Its poster.
 Uri? get poster;/// When it first aired.
 DateTime? get airDate;
/// Create a copy of ProviderSeason
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProviderSeasonCopyWith<ProviderSeason> get copyWith => _$ProviderSeasonCopyWithImpl<ProviderSeason>(this as ProviderSeason, _$identity);

  /// Serializes this ProviderSeason to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProviderSeason;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProviderSeason&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.overview, _this.overview) || other.overview == _this.overview)&&(identical(other.poster, _this.poster) || other.poster == _this.poster)&&(identical(other.airDate, _this.airDate) || other.airDate == _this.airDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProviderSeason;
  return Object.hash(runtimeType,_this.number,_this.name,_this.overview,_this.poster,_this.airDate);
}

@override
String toString() {
  final _this = this as ProviderSeason;
  return 'ProviderSeason(number: ${_this.number}, name: ${_this.name}, overview: ${_this.overview}, poster: ${_this.poster}, airDate: ${_this.airDate})';
}


}

/// @nodoc
abstract mixin class $ProviderSeasonCopyWith<$Res>  {
  factory $ProviderSeasonCopyWith(ProviderSeason value, $Res Function(ProviderSeason) _then) = _$ProviderSeasonCopyWithImpl;
@useResult
$Res call({
 int number, String? name, String? overview, Uri? poster, DateTime? airDate
});




}
/// @nodoc
class _$ProviderSeasonCopyWithImpl<$Res>
    implements $ProviderSeasonCopyWith<$Res> {
  _$ProviderSeasonCopyWithImpl(this._self, this._then);

  final ProviderSeason _self;
  final $Res Function(ProviderSeason) _then;

/// Create a copy of ProviderSeason
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? number = null,Object? name = freezed,Object? overview = freezed,Object? poster = freezed,Object? airDate = freezed,}) {
  return _then(ProviderSeason(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,overview: freezed == overview ? _self.overview : overview // ignore: cast_nullable_to_non_nullable
as String?,poster: freezed == poster ? _self.poster : poster // ignore: cast_nullable_to_non_nullable
as Uri?,airDate: freezed == airDate ? _self.airDate : airDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _ProviderSeason implements ProviderSeason {
  const _ProviderSeason({required this.number, this.name, this.overview, this.poster, this.airDate});
  factory _ProviderSeason.fromJson(Map<String, dynamic> json) => _$ProviderSeasonFromJson(json);

/// Its number.
@override final  int number;
/// Its name, as the provider writes it.
@override final  String? name;
/// Its summary.
@override final  String? overview;
/// Its poster.
@override final  Uri? poster;
/// When it first aired.
@override final  DateTime? airDate;

/// Create a copy of ProviderSeason
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProviderSeasonCopyWith<_ProviderSeason> get copyWith => __$ProviderSeasonCopyWithImpl<_ProviderSeason>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProviderSeasonToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProviderSeason&&(identical(other.number, number) || other.number == number)&&(identical(other.name, name) || other.name == name)&&(identical(other.overview, overview) || other.overview == overview)&&(identical(other.poster, poster) || other.poster == poster)&&(identical(other.airDate, airDate) || other.airDate == airDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,number,name,overview,poster,airDate);
}

@override
String toString() {
    return 'ProviderSeason(number: $number, name: $name, overview: $overview, poster: $poster, airDate: $airDate)';
}


}

/// @nodoc
abstract mixin class _$ProviderSeasonCopyWith<$Res> implements $ProviderSeasonCopyWith<$Res> {
  factory _$ProviderSeasonCopyWith(_ProviderSeason value, $Res Function(_ProviderSeason) _then) = __$ProviderSeasonCopyWithImpl;
@override @useResult
$Res call({
 int number, String? name, String? overview, Uri? poster, DateTime? airDate
});




}
/// @nodoc
class __$ProviderSeasonCopyWithImpl<$Res>
    implements _$ProviderSeasonCopyWith<$Res> {
  __$ProviderSeasonCopyWithImpl(this._self, this._then);

  final _ProviderSeason _self;
  final $Res Function(_ProviderSeason) _then;

/// Create a copy of ProviderSeason
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? number = null,Object? name = freezed,Object? overview = freezed,Object? poster = freezed,Object? airDate = freezed,}) {
  return _then(_ProviderSeason(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,overview: freezed == overview ? _self.overview : overview // ignore: cast_nullable_to_non_nullable
as String?,poster: freezed == poster ? _self.poster : poster // ignore: cast_nullable_to_non_nullable
as Uri?,airDate: freezed == airDate ? _self.airDate : airDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$SeriesInfo {

/// The provider's series identifier.
 int get seriesId;/// The provider's title.
 String? get title;/// The summary.
 String? get plot;/// The cast, as the provider writes it.
 String? get cast;/// Who created it, as the provider writes it.
 String? get director;/// The names of its genres.
 List<String> get genres;/// When it first aired.
 DateTime? get releaseDate;/// The poster.
 Uri? get poster;/// A wide picture.
 Uri? get backdrop;/// The usual length of an episode.
 Duration? get episodeRuntime;/// The seasons the provider describes. Some providers describe none:
/// the episodes still tell which seasons there are.
 List<ProviderSeason> get seasons;/// Every episode, by season then by number.
 List<ProviderEpisode> get episodes;
/// Create a copy of SeriesInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeriesInfoCopyWith<SeriesInfo> get copyWith => _$SeriesInfoCopyWithImpl<SeriesInfo>(this as SeriesInfo, _$identity);

  /// Serializes this SeriesInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SeriesInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SeriesInfo&&(identical(other.seriesId, _this.seriesId) || other.seriesId == _this.seriesId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.plot, _this.plot) || other.plot == _this.plot)&&(identical(other.cast, _this.cast) || other.cast == _this.cast)&&(identical(other.director, _this.director) || other.director == _this.director)&&const DeepCollectionEquality().equals(other.genres, _this.genres)&&(identical(other.releaseDate, _this.releaseDate) || other.releaseDate == _this.releaseDate)&&(identical(other.poster, _this.poster) || other.poster == _this.poster)&&(identical(other.backdrop, _this.backdrop) || other.backdrop == _this.backdrop)&&(identical(other.episodeRuntime, _this.episodeRuntime) || other.episodeRuntime == _this.episodeRuntime)&&const DeepCollectionEquality().equals(other.seasons, _this.seasons)&&const DeepCollectionEquality().equals(other.episodes, _this.episodes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SeriesInfo;
  return Object.hash(runtimeType,_this.seriesId,_this.title,_this.plot,_this.cast,_this.director,const DeepCollectionEquality().hash(_this.genres),_this.releaseDate,_this.poster,_this.backdrop,_this.episodeRuntime,const DeepCollectionEquality().hash(_this.seasons),const DeepCollectionEquality().hash(_this.episodes));
}

@override
String toString() {
  final _this = this as SeriesInfo;
  return 'SeriesInfo(seriesId: ${_this.seriesId}, title: ${_this.title}, plot: ${_this.plot}, cast: ${_this.cast}, director: ${_this.director}, genres: ${_this.genres}, releaseDate: ${_this.releaseDate}, poster: ${_this.poster}, backdrop: ${_this.backdrop}, episodeRuntime: ${_this.episodeRuntime}, seasons: ${_this.seasons}, episodes: ${_this.episodes})';
}


}

/// @nodoc
abstract mixin class $SeriesInfoCopyWith<$Res>  {
  factory $SeriesInfoCopyWith(SeriesInfo value, $Res Function(SeriesInfo) _then) = _$SeriesInfoCopyWithImpl;
@useResult
$Res call({
 int seriesId, String? title, String? plot, String? cast, String? director, List<String> genres, DateTime? releaseDate, Uri? poster, Uri? backdrop, Duration? episodeRuntime, List<ProviderSeason> seasons, List<ProviderEpisode> episodes
});




}
/// @nodoc
class _$SeriesInfoCopyWithImpl<$Res>
    implements $SeriesInfoCopyWith<$Res> {
  _$SeriesInfoCopyWithImpl(this._self, this._then);

  final SeriesInfo _self;
  final $Res Function(SeriesInfo) _then;

/// Create a copy of SeriesInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? seriesId = null,Object? title = freezed,Object? plot = freezed,Object? cast = freezed,Object? director = freezed,Object? genres = null,Object? releaseDate = freezed,Object? poster = freezed,Object? backdrop = freezed,Object? episodeRuntime = freezed,Object? seasons = null,Object? episodes = null,}) {
  return _then(SeriesInfo(
seriesId: null == seriesId ? _self.seriesId : seriesId // ignore: cast_nullable_to_non_nullable
as int,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,plot: freezed == plot ? _self.plot : plot // ignore: cast_nullable_to_non_nullable
as String?,cast: freezed == cast ? _self.cast : cast // ignore: cast_nullable_to_non_nullable
as String?,director: freezed == director ? _self.director : director // ignore: cast_nullable_to_non_nullable
as String?,genres: null == genres ? _self.genres : genres // ignore: cast_nullable_to_non_nullable
as List<String>,releaseDate: freezed == releaseDate ? _self.releaseDate : releaseDate // ignore: cast_nullable_to_non_nullable
as DateTime?,poster: freezed == poster ? _self.poster : poster // ignore: cast_nullable_to_non_nullable
as Uri?,backdrop: freezed == backdrop ? _self.backdrop : backdrop // ignore: cast_nullable_to_non_nullable
as Uri?,episodeRuntime: freezed == episodeRuntime ? _self.episodeRuntime : episodeRuntime // ignore: cast_nullable_to_non_nullable
as Duration?,seasons: null == seasons ? _self.seasons : seasons // ignore: cast_nullable_to_non_nullable
as List<ProviderSeason>,episodes: null == episodes ? _self.episodes : episodes // ignore: cast_nullable_to_non_nullable
as List<ProviderEpisode>,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _SeriesInfo implements SeriesInfo {
  const _SeriesInfo({required this.seriesId, this.title, this.plot, this.cast, this.director,  List<String> genres = const <String>[], this.releaseDate, this.poster, this.backdrop, this.episodeRuntime,  List<ProviderSeason> seasons = const <ProviderSeason>[],  List<ProviderEpisode> episodes = const <ProviderEpisode>[]}): _genres = genres,_seasons = seasons,_episodes = episodes;
  factory _SeriesInfo.fromJson(Map<String, dynamic> json) => _$SeriesInfoFromJson(json);

/// The provider's series identifier.
@override final  int seriesId;
/// The provider's title.
@override final  String? title;
/// The summary.
@override final  String? plot;
/// The cast, as the provider writes it.
@override final  String? cast;
/// Who created it, as the provider writes it.
@override final  String? director;
/// The names of its genres.
 final  List<String> _genres;
/// The names of its genres.
@override@JsonKey() List<String> get genres {
  if (_genres is EqualUnmodifiableListView) return _genres;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_genres);
}

/// When it first aired.
@override final  DateTime? releaseDate;
/// The poster.
@override final  Uri? poster;
/// A wide picture.
@override final  Uri? backdrop;
/// The usual length of an episode.
@override final  Duration? episodeRuntime;
/// The seasons the provider describes. Some providers describe none:
/// the episodes still tell which seasons there are.
 final  List<ProviderSeason> _seasons;
/// The seasons the provider describes. Some providers describe none:
/// the episodes still tell which seasons there are.
@override@JsonKey() List<ProviderSeason> get seasons {
  if (_seasons is EqualUnmodifiableListView) return _seasons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_seasons);
}

/// Every episode, by season then by number.
 final  List<ProviderEpisode> _episodes;
/// Every episode, by season then by number.
@override@JsonKey() List<ProviderEpisode> get episodes {
  if (_episodes is EqualUnmodifiableListView) return _episodes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_episodes);
}


/// Create a copy of SeriesInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeriesInfoCopyWith<_SeriesInfo> get copyWith => __$SeriesInfoCopyWithImpl<_SeriesInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SeriesInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SeriesInfo&&(identical(other.seriesId, seriesId) || other.seriesId == seriesId)&&(identical(other.title, title) || other.title == title)&&(identical(other.plot, plot) || other.plot == plot)&&(identical(other.cast, cast) || other.cast == cast)&&(identical(other.director, director) || other.director == director)&&const DeepCollectionEquality().equals(other.genres, _genres)&&(identical(other.releaseDate, releaseDate) || other.releaseDate == releaseDate)&&(identical(other.poster, poster) || other.poster == poster)&&(identical(other.backdrop, backdrop) || other.backdrop == backdrop)&&(identical(other.episodeRuntime, episodeRuntime) || other.episodeRuntime == episodeRuntime)&&const DeepCollectionEquality().equals(other.seasons, _seasons)&&const DeepCollectionEquality().equals(other.episodes, _episodes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,seriesId,title,plot,cast,director,const DeepCollectionEquality().hash(_genres),releaseDate,poster,backdrop,episodeRuntime,const DeepCollectionEquality().hash(_seasons),const DeepCollectionEquality().hash(_episodes));
}

@override
String toString() {
    return 'SeriesInfo(seriesId: $seriesId, title: $title, plot: $plot, cast: $cast, director: $director, genres: $genres, releaseDate: $releaseDate, poster: $poster, backdrop: $backdrop, episodeRuntime: $episodeRuntime, seasons: $seasons, episodes: $episodes)';
}


}

/// @nodoc
abstract mixin class _$SeriesInfoCopyWith<$Res> implements $SeriesInfoCopyWith<$Res> {
  factory _$SeriesInfoCopyWith(_SeriesInfo value, $Res Function(_SeriesInfo) _then) = __$SeriesInfoCopyWithImpl;
@override @useResult
$Res call({
 int seriesId, String? title, String? plot, String? cast, String? director, List<String> genres, DateTime? releaseDate, Uri? poster, Uri? backdrop, Duration? episodeRuntime, List<ProviderSeason> seasons, List<ProviderEpisode> episodes
});




}
/// @nodoc
class __$SeriesInfoCopyWithImpl<$Res>
    implements _$SeriesInfoCopyWith<$Res> {
  __$SeriesInfoCopyWithImpl(this._self, this._then);

  final _SeriesInfo _self;
  final $Res Function(_SeriesInfo) _then;

/// Create a copy of SeriesInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? seriesId = null,Object? title = freezed,Object? plot = freezed,Object? cast = freezed,Object? director = freezed,Object? genres = null,Object? releaseDate = freezed,Object? poster = freezed,Object? backdrop = freezed,Object? episodeRuntime = freezed,Object? seasons = null,Object? episodes = null,}) {
  return _then(_SeriesInfo(
seriesId: null == seriesId ? _self.seriesId : seriesId // ignore: cast_nullable_to_non_nullable
as int,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,plot: freezed == plot ? _self.plot : plot // ignore: cast_nullable_to_non_nullable
as String?,cast: freezed == cast ? _self.cast : cast // ignore: cast_nullable_to_non_nullable
as String?,director: freezed == director ? _self.director : director // ignore: cast_nullable_to_non_nullable
as String?,genres: null == genres ? _self._genres : genres // ignore: cast_nullable_to_non_nullable
as List<String>,releaseDate: freezed == releaseDate ? _self.releaseDate : releaseDate // ignore: cast_nullable_to_non_nullable
as DateTime?,poster: freezed == poster ? _self.poster : poster // ignore: cast_nullable_to_non_nullable
as Uri?,backdrop: freezed == backdrop ? _self.backdrop : backdrop // ignore: cast_nullable_to_non_nullable
as Uri?,episodeRuntime: freezed == episodeRuntime ? _self.episodeRuntime : episodeRuntime // ignore: cast_nullable_to_non_nullable
as Duration?,seasons: null == seasons ? _self._seasons : seasons // ignore: cast_nullable_to_non_nullable
as List<ProviderSeason>,episodes: null == episodes ? _self._episodes : episodes // ignore: cast_nullable_to_non_nullable
as List<ProviderEpisode>,
  ));
}


}

// dart format on

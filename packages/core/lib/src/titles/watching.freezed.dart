// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'watching.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CatalogTitle {

/// The work, with its versions.
 Work get work;/// What the metadata source says of it, if it has been matched.
 TitleSummary? get metadata;/// Its rating on IMDb, if it is known.
 ImdbRating? get imdb;
/// Create a copy of CatalogTitle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogTitleCopyWith<CatalogTitle> get copyWith => _$CatalogTitleCopyWithImpl<CatalogTitle>(this as CatalogTitle, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CatalogTitle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogTitle&&(identical(other.work, _this.work) || other.work == _this.work)&&(identical(other.metadata, _this.metadata) || other.metadata == _this.metadata)&&(identical(other.imdb, _this.imdb) || other.imdb == _this.imdb));
}


@override
int get hashCode {
  final _this = this as CatalogTitle;
  return Object.hash(runtimeType,_this.work,_this.metadata,_this.imdb);
}

@override
String toString() {
  final _this = this as CatalogTitle;
  return 'CatalogTitle(work: ${_this.work}, metadata: ${_this.metadata}, imdb: ${_this.imdb})';
}


}

/// @nodoc
abstract mixin class $CatalogTitleCopyWith<$Res>  {
  factory $CatalogTitleCopyWith(CatalogTitle value, $Res Function(CatalogTitle) _then) = _$CatalogTitleCopyWithImpl;
@useResult
$Res call({
 Work work, TitleSummary? metadata, ImdbRating? imdb
});


$WorkCopyWith<$Res> get work;$TitleSummaryCopyWith<$Res>? get metadata;$ImdbRatingCopyWith<$Res>? get imdb;

}
/// @nodoc
class _$CatalogTitleCopyWithImpl<$Res>
    implements $CatalogTitleCopyWith<$Res> {
  _$CatalogTitleCopyWithImpl(this._self, this._then);

  final CatalogTitle _self;
  final $Res Function(CatalogTitle) _then;

/// Create a copy of CatalogTitle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? work = null,Object? metadata = freezed,Object? imdb = freezed,}) {
  return _then(CatalogTitle(
work: null == work ? _self.work : work // ignore: cast_nullable_to_non_nullable
as Work,metadata: freezed == metadata ? _self.metadata : metadata // ignore: cast_nullable_to_non_nullable
as TitleSummary?,imdb: freezed == imdb ? _self.imdb : imdb // ignore: cast_nullable_to_non_nullable
as ImdbRating?,
  ));
}
/// Create a copy of CatalogTitle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorkCopyWith<$Res> get work {
  
  return $WorkCopyWith<$Res>(_self.work, (value) {
    return _then(_self.copyWith(work: value));
  });
}/// Create a copy of CatalogTitle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TitleSummaryCopyWith<$Res>? get metadata {
    if (_self.metadata == null) {
    return null;
  }

  return $TitleSummaryCopyWith<$Res>(_self.metadata!, (value) {
    return _then(_self.copyWith(metadata: value));
  });
}/// Create a copy of CatalogTitle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImdbRatingCopyWith<$Res>? get imdb {
    if (_self.imdb == null) {
    return null;
  }

  return $ImdbRatingCopyWith<$Res>(_self.imdb!, (value) {
    return _then(_self.copyWith(imdb: value));
  });
}
}



/// @nodoc


class _CatalogTitle implements CatalogTitle {
  const _CatalogTitle({required this.work, this.metadata, this.imdb});
  

/// The work, with its versions.
@override final  Work work;
/// What the metadata source says of it, if it has been matched.
@override final  TitleSummary? metadata;
/// Its rating on IMDb, if it is known.
@override final  ImdbRating? imdb;

/// Create a copy of CatalogTitle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogTitleCopyWith<_CatalogTitle> get copyWith => __$CatalogTitleCopyWithImpl<_CatalogTitle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogTitle&&(identical(other.work, work) || other.work == work)&&(identical(other.metadata, metadata) || other.metadata == metadata)&&(identical(other.imdb, imdb) || other.imdb == imdb));
}


@override
int get hashCode {
    return Object.hash(runtimeType,work,metadata,imdb);
}

@override
String toString() {
    return 'CatalogTitle(work: $work, metadata: $metadata, imdb: $imdb)';
}


}

/// @nodoc
abstract mixin class _$CatalogTitleCopyWith<$Res> implements $CatalogTitleCopyWith<$Res> {
  factory _$CatalogTitleCopyWith(_CatalogTitle value, $Res Function(_CatalogTitle) _then) = __$CatalogTitleCopyWithImpl;
@override @useResult
$Res call({
 Work work, TitleSummary? metadata, ImdbRating? imdb
});


@override $WorkCopyWith<$Res> get work;@override $TitleSummaryCopyWith<$Res>? get metadata;@override $ImdbRatingCopyWith<$Res>? get imdb;

}
/// @nodoc
class __$CatalogTitleCopyWithImpl<$Res>
    implements _$CatalogTitleCopyWith<$Res> {
  __$CatalogTitleCopyWithImpl(this._self, this._then);

  final _CatalogTitle _self;
  final $Res Function(_CatalogTitle) _then;

/// Create a copy of CatalogTitle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? work = null,Object? metadata = freezed,Object? imdb = freezed,}) {
  return _then(_CatalogTitle(
work: null == work ? _self.work : work // ignore: cast_nullable_to_non_nullable
as Work,metadata: freezed == metadata ? _self.metadata : metadata // ignore: cast_nullable_to_non_nullable
as TitleSummary?,imdb: freezed == imdb ? _self.imdb : imdb // ignore: cast_nullable_to_non_nullable
as ImdbRating?,
  ));
}

/// Create a copy of CatalogTitle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorkCopyWith<$Res> get work {
  
  return $WorkCopyWith<$Res>(_self.work, (value) {
    return _then(_self.copyWith(work: value));
  });
}/// Create a copy of CatalogTitle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TitleSummaryCopyWith<$Res>? get metadata {
    if (_self.metadata == null) {
    return null;
  }

  return $TitleSummaryCopyWith<$Res>(_self.metadata!, (value) {
    return _then(_self.copyWith(metadata: value));
  });
}/// Create a copy of CatalogTitle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImdbRatingCopyWith<$Res>? get imdb {
    if (_self.imdb == null) {
    return null;
  }

  return $ImdbRatingCopyWith<$Res>(_self.imdb!, (value) {
    return _then(_self.copyWith(imdb: value));
  });
}
}

/// @nodoc
mixin _$WatchKey {

/// [CatalogKind.movie] or [CatalogKind.series].
 CatalogKind get kind;/// The work.
 WorkKey get work;/// The season of an episode; 0 for a movie.
 int get season;/// The number of an episode in its season; 0 for a movie.
 int get episode;
/// Create a copy of WatchKey
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WatchKeyCopyWith<WatchKey> get copyWith => _$WatchKeyCopyWithImpl<WatchKey>(this as WatchKey, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WatchKey;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WatchKey&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.work, _this.work) || other.work == _this.work)&&(identical(other.season, _this.season) || other.season == _this.season)&&(identical(other.episode, _this.episode) || other.episode == _this.episode));
}


@override
int get hashCode {
  final _this = this as WatchKey;
  return Object.hash(runtimeType,_this.kind,_this.work,_this.season,_this.episode);
}

@override
String toString() {
  final _this = this as WatchKey;
  return 'WatchKey(kind: ${_this.kind}, work: ${_this.work}, season: ${_this.season}, episode: ${_this.episode})';
}


}

/// @nodoc
abstract mixin class $WatchKeyCopyWith<$Res>  {
  factory $WatchKeyCopyWith(WatchKey value, $Res Function(WatchKey) _then) = _$WatchKeyCopyWithImpl;
@useResult
$Res call({
 CatalogKind kind, WorkKey work, int season, int episode
});




}
/// @nodoc
class _$WatchKeyCopyWithImpl<$Res>
    implements $WatchKeyCopyWith<$Res> {
  _$WatchKeyCopyWithImpl(this._self, this._then);

  final WatchKey _self;
  final $Res Function(WatchKey) _then;

/// Create a copy of WatchKey
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? work = null,Object? season = null,Object? episode = null,}) {
  return _then(WatchKey(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CatalogKind,work: null == work ? _self.work : work // ignore: cast_nullable_to_non_nullable
as WorkKey,season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as int,episode: null == episode ? _self.episode : episode // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc


class _WatchKey implements WatchKey {
  const _WatchKey({required this.kind, required this.work, this.season = 0, this.episode = 0});
  

/// [CatalogKind.movie] or [CatalogKind.series].
@override final  CatalogKind kind;
/// The work.
@override final  WorkKey work;
/// The season of an episode; 0 for a movie.
@override@JsonKey() final  int season;
/// The number of an episode in its season; 0 for a movie.
@override@JsonKey() final  int episode;

/// Create a copy of WatchKey
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WatchKeyCopyWith<_WatchKey> get copyWith => __$WatchKeyCopyWithImpl<_WatchKey>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WatchKey&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.work, work) || other.work == work)&&(identical(other.season, season) || other.season == season)&&(identical(other.episode, episode) || other.episode == episode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,work,season,episode);
}

@override
String toString() {
    return 'WatchKey(kind: $kind, work: $work, season: $season, episode: $episode)';
}


}

/// @nodoc
abstract mixin class _$WatchKeyCopyWith<$Res> implements $WatchKeyCopyWith<$Res> {
  factory _$WatchKeyCopyWith(_WatchKey value, $Res Function(_WatchKey) _then) = __$WatchKeyCopyWithImpl;
@override @useResult
$Res call({
 CatalogKind kind, WorkKey work, int season, int episode
});




}
/// @nodoc
class __$WatchKeyCopyWithImpl<$Res>
    implements _$WatchKeyCopyWith<$Res> {
  __$WatchKeyCopyWithImpl(this._self, this._then);

  final _WatchKey _self;
  final $Res Function(_WatchKey) _then;

/// Create a copy of WatchKey
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? work = null,Object? season = null,Object? episode = null,}) {
  return _then(_WatchKey(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CatalogKind,work: null == work ? _self.work : work // ignore: cast_nullable_to_non_nullable
as WorkKey,season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as int,episode: null == episode ? _self.episode : episode // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$WatchProgress {

/// What was watched.
 WatchKey get key;/// Where the playback stopped.
 Duration get position;/// How long the video lasts; zero when it is not known.
 Duration get duration;/// Whether it has been watched to the end, or marked as watched.
 bool get finished;/// When it was last watched or marked.
 DateTime get modifiedAt;
/// Create a copy of WatchProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WatchProgressCopyWith<WatchProgress> get copyWith => _$WatchProgressCopyWithImpl<WatchProgress>(this as WatchProgress, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WatchProgress;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WatchProgress&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.finished, _this.finished) || other.finished == _this.finished)&&(identical(other.modifiedAt, _this.modifiedAt) || other.modifiedAt == _this.modifiedAt));
}


@override
int get hashCode {
  final _this = this as WatchProgress;
  return Object.hash(runtimeType,_this.key,_this.position,_this.duration,_this.finished,_this.modifiedAt);
}

@override
String toString() {
  final _this = this as WatchProgress;
  return 'WatchProgress(key: ${_this.key}, position: ${_this.position}, duration: ${_this.duration}, finished: ${_this.finished}, modifiedAt: ${_this.modifiedAt})';
}


}

/// @nodoc
abstract mixin class $WatchProgressCopyWith<$Res>  {
  factory $WatchProgressCopyWith(WatchProgress value, $Res Function(WatchProgress) _then) = _$WatchProgressCopyWithImpl;
@useResult
$Res call({
 WatchKey key, Duration position, Duration duration, bool finished, DateTime modifiedAt
});


$WatchKeyCopyWith<$Res> get key;

}
/// @nodoc
class _$WatchProgressCopyWithImpl<$Res>
    implements $WatchProgressCopyWith<$Res> {
  _$WatchProgressCopyWithImpl(this._self, this._then);

  final WatchProgress _self;
  final $Res Function(WatchProgress) _then;

/// Create a copy of WatchProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? position = null,Object? duration = null,Object? finished = null,Object? modifiedAt = null,}) {
  return _then(WatchProgress(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as WatchKey,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Duration,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration,finished: null == finished ? _self.finished : finished // ignore: cast_nullable_to_non_nullable
as bool,modifiedAt: null == modifiedAt ? _self.modifiedAt : modifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of WatchProgress
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WatchKeyCopyWith<$Res> get key {
  
  return $WatchKeyCopyWith<$Res>(_self.key, (value) {
    return _then(_self.copyWith(key: value));
  });
}
}



/// @nodoc


class _WatchProgress implements WatchProgress {
  const _WatchProgress({required this.key, required this.position, required this.duration, required this.finished, required this.modifiedAt});
  

/// What was watched.
@override final  WatchKey key;
/// Where the playback stopped.
@override final  Duration position;
/// How long the video lasts; zero when it is not known.
@override final  Duration duration;
/// Whether it has been watched to the end, or marked as watched.
@override final  bool finished;
/// When it was last watched or marked.
@override final  DateTime modifiedAt;

/// Create a copy of WatchProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WatchProgressCopyWith<_WatchProgress> get copyWith => __$WatchProgressCopyWithImpl<_WatchProgress>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WatchProgress&&(identical(other.key, key) || other.key == key)&&(identical(other.position, position) || other.position == position)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.finished, finished) || other.finished == finished)&&(identical(other.modifiedAt, modifiedAt) || other.modifiedAt == modifiedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,key,position,duration,finished,modifiedAt);
}

@override
String toString() {
    return 'WatchProgress(key: $key, position: $position, duration: $duration, finished: $finished, modifiedAt: $modifiedAt)';
}


}

/// @nodoc
abstract mixin class _$WatchProgressCopyWith<$Res> implements $WatchProgressCopyWith<$Res> {
  factory _$WatchProgressCopyWith(_WatchProgress value, $Res Function(_WatchProgress) _then) = __$WatchProgressCopyWithImpl;
@override @useResult
$Res call({
 WatchKey key, Duration position, Duration duration, bool finished, DateTime modifiedAt
});


@override $WatchKeyCopyWith<$Res> get key;

}
/// @nodoc
class __$WatchProgressCopyWithImpl<$Res>
    implements _$WatchProgressCopyWith<$Res> {
  __$WatchProgressCopyWithImpl(this._self, this._then);

  final _WatchProgress _self;
  final $Res Function(_WatchProgress) _then;

/// Create a copy of WatchProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? position = null,Object? duration = null,Object? finished = null,Object? modifiedAt = null,}) {
  return _then(_WatchProgress(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as WatchKey,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Duration,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration,finished: null == finished ? _self.finished : finished // ignore: cast_nullable_to_non_nullable
as bool,modifiedAt: null == modifiedAt ? _self.modifiedAt : modifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of WatchProgress
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WatchKeyCopyWith<$Res> get key {
  
  return $WatchKeyCopyWith<$Res>(_self.key, (value) {
    return _then(_self.copyWith(key: value));
  });
}
}

/// @nodoc
mixin _$TitleChoice {

/// When a choice was last made.
 DateTime get modifiedAt;/// The provider's identifier of the version chosen, if one was.
 int? get version;/// How much later than the provider's timing the subtitles are shown
/// (negative: earlier), for the movie or the whole series.
 Duration get subtitleDelay;/// The subtitles found online last chosen, if any still are: for a
/// series, those of an episode, whose language the others follow.
 OnlineSubtitleChoice? get onlineSubtitles;
/// Create a copy of TitleChoice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TitleChoiceCopyWith<TitleChoice> get copyWith => _$TitleChoiceCopyWithImpl<TitleChoice>(this as TitleChoice, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TitleChoice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TitleChoice&&(identical(other.modifiedAt, _this.modifiedAt) || other.modifiedAt == _this.modifiedAt)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.subtitleDelay, _this.subtitleDelay) || other.subtitleDelay == _this.subtitleDelay)&&(identical(other.onlineSubtitles, _this.onlineSubtitles) || other.onlineSubtitles == _this.onlineSubtitles));
}


@override
int get hashCode {
  final _this = this as TitleChoice;
  return Object.hash(runtimeType,_this.modifiedAt,_this.version,_this.subtitleDelay,_this.onlineSubtitles);
}

@override
String toString() {
  final _this = this as TitleChoice;
  return 'TitleChoice(modifiedAt: ${_this.modifiedAt}, version: ${_this.version}, subtitleDelay: ${_this.subtitleDelay}, onlineSubtitles: ${_this.onlineSubtitles})';
}


}

/// @nodoc
abstract mixin class $TitleChoiceCopyWith<$Res>  {
  factory $TitleChoiceCopyWith(TitleChoice value, $Res Function(TitleChoice) _then) = _$TitleChoiceCopyWithImpl;
@useResult
$Res call({
 DateTime modifiedAt, int? version, Duration subtitleDelay, OnlineSubtitleChoice? onlineSubtitles
});




}
/// @nodoc
class _$TitleChoiceCopyWithImpl<$Res>
    implements $TitleChoiceCopyWith<$Res> {
  _$TitleChoiceCopyWithImpl(this._self, this._then);

  final TitleChoice _self;
  final $Res Function(TitleChoice) _then;

/// Create a copy of TitleChoice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? modifiedAt = null,Object? version = freezed,Object? subtitleDelay = null,Object? onlineSubtitles = freezed,}) {
  return _then(TitleChoice(
modifiedAt: null == modifiedAt ? _self.modifiedAt : modifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: freezed == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int?,subtitleDelay: null == subtitleDelay ? _self.subtitleDelay : subtitleDelay // ignore: cast_nullable_to_non_nullable
as Duration,onlineSubtitles: freezed == onlineSubtitles ? _self.onlineSubtitles : onlineSubtitles // ignore: cast_nullable_to_non_nullable
as OnlineSubtitleChoice?,
  ));
}

}



/// @nodoc


class _TitleChoice implements TitleChoice {
  const _TitleChoice({required this.modifiedAt, this.version, this.subtitleDelay = Duration.zero, this.onlineSubtitles});
  

/// When a choice was last made.
@override final  DateTime modifiedAt;
/// The provider's identifier of the version chosen, if one was.
@override final  int? version;
/// How much later than the provider's timing the subtitles are shown
/// (negative: earlier), for the movie or the whole series.
@override@JsonKey() final  Duration subtitleDelay;
/// The subtitles found online last chosen, if any still are: for a
/// series, those of an episode, whose language the others follow.
@override final  OnlineSubtitleChoice? onlineSubtitles;

/// Create a copy of TitleChoice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TitleChoiceCopyWith<_TitleChoice> get copyWith => __$TitleChoiceCopyWithImpl<_TitleChoice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TitleChoice&&(identical(other.modifiedAt, modifiedAt) || other.modifiedAt == modifiedAt)&&(identical(other.version, version) || other.version == version)&&(identical(other.subtitleDelay, subtitleDelay) || other.subtitleDelay == subtitleDelay)&&(identical(other.onlineSubtitles, onlineSubtitles) || other.onlineSubtitles == onlineSubtitles));
}


@override
int get hashCode {
    return Object.hash(runtimeType,modifiedAt,version,subtitleDelay,onlineSubtitles);
}

@override
String toString() {
    return 'TitleChoice(modifiedAt: $modifiedAt, version: $version, subtitleDelay: $subtitleDelay, onlineSubtitles: $onlineSubtitles)';
}


}

/// @nodoc
abstract mixin class _$TitleChoiceCopyWith<$Res> implements $TitleChoiceCopyWith<$Res> {
  factory _$TitleChoiceCopyWith(_TitleChoice value, $Res Function(_TitleChoice) _then) = __$TitleChoiceCopyWithImpl;
@override @useResult
$Res call({
 DateTime modifiedAt, int? version, Duration subtitleDelay, OnlineSubtitleChoice? onlineSubtitles
});




}
/// @nodoc
class __$TitleChoiceCopyWithImpl<$Res>
    implements _$TitleChoiceCopyWith<$Res> {
  __$TitleChoiceCopyWithImpl(this._self, this._then);

  final _TitleChoice _self;
  final $Res Function(_TitleChoice) _then;

/// Create a copy of TitleChoice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? modifiedAt = null,Object? version = freezed,Object? subtitleDelay = null,Object? onlineSubtitles = freezed,}) {
  return _then(_TitleChoice(
modifiedAt: null == modifiedAt ? _self.modifiedAt : modifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: freezed == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int?,subtitleDelay: null == subtitleDelay ? _self.subtitleDelay : subtitleDelay // ignore: cast_nullable_to_non_nullable
as Duration,onlineSubtitles: freezed == onlineSubtitles ? _self.onlineSubtitles : onlineSubtitles // ignore: cast_nullable_to_non_nullable
as OnlineSubtitleChoice?,
  ));
}


}

/// @nodoc
mixin _$WorkMatch {

/// How it was matched.
 MatchMethod get method;/// How sure the match is, from 0 to 1.
 double get confidence;/// When it was matched.
 DateTime get matchedAt;/// The identifier in the metadata source; null when the source was
/// searched and nothing close enough was found.
 int? get metadataId;
/// Create a copy of WorkMatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkMatchCopyWith<WorkMatch> get copyWith => _$WorkMatchCopyWithImpl<WorkMatch>(this as WorkMatch, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WorkMatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkMatch&&(identical(other.method, _this.method) || other.method == _this.method)&&(identical(other.confidence, _this.confidence) || other.confidence == _this.confidence)&&(identical(other.matchedAt, _this.matchedAt) || other.matchedAt == _this.matchedAt)&&(identical(other.metadataId, _this.metadataId) || other.metadataId == _this.metadataId));
}


@override
int get hashCode {
  final _this = this as WorkMatch;
  return Object.hash(runtimeType,_this.method,_this.confidence,_this.matchedAt,_this.metadataId);
}

@override
String toString() {
  final _this = this as WorkMatch;
  return 'WorkMatch(method: ${_this.method}, confidence: ${_this.confidence}, matchedAt: ${_this.matchedAt}, metadataId: ${_this.metadataId})';
}


}

/// @nodoc
abstract mixin class $WorkMatchCopyWith<$Res>  {
  factory $WorkMatchCopyWith(WorkMatch value, $Res Function(WorkMatch) _then) = _$WorkMatchCopyWithImpl;
@useResult
$Res call({
 MatchMethod method, double confidence, DateTime matchedAt, int? metadataId
});




}
/// @nodoc
class _$WorkMatchCopyWithImpl<$Res>
    implements $WorkMatchCopyWith<$Res> {
  _$WorkMatchCopyWithImpl(this._self, this._then);

  final WorkMatch _self;
  final $Res Function(WorkMatch) _then;

/// Create a copy of WorkMatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? method = null,Object? confidence = null,Object? matchedAt = null,Object? metadataId = freezed,}) {
  return _then(WorkMatch(
method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as MatchMethod,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,matchedAt: null == matchedAt ? _self.matchedAt : matchedAt // ignore: cast_nullable_to_non_nullable
as DateTime,metadataId: freezed == metadataId ? _self.metadataId : metadataId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}



/// @nodoc


class _WorkMatch implements WorkMatch {
  const _WorkMatch({required this.method, required this.confidence, required this.matchedAt, this.metadataId});
  

/// How it was matched.
@override final  MatchMethod method;
/// How sure the match is, from 0 to 1.
@override final  double confidence;
/// When it was matched.
@override final  DateTime matchedAt;
/// The identifier in the metadata source; null when the source was
/// searched and nothing close enough was found.
@override final  int? metadataId;

/// Create a copy of WorkMatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkMatchCopyWith<_WorkMatch> get copyWith => __$WorkMatchCopyWithImpl<_WorkMatch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkMatch&&(identical(other.method, method) || other.method == method)&&(identical(other.confidence, confidence) || other.confidence == confidence)&&(identical(other.matchedAt, matchedAt) || other.matchedAt == matchedAt)&&(identical(other.metadataId, metadataId) || other.metadataId == metadataId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,method,confidence,matchedAt,metadataId);
}

@override
String toString() {
    return 'WorkMatch(method: $method, confidence: $confidence, matchedAt: $matchedAt, metadataId: $metadataId)';
}


}

/// @nodoc
abstract mixin class _$WorkMatchCopyWith<$Res> implements $WorkMatchCopyWith<$Res> {
  factory _$WorkMatchCopyWith(_WorkMatch value, $Res Function(_WorkMatch) _then) = __$WorkMatchCopyWithImpl;
@override @useResult
$Res call({
 MatchMethod method, double confidence, DateTime matchedAt, int? metadataId
});




}
/// @nodoc
class __$WorkMatchCopyWithImpl<$Res>
    implements _$WorkMatchCopyWith<$Res> {
  __$WorkMatchCopyWithImpl(this._self, this._then);

  final _WorkMatch _self;
  final $Res Function(_WorkMatch) _then;

/// Create a copy of WorkMatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? method = null,Object? confidence = null,Object? matchedAt = null,Object? metadataId = freezed,}) {
  return _then(_WorkMatch(
method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as MatchMethod,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,matchedAt: null == matchedAt ? _self.matchedAt : matchedAt // ignore: cast_nullable_to_non_nullable
as DateTime,metadataId: freezed == metadataId ? _self.metadataId : metadataId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on

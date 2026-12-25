// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'listed_video.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ListedVideo {

 VideoSpot get spot;
/// Create a copy of ListedVideo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListedVideoCopyWith<ListedVideo> get copyWith => _$ListedVideoCopyWithImpl<ListedVideo>(this as ListedVideo, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ListedVideo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListedVideo&&(identical(other.spot, _this.spot) || other.spot == _this.spot));
}


@override
int get hashCode {
  final _this = this as ListedVideo;
  return Object.hash(runtimeType,_this.spot);
}

@override
String toString() {
  final _this = this as ListedVideo;
  return 'ListedVideo(spot: ${_this.spot})';
}


}

/// @nodoc
abstract mixin class $ListedVideoCopyWith<$Res>  {
  factory $ListedVideoCopyWith(ListedVideo value, $Res Function(ListedVideo) _then) = _$ListedVideoCopyWithImpl;
@useResult
$Res call({
 ({String file, int place,}) spot
});




}
/// @nodoc
class _$ListedVideoCopyWithImpl<$Res>
    implements $ListedVideoCopyWith<$Res> {
  _$ListedVideoCopyWithImpl(this._self, this._then);

  final ListedVideo _self;
  final $Res Function(ListedVideo) _then;

/// Create a copy of ListedVideo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? spot = null,}) {
  return _then(_self.copyWith(
spot: null == spot ? _self.spot : spot // ignore: cast_nullable_to_non_nullable
as ({String file, int place,}),
  ));
}

}



/// @nodoc


class ListedChannel implements ListedVideo {
  const ListedChannel(this.entry, this.spot);
  

 final  LiveEntry entry;
@override final  VideoSpot spot;

/// Create a copy of ListedVideo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListedChannelCopyWith<ListedChannel> get copyWith => _$ListedChannelCopyWithImpl<ListedChannel>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ListedChannel&&(identical(other.entry, entry) || other.entry == entry)&&(identical(other.spot, spot) || other.spot == spot));
}


@override
int get hashCode {
    return Object.hash(runtimeType,entry,spot);
}

@override
String toString() {
    return 'ListedVideo.channel(entry: $entry, spot: $spot)';
}


}

/// @nodoc
abstract mixin class $ListedChannelCopyWith<$Res> implements $ListedVideoCopyWith<$Res> {
  factory $ListedChannelCopyWith(ListedChannel value, $Res Function(ListedChannel) _then) = _$ListedChannelCopyWithImpl;
@override @useResult
$Res call({
 LiveEntry entry, VideoSpot spot
});


$LiveEntryCopyWith<$Res> get entry;

}
/// @nodoc
class _$ListedChannelCopyWithImpl<$Res>
    implements $ListedChannelCopyWith<$Res> {
  _$ListedChannelCopyWithImpl(this._self, this._then);

  final ListedChannel _self;
  final $Res Function(ListedChannel) _then;

/// Create a copy of ListedVideo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entry = null,Object? spot = null,}) {
  return _then(ListedChannel(
null == entry ? _self.entry : entry // ignore: cast_nullable_to_non_nullable
as LiveEntry,null == spot ? _self.spot : spot // ignore: cast_nullable_to_non_nullable
as VideoSpot,
  ));
}

/// Create a copy of ListedVideo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LiveEntryCopyWith<$Res> get entry {
  
  return $LiveEntryCopyWith<$Res>(_self.entry, (value) {
    return _then(_self.copyWith(entry: value));
  });
}
}

/// @nodoc


class ListedMovie implements ListedVideo {
  const ListedMovie(this.entry, this.spot);
  

 final  MovieEntry entry;
@override final  VideoSpot spot;

/// Create a copy of ListedVideo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListedMovieCopyWith<ListedMovie> get copyWith => _$ListedMovieCopyWithImpl<ListedMovie>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ListedMovie&&(identical(other.entry, entry) || other.entry == entry)&&(identical(other.spot, spot) || other.spot == spot));
}


@override
int get hashCode {
    return Object.hash(runtimeType,entry,spot);
}

@override
String toString() {
    return 'ListedVideo.movie(entry: $entry, spot: $spot)';
}


}

/// @nodoc
abstract mixin class $ListedMovieCopyWith<$Res> implements $ListedVideoCopyWith<$Res> {
  factory $ListedMovieCopyWith(ListedMovie value, $Res Function(ListedMovie) _then) = _$ListedMovieCopyWithImpl;
@override @useResult
$Res call({
 MovieEntry entry, VideoSpot spot
});


$MovieEntryCopyWith<$Res> get entry;

}
/// @nodoc
class _$ListedMovieCopyWithImpl<$Res>
    implements $ListedMovieCopyWith<$Res> {
  _$ListedMovieCopyWithImpl(this._self, this._then);

  final ListedMovie _self;
  final $Res Function(ListedMovie) _then;

/// Create a copy of ListedVideo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entry = null,Object? spot = null,}) {
  return _then(ListedMovie(
null == entry ? _self.entry : entry // ignore: cast_nullable_to_non_nullable
as MovieEntry,null == spot ? _self.spot : spot // ignore: cast_nullable_to_non_nullable
as VideoSpot,
  ));
}

/// Create a copy of ListedVideo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MovieEntryCopyWith<$Res> get entry {
  
  return $MovieEntryCopyWith<$Res>(_self.entry, (value) {
    return _then(_self.copyWith(entry: value));
  });
}
}

/// @nodoc


class ListedEpisode implements ListedVideo {
  const ListedEpisode(this.seriesId, this.episode, this.spot);
  

 final  int seriesId;
 final  ProviderEpisode episode;
@override final  VideoSpot spot;

/// Create a copy of ListedVideo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListedEpisodeCopyWith<ListedEpisode> get copyWith => _$ListedEpisodeCopyWithImpl<ListedEpisode>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ListedEpisode&&(identical(other.seriesId, seriesId) || other.seriesId == seriesId)&&(identical(other.episode, episode) || other.episode == episode)&&(identical(other.spot, spot) || other.spot == spot));
}


@override
int get hashCode {
    return Object.hash(runtimeType,seriesId,episode,spot);
}

@override
String toString() {
    return 'ListedVideo.episode(seriesId: $seriesId, episode: $episode, spot: $spot)';
}


}

/// @nodoc
abstract mixin class $ListedEpisodeCopyWith<$Res> implements $ListedVideoCopyWith<$Res> {
  factory $ListedEpisodeCopyWith(ListedEpisode value, $Res Function(ListedEpisode) _then) = _$ListedEpisodeCopyWithImpl;
@override @useResult
$Res call({
 int seriesId, ProviderEpisode episode, VideoSpot spot
});


$ProviderEpisodeCopyWith<$Res> get episode;

}
/// @nodoc
class _$ListedEpisodeCopyWithImpl<$Res>
    implements $ListedEpisodeCopyWith<$Res> {
  _$ListedEpisodeCopyWithImpl(this._self, this._then);

  final ListedEpisode _self;
  final $Res Function(ListedEpisode) _then;

/// Create a copy of ListedVideo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? seriesId = null,Object? episode = null,Object? spot = null,}) {
  return _then(ListedEpisode(
null == seriesId ? _self.seriesId : seriesId // ignore: cast_nullable_to_non_nullable
as int,null == episode ? _self.episode : episode // ignore: cast_nullable_to_non_nullable
as ProviderEpisode,null == spot ? _self.spot : spot // ignore: cast_nullable_to_non_nullable
as VideoSpot,
  ));
}

/// Create a copy of ListedVideo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProviderEpisodeCopyWith<$Res> get episode {
  
  return $ProviderEpisodeCopyWith<$Res>(_self.episode, (value) {
    return _then(_self.copyWith(episode: value));
  });
}
}

// dart format on

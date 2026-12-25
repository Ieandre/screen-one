// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'video_place.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VideoPlace {

/// The address, up to the name of the file.
 String get before;/// What follows the name of the file: the query.
 String get after;/// HTTP headers required to play the videos.
 Map<String, String> get headers;
/// Create a copy of VideoPlace
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VideoPlaceCopyWith<VideoPlace> get copyWith => _$VideoPlaceCopyWithImpl<VideoPlace>(this as VideoPlace, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as VideoPlace;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VideoPlace&&(identical(other.before, _this.before) || other.before == _this.before)&&(identical(other.after, _this.after) || other.after == _this.after)&&const DeepCollectionEquality().equals(other.headers, _this.headers));
}


@override
int get hashCode {
  final _this = this as VideoPlace;
  return Object.hash(runtimeType,_this.before,_this.after,const DeepCollectionEquality().hash(_this.headers));
}



}

/// @nodoc
abstract mixin class $VideoPlaceCopyWith<$Res>  {
  factory $VideoPlaceCopyWith(VideoPlace value, $Res Function(VideoPlace) _then) = _$VideoPlaceCopyWithImpl;
@useResult
$Res call({
 String before, String after, Map<String, String> headers
});




}
/// @nodoc
class _$VideoPlaceCopyWithImpl<$Res>
    implements $VideoPlaceCopyWith<$Res> {
  _$VideoPlaceCopyWithImpl(this._self, this._then);

  final VideoPlace _self;
  final $Res Function(VideoPlace) _then;

/// Create a copy of VideoPlace
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? before = null,Object? after = null,Object? headers = null,}) {
  return _then(VideoPlace(
before: null == before ? _self.before : before // ignore: cast_nullable_to_non_nullable
as String,after: null == after ? _self.after : after // ignore: cast_nullable_to_non_nullable
as String,headers: null == headers ? _self.headers : headers // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}

}



/// @nodoc


class _VideoPlace implements VideoPlace {
  const _VideoPlace({required this.before, this.after = '',  Map<String, String> headers = const <String, String>{}}): _headers = headers;
  

/// The address, up to the name of the file.
@override final  String before;
/// What follows the name of the file: the query.
@override@JsonKey() final  String after;
/// HTTP headers required to play the videos.
 final  Map<String, String> _headers;
/// HTTP headers required to play the videos.
@override@JsonKey() Map<String, String> get headers {
  if (_headers is EqualUnmodifiableMapView) return _headers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_headers);
}


/// Create a copy of VideoPlace
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VideoPlaceCopyWith<_VideoPlace> get copyWith => __$VideoPlaceCopyWithImpl<_VideoPlace>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VideoPlace&&(identical(other.before, before) || other.before == before)&&(identical(other.after, after) || other.after == after)&&const DeepCollectionEquality().equals(other.headers, _headers));
}


@override
int get hashCode {
    return Object.hash(runtimeType,before,after,const DeepCollectionEquality().hash(_headers));
}



}

/// @nodoc
abstract mixin class _$VideoPlaceCopyWith<$Res> implements $VideoPlaceCopyWith<$Res> {
  factory _$VideoPlaceCopyWith(_VideoPlace value, $Res Function(_VideoPlace) _then) = __$VideoPlaceCopyWithImpl;
@override @useResult
$Res call({
 String before, String after, Map<String, String> headers
});




}
/// @nodoc
class __$VideoPlaceCopyWithImpl<$Res>
    implements _$VideoPlaceCopyWith<$Res> {
  __$VideoPlaceCopyWithImpl(this._self, this._then);

  final _VideoPlace _self;
  final $Res Function(_VideoPlace) _then;

/// Create a copy of VideoPlace
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? before = null,Object? after = null,Object? headers = null,}) {
  return _then(_VideoPlace(
before: null == before ? _self.before : before // ignore: cast_nullable_to_non_nullable
as String,after: null == after ? _self.after : after // ignore: cast_nullable_to_non_nullable
as String,headers: null == headers ? _self._headers : headers // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}


}

// dart format on

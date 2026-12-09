// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'playlist_source.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlaylistSource {

 SourceId get id; List<Uri> get playlists;/// TV guide links (XMLTV) given by the user. The playlist may announce
/// others.
 List<Uri> get guides;/// The User-Agent sent to the provider, when it requires a given one.
 String? get userAgent;
/// Create a copy of PlaylistSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaylistSourceCopyWith<PlaylistSource> get copyWith => _$PlaylistSourceCopyWithImpl<PlaylistSource>(this as PlaylistSource, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlaylistSource;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaylistSource&&(identical(other.id, _this.id) || other.id == _this.id)&&const DeepCollectionEquality().equals(other.playlists, _this.playlists)&&const DeepCollectionEquality().equals(other.guides, _this.guides)&&(identical(other.userAgent, _this.userAgent) || other.userAgent == _this.userAgent));
}


@override
int get hashCode {
  final _this = this as PlaylistSource;
  return Object.hash(runtimeType,_this.id,const DeepCollectionEquality().hash(_this.playlists),const DeepCollectionEquality().hash(_this.guides),_this.userAgent);
}



}

/// @nodoc
abstract mixin class $PlaylistSourceCopyWith<$Res>  {
  factory $PlaylistSourceCopyWith(PlaylistSource value, $Res Function(PlaylistSource) _then) = _$PlaylistSourceCopyWithImpl;
@useResult
$Res call({
 SourceId id, List<Uri> playlists, List<Uri> guides, String? userAgent
});




}
/// @nodoc
class _$PlaylistSourceCopyWithImpl<$Res>
    implements $PlaylistSourceCopyWith<$Res> {
  _$PlaylistSourceCopyWithImpl(this._self, this._then);

  final PlaylistSource _self;
  final $Res Function(PlaylistSource) _then;

/// Create a copy of PlaylistSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? playlists = null,Object? guides = null,Object? userAgent = freezed,}) {
  return _then(PlaylistSource(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as SourceId,playlists: null == playlists ? _self.playlists : playlists // ignore: cast_nullable_to_non_nullable
as List<Uri>,guides: null == guides ? _self.guides : guides // ignore: cast_nullable_to_non_nullable
as List<Uri>,userAgent: freezed == userAgent ? _self.userAgent : userAgent // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}



/// @nodoc


class _PlaylistSource implements PlaylistSource {
  const _PlaylistSource({required this.id, required  List<Uri> playlists,  List<Uri> guides = const <Uri>[], this.userAgent}): _playlists = playlists,_guides = guides;
  

@override final  SourceId id;
 final  List<Uri> _playlists;
@override List<Uri> get playlists {
  if (_playlists is EqualUnmodifiableListView) return _playlists;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_playlists);
}

/// TV guide links (XMLTV) given by the user. The playlist may announce
/// others.
 final  List<Uri> _guides;
/// TV guide links (XMLTV) given by the user. The playlist may announce
/// others.
@override@JsonKey() List<Uri> get guides {
  if (_guides is EqualUnmodifiableListView) return _guides;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_guides);
}

/// The User-Agent sent to the provider, when it requires a given one.
@override final  String? userAgent;

/// Create a copy of PlaylistSource
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaylistSourceCopyWith<_PlaylistSource> get copyWith => __$PlaylistSourceCopyWithImpl<_PlaylistSource>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaylistSource&&(identical(other.id, id) || other.id == id)&&const DeepCollectionEquality().equals(other.playlists, _playlists)&&const DeepCollectionEquality().equals(other.guides, _guides)&&(identical(other.userAgent, userAgent) || other.userAgent == userAgent));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,const DeepCollectionEquality().hash(_playlists),const DeepCollectionEquality().hash(_guides),userAgent);
}



}

/// @nodoc
abstract mixin class _$PlaylistSourceCopyWith<$Res> implements $PlaylistSourceCopyWith<$Res> {
  factory _$PlaylistSourceCopyWith(_PlaylistSource value, $Res Function(_PlaylistSource) _then) = __$PlaylistSourceCopyWithImpl;
@override @useResult
$Res call({
 SourceId id, List<Uri> playlists, List<Uri> guides, String? userAgent
});




}
/// @nodoc
class __$PlaylistSourceCopyWithImpl<$Res>
    implements _$PlaylistSourceCopyWith<$Res> {
  __$PlaylistSourceCopyWithImpl(this._self, this._then);

  final _PlaylistSource _self;
  final $Res Function(_PlaylistSource) _then;

/// Create a copy of PlaylistSource
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? playlists = null,Object? guides = null,Object? userAgent = freezed,}) {
  return _then(_PlaylistSource(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as SourceId,playlists: null == playlists ? _self._playlists : playlists // ignore: cast_nullable_to_non_nullable
as List<Uri>,guides: null == guides ? _self._guides : guides // ignore: cast_nullable_to_non_nullable
as List<Uri>,userAgent: freezed == userAgent ? _self.userAgent : userAgent // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

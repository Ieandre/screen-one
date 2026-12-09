// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'playlist_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlaylistEntry {

 String get name;/// Address of the video.
 Uri get url;/// What the entry most likely is. Playlists do not say it: it is guessed
/// from the address.
 CatalogKind get kind;/// The provider's category (`group-title`).
 String? get group; Uri? get logo;/// Identifier of the channel in the TV guide (`tvg-id`).
 String? get guideId;/// Name of the channel in the TV guide (`tvg-name`).
 String? get guideName;/// The provider's channel number (`tvg-chno`).
 int? get number;/// Days of past programs the provider keeps, 0 when it keeps none.
 int get archiveDays;/// HTTP headers required to play the video (User-Agent, Referer…).
 Map<String, String> get headers;
/// Create a copy of PlaylistEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaylistEntryCopyWith<PlaylistEntry> get copyWith => _$PlaylistEntryCopyWithImpl<PlaylistEntry>(this as PlaylistEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlaylistEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaylistEntry&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.group, _this.group) || other.group == _this.group)&&(identical(other.logo, _this.logo) || other.logo == _this.logo)&&(identical(other.guideId, _this.guideId) || other.guideId == _this.guideId)&&(identical(other.guideName, _this.guideName) || other.guideName == _this.guideName)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.archiveDays, _this.archiveDays) || other.archiveDays == _this.archiveDays)&&const DeepCollectionEquality().equals(other.headers, _this.headers));
}


@override
int get hashCode {
  final _this = this as PlaylistEntry;
  return Object.hash(runtimeType,_this.name,_this.url,_this.kind,_this.group,_this.logo,_this.guideId,_this.guideName,_this.number,_this.archiveDays,const DeepCollectionEquality().hash(_this.headers));
}



}

/// @nodoc
abstract mixin class $PlaylistEntryCopyWith<$Res>  {
  factory $PlaylistEntryCopyWith(PlaylistEntry value, $Res Function(PlaylistEntry) _then) = _$PlaylistEntryCopyWithImpl;
@useResult
$Res call({
 String name, Uri url, CatalogKind kind, String? group, Uri? logo, String? guideId, String? guideName, int? number, int archiveDays, Map<String, String> headers
});




}
/// @nodoc
class _$PlaylistEntryCopyWithImpl<$Res>
    implements $PlaylistEntryCopyWith<$Res> {
  _$PlaylistEntryCopyWithImpl(this._self, this._then);

  final PlaylistEntry _self;
  final $Res Function(PlaylistEntry) _then;

/// Create a copy of PlaylistEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? url = null,Object? kind = null,Object? group = freezed,Object? logo = freezed,Object? guideId = freezed,Object? guideName = freezed,Object? number = freezed,Object? archiveDays = null,Object? headers = null,}) {
  return _then(PlaylistEntry(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as Uri,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CatalogKind,group: freezed == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as String?,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as Uri?,guideId: freezed == guideId ? _self.guideId : guideId // ignore: cast_nullable_to_non_nullable
as String?,guideName: freezed == guideName ? _self.guideName : guideName // ignore: cast_nullable_to_non_nullable
as String?,number: freezed == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int?,archiveDays: null == archiveDays ? _self.archiveDays : archiveDays // ignore: cast_nullable_to_non_nullable
as int,headers: null == headers ? _self.headers : headers // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}

}



/// @nodoc


class _PlaylistEntry implements PlaylistEntry {
  const _PlaylistEntry({required this.name, required this.url, required this.kind, this.group, this.logo, this.guideId, this.guideName, this.number, this.archiveDays = 0,  Map<String, String> headers = const <String, String>{}}): _headers = headers;
  

@override final  String name;
/// Address of the video.
@override final  Uri url;
/// What the entry most likely is. Playlists do not say it: it is guessed
/// from the address.
@override final  CatalogKind kind;
/// The provider's category (`group-title`).
@override final  String? group;
@override final  Uri? logo;
/// Identifier of the channel in the TV guide (`tvg-id`).
@override final  String? guideId;
/// Name of the channel in the TV guide (`tvg-name`).
@override final  String? guideName;
/// The provider's channel number (`tvg-chno`).
@override final  int? number;
/// Days of past programs the provider keeps, 0 when it keeps none.
@override@JsonKey() final  int archiveDays;
/// HTTP headers required to play the video (User-Agent, Referer…).
 final  Map<String, String> _headers;
/// HTTP headers required to play the video (User-Agent, Referer…).
@override@JsonKey() Map<String, String> get headers {
  if (_headers is EqualUnmodifiableMapView) return _headers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_headers);
}


/// Create a copy of PlaylistEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaylistEntryCopyWith<_PlaylistEntry> get copyWith => __$PlaylistEntryCopyWithImpl<_PlaylistEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaylistEntry&&(identical(other.name, name) || other.name == name)&&(identical(other.url, url) || other.url == url)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.group, group) || other.group == group)&&(identical(other.logo, logo) || other.logo == logo)&&(identical(other.guideId, guideId) || other.guideId == guideId)&&(identical(other.guideName, guideName) || other.guideName == guideName)&&(identical(other.number, number) || other.number == number)&&(identical(other.archiveDays, archiveDays) || other.archiveDays == archiveDays)&&const DeepCollectionEquality().equals(other.headers, _headers));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,url,kind,group,logo,guideId,guideName,number,archiveDays,const DeepCollectionEquality().hash(_headers));
}



}

/// @nodoc
abstract mixin class _$PlaylistEntryCopyWith<$Res> implements $PlaylistEntryCopyWith<$Res> {
  factory _$PlaylistEntryCopyWith(_PlaylistEntry value, $Res Function(_PlaylistEntry) _then) = __$PlaylistEntryCopyWithImpl;
@override @useResult
$Res call({
 String name, Uri url, CatalogKind kind, String? group, Uri? logo, String? guideId, String? guideName, int? number, int archiveDays, Map<String, String> headers
});




}
/// @nodoc
class __$PlaylistEntryCopyWithImpl<$Res>
    implements _$PlaylistEntryCopyWith<$Res> {
  __$PlaylistEntryCopyWithImpl(this._self, this._then);

  final _PlaylistEntry _self;
  final $Res Function(_PlaylistEntry) _then;

/// Create a copy of PlaylistEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? url = null,Object? kind = null,Object? group = freezed,Object? logo = freezed,Object? guideId = freezed,Object? guideName = freezed,Object? number = freezed,Object? archiveDays = null,Object? headers = null,}) {
  return _then(_PlaylistEntry(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as Uri,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CatalogKind,group: freezed == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as String?,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as Uri?,guideId: freezed == guideId ? _self.guideId : guideId // ignore: cast_nullable_to_non_nullable
as String?,guideName: freezed == guideName ? _self.guideName : guideName // ignore: cast_nullable_to_non_nullable
as String?,number: freezed == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int?,archiveDays: null == archiveDays ? _self.archiveDays : archiveDays // ignore: cast_nullable_to_non_nullable
as int,headers: null == headers ? _self._headers : headers // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}


}

// dart format on

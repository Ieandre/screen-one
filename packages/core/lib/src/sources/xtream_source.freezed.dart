// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'xtream_source.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$XtreamSource {

 SourceId get id; List<Uri> get servers; String get username; String get password;/// The User-Agent sent to the provider, when it requires a given one.
 String? get userAgent;/// TV guide links (XMLTV) given by the user, read instead of the
/// provider's guide; none to read the provider's.
 List<Uri> get guides;
/// Create a copy of XtreamSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$XtreamSourceCopyWith<XtreamSource> get copyWith => _$XtreamSourceCopyWithImpl<XtreamSource>(this as XtreamSource, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as XtreamSource;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is XtreamSource&&(identical(other.id, _this.id) || other.id == _this.id)&&const DeepCollectionEquality().equals(other.servers, _this.servers)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.password, _this.password) || other.password == _this.password)&&(identical(other.userAgent, _this.userAgent) || other.userAgent == _this.userAgent)&&const DeepCollectionEquality().equals(other.guides, _this.guides));
}


@override
int get hashCode {
  final _this = this as XtreamSource;
  return Object.hash(runtimeType,_this.id,const DeepCollectionEquality().hash(_this.servers),_this.username,_this.password,_this.userAgent,const DeepCollectionEquality().hash(_this.guides));
}



}

/// @nodoc
abstract mixin class $XtreamSourceCopyWith<$Res>  {
  factory $XtreamSourceCopyWith(XtreamSource value, $Res Function(XtreamSource) _then) = _$XtreamSourceCopyWithImpl;
@useResult
$Res call({
 SourceId id, List<Uri> servers, String username, String password, String? userAgent, List<Uri> guides
});




}
/// @nodoc
class _$XtreamSourceCopyWithImpl<$Res>
    implements $XtreamSourceCopyWith<$Res> {
  _$XtreamSourceCopyWithImpl(this._self, this._then);

  final XtreamSource _self;
  final $Res Function(XtreamSource) _then;

/// Create a copy of XtreamSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? servers = null,Object? username = null,Object? password = null,Object? userAgent = freezed,Object? guides = null,}) {
  return _then(XtreamSource(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as SourceId,servers: null == servers ? _self.servers : servers // ignore: cast_nullable_to_non_nullable
as List<Uri>,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,userAgent: freezed == userAgent ? _self.userAgent : userAgent // ignore: cast_nullable_to_non_nullable
as String?,guides: null == guides ? _self.guides : guides // ignore: cast_nullable_to_non_nullable
as List<Uri>,
  ));
}

}



/// @nodoc


class _XtreamSource implements XtreamSource {
  const _XtreamSource({required this.id, required  List<Uri> servers, required this.username, required this.password, this.userAgent,  List<Uri> guides = const <Uri>[]}): _servers = servers,_guides = guides;
  

@override final  SourceId id;
 final  List<Uri> _servers;
@override List<Uri> get servers {
  if (_servers is EqualUnmodifiableListView) return _servers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_servers);
}

@override final  String username;
@override final  String password;
/// The User-Agent sent to the provider, when it requires a given one.
@override final  String? userAgent;
/// TV guide links (XMLTV) given by the user, read instead of the
/// provider's guide; none to read the provider's.
 final  List<Uri> _guides;
/// TV guide links (XMLTV) given by the user, read instead of the
/// provider's guide; none to read the provider's.
@override@JsonKey() List<Uri> get guides {
  if (_guides is EqualUnmodifiableListView) return _guides;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_guides);
}


/// Create a copy of XtreamSource
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$XtreamSourceCopyWith<_XtreamSource> get copyWith => __$XtreamSourceCopyWithImpl<_XtreamSource>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _XtreamSource&&(identical(other.id, id) || other.id == id)&&const DeepCollectionEquality().equals(other.servers, _servers)&&(identical(other.username, username) || other.username == username)&&(identical(other.password, password) || other.password == password)&&(identical(other.userAgent, userAgent) || other.userAgent == userAgent)&&const DeepCollectionEquality().equals(other.guides, _guides));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,const DeepCollectionEquality().hash(_servers),username,password,userAgent,const DeepCollectionEquality().hash(_guides));
}



}

/// @nodoc
abstract mixin class _$XtreamSourceCopyWith<$Res> implements $XtreamSourceCopyWith<$Res> {
  factory _$XtreamSourceCopyWith(_XtreamSource value, $Res Function(_XtreamSource) _then) = __$XtreamSourceCopyWithImpl;
@override @useResult
$Res call({
 SourceId id, List<Uri> servers, String username, String password, String? userAgent, List<Uri> guides
});




}
/// @nodoc
class __$XtreamSourceCopyWithImpl<$Res>
    implements _$XtreamSourceCopyWith<$Res> {
  __$XtreamSourceCopyWithImpl(this._self, this._then);

  final _XtreamSource _self;
  final $Res Function(_XtreamSource) _then;

/// Create a copy of XtreamSource
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? servers = null,Object? username = null,Object? password = null,Object? userAgent = freezed,Object? guides = null,}) {
  return _then(_XtreamSource(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as SourceId,servers: null == servers ? _self._servers : servers // ignore: cast_nullable_to_non_nullable
as List<Uri>,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,userAgent: freezed == userAgent ? _self.userAgent : userAgent // ignore: cast_nullable_to_non_nullable
as String?,guides: null == guides ? _self._guides : guides // ignore: cast_nullable_to_non_nullable
as List<Uri>,
  ));
}


}

// dart format on

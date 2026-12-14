// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Profile {

/// Its stable identifier.
 ProfileId get id;/// Its name: 14 characters at most, capitalized ([profileNameOf]).
 String get name;/// The index of the color of its avatar, from 0 to 7.
 int get color;/// When it was created: the profiles show in that order.
 DateTime get createdAt;/// When its name, color or limit last changed.
 DateTime get modifiedAt;/// What it shows, for a child.
 KidLimit get kid;/// When it was last chosen: « Qui regarde ? » selects it first, and the
/// app opens on it when it alone exists.
 DateTime? get chosenAt;
/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileCopyWith<Profile> get copyWith => _$ProfileCopyWithImpl<Profile>(this as Profile, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Profile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Profile&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.modifiedAt, _this.modifiedAt) || other.modifiedAt == _this.modifiedAt)&&(identical(other.kid, _this.kid) || other.kid == _this.kid)&&(identical(other.chosenAt, _this.chosenAt) || other.chosenAt == _this.chosenAt));
}


@override
int get hashCode {
  final _this = this as Profile;
  return Object.hash(runtimeType,_this.id,_this.name,_this.color,_this.createdAt,_this.modifiedAt,_this.kid,_this.chosenAt);
}

@override
String toString() {
  final _this = this as Profile;
  return 'Profile(id: ${_this.id}, name: ${_this.name}, color: ${_this.color}, createdAt: ${_this.createdAt}, modifiedAt: ${_this.modifiedAt}, kid: ${_this.kid}, chosenAt: ${_this.chosenAt})';
}


}

/// @nodoc
abstract mixin class $ProfileCopyWith<$Res>  {
  factory $ProfileCopyWith(Profile value, $Res Function(Profile) _then) = _$ProfileCopyWithImpl;
@useResult
$Res call({
 ProfileId id, String name, int color, DateTime createdAt, DateTime modifiedAt, KidLimit kid, DateTime? chosenAt
});




}
/// @nodoc
class _$ProfileCopyWithImpl<$Res>
    implements $ProfileCopyWith<$Res> {
  _$ProfileCopyWithImpl(this._self, this._then);

  final Profile _self;
  final $Res Function(Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? color = null,Object? createdAt = null,Object? modifiedAt = null,Object? kid = null,Object? chosenAt = freezed,}) {
  return _then(Profile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as ProfileId,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,modifiedAt: null == modifiedAt ? _self.modifiedAt : modifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime,kid: null == kid ? _self.kid : kid // ignore: cast_nullable_to_non_nullable
as KidLimit,chosenAt: freezed == chosenAt ? _self.chosenAt : chosenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}



/// @nodoc


class _Profile implements Profile {
  const _Profile({required this.id, required this.name, required this.color, required this.createdAt, required this.modifiedAt, this.kid = KidLimit.none, this.chosenAt});
  

/// Its stable identifier.
@override final  ProfileId id;
/// Its name: 14 characters at most, capitalized ([profileNameOf]).
@override final  String name;
/// The index of the color of its avatar, from 0 to 7.
@override final  int color;
/// When it was created: the profiles show in that order.
@override final  DateTime createdAt;
/// When its name, color or limit last changed.
@override final  DateTime modifiedAt;
/// What it shows, for a child.
@override@JsonKey() final  KidLimit kid;
/// When it was last chosen: « Qui regarde ? » selects it first, and the
/// app opens on it when it alone exists.
@override final  DateTime? chosenAt;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileCopyWith<_Profile> get copyWith => __$ProfileCopyWithImpl<_Profile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Profile&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.color, color) || other.color == color)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.modifiedAt, modifiedAt) || other.modifiedAt == modifiedAt)&&(identical(other.kid, kid) || other.kid == kid)&&(identical(other.chosenAt, chosenAt) || other.chosenAt == chosenAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,color,createdAt,modifiedAt,kid,chosenAt);
}

@override
String toString() {
    return 'Profile(id: $id, name: $name, color: $color, createdAt: $createdAt, modifiedAt: $modifiedAt, kid: $kid, chosenAt: $chosenAt)';
}


}

/// @nodoc
abstract mixin class _$ProfileCopyWith<$Res> implements $ProfileCopyWith<$Res> {
  factory _$ProfileCopyWith(_Profile value, $Res Function(_Profile) _then) = __$ProfileCopyWithImpl;
@override @useResult
$Res call({
 ProfileId id, String name, int color, DateTime createdAt, DateTime modifiedAt, KidLimit kid, DateTime? chosenAt
});




}
/// @nodoc
class __$ProfileCopyWithImpl<$Res>
    implements _$ProfileCopyWith<$Res> {
  __$ProfileCopyWithImpl(this._self, this._then);

  final _Profile _self;
  final $Res Function(_Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? color = null,Object? createdAt = null,Object? modifiedAt = null,Object? kid = null,Object? chosenAt = freezed,}) {
  return _then(_Profile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as ProfileId,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,modifiedAt: null == modifiedAt ? _self.modifiedAt : modifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime,kid: null == kid ? _self.kid : kid // ignore: cast_nullable_to_non_nullable
as KidLimit,chosenAt: freezed == chosenAt ? _self.chosenAt : chosenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on

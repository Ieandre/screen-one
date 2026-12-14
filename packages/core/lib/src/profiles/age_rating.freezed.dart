// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'age_rating.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AgeLimit {

/// The oldest rating shown.
 int get maxAge;/// The country of the ratings (ISO 3166-1): the device's.
 String get country;
/// Create a copy of AgeLimit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgeLimitCopyWith<AgeLimit> get copyWith => _$AgeLimitCopyWithImpl<AgeLimit>(this as AgeLimit, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AgeLimit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgeLimit&&(identical(other.maxAge, _this.maxAge) || other.maxAge == _this.maxAge)&&(identical(other.country, _this.country) || other.country == _this.country));
}


@override
int get hashCode {
  final _this = this as AgeLimit;
  return Object.hash(runtimeType,_this.maxAge,_this.country);
}

@override
String toString() {
  final _this = this as AgeLimit;
  return 'AgeLimit(maxAge: ${_this.maxAge}, country: ${_this.country})';
}


}

/// @nodoc
abstract mixin class $AgeLimitCopyWith<$Res>  {
  factory $AgeLimitCopyWith(AgeLimit value, $Res Function(AgeLimit) _then) = _$AgeLimitCopyWithImpl;
@useResult
$Res call({
 int maxAge, String country
});




}
/// @nodoc
class _$AgeLimitCopyWithImpl<$Res>
    implements $AgeLimitCopyWith<$Res> {
  _$AgeLimitCopyWithImpl(this._self, this._then);

  final AgeLimit _self;
  final $Res Function(AgeLimit) _then;

/// Create a copy of AgeLimit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? maxAge = null,Object? country = null,}) {
  return _then(AgeLimit(
maxAge: null == maxAge ? _self.maxAge : maxAge // ignore: cast_nullable_to_non_nullable
as int,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc


class _AgeLimit implements AgeLimit {
  const _AgeLimit({required this.maxAge, required this.country});
  

/// The oldest rating shown.
@override final  int maxAge;
/// The country of the ratings (ISO 3166-1): the device's.
@override final  String country;

/// Create a copy of AgeLimit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgeLimitCopyWith<_AgeLimit> get copyWith => __$AgeLimitCopyWithImpl<_AgeLimit>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgeLimit&&(identical(other.maxAge, maxAge) || other.maxAge == maxAge)&&(identical(other.country, country) || other.country == country));
}


@override
int get hashCode {
    return Object.hash(runtimeType,maxAge,country);
}

@override
String toString() {
    return 'AgeLimit(maxAge: $maxAge, country: $country)';
}


}

/// @nodoc
abstract mixin class _$AgeLimitCopyWith<$Res> implements $AgeLimitCopyWith<$Res> {
  factory _$AgeLimitCopyWith(_AgeLimit value, $Res Function(_AgeLimit) _then) = __$AgeLimitCopyWithImpl;
@override @useResult
$Res call({
 int maxAge, String country
});




}
/// @nodoc
class __$AgeLimitCopyWithImpl<$Res>
    implements _$AgeLimitCopyWith<$Res> {
  __$AgeLimitCopyWithImpl(this._self, this._then);

  final _AgeLimit _self;
  final $Res Function(_AgeLimit) _then;

/// Create a copy of AgeLimit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? maxAge = null,Object? country = null,}) {
  return _then(_AgeLimit(
maxAge: null == maxAge ? _self.maxAge : maxAge // ignore: cast_nullable_to_non_nullable
as int,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on

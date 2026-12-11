// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'metadata_cache.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CachedText {

 String get text; DateTime get savedAt;
/// Create a copy of CachedText
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CachedTextCopyWith<CachedText> get copyWith => _$CachedTextCopyWithImpl<CachedText>(this as CachedText, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CachedText;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CachedText&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.savedAt, _this.savedAt) || other.savedAt == _this.savedAt));
}


@override
int get hashCode {
  final _this = this as CachedText;
  return Object.hash(runtimeType,_this.text,_this.savedAt);
}

@override
String toString() {
  final _this = this as CachedText;
  return 'CachedText(text: ${_this.text}, savedAt: ${_this.savedAt})';
}


}

/// @nodoc
abstract mixin class $CachedTextCopyWith<$Res>  {
  factory $CachedTextCopyWith(CachedText value, $Res Function(CachedText) _then) = _$CachedTextCopyWithImpl;
@useResult
$Res call({
 String text, DateTime savedAt
});




}
/// @nodoc
class _$CachedTextCopyWithImpl<$Res>
    implements $CachedTextCopyWith<$Res> {
  _$CachedTextCopyWithImpl(this._self, this._then);

  final CachedText _self;
  final $Res Function(CachedText) _then;

/// Create a copy of CachedText
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? savedAt = null,}) {
  return _then(CachedText(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,savedAt: null == savedAt ? _self.savedAt : savedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}



/// @nodoc


class _CachedText implements CachedText {
  const _CachedText({required this.text, required this.savedAt});
  

@override final  String text;
@override final  DateTime savedAt;

/// Create a copy of CachedText
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CachedTextCopyWith<_CachedText> get copyWith => __$CachedTextCopyWithImpl<_CachedText>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CachedText&&(identical(other.text, text) || other.text == text)&&(identical(other.savedAt, savedAt) || other.savedAt == savedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text,savedAt);
}

@override
String toString() {
    return 'CachedText(text: $text, savedAt: $savedAt)';
}


}

/// @nodoc
abstract mixin class _$CachedTextCopyWith<$Res> implements $CachedTextCopyWith<$Res> {
  factory _$CachedTextCopyWith(_CachedText value, $Res Function(_CachedText) _then) = __$CachedTextCopyWithImpl;
@override @useResult
$Res call({
 String text, DateTime savedAt
});




}
/// @nodoc
class __$CachedTextCopyWithImpl<$Res>
    implements _$CachedTextCopyWith<$Res> {
  __$CachedTextCopyWithImpl(this._self, this._then);

  final _CachedText _self;
  final $Res Function(_CachedText) _then;

/// Create a copy of CachedText
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? savedAt = null,}) {
  return _then(_CachedText(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,savedAt: null == savedAt ? _self.savedAt : savedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on

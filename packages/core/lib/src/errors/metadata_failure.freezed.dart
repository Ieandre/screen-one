// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'metadata_failure.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MetadataFailure {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MetadataFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MetadataFailure()';
}


}

/// @nodoc
class $MetadataFailureCopyWith<$Res>  {
$MetadataFailureCopyWith(MetadataFailure _, $Res Function(MetadataFailure) __);
}



/// @nodoc


class MetadataUnavailable implements MetadataFailure {
  const MetadataUnavailable();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MetadataUnavailable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MetadataFailure.unavailable()';
}


}




/// @nodoc


class MetadataUnreachable implements MetadataFailure {
  const MetadataUnreachable();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MetadataUnreachable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MetadataFailure.unreachable()';
}


}




/// @nodoc


class MetadataTooManyRequests implements MetadataFailure {
  const MetadataTooManyRequests({this.retryAfter});
  

 final  Duration? retryAfter;

/// Create a copy of MetadataFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MetadataTooManyRequestsCopyWith<MetadataTooManyRequests> get copyWith => _$MetadataTooManyRequestsCopyWithImpl<MetadataTooManyRequests>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MetadataTooManyRequests&&(identical(other.retryAfter, retryAfter) || other.retryAfter == retryAfter));
}


@override
int get hashCode {
    return Object.hash(runtimeType,retryAfter);
}

@override
String toString() {
    return 'MetadataFailure.tooManyRequests(retryAfter: $retryAfter)';
}


}

/// @nodoc
abstract mixin class $MetadataTooManyRequestsCopyWith<$Res> implements $MetadataFailureCopyWith<$Res> {
  factory $MetadataTooManyRequestsCopyWith(MetadataTooManyRequests value, $Res Function(MetadataTooManyRequests) _then) = _$MetadataTooManyRequestsCopyWithImpl;
@useResult
$Res call({
 Duration? retryAfter
});




}
/// @nodoc
class _$MetadataTooManyRequestsCopyWithImpl<$Res>
    implements $MetadataTooManyRequestsCopyWith<$Res> {
  _$MetadataTooManyRequestsCopyWithImpl(this._self, this._then);

  final MetadataTooManyRequests _self;
  final $Res Function(MetadataTooManyRequests) _then;

/// Create a copy of MetadataFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? retryAfter = freezed,}) {
  return _then(MetadataTooManyRequests(
retryAfter: freezed == retryAfter ? _self.retryAfter : retryAfter // ignore: cast_nullable_to_non_nullable
as Duration?,
  ));
}


}

/// @nodoc


class MetadataNotFound implements MetadataFailure {
  const MetadataNotFound();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MetadataNotFound);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MetadataFailure.notFound()';
}


}




/// @nodoc


class MetadataUnreadable implements MetadataFailure {
  const MetadataUnreadable(this.detail);
  

 final  String detail;

/// Create a copy of MetadataFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MetadataUnreadableCopyWith<MetadataUnreadable> get copyWith => _$MetadataUnreadableCopyWithImpl<MetadataUnreadable>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MetadataUnreadable&&(identical(other.detail, detail) || other.detail == detail));
}


@override
int get hashCode {
    return Object.hash(runtimeType,detail);
}

@override
String toString() {
    return 'MetadataFailure.unreadable(detail: $detail)';
}


}

/// @nodoc
abstract mixin class $MetadataUnreadableCopyWith<$Res> implements $MetadataFailureCopyWith<$Res> {
  factory $MetadataUnreadableCopyWith(MetadataUnreadable value, $Res Function(MetadataUnreadable) _then) = _$MetadataUnreadableCopyWithImpl;
@useResult
$Res call({
 String detail
});




}
/// @nodoc
class _$MetadataUnreadableCopyWithImpl<$Res>
    implements $MetadataUnreadableCopyWith<$Res> {
  _$MetadataUnreadableCopyWithImpl(this._self, this._then);

  final MetadataUnreadable _self;
  final $Res Function(MetadataUnreadable) _then;

/// Create a copy of MetadataFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? detail = null,}) {
  return _then(MetadataUnreadable(
null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on

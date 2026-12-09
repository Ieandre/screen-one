// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'source_failure.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SourceFailure {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SourceFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SourceFailure()';
}


}

/// @nodoc
class $SourceFailureCopyWith<$Res>  {
$SourceFailureCopyWith(SourceFailure _, $Res Function(SourceFailure) __);
}



/// @nodoc


class ServerUnreachable implements SourceFailure {
  const ServerUnreachable();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServerUnreachable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SourceFailure.serverUnreachable()';
}


}




/// @nodoc


class InvalidCredentials implements SourceFailure {
  const InvalidCredentials();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InvalidCredentials);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SourceFailure.invalidCredentials()';
}


}




/// @nodoc


class SubscriptionExpired implements SourceFailure {
  const SubscriptionExpired({this.endedAt});
  

 final  DateTime? endedAt;

/// Create a copy of SourceFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionExpiredCopyWith<SubscriptionExpired> get copyWith => _$SubscriptionExpiredCopyWithImpl<SubscriptionExpired>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionExpired&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,endedAt);
}

@override
String toString() {
    return 'SourceFailure.subscriptionExpired(endedAt: $endedAt)';
}


}

/// @nodoc
abstract mixin class $SubscriptionExpiredCopyWith<$Res> implements $SourceFailureCopyWith<$Res> {
  factory $SubscriptionExpiredCopyWith(SubscriptionExpired value, $Res Function(SubscriptionExpired) _then) = _$SubscriptionExpiredCopyWithImpl;
@useResult
$Res call({
 DateTime? endedAt
});




}
/// @nodoc
class _$SubscriptionExpiredCopyWithImpl<$Res>
    implements $SubscriptionExpiredCopyWith<$Res> {
  _$SubscriptionExpiredCopyWithImpl(this._self, this._then);

  final SubscriptionExpired _self;
  final $Res Function(SubscriptionExpired) _then;

/// Create a copy of SourceFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? endedAt = freezed,}) {
  return _then(SubscriptionExpired(
endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc


class SubscriptionSuspended implements SourceFailure {
  const SubscriptionSuspended();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionSuspended);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SourceFailure.subscriptionSuspended()';
}


}




/// @nodoc


class UnexpectedResponse implements SourceFailure {
  const UnexpectedResponse(this.detail);
  

 final  String detail;

/// Create a copy of SourceFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnexpectedResponseCopyWith<UnexpectedResponse> get copyWith => _$UnexpectedResponseCopyWithImpl<UnexpectedResponse>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UnexpectedResponse&&(identical(other.detail, detail) || other.detail == detail));
}


@override
int get hashCode {
    return Object.hash(runtimeType,detail);
}

@override
String toString() {
    return 'SourceFailure.unexpectedResponse(detail: $detail)';
}


}

/// @nodoc
abstract mixin class $UnexpectedResponseCopyWith<$Res> implements $SourceFailureCopyWith<$Res> {
  factory $UnexpectedResponseCopyWith(UnexpectedResponse value, $Res Function(UnexpectedResponse) _then) = _$UnexpectedResponseCopyWithImpl;
@useResult
$Res call({
 String detail
});




}
/// @nodoc
class _$UnexpectedResponseCopyWithImpl<$Res>
    implements $UnexpectedResponseCopyWith<$Res> {
  _$UnexpectedResponseCopyWithImpl(this._self, this._then);

  final UnexpectedResponse _self;
  final $Res Function(UnexpectedResponse) _then;

/// Create a copy of SourceFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? detail = null,}) {
  return _then(UnexpectedResponse(
null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SourceRequestCancelled implements SourceFailure {
  const SourceRequestCancelled();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SourceRequestCancelled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SourceFailure.cancelled()';
}


}




// dart format on

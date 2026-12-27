// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'account_failure.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AccountFailure {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AccountFailure()';
}


}

/// @nodoc
class $AccountFailureCopyWith<$Res>  {
$AccountFailureCopyWith(AccountFailure _, $Res Function(AccountFailure) __);
}



/// @nodoc


class AccountUnreachable implements AccountFailure {
  const AccountUnreachable();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountUnreachable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AccountFailure.unreachable()';
}


}




/// @nodoc


class AccountWrongCredentials implements AccountFailure {
  const AccountWrongCredentials();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountWrongCredentials);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AccountFailure.wrongCredentials()';
}


}




/// @nodoc


class AccountEmailTaken implements AccountFailure {
  const AccountEmailTaken();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountEmailTaken);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AccountFailure.emailTaken()';
}


}




/// @nodoc


class AccountInvalidEmail implements AccountFailure {
  const AccountInvalidEmail();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountInvalidEmail);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AccountFailure.invalidEmail()';
}


}




/// @nodoc


class AccountTooManyRequests implements AccountFailure {
  const AccountTooManyRequests();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountTooManyRequests);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AccountFailure.tooManyRequests()';
}


}




/// @nodoc


class AccountSignedOut implements AccountFailure {
  const AccountSignedOut();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountSignedOut);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AccountFailure.signedOut()';
}


}




/// @nodoc


class AccountChangedMeanwhile implements AccountFailure {
  const AccountChangedMeanwhile();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountChangedMeanwhile);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AccountFailure.changedMeanwhile()';
}


}




/// @nodoc


class AccountUnreadable implements AccountFailure {
  const AccountUnreadable(this.detail);
  

 final  String detail;

/// Create a copy of AccountFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountUnreadableCopyWith<AccountUnreadable> get copyWith => _$AccountUnreadableCopyWithImpl<AccountUnreadable>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountUnreadable&&(identical(other.detail, detail) || other.detail == detail));
}


@override
int get hashCode {
    return Object.hash(runtimeType,detail);
}

@override
String toString() {
    return 'AccountFailure.unreadable(detail: $detail)';
}


}

/// @nodoc
abstract mixin class $AccountUnreadableCopyWith<$Res> implements $AccountFailureCopyWith<$Res> {
  factory $AccountUnreadableCopyWith(AccountUnreadable value, $Res Function(AccountUnreadable) _then) = _$AccountUnreadableCopyWithImpl;
@useResult
$Res call({
 String detail
});




}
/// @nodoc
class _$AccountUnreadableCopyWithImpl<$Res>
    implements $AccountUnreadableCopyWith<$Res> {
  _$AccountUnreadableCopyWithImpl(this._self, this._then);

  final AccountUnreadable _self;
  final $Res Function(AccountUnreadable) _then;

/// Create a copy of AccountFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? detail = null,}) {
  return _then(AccountUnreadable(
null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on

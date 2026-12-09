// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'account.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AccountInfo {

 AccountStatus get status;/// End of the subscription, `null` when it has none.
 DateTime? get expiresAt;/// Number of screens allowed at the same time.
 int? get maxConnections;/// Number of screens in use right now.
 int? get activeConnections;/// Whether the subscription is a trial.
 bool get isTrial;/// When the subscription was created.
 DateTime? get createdAt;/// How far the server's clock is ahead of UTC. Event channels give the
/// time of their match in it.
 Duration? get serverUtcOffset;
/// Create a copy of AccountInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountInfoCopyWith<AccountInfo> get copyWith => _$AccountInfoCopyWithImpl<AccountInfo>(this as AccountInfo, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AccountInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountInfo&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.maxConnections, _this.maxConnections) || other.maxConnections == _this.maxConnections)&&(identical(other.activeConnections, _this.activeConnections) || other.activeConnections == _this.activeConnections)&&(identical(other.isTrial, _this.isTrial) || other.isTrial == _this.isTrial)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.serverUtcOffset, _this.serverUtcOffset) || other.serverUtcOffset == _this.serverUtcOffset));
}


@override
int get hashCode {
  final _this = this as AccountInfo;
  return Object.hash(runtimeType,_this.status,_this.expiresAt,_this.maxConnections,_this.activeConnections,_this.isTrial,_this.createdAt,_this.serverUtcOffset);
}

@override
String toString() {
  final _this = this as AccountInfo;
  return 'AccountInfo(status: ${_this.status}, expiresAt: ${_this.expiresAt}, maxConnections: ${_this.maxConnections}, activeConnections: ${_this.activeConnections}, isTrial: ${_this.isTrial}, createdAt: ${_this.createdAt}, serverUtcOffset: ${_this.serverUtcOffset})';
}


}

/// @nodoc
abstract mixin class $AccountInfoCopyWith<$Res>  {
  factory $AccountInfoCopyWith(AccountInfo value, $Res Function(AccountInfo) _then) = _$AccountInfoCopyWithImpl;
@useResult
$Res call({
 AccountStatus status, DateTime? expiresAt, int? maxConnections, int? activeConnections, bool isTrial, DateTime? createdAt, Duration? serverUtcOffset
});




}
/// @nodoc
class _$AccountInfoCopyWithImpl<$Res>
    implements $AccountInfoCopyWith<$Res> {
  _$AccountInfoCopyWithImpl(this._self, this._then);

  final AccountInfo _self;
  final $Res Function(AccountInfo) _then;

/// Create a copy of AccountInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? expiresAt = freezed,Object? maxConnections = freezed,Object? activeConnections = freezed,Object? isTrial = null,Object? createdAt = freezed,Object? serverUtcOffset = freezed,}) {
  return _then(AccountInfo(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AccountStatus,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,maxConnections: freezed == maxConnections ? _self.maxConnections : maxConnections // ignore: cast_nullable_to_non_nullable
as int?,activeConnections: freezed == activeConnections ? _self.activeConnections : activeConnections // ignore: cast_nullable_to_non_nullable
as int?,isTrial: null == isTrial ? _self.isTrial : isTrial // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,serverUtcOffset: freezed == serverUtcOffset ? _self.serverUtcOffset : serverUtcOffset // ignore: cast_nullable_to_non_nullable
as Duration?,
  ));
}

}



/// @nodoc


class _AccountInfo implements AccountInfo {
  const _AccountInfo({required this.status, this.expiresAt, this.maxConnections, this.activeConnections, this.isTrial = false, this.createdAt, this.serverUtcOffset});
  

@override final  AccountStatus status;
/// End of the subscription, `null` when it has none.
@override final  DateTime? expiresAt;
/// Number of screens allowed at the same time.
@override final  int? maxConnections;
/// Number of screens in use right now.
@override final  int? activeConnections;
/// Whether the subscription is a trial.
@override@JsonKey() final  bool isTrial;
/// When the subscription was created.
@override final  DateTime? createdAt;
/// How far the server's clock is ahead of UTC. Event channels give the
/// time of their match in it.
@override final  Duration? serverUtcOffset;

/// Create a copy of AccountInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccountInfoCopyWith<_AccountInfo> get copyWith => __$AccountInfoCopyWithImpl<_AccountInfo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccountInfo&&(identical(other.status, status) || other.status == status)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.maxConnections, maxConnections) || other.maxConnections == maxConnections)&&(identical(other.activeConnections, activeConnections) || other.activeConnections == activeConnections)&&(identical(other.isTrial, isTrial) || other.isTrial == isTrial)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.serverUtcOffset, serverUtcOffset) || other.serverUtcOffset == serverUtcOffset));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,expiresAt,maxConnections,activeConnections,isTrial,createdAt,serverUtcOffset);
}

@override
String toString() {
    return 'AccountInfo(status: $status, expiresAt: $expiresAt, maxConnections: $maxConnections, activeConnections: $activeConnections, isTrial: $isTrial, createdAt: $createdAt, serverUtcOffset: $serverUtcOffset)';
}


}

/// @nodoc
abstract mixin class _$AccountInfoCopyWith<$Res> implements $AccountInfoCopyWith<$Res> {
  factory _$AccountInfoCopyWith(_AccountInfo value, $Res Function(_AccountInfo) _then) = __$AccountInfoCopyWithImpl;
@override @useResult
$Res call({
 AccountStatus status, DateTime? expiresAt, int? maxConnections, int? activeConnections, bool isTrial, DateTime? createdAt, Duration? serverUtcOffset
});




}
/// @nodoc
class __$AccountInfoCopyWithImpl<$Res>
    implements _$AccountInfoCopyWith<$Res> {
  __$AccountInfoCopyWithImpl(this._self, this._then);

  final _AccountInfo _self;
  final $Res Function(_AccountInfo) _then;

/// Create a copy of AccountInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? expiresAt = freezed,Object? maxConnections = freezed,Object? activeConnections = freezed,Object? isTrial = null,Object? createdAt = freezed,Object? serverUtcOffset = freezed,}) {
  return _then(_AccountInfo(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AccountStatus,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,maxConnections: freezed == maxConnections ? _self.maxConnections : maxConnections // ignore: cast_nullable_to_non_nullable
as int?,activeConnections: freezed == activeConnections ? _self.activeConnections : activeConnections // ignore: cast_nullable_to_non_nullable
as int?,isTrial: null == isTrial ? _self.isTrial : isTrial // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,serverUtcOffset: freezed == serverUtcOffset ? _self.serverUtcOffset : serverUtcOffset // ignore: cast_nullable_to_non_nullable
as Duration?,
  ));
}


}

// dart format on

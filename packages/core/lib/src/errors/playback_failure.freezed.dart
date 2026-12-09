// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'playback_failure.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlaybackFailure {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaybackFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PlaybackFailure()';
}


}

/// @nodoc
class $PlaybackFailureCopyWith<$Res>  {
$PlaybackFailureCopyWith(PlaybackFailure _, $Res Function(PlaybackFailure) __);
}



/// @nodoc


class StreamUnreachable implements PlaybackFailure {
  const StreamUnreachable({this.detail});
  

 final  String? detail;

/// Create a copy of PlaybackFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StreamUnreachableCopyWith<StreamUnreachable> get copyWith => _$StreamUnreachableCopyWithImpl<StreamUnreachable>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StreamUnreachable&&(identical(other.detail, detail) || other.detail == detail));
}


@override
int get hashCode {
    return Object.hash(runtimeType,detail);
}

@override
String toString() {
    return 'PlaybackFailure.unreachable(detail: $detail)';
}


}

/// @nodoc
abstract mixin class $StreamUnreachableCopyWith<$Res> implements $PlaybackFailureCopyWith<$Res> {
  factory $StreamUnreachableCopyWith(StreamUnreachable value, $Res Function(StreamUnreachable) _then) = _$StreamUnreachableCopyWithImpl;
@useResult
$Res call({
 String? detail
});




}
/// @nodoc
class _$StreamUnreachableCopyWithImpl<$Res>
    implements $StreamUnreachableCopyWith<$Res> {
  _$StreamUnreachableCopyWithImpl(this._self, this._then);

  final StreamUnreachable _self;
  final $Res Function(StreamUnreachable) _then;

/// Create a copy of PlaybackFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? detail = freezed,}) {
  return _then(StreamUnreachable(
detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class StreamRefused implements PlaybackFailure {
  const StreamRefused({this.status});
  

 final  int? status;

/// Create a copy of PlaybackFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StreamRefusedCopyWith<StreamRefused> get copyWith => _$StreamRefusedCopyWithImpl<StreamRefused>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StreamRefused&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status);
}

@override
String toString() {
    return 'PlaybackFailure.refused(status: $status)';
}


}

/// @nodoc
abstract mixin class $StreamRefusedCopyWith<$Res> implements $PlaybackFailureCopyWith<$Res> {
  factory $StreamRefusedCopyWith(StreamRefused value, $Res Function(StreamRefused) _then) = _$StreamRefusedCopyWithImpl;
@useResult
$Res call({
 int? status
});




}
/// @nodoc
class _$StreamRefusedCopyWithImpl<$Res>
    implements $StreamRefusedCopyWith<$Res> {
  _$StreamRefusedCopyWithImpl(this._self, this._then);

  final StreamRefused _self;
  final $Res Function(StreamRefused) _then;

/// Create a copy of PlaybackFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? status = freezed,}) {
  return _then(StreamRefused(
status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc


class StreamNotFound implements PlaybackFailure {
  const StreamNotFound();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StreamNotFound);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PlaybackFailure.notFound()';
}


}




/// @nodoc


class StreamUnplayable implements PlaybackFailure {
  const StreamUnplayable({this.detail});
  

 final  String? detail;

/// Create a copy of PlaybackFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StreamUnplayableCopyWith<StreamUnplayable> get copyWith => _$StreamUnplayableCopyWithImpl<StreamUnplayable>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StreamUnplayable&&(identical(other.detail, detail) || other.detail == detail));
}


@override
int get hashCode {
    return Object.hash(runtimeType,detail);
}

@override
String toString() {
    return 'PlaybackFailure.unplayable(detail: $detail)';
}


}

/// @nodoc
abstract mixin class $StreamUnplayableCopyWith<$Res> implements $PlaybackFailureCopyWith<$Res> {
  factory $StreamUnplayableCopyWith(StreamUnplayable value, $Res Function(StreamUnplayable) _then) = _$StreamUnplayableCopyWithImpl;
@useResult
$Res call({
 String? detail
});




}
/// @nodoc
class _$StreamUnplayableCopyWithImpl<$Res>
    implements $StreamUnplayableCopyWith<$Res> {
  _$StreamUnplayableCopyWithImpl(this._self, this._then);

  final StreamUnplayable _self;
  final $Res Function(StreamUnplayable) _then;

/// Create a copy of PlaybackFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? detail = freezed,}) {
  return _then(StreamUnplayable(
detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class StreamInterrupted implements PlaybackFailure {
  const StreamInterrupted({this.detail});
  

 final  String? detail;

/// Create a copy of PlaybackFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StreamInterruptedCopyWith<StreamInterrupted> get copyWith => _$StreamInterruptedCopyWithImpl<StreamInterrupted>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StreamInterrupted&&(identical(other.detail, detail) || other.detail == detail));
}


@override
int get hashCode {
    return Object.hash(runtimeType,detail);
}

@override
String toString() {
    return 'PlaybackFailure.interrupted(detail: $detail)';
}


}

/// @nodoc
abstract mixin class $StreamInterruptedCopyWith<$Res> implements $PlaybackFailureCopyWith<$Res> {
  factory $StreamInterruptedCopyWith(StreamInterrupted value, $Res Function(StreamInterrupted) _then) = _$StreamInterruptedCopyWithImpl;
@useResult
$Res call({
 String? detail
});




}
/// @nodoc
class _$StreamInterruptedCopyWithImpl<$Res>
    implements $StreamInterruptedCopyWith<$Res> {
  _$StreamInterruptedCopyWithImpl(this._self, this._then);

  final StreamInterrupted _self;
  final $Res Function(StreamInterrupted) _then;

/// Create a copy of PlaybackFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? detail = freezed,}) {
  return _then(StreamInterrupted(
detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class PlaybackFailed implements PlaybackFailure {
  const PlaybackFailed(this.detail);
  

 final  String detail;

/// Create a copy of PlaybackFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaybackFailedCopyWith<PlaybackFailed> get copyWith => _$PlaybackFailedCopyWithImpl<PlaybackFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaybackFailed&&(identical(other.detail, detail) || other.detail == detail));
}


@override
int get hashCode {
    return Object.hash(runtimeType,detail);
}

@override
String toString() {
    return 'PlaybackFailure.other(detail: $detail)';
}


}

/// @nodoc
abstract mixin class $PlaybackFailedCopyWith<$Res> implements $PlaybackFailureCopyWith<$Res> {
  factory $PlaybackFailedCopyWith(PlaybackFailed value, $Res Function(PlaybackFailed) _then) = _$PlaybackFailedCopyWithImpl;
@useResult
$Res call({
 String detail
});




}
/// @nodoc
class _$PlaybackFailedCopyWithImpl<$Res>
    implements $PlaybackFailedCopyWith<$Res> {
  _$PlaybackFailedCopyWithImpl(this._self, this._then);

  final PlaybackFailed _self;
  final $Res Function(PlaybackFailed) _then;

/// Create a copy of PlaybackFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? detail = null,}) {
  return _then(PlaybackFailed(
null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on

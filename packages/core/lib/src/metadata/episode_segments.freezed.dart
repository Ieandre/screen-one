// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'episode_segments.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SkipSegment {

 SkipKind get kind; Duration get start; Duration get end;
/// Create a copy of SkipSegment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SkipSegmentCopyWith<SkipSegment> get copyWith => _$SkipSegmentCopyWithImpl<SkipSegment>(this as SkipSegment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SkipSegment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SkipSegment&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end));
}


@override
int get hashCode {
  final _this = this as SkipSegment;
  return Object.hash(runtimeType,_this.kind,_this.start,_this.end);
}

@override
String toString() {
  final _this = this as SkipSegment;
  return 'SkipSegment(kind: ${_this.kind}, start: ${_this.start}, end: ${_this.end})';
}


}

/// @nodoc
abstract mixin class $SkipSegmentCopyWith<$Res>  {
  factory $SkipSegmentCopyWith(SkipSegment value, $Res Function(SkipSegment) _then) = _$SkipSegmentCopyWithImpl;
@useResult
$Res call({
 SkipKind kind, Duration start, Duration end
});




}
/// @nodoc
class _$SkipSegmentCopyWithImpl<$Res>
    implements $SkipSegmentCopyWith<$Res> {
  _$SkipSegmentCopyWithImpl(this._self, this._then);

  final SkipSegment _self;
  final $Res Function(SkipSegment) _then;

/// Create a copy of SkipSegment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? start = null,Object? end = null,}) {
  return _then(SkipSegment(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SkipKind,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as Duration,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}

}



/// @nodoc


class _SkipSegment implements SkipSegment {
  const _SkipSegment({required this.kind, required this.start, required this.end});
  

@override final  SkipKind kind;
@override final  Duration start;
@override final  Duration end;

/// Create a copy of SkipSegment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SkipSegmentCopyWith<_SkipSegment> get copyWith => __$SkipSegmentCopyWithImpl<_SkipSegment>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SkipSegment&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,start,end);
}

@override
String toString() {
    return 'SkipSegment(kind: $kind, start: $start, end: $end)';
}


}

/// @nodoc
abstract mixin class _$SkipSegmentCopyWith<$Res> implements $SkipSegmentCopyWith<$Res> {
  factory _$SkipSegmentCopyWith(_SkipSegment value, $Res Function(_SkipSegment) _then) = __$SkipSegmentCopyWithImpl;
@override @useResult
$Res call({
 SkipKind kind, Duration start, Duration end
});




}
/// @nodoc
class __$SkipSegmentCopyWithImpl<$Res>
    implements _$SkipSegmentCopyWith<$Res> {
  __$SkipSegmentCopyWithImpl(this._self, this._then);

  final _SkipSegment _self;
  final $Res Function(_SkipSegment) _then;

/// Create a copy of SkipSegment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? start = null,Object? end = null,}) {
  return _then(_SkipSegment(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SkipKind,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as Duration,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}


}

/// @nodoc
mixin _$EpisodeSegments {

/// The length of the video they were timed on: another cut of the
/// episode does not match them. Null when it is not known.
 Duration? get duration;/// What can be skipped, in the order of the episode.
 List<SkipSegment> get skips;/// Where the end credits start.
 Duration? get credits;
/// Create a copy of EpisodeSegments
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EpisodeSegmentsCopyWith<EpisodeSegments> get copyWith => _$EpisodeSegmentsCopyWithImpl<EpisodeSegments>(this as EpisodeSegments, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EpisodeSegments;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EpisodeSegments&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&const DeepCollectionEquality().equals(other.skips, _this.skips)&&(identical(other.credits, _this.credits) || other.credits == _this.credits));
}


@override
int get hashCode {
  final _this = this as EpisodeSegments;
  return Object.hash(runtimeType,_this.duration,const DeepCollectionEquality().hash(_this.skips),_this.credits);
}

@override
String toString() {
  final _this = this as EpisodeSegments;
  return 'EpisodeSegments(duration: ${_this.duration}, skips: ${_this.skips}, credits: ${_this.credits})';
}


}

/// @nodoc
abstract mixin class $EpisodeSegmentsCopyWith<$Res>  {
  factory $EpisodeSegmentsCopyWith(EpisodeSegments value, $Res Function(EpisodeSegments) _then) = _$EpisodeSegmentsCopyWithImpl;
@useResult
$Res call({
 Duration? duration, List<SkipSegment> skips, Duration? credits
});




}
/// @nodoc
class _$EpisodeSegmentsCopyWithImpl<$Res>
    implements $EpisodeSegmentsCopyWith<$Res> {
  _$EpisodeSegmentsCopyWithImpl(this._self, this._then);

  final EpisodeSegments _self;
  final $Res Function(EpisodeSegments) _then;

/// Create a copy of EpisodeSegments
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? duration = freezed,Object? skips = null,Object? credits = freezed,}) {
  return _then(EpisodeSegments(
duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,skips: null == skips ? _self.skips : skips // ignore: cast_nullable_to_non_nullable
as List<SkipSegment>,credits: freezed == credits ? _self.credits : credits // ignore: cast_nullable_to_non_nullable
as Duration?,
  ));
}

}



/// @nodoc


class _EpisodeSegments implements EpisodeSegments {
  const _EpisodeSegments({this.duration,  List<SkipSegment> skips = const <SkipSegment>[], this.credits}): _skips = skips;
  

/// The length of the video they were timed on: another cut of the
/// episode does not match them. Null when it is not known.
@override final  Duration? duration;
/// What can be skipped, in the order of the episode.
 final  List<SkipSegment> _skips;
/// What can be skipped, in the order of the episode.
@override@JsonKey() List<SkipSegment> get skips {
  if (_skips is EqualUnmodifiableListView) return _skips;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_skips);
}

/// Where the end credits start.
@override final  Duration? credits;

/// Create a copy of EpisodeSegments
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EpisodeSegmentsCopyWith<_EpisodeSegments> get copyWith => __$EpisodeSegmentsCopyWithImpl<_EpisodeSegments>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EpisodeSegments&&(identical(other.duration, duration) || other.duration == duration)&&const DeepCollectionEquality().equals(other.skips, _skips)&&(identical(other.credits, credits) || other.credits == credits));
}


@override
int get hashCode {
    return Object.hash(runtimeType,duration,const DeepCollectionEquality().hash(_skips),credits);
}

@override
String toString() {
    return 'EpisodeSegments(duration: $duration, skips: $skips, credits: $credits)';
}


}

/// @nodoc
abstract mixin class _$EpisodeSegmentsCopyWith<$Res> implements $EpisodeSegmentsCopyWith<$Res> {
  factory _$EpisodeSegmentsCopyWith(_EpisodeSegments value, $Res Function(_EpisodeSegments) _then) = __$EpisodeSegmentsCopyWithImpl;
@override @useResult
$Res call({
 Duration? duration, List<SkipSegment> skips, Duration? credits
});




}
/// @nodoc
class __$EpisodeSegmentsCopyWithImpl<$Res>
    implements _$EpisodeSegmentsCopyWith<$Res> {
  __$EpisodeSegmentsCopyWithImpl(this._self, this._then);

  final _EpisodeSegments _self;
  final $Res Function(_EpisodeSegments) _then;

/// Create a copy of EpisodeSegments
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? duration = freezed,Object? skips = null,Object? credits = freezed,}) {
  return _then(_EpisodeSegments(
duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,skips: null == skips ? _self._skips : skips // ignore: cast_nullable_to_non_nullable
as List<SkipSegment>,credits: freezed == credits ? _self.credits : credits // ignore: cast_nullable_to_non_nullable
as Duration?,
  ));
}


}

// dart format on

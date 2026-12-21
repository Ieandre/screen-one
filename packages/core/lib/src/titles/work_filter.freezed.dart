// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'work_filter.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WorkFilter {

/// ISO 639-1 codes of the original languages kept; all when empty.
 Set<String> get originalLanguages;/// The fewest votes its rating may have.
 int? get minVotes;/// The most votes its rating may have.
 int? get maxVotes;/// The lowest rating it may have, out of 10.
 double? get minRating;/// Released on that day or after.
 DateTime? get releasedFrom;/// Released before that day.
 DateTime? get releasedBefore;/// Only the works with a version in 4K.
 bool get uhd;/// The genres left out.
 Set<Genre> get withoutGenres;/// Only among the first [among] works of the order, in the languages
/// asked: a filter few works pass would otherwise go through the whole
/// catalog, which takes seconds on a weak device.
 int? get among;
/// Create a copy of WorkFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkFilterCopyWith<WorkFilter> get copyWith => _$WorkFilterCopyWithImpl<WorkFilter>(this as WorkFilter, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WorkFilter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkFilter&&const DeepCollectionEquality().equals(other.originalLanguages, _this.originalLanguages)&&(identical(other.minVotes, _this.minVotes) || other.minVotes == _this.minVotes)&&(identical(other.maxVotes, _this.maxVotes) || other.maxVotes == _this.maxVotes)&&(identical(other.minRating, _this.minRating) || other.minRating == _this.minRating)&&(identical(other.releasedFrom, _this.releasedFrom) || other.releasedFrom == _this.releasedFrom)&&(identical(other.releasedBefore, _this.releasedBefore) || other.releasedBefore == _this.releasedBefore)&&(identical(other.uhd, _this.uhd) || other.uhd == _this.uhd)&&const DeepCollectionEquality().equals(other.withoutGenres, _this.withoutGenres)&&(identical(other.among, _this.among) || other.among == _this.among));
}


@override
int get hashCode {
  final _this = this as WorkFilter;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.originalLanguages),_this.minVotes,_this.maxVotes,_this.minRating,_this.releasedFrom,_this.releasedBefore,_this.uhd,const DeepCollectionEquality().hash(_this.withoutGenres),_this.among);
}

@override
String toString() {
  final _this = this as WorkFilter;
  return 'WorkFilter(originalLanguages: ${_this.originalLanguages}, minVotes: ${_this.minVotes}, maxVotes: ${_this.maxVotes}, minRating: ${_this.minRating}, releasedFrom: ${_this.releasedFrom}, releasedBefore: ${_this.releasedBefore}, uhd: ${_this.uhd}, withoutGenres: ${_this.withoutGenres}, among: ${_this.among})';
}


}

/// @nodoc
abstract mixin class $WorkFilterCopyWith<$Res>  {
  factory $WorkFilterCopyWith(WorkFilter value, $Res Function(WorkFilter) _then) = _$WorkFilterCopyWithImpl;
@useResult
$Res call({
 Set<String> originalLanguages, int? minVotes, int? maxVotes, double? minRating, DateTime? releasedFrom, DateTime? releasedBefore, bool uhd, Set<Genre> withoutGenres, int? among
});




}
/// @nodoc
class _$WorkFilterCopyWithImpl<$Res>
    implements $WorkFilterCopyWith<$Res> {
  _$WorkFilterCopyWithImpl(this._self, this._then);

  final WorkFilter _self;
  final $Res Function(WorkFilter) _then;

/// Create a copy of WorkFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? originalLanguages = null,Object? minVotes = freezed,Object? maxVotes = freezed,Object? minRating = freezed,Object? releasedFrom = freezed,Object? releasedBefore = freezed,Object? uhd = null,Object? withoutGenres = null,Object? among = freezed,}) {
  return _then(WorkFilter(
originalLanguages: null == originalLanguages ? _self.originalLanguages : originalLanguages // ignore: cast_nullable_to_non_nullable
as Set<String>,minVotes: freezed == minVotes ? _self.minVotes : minVotes // ignore: cast_nullable_to_non_nullable
as int?,maxVotes: freezed == maxVotes ? _self.maxVotes : maxVotes // ignore: cast_nullable_to_non_nullable
as int?,minRating: freezed == minRating ? _self.minRating : minRating // ignore: cast_nullable_to_non_nullable
as double?,releasedFrom: freezed == releasedFrom ? _self.releasedFrom : releasedFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,releasedBefore: freezed == releasedBefore ? _self.releasedBefore : releasedBefore // ignore: cast_nullable_to_non_nullable
as DateTime?,uhd: null == uhd ? _self.uhd : uhd // ignore: cast_nullable_to_non_nullable
as bool,withoutGenres: null == withoutGenres ? _self.withoutGenres : withoutGenres // ignore: cast_nullable_to_non_nullable
as Set<Genre>,among: freezed == among ? _self.among : among // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}



/// @nodoc


class _WorkFilter implements WorkFilter {
  const _WorkFilter({ Set<String> originalLanguages = const <String>{}, this.minVotes, this.maxVotes, this.minRating, this.releasedFrom, this.releasedBefore, this.uhd = false,  Set<Genre> withoutGenres = const <Genre>{}, this.among}): _originalLanguages = originalLanguages,_withoutGenres = withoutGenres;
  

/// ISO 639-1 codes of the original languages kept; all when empty.
 final  Set<String> _originalLanguages;
/// ISO 639-1 codes of the original languages kept; all when empty.
@override@JsonKey() Set<String> get originalLanguages {
  if (_originalLanguages is EqualUnmodifiableSetView) return _originalLanguages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_originalLanguages);
}

/// The fewest votes its rating may have.
@override final  int? minVotes;
/// The most votes its rating may have.
@override final  int? maxVotes;
/// The lowest rating it may have, out of 10.
@override final  double? minRating;
/// Released on that day or after.
@override final  DateTime? releasedFrom;
/// Released before that day.
@override final  DateTime? releasedBefore;
/// Only the works with a version in 4K.
@override@JsonKey() final  bool uhd;
/// The genres left out.
 final  Set<Genre> _withoutGenres;
/// The genres left out.
@override@JsonKey() Set<Genre> get withoutGenres {
  if (_withoutGenres is EqualUnmodifiableSetView) return _withoutGenres;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_withoutGenres);
}

/// Only among the first [among] works of the order, in the languages
/// asked: a filter few works pass would otherwise go through the whole
/// catalog, which takes seconds on a weak device.
@override final  int? among;

/// Create a copy of WorkFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkFilterCopyWith<_WorkFilter> get copyWith => __$WorkFilterCopyWithImpl<_WorkFilter>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkFilter&&const DeepCollectionEquality().equals(other.originalLanguages, _originalLanguages)&&(identical(other.minVotes, minVotes) || other.minVotes == minVotes)&&(identical(other.maxVotes, maxVotes) || other.maxVotes == maxVotes)&&(identical(other.minRating, minRating) || other.minRating == minRating)&&(identical(other.releasedFrom, releasedFrom) || other.releasedFrom == releasedFrom)&&(identical(other.releasedBefore, releasedBefore) || other.releasedBefore == releasedBefore)&&(identical(other.uhd, uhd) || other.uhd == uhd)&&const DeepCollectionEquality().equals(other.withoutGenres, _withoutGenres)&&(identical(other.among, among) || other.among == among));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_originalLanguages),minVotes,maxVotes,minRating,releasedFrom,releasedBefore,uhd,const DeepCollectionEquality().hash(_withoutGenres),among);
}

@override
String toString() {
    return 'WorkFilter(originalLanguages: $originalLanguages, minVotes: $minVotes, maxVotes: $maxVotes, minRating: $minRating, releasedFrom: $releasedFrom, releasedBefore: $releasedBefore, uhd: $uhd, withoutGenres: $withoutGenres, among: $among)';
}


}

/// @nodoc
abstract mixin class _$WorkFilterCopyWith<$Res> implements $WorkFilterCopyWith<$Res> {
  factory _$WorkFilterCopyWith(_WorkFilter value, $Res Function(_WorkFilter) _then) = __$WorkFilterCopyWithImpl;
@override @useResult
$Res call({
 Set<String> originalLanguages, int? minVotes, int? maxVotes, double? minRating, DateTime? releasedFrom, DateTime? releasedBefore, bool uhd, Set<Genre> withoutGenres, int? among
});




}
/// @nodoc
class __$WorkFilterCopyWithImpl<$Res>
    implements _$WorkFilterCopyWith<$Res> {
  __$WorkFilterCopyWithImpl(this._self, this._then);

  final _WorkFilter _self;
  final $Res Function(_WorkFilter) _then;

/// Create a copy of WorkFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? originalLanguages = null,Object? minVotes = freezed,Object? maxVotes = freezed,Object? minRating = freezed,Object? releasedFrom = freezed,Object? releasedBefore = freezed,Object? uhd = null,Object? withoutGenres = null,Object? among = freezed,}) {
  return _then(_WorkFilter(
originalLanguages: null == originalLanguages ? _self._originalLanguages : originalLanguages // ignore: cast_nullable_to_non_nullable
as Set<String>,minVotes: freezed == minVotes ? _self.minVotes : minVotes // ignore: cast_nullable_to_non_nullable
as int?,maxVotes: freezed == maxVotes ? _self.maxVotes : maxVotes // ignore: cast_nullable_to_non_nullable
as int?,minRating: freezed == minRating ? _self.minRating : minRating // ignore: cast_nullable_to_non_nullable
as double?,releasedFrom: freezed == releasedFrom ? _self.releasedFrom : releasedFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,releasedBefore: freezed == releasedBefore ? _self.releasedBefore : releasedBefore // ignore: cast_nullable_to_non_nullable
as DateTime?,uhd: null == uhd ? _self.uhd : uhd // ignore: cast_nullable_to_non_nullable
as bool,withoutGenres: null == withoutGenres ? _self._withoutGenres : withoutGenres // ignore: cast_nullable_to_non_nullable
as Set<Genre>,among: freezed == among ? _self.among : among // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on

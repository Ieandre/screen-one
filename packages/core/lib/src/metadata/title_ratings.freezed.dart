// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'title_ratings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ImdbRating {

/// The average, out of 10.
 double get average;/// How many votes make it.
 int get votes;
/// Create a copy of ImdbRating
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImdbRatingCopyWith<ImdbRating> get copyWith => _$ImdbRatingCopyWithImpl<ImdbRating>(this as ImdbRating, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ImdbRating;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImdbRating&&(identical(other.average, _this.average) || other.average == _this.average)&&(identical(other.votes, _this.votes) || other.votes == _this.votes));
}


@override
int get hashCode {
  final _this = this as ImdbRating;
  return Object.hash(runtimeType,_this.average,_this.votes);
}

@override
String toString() {
  final _this = this as ImdbRating;
  return 'ImdbRating(average: ${_this.average}, votes: ${_this.votes})';
}


}

/// @nodoc
abstract mixin class $ImdbRatingCopyWith<$Res>  {
  factory $ImdbRatingCopyWith(ImdbRating value, $Res Function(ImdbRating) _then) = _$ImdbRatingCopyWithImpl;
@useResult
$Res call({
 double average, int votes
});




}
/// @nodoc
class _$ImdbRatingCopyWithImpl<$Res>
    implements $ImdbRatingCopyWith<$Res> {
  _$ImdbRatingCopyWithImpl(this._self, this._then);

  final ImdbRating _self;
  final $Res Function(ImdbRating) _then;

/// Create a copy of ImdbRating
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? average = null,Object? votes = null,}) {
  return _then(ImdbRating(
average: null == average ? _self.average : average // ignore: cast_nullable_to_non_nullable
as double,votes: null == votes ? _self.votes : votes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc


class _ImdbRating implements ImdbRating {
  const _ImdbRating({required this.average, required this.votes});
  

/// The average, out of 10.
@override final  double average;
/// How many votes make it.
@override final  int votes;

/// Create a copy of ImdbRating
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImdbRatingCopyWith<_ImdbRating> get copyWith => __$ImdbRatingCopyWithImpl<_ImdbRating>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImdbRating&&(identical(other.average, average) || other.average == average)&&(identical(other.votes, votes) || other.votes == votes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,average,votes);
}

@override
String toString() {
    return 'ImdbRating(average: $average, votes: $votes)';
}


}

/// @nodoc
abstract mixin class _$ImdbRatingCopyWith<$Res> implements $ImdbRatingCopyWith<$Res> {
  factory _$ImdbRatingCopyWith(_ImdbRating value, $Res Function(_ImdbRating) _then) = __$ImdbRatingCopyWithImpl;
@override @useResult
$Res call({
 double average, int votes
});




}
/// @nodoc
class __$ImdbRatingCopyWithImpl<$Res>
    implements _$ImdbRatingCopyWith<$Res> {
  __$ImdbRatingCopyWithImpl(this._self, this._then);

  final _ImdbRating _self;
  final $Res Function(_ImdbRating) _then;

/// Create a copy of ImdbRating
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? average = null,Object? votes = null,}) {
  return _then(_ImdbRating(
average: null == average ? _self.average : average // ignore: cast_nullable_to_non_nullable
as double,votes: null == votes ? _self.votes : votes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PressRatings {

/// The share of good reviews on Rotten Tomatoes, out of 100.
 int? get rottenTomatoes;/// The score of Metacritic, out of 100.
 int? get metacritic;
/// Create a copy of PressRatings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PressRatingsCopyWith<PressRatings> get copyWith => _$PressRatingsCopyWithImpl<PressRatings>(this as PressRatings, _$identity);

  /// Serializes this PressRatings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PressRatings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PressRatings&&(identical(other.rottenTomatoes, _this.rottenTomatoes) || other.rottenTomatoes == _this.rottenTomatoes)&&(identical(other.metacritic, _this.metacritic) || other.metacritic == _this.metacritic));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PressRatings;
  return Object.hash(runtimeType,_this.rottenTomatoes,_this.metacritic);
}

@override
String toString() {
  final _this = this as PressRatings;
  return 'PressRatings(rottenTomatoes: ${_this.rottenTomatoes}, metacritic: ${_this.metacritic})';
}


}

/// @nodoc
abstract mixin class $PressRatingsCopyWith<$Res>  {
  factory $PressRatingsCopyWith(PressRatings value, $Res Function(PressRatings) _then) = _$PressRatingsCopyWithImpl;
@useResult
$Res call({
 int? rottenTomatoes, int? metacritic
});




}
/// @nodoc
class _$PressRatingsCopyWithImpl<$Res>
    implements $PressRatingsCopyWith<$Res> {
  _$PressRatingsCopyWithImpl(this._self, this._then);

  final PressRatings _self;
  final $Res Function(PressRatings) _then;

/// Create a copy of PressRatings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rottenTomatoes = freezed,Object? metacritic = freezed,}) {
  return _then(PressRatings(
rottenTomatoes: freezed == rottenTomatoes ? _self.rottenTomatoes : rottenTomatoes // ignore: cast_nullable_to_non_nullable
as int?,metacritic: freezed == metacritic ? _self.metacritic : metacritic // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _PressRatings implements PressRatings {
  const _PressRatings({this.rottenTomatoes, this.metacritic});
  factory _PressRatings.fromJson(Map<String, dynamic> json) => _$PressRatingsFromJson(json);

/// The share of good reviews on Rotten Tomatoes, out of 100.
@override final  int? rottenTomatoes;
/// The score of Metacritic, out of 100.
@override final  int? metacritic;

/// Create a copy of PressRatings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PressRatingsCopyWith<_PressRatings> get copyWith => __$PressRatingsCopyWithImpl<_PressRatings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PressRatingsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PressRatings&&(identical(other.rottenTomatoes, rottenTomatoes) || other.rottenTomatoes == rottenTomatoes)&&(identical(other.metacritic, metacritic) || other.metacritic == metacritic));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,rottenTomatoes,metacritic);
}

@override
String toString() {
    return 'PressRatings(rottenTomatoes: $rottenTomatoes, metacritic: $metacritic)';
}


}

/// @nodoc
abstract mixin class _$PressRatingsCopyWith<$Res> implements $PressRatingsCopyWith<$Res> {
  factory _$PressRatingsCopyWith(_PressRatings value, $Res Function(_PressRatings) _then) = __$PressRatingsCopyWithImpl;
@override @useResult
$Res call({
 int? rottenTomatoes, int? metacritic
});




}
/// @nodoc
class __$PressRatingsCopyWithImpl<$Res>
    implements _$PressRatingsCopyWith<$Res> {
  __$PressRatingsCopyWithImpl(this._self, this._then);

  final _PressRatings _self;
  final $Res Function(_PressRatings) _then;

/// Create a copy of PressRatings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rottenTomatoes = freezed,Object? metacritic = freezed,}) {
  return _then(_PressRatings(
rottenTomatoes: freezed == rottenTomatoes ? _self.rottenTomatoes : rottenTomatoes // ignore: cast_nullable_to_non_nullable
as int?,metacritic: freezed == metacritic ? _self.metacritic : metacritic // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$ImdbTitle {

/// [CatalogKind.movie] or [CatalogKind.series].
 CatalogKind get kind;/// Its identifier in the metadata source.
 int get id;/// The work of the catalog matched with it.
 WorkKey get work;/// The number of its identifier on IMDb (`tt0110912` is 110912); null
/// when it is not known, or when IMDb does not have the title.
 int? get imdb;/// Its rating on IMDb, if any.
 ImdbRating? get rating;
/// Create a copy of ImdbTitle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImdbTitleCopyWith<ImdbTitle> get copyWith => _$ImdbTitleCopyWithImpl<ImdbTitle>(this as ImdbTitle, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ImdbTitle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImdbTitle&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.work, _this.work) || other.work == _this.work)&&(identical(other.imdb, _this.imdb) || other.imdb == _this.imdb)&&(identical(other.rating, _this.rating) || other.rating == _this.rating));
}


@override
int get hashCode {
  final _this = this as ImdbTitle;
  return Object.hash(runtimeType,_this.kind,_this.id,_this.work,_this.imdb,_this.rating);
}

@override
String toString() {
  final _this = this as ImdbTitle;
  return 'ImdbTitle(kind: ${_this.kind}, id: ${_this.id}, work: ${_this.work}, imdb: ${_this.imdb}, rating: ${_this.rating})';
}


}

/// @nodoc
abstract mixin class $ImdbTitleCopyWith<$Res>  {
  factory $ImdbTitleCopyWith(ImdbTitle value, $Res Function(ImdbTitle) _then) = _$ImdbTitleCopyWithImpl;
@useResult
$Res call({
 CatalogKind kind, int id, WorkKey work, int? imdb, ImdbRating? rating
});


$ImdbRatingCopyWith<$Res>? get rating;

}
/// @nodoc
class _$ImdbTitleCopyWithImpl<$Res>
    implements $ImdbTitleCopyWith<$Res> {
  _$ImdbTitleCopyWithImpl(this._self, this._then);

  final ImdbTitle _self;
  final $Res Function(ImdbTitle) _then;

/// Create a copy of ImdbTitle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? id = null,Object? work = null,Object? imdb = freezed,Object? rating = freezed,}) {
  return _then(ImdbTitle(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CatalogKind,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,work: null == work ? _self.work : work // ignore: cast_nullable_to_non_nullable
as WorkKey,imdb: freezed == imdb ? _self.imdb : imdb // ignore: cast_nullable_to_non_nullable
as int?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as ImdbRating?,
  ));
}
/// Create a copy of ImdbTitle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImdbRatingCopyWith<$Res>? get rating {
    if (_self.rating == null) {
    return null;
  }

  return $ImdbRatingCopyWith<$Res>(_self.rating!, (value) {
    return _then(_self.copyWith(rating: value));
  });
}
}



/// @nodoc


class _ImdbTitle implements ImdbTitle {
  const _ImdbTitle({required this.kind, required this.id, required this.work, this.imdb, this.rating});
  

/// [CatalogKind.movie] or [CatalogKind.series].
@override final  CatalogKind kind;
/// Its identifier in the metadata source.
@override final  int id;
/// The work of the catalog matched with it.
@override final  WorkKey work;
/// The number of its identifier on IMDb (`tt0110912` is 110912); null
/// when it is not known, or when IMDb does not have the title.
@override final  int? imdb;
/// Its rating on IMDb, if any.
@override final  ImdbRating? rating;

/// Create a copy of ImdbTitle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImdbTitleCopyWith<_ImdbTitle> get copyWith => __$ImdbTitleCopyWithImpl<_ImdbTitle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImdbTitle&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.id, id) || other.id == id)&&(identical(other.work, work) || other.work == work)&&(identical(other.imdb, imdb) || other.imdb == imdb)&&(identical(other.rating, rating) || other.rating == rating));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,id,work,imdb,rating);
}

@override
String toString() {
    return 'ImdbTitle(kind: $kind, id: $id, work: $work, imdb: $imdb, rating: $rating)';
}


}

/// @nodoc
abstract mixin class _$ImdbTitleCopyWith<$Res> implements $ImdbTitleCopyWith<$Res> {
  factory _$ImdbTitleCopyWith(_ImdbTitle value, $Res Function(_ImdbTitle) _then) = __$ImdbTitleCopyWithImpl;
@override @useResult
$Res call({
 CatalogKind kind, int id, WorkKey work, int? imdb, ImdbRating? rating
});


@override $ImdbRatingCopyWith<$Res>? get rating;

}
/// @nodoc
class __$ImdbTitleCopyWithImpl<$Res>
    implements _$ImdbTitleCopyWith<$Res> {
  __$ImdbTitleCopyWithImpl(this._self, this._then);

  final _ImdbTitle _self;
  final $Res Function(_ImdbTitle) _then;

/// Create a copy of ImdbTitle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? id = null,Object? work = null,Object? imdb = freezed,Object? rating = freezed,}) {
  return _then(_ImdbTitle(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CatalogKind,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,work: null == work ? _self.work : work // ignore: cast_nullable_to_non_nullable
as WorkKey,imdb: freezed == imdb ? _self.imdb : imdb // ignore: cast_nullable_to_non_nullable
as int?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as ImdbRating?,
  ));
}

/// Create a copy of ImdbTitle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImdbRatingCopyWith<$Res>? get rating {
    if (_self.rating == null) {
    return null;
  }

  return $ImdbRatingCopyWith<$Res>(_self.rating!, (value) {
    return _then(_self.copyWith(rating: value));
  });
}
}

// dart format on

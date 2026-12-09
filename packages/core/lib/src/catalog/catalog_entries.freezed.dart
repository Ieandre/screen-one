// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalog_entries.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CatalogCategory {

 String get id; String get name; CatalogKind get kind;
/// Create a copy of CatalogCategory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogCategoryCopyWith<CatalogCategory> get copyWith => _$CatalogCategoryCopyWithImpl<CatalogCategory>(this as CatalogCategory, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CatalogCategory;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogCategory&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.kind, _this.kind) || other.kind == _this.kind));
}


@override
int get hashCode {
  final _this = this as CatalogCategory;
  return Object.hash(runtimeType,_this.id,_this.name,_this.kind);
}

@override
String toString() {
  final _this = this as CatalogCategory;
  return 'CatalogCategory(id: ${_this.id}, name: ${_this.name}, kind: ${_this.kind})';
}


}

/// @nodoc
abstract mixin class $CatalogCategoryCopyWith<$Res>  {
  factory $CatalogCategoryCopyWith(CatalogCategory value, $Res Function(CatalogCategory) _then) = _$CatalogCategoryCopyWithImpl;
@useResult
$Res call({
 String id, String name, CatalogKind kind
});




}
/// @nodoc
class _$CatalogCategoryCopyWithImpl<$Res>
    implements $CatalogCategoryCopyWith<$Res> {
  _$CatalogCategoryCopyWithImpl(this._self, this._then);

  final CatalogCategory _self;
  final $Res Function(CatalogCategory) _then;

/// Create a copy of CatalogCategory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? kind = null,}) {
  return _then(CatalogCategory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CatalogKind,
  ));
}

}



/// @nodoc


class _CatalogCategory implements CatalogCategory {
  const _CatalogCategory({required this.id, required this.name, required this.kind});
  

@override final  String id;
@override final  String name;
@override final  CatalogKind kind;

/// Create a copy of CatalogCategory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogCategoryCopyWith<_CatalogCategory> get copyWith => __$CatalogCategoryCopyWithImpl<_CatalogCategory>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogCategory&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,kind);
}

@override
String toString() {
    return 'CatalogCategory(id: $id, name: $name, kind: $kind)';
}


}

/// @nodoc
abstract mixin class _$CatalogCategoryCopyWith<$Res> implements $CatalogCategoryCopyWith<$Res> {
  factory _$CatalogCategoryCopyWith(_CatalogCategory value, $Res Function(_CatalogCategory) _then) = __$CatalogCategoryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, CatalogKind kind
});




}
/// @nodoc
class __$CatalogCategoryCopyWithImpl<$Res>
    implements _$CatalogCategoryCopyWith<$Res> {
  __$CatalogCategoryCopyWithImpl(this._self, this._then);

  final _CatalogCategory _self;
  final $Res Function(_CatalogCategory) _then;

/// Create a copy of CatalogCategory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? kind = null,}) {
  return _then(_CatalogCategory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CatalogKind,
  ));
}


}

/// @nodoc
mixin _$LiveEntry {

 int get streamId; String get name; String? get categoryId;/// The provider's channel number.
 int? get number; Uri? get logo;/// Identifier of the channel in the TV guide.
 String? get guideId; DateTime? get addedAt;/// Days of past programs the provider keeps, 0 when it keeps none.
 int get archiveDays;
/// Create a copy of LiveEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveEntryCopyWith<LiveEntry> get copyWith => _$LiveEntryCopyWithImpl<LiveEntry>(this as LiveEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LiveEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveEntry&&(identical(other.streamId, _this.streamId) || other.streamId == _this.streamId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.logo, _this.logo) || other.logo == _this.logo)&&(identical(other.guideId, _this.guideId) || other.guideId == _this.guideId)&&(identical(other.addedAt, _this.addedAt) || other.addedAt == _this.addedAt)&&(identical(other.archiveDays, _this.archiveDays) || other.archiveDays == _this.archiveDays));
}


@override
int get hashCode {
  final _this = this as LiveEntry;
  return Object.hash(runtimeType,_this.streamId,_this.name,_this.categoryId,_this.number,_this.logo,_this.guideId,_this.addedAt,_this.archiveDays);
}

@override
String toString() {
  final _this = this as LiveEntry;
  return 'LiveEntry(streamId: ${_this.streamId}, name: ${_this.name}, categoryId: ${_this.categoryId}, number: ${_this.number}, logo: ${_this.logo}, guideId: ${_this.guideId}, addedAt: ${_this.addedAt}, archiveDays: ${_this.archiveDays})';
}


}

/// @nodoc
abstract mixin class $LiveEntryCopyWith<$Res>  {
  factory $LiveEntryCopyWith(LiveEntry value, $Res Function(LiveEntry) _then) = _$LiveEntryCopyWithImpl;
@useResult
$Res call({
 int streamId, String name, String? categoryId, int? number, Uri? logo, String? guideId, DateTime? addedAt, int archiveDays
});




}
/// @nodoc
class _$LiveEntryCopyWithImpl<$Res>
    implements $LiveEntryCopyWith<$Res> {
  _$LiveEntryCopyWithImpl(this._self, this._then);

  final LiveEntry _self;
  final $Res Function(LiveEntry) _then;

/// Create a copy of LiveEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? streamId = null,Object? name = null,Object? categoryId = freezed,Object? number = freezed,Object? logo = freezed,Object? guideId = freezed,Object? addedAt = freezed,Object? archiveDays = null,}) {
  return _then(LiveEntry(
streamId: null == streamId ? _self.streamId : streamId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,number: freezed == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int?,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as Uri?,guideId: freezed == guideId ? _self.guideId : guideId // ignore: cast_nullable_to_non_nullable
as String?,addedAt: freezed == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,archiveDays: null == archiveDays ? _self.archiveDays : archiveDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc


class _LiveEntry implements LiveEntry {
  const _LiveEntry({required this.streamId, required this.name, this.categoryId, this.number, this.logo, this.guideId, this.addedAt, this.archiveDays = 0});
  

@override final  int streamId;
@override final  String name;
@override final  String? categoryId;
/// The provider's channel number.
@override final  int? number;
@override final  Uri? logo;
/// Identifier of the channel in the TV guide.
@override final  String? guideId;
@override final  DateTime? addedAt;
/// Days of past programs the provider keeps, 0 when it keeps none.
@override@JsonKey() final  int archiveDays;

/// Create a copy of LiveEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LiveEntryCopyWith<_LiveEntry> get copyWith => __$LiveEntryCopyWithImpl<_LiveEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LiveEntry&&(identical(other.streamId, streamId) || other.streamId == streamId)&&(identical(other.name, name) || other.name == name)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.number, number) || other.number == number)&&(identical(other.logo, logo) || other.logo == logo)&&(identical(other.guideId, guideId) || other.guideId == guideId)&&(identical(other.addedAt, addedAt) || other.addedAt == addedAt)&&(identical(other.archiveDays, archiveDays) || other.archiveDays == archiveDays));
}


@override
int get hashCode {
    return Object.hash(runtimeType,streamId,name,categoryId,number,logo,guideId,addedAt,archiveDays);
}

@override
String toString() {
    return 'LiveEntry(streamId: $streamId, name: $name, categoryId: $categoryId, number: $number, logo: $logo, guideId: $guideId, addedAt: $addedAt, archiveDays: $archiveDays)';
}


}

/// @nodoc
abstract mixin class _$LiveEntryCopyWith<$Res> implements $LiveEntryCopyWith<$Res> {
  factory _$LiveEntryCopyWith(_LiveEntry value, $Res Function(_LiveEntry) _then) = __$LiveEntryCopyWithImpl;
@override @useResult
$Res call({
 int streamId, String name, String? categoryId, int? number, Uri? logo, String? guideId, DateTime? addedAt, int archiveDays
});




}
/// @nodoc
class __$LiveEntryCopyWithImpl<$Res>
    implements _$LiveEntryCopyWith<$Res> {
  __$LiveEntryCopyWithImpl(this._self, this._then);

  final _LiveEntry _self;
  final $Res Function(_LiveEntry) _then;

/// Create a copy of LiveEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? streamId = null,Object? name = null,Object? categoryId = freezed,Object? number = freezed,Object? logo = freezed,Object? guideId = freezed,Object? addedAt = freezed,Object? archiveDays = null,}) {
  return _then(_LiveEntry(
streamId: null == streamId ? _self.streamId : streamId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,number: freezed == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int?,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as Uri?,guideId: freezed == guideId ? _self.guideId : guideId // ignore: cast_nullable_to_non_nullable
as String?,addedAt: freezed == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,archiveDays: null == archiveDays ? _self.archiveDays : archiveDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$MovieEntry {

 int get streamId; String get name; String? get categoryId; Uri? get poster;/// The provider's rating, out of 10.
 double? get rating; DateTime? get addedAt;/// File extension of the video (`mkv`, `mp4`…), needed to play it.
 String? get containerExtension;
/// Create a copy of MovieEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MovieEntryCopyWith<MovieEntry> get copyWith => _$MovieEntryCopyWithImpl<MovieEntry>(this as MovieEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MovieEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MovieEntry&&(identical(other.streamId, _this.streamId) || other.streamId == _this.streamId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.poster, _this.poster) || other.poster == _this.poster)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.addedAt, _this.addedAt) || other.addedAt == _this.addedAt)&&(identical(other.containerExtension, _this.containerExtension) || other.containerExtension == _this.containerExtension));
}


@override
int get hashCode {
  final _this = this as MovieEntry;
  return Object.hash(runtimeType,_this.streamId,_this.name,_this.categoryId,_this.poster,_this.rating,_this.addedAt,_this.containerExtension);
}

@override
String toString() {
  final _this = this as MovieEntry;
  return 'MovieEntry(streamId: ${_this.streamId}, name: ${_this.name}, categoryId: ${_this.categoryId}, poster: ${_this.poster}, rating: ${_this.rating}, addedAt: ${_this.addedAt}, containerExtension: ${_this.containerExtension})';
}


}

/// @nodoc
abstract mixin class $MovieEntryCopyWith<$Res>  {
  factory $MovieEntryCopyWith(MovieEntry value, $Res Function(MovieEntry) _then) = _$MovieEntryCopyWithImpl;
@useResult
$Res call({
 int streamId, String name, String? categoryId, Uri? poster, double? rating, DateTime? addedAt, String? containerExtension
});




}
/// @nodoc
class _$MovieEntryCopyWithImpl<$Res>
    implements $MovieEntryCopyWith<$Res> {
  _$MovieEntryCopyWithImpl(this._self, this._then);

  final MovieEntry _self;
  final $Res Function(MovieEntry) _then;

/// Create a copy of MovieEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? streamId = null,Object? name = null,Object? categoryId = freezed,Object? poster = freezed,Object? rating = freezed,Object? addedAt = freezed,Object? containerExtension = freezed,}) {
  return _then(MovieEntry(
streamId: null == streamId ? _self.streamId : streamId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,poster: freezed == poster ? _self.poster : poster // ignore: cast_nullable_to_non_nullable
as Uri?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,addedAt: freezed == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,containerExtension: freezed == containerExtension ? _self.containerExtension : containerExtension // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}



/// @nodoc


class _MovieEntry implements MovieEntry {
  const _MovieEntry({required this.streamId, required this.name, this.categoryId, this.poster, this.rating, this.addedAt, this.containerExtension});
  

@override final  int streamId;
@override final  String name;
@override final  String? categoryId;
@override final  Uri? poster;
/// The provider's rating, out of 10.
@override final  double? rating;
@override final  DateTime? addedAt;
/// File extension of the video (`mkv`, `mp4`…), needed to play it.
@override final  String? containerExtension;

/// Create a copy of MovieEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MovieEntryCopyWith<_MovieEntry> get copyWith => __$MovieEntryCopyWithImpl<_MovieEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MovieEntry&&(identical(other.streamId, streamId) || other.streamId == streamId)&&(identical(other.name, name) || other.name == name)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.poster, poster) || other.poster == poster)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.addedAt, addedAt) || other.addedAt == addedAt)&&(identical(other.containerExtension, containerExtension) || other.containerExtension == containerExtension));
}


@override
int get hashCode {
    return Object.hash(runtimeType,streamId,name,categoryId,poster,rating,addedAt,containerExtension);
}

@override
String toString() {
    return 'MovieEntry(streamId: $streamId, name: $name, categoryId: $categoryId, poster: $poster, rating: $rating, addedAt: $addedAt, containerExtension: $containerExtension)';
}


}

/// @nodoc
abstract mixin class _$MovieEntryCopyWith<$Res> implements $MovieEntryCopyWith<$Res> {
  factory _$MovieEntryCopyWith(_MovieEntry value, $Res Function(_MovieEntry) _then) = __$MovieEntryCopyWithImpl;
@override @useResult
$Res call({
 int streamId, String name, String? categoryId, Uri? poster, double? rating, DateTime? addedAt, String? containerExtension
});




}
/// @nodoc
class __$MovieEntryCopyWithImpl<$Res>
    implements _$MovieEntryCopyWith<$Res> {
  __$MovieEntryCopyWithImpl(this._self, this._then);

  final _MovieEntry _self;
  final $Res Function(_MovieEntry) _then;

/// Create a copy of MovieEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? streamId = null,Object? name = null,Object? categoryId = freezed,Object? poster = freezed,Object? rating = freezed,Object? addedAt = freezed,Object? containerExtension = freezed,}) {
  return _then(_MovieEntry(
streamId: null == streamId ? _self.streamId : streamId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,poster: freezed == poster ? _self.poster : poster // ignore: cast_nullable_to_non_nullable
as Uri?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,addedAt: freezed == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,containerExtension: freezed == containerExtension ? _self.containerExtension : containerExtension // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$SeriesEntry {

 int get seriesId; String get name; String? get categoryId; Uri? get cover; String? get plot; String? get genre; DateTime? get releaseDate;/// The provider's rating, out of 10.
 double? get rating;/// Last time the provider changed the series (new episode…).
 DateTime? get updatedAt;
/// Create a copy of SeriesEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeriesEntryCopyWith<SeriesEntry> get copyWith => _$SeriesEntryCopyWithImpl<SeriesEntry>(this as SeriesEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SeriesEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SeriesEntry&&(identical(other.seriesId, _this.seriesId) || other.seriesId == _this.seriesId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.cover, _this.cover) || other.cover == _this.cover)&&(identical(other.plot, _this.plot) || other.plot == _this.plot)&&(identical(other.genre, _this.genre) || other.genre == _this.genre)&&(identical(other.releaseDate, _this.releaseDate) || other.releaseDate == _this.releaseDate)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}


@override
int get hashCode {
  final _this = this as SeriesEntry;
  return Object.hash(runtimeType,_this.seriesId,_this.name,_this.categoryId,_this.cover,_this.plot,_this.genre,_this.releaseDate,_this.rating,_this.updatedAt);
}

@override
String toString() {
  final _this = this as SeriesEntry;
  return 'SeriesEntry(seriesId: ${_this.seriesId}, name: ${_this.name}, categoryId: ${_this.categoryId}, cover: ${_this.cover}, plot: ${_this.plot}, genre: ${_this.genre}, releaseDate: ${_this.releaseDate}, rating: ${_this.rating}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $SeriesEntryCopyWith<$Res>  {
  factory $SeriesEntryCopyWith(SeriesEntry value, $Res Function(SeriesEntry) _then) = _$SeriesEntryCopyWithImpl;
@useResult
$Res call({
 int seriesId, String name, String? categoryId, Uri? cover, String? plot, String? genre, DateTime? releaseDate, double? rating, DateTime? updatedAt
});




}
/// @nodoc
class _$SeriesEntryCopyWithImpl<$Res>
    implements $SeriesEntryCopyWith<$Res> {
  _$SeriesEntryCopyWithImpl(this._self, this._then);

  final SeriesEntry _self;
  final $Res Function(SeriesEntry) _then;

/// Create a copy of SeriesEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? seriesId = null,Object? name = null,Object? categoryId = freezed,Object? cover = freezed,Object? plot = freezed,Object? genre = freezed,Object? releaseDate = freezed,Object? rating = freezed,Object? updatedAt = freezed,}) {
  return _then(SeriesEntry(
seriesId: null == seriesId ? _self.seriesId : seriesId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as Uri?,plot: freezed == plot ? _self.plot : plot // ignore: cast_nullable_to_non_nullable
as String?,genre: freezed == genre ? _self.genre : genre // ignore: cast_nullable_to_non_nullable
as String?,releaseDate: freezed == releaseDate ? _self.releaseDate : releaseDate // ignore: cast_nullable_to_non_nullable
as DateTime?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}



/// @nodoc


class _SeriesEntry implements SeriesEntry {
  const _SeriesEntry({required this.seriesId, required this.name, this.categoryId, this.cover, this.plot, this.genre, this.releaseDate, this.rating, this.updatedAt});
  

@override final  int seriesId;
@override final  String name;
@override final  String? categoryId;
@override final  Uri? cover;
@override final  String? plot;
@override final  String? genre;
@override final  DateTime? releaseDate;
/// The provider's rating, out of 10.
@override final  double? rating;
/// Last time the provider changed the series (new episode…).
@override final  DateTime? updatedAt;

/// Create a copy of SeriesEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeriesEntryCopyWith<_SeriesEntry> get copyWith => __$SeriesEntryCopyWithImpl<_SeriesEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SeriesEntry&&(identical(other.seriesId, seriesId) || other.seriesId == seriesId)&&(identical(other.name, name) || other.name == name)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.cover, cover) || other.cover == cover)&&(identical(other.plot, plot) || other.plot == plot)&&(identical(other.genre, genre) || other.genre == genre)&&(identical(other.releaseDate, releaseDate) || other.releaseDate == releaseDate)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,seriesId,name,categoryId,cover,plot,genre,releaseDate,rating,updatedAt);
}

@override
String toString() {
    return 'SeriesEntry(seriesId: $seriesId, name: $name, categoryId: $categoryId, cover: $cover, plot: $plot, genre: $genre, releaseDate: $releaseDate, rating: $rating, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$SeriesEntryCopyWith<$Res> implements $SeriesEntryCopyWith<$Res> {
  factory _$SeriesEntryCopyWith(_SeriesEntry value, $Res Function(_SeriesEntry) _then) = __$SeriesEntryCopyWithImpl;
@override @useResult
$Res call({
 int seriesId, String name, String? categoryId, Uri? cover, String? plot, String? genre, DateTime? releaseDate, double? rating, DateTime? updatedAt
});




}
/// @nodoc
class __$SeriesEntryCopyWithImpl<$Res>
    implements _$SeriesEntryCopyWith<$Res> {
  __$SeriesEntryCopyWithImpl(this._self, this._then);

  final _SeriesEntry _self;
  final $Res Function(_SeriesEntry) _then;

/// Create a copy of SeriesEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? seriesId = null,Object? name = null,Object? categoryId = freezed,Object? cover = freezed,Object? plot = freezed,Object? genre = freezed,Object? releaseDate = freezed,Object? rating = freezed,Object? updatedAt = freezed,}) {
  return _then(_SeriesEntry(
seriesId: null == seriesId ? _self.seriesId : seriesId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as Uri?,plot: freezed == plot ? _self.plot : plot // ignore: cast_nullable_to_non_nullable
as String?,genre: freezed == genre ? _self.genre : genre // ignore: cast_nullable_to_non_nullable
as String?,releaseDate: freezed == releaseDate ? _self.releaseDate : releaseDate // ignore: cast_nullable_to_non_nullable
as DateTime?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on

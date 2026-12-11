// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'work.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorkVersion {

/// The provider's identifier of the entry: a stream identifier for a
/// movie, a series identifier for a series.
 int get id;/// What the name and the category say about the version.
 VersionTags get tags;/// The provider's category.
 String? get categoryId;/// The provider's poster.
 Uri? get poster;/// When the provider added the entry, or last updated a series.
 DateTime? get addedAt;/// The file extension of a movie (`mkv`, `mp4`…).
 String? get extension;
/// Create a copy of WorkVersion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkVersionCopyWith<WorkVersion> get copyWith => _$WorkVersionCopyWithImpl<WorkVersion>(this as WorkVersion, _$identity);

  /// Serializes this WorkVersion to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkVersion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkVersion&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.tags, _this.tags) || other.tags == _this.tags)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.poster, _this.poster) || other.poster == _this.poster)&&(identical(other.addedAt, _this.addedAt) || other.addedAt == _this.addedAt)&&(identical(other.extension, _this.extension) || other.extension == _this.extension));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkVersion;
  return Object.hash(runtimeType,_this.id,_this.tags,_this.categoryId,_this.poster,_this.addedAt,_this.extension);
}

@override
String toString() {
  final _this = this as WorkVersion;
  return 'WorkVersion(id: ${_this.id}, tags: ${_this.tags}, categoryId: ${_this.categoryId}, poster: ${_this.poster}, addedAt: ${_this.addedAt}, extension: ${_this.extension})';
}


}

/// @nodoc
abstract mixin class $WorkVersionCopyWith<$Res>  {
  factory $WorkVersionCopyWith(WorkVersion value, $Res Function(WorkVersion) _then) = _$WorkVersionCopyWithImpl;
@useResult
$Res call({
 int id, VersionTags tags, String? categoryId, Uri? poster, DateTime? addedAt, String? extension
});


$VersionTagsCopyWith<$Res> get tags;

}
/// @nodoc
class _$WorkVersionCopyWithImpl<$Res>
    implements $WorkVersionCopyWith<$Res> {
  _$WorkVersionCopyWithImpl(this._self, this._then);

  final WorkVersion _self;
  final $Res Function(WorkVersion) _then;

/// Create a copy of WorkVersion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tags = null,Object? categoryId = freezed,Object? poster = freezed,Object? addedAt = freezed,Object? extension = freezed,}) {
  return _then(WorkVersion(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as VersionTags,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,poster: freezed == poster ? _self.poster : poster // ignore: cast_nullable_to_non_nullable
as Uri?,addedAt: freezed == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,extension: freezed == extension ? _self.extension : extension // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of WorkVersion
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VersionTagsCopyWith<$Res> get tags {
  
  return $VersionTagsCopyWith<$Res>(_self.tags, (value) {
    return _then(_self.copyWith(tags: value));
  });
}
}



/// @nodoc
@JsonSerializable()

class _WorkVersion implements WorkVersion {
  const _WorkVersion({required this.id, this.tags = const VersionTags(), this.categoryId, this.poster, this.addedAt, this.extension});
  factory _WorkVersion.fromJson(Map<String, dynamic> json) => _$WorkVersionFromJson(json);

/// The provider's identifier of the entry: a stream identifier for a
/// movie, a series identifier for a series.
@override final  int id;
/// What the name and the category say about the version.
@override@JsonKey() final  VersionTags tags;
/// The provider's category.
@override final  String? categoryId;
/// The provider's poster.
@override final  Uri? poster;
/// When the provider added the entry, or last updated a series.
@override final  DateTime? addedAt;
/// The file extension of a movie (`mkv`, `mp4`…).
@override final  String? extension;

/// Create a copy of WorkVersion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkVersionCopyWith<_WorkVersion> get copyWith => __$WorkVersionCopyWithImpl<_WorkVersion>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkVersionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkVersion&&(identical(other.id, id) || other.id == id)&&(identical(other.tags, tags) || other.tags == tags)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.poster, poster) || other.poster == poster)&&(identical(other.addedAt, addedAt) || other.addedAt == addedAt)&&(identical(other.extension, extension) || other.extension == extension));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,tags,categoryId,poster,addedAt,extension);
}

@override
String toString() {
    return 'WorkVersion(id: $id, tags: $tags, categoryId: $categoryId, poster: $poster, addedAt: $addedAt, extension: $extension)';
}


}

/// @nodoc
abstract mixin class _$WorkVersionCopyWith<$Res> implements $WorkVersionCopyWith<$Res> {
  factory _$WorkVersionCopyWith(_WorkVersion value, $Res Function(_WorkVersion) _then) = __$WorkVersionCopyWithImpl;
@override @useResult
$Res call({
 int id, VersionTags tags, String? categoryId, Uri? poster, DateTime? addedAt, String? extension
});


@override $VersionTagsCopyWith<$Res> get tags;

}
/// @nodoc
class __$WorkVersionCopyWithImpl<$Res>
    implements _$WorkVersionCopyWith<$Res> {
  __$WorkVersionCopyWithImpl(this._self, this._then);

  final _WorkVersion _self;
  final $Res Function(_WorkVersion) _then;

/// Create a copy of WorkVersion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tags = null,Object? categoryId = freezed,Object? poster = freezed,Object? addedAt = freezed,Object? extension = freezed,}) {
  return _then(_WorkVersion(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as VersionTags,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,poster: freezed == poster ? _self.poster : poster // ignore: cast_nullable_to_non_nullable
as Uri?,addedAt: freezed == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,extension: freezed == extension ? _self.extension : extension // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of WorkVersion
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VersionTagsCopyWith<$Res> get tags {
  
  return $VersionTagsCopyWith<$Res>(_self.tags, (value) {
    return _then(_self.copyWith(tags: value));
  });
}
}

/// @nodoc
mixin _$Work {

/// Its stable identifier in the catalog of its source.
 WorkKey get key;/// [CatalogKind.movie] or [CatalogKind.series].
 CatalogKind get kind;/// The clean title to show.
 String get title;/// The title reduced to its letters and digits, as [CleanTitle.key]: to
/// compare titles and to sort them from A to Z.
 String get titleKey;/// Its versions, the best first: at least one.
 List<WorkVersion> get versions;/// Its year, if the provider gives it.
 int? get year;/// The provider's poster, from one of its versions.
 Uri? get poster;/// When the last of its versions was added.
 DateTime? get addedAt;/// The languages of the provider's lists that hold it (ISO 639-1
/// codes): the catalog shows the works of the user's languages.
 Set<String> get languages;/// The genres the provider gives (series only).
 Set<Genre> get genres;/// The provider's summary (series only).
 String? get plot;/// The provider's backdrop (series only, rarely).
 Uri? get backdrop;
/// Create a copy of Work
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkCopyWith<Work> get copyWith => _$WorkCopyWithImpl<Work>(this as Work, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Work;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Work&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.titleKey, _this.titleKey) || other.titleKey == _this.titleKey)&&const DeepCollectionEquality().equals(other.versions, _this.versions)&&(identical(other.year, _this.year) || other.year == _this.year)&&(identical(other.poster, _this.poster) || other.poster == _this.poster)&&(identical(other.addedAt, _this.addedAt) || other.addedAt == _this.addedAt)&&const DeepCollectionEquality().equals(other.languages, _this.languages)&&const DeepCollectionEquality().equals(other.genres, _this.genres)&&(identical(other.plot, _this.plot) || other.plot == _this.plot)&&(identical(other.backdrop, _this.backdrop) || other.backdrop == _this.backdrop));
}


@override
int get hashCode {
  final _this = this as Work;
  return Object.hash(runtimeType,_this.key,_this.kind,_this.title,_this.titleKey,const DeepCollectionEquality().hash(_this.versions),_this.year,_this.poster,_this.addedAt,const DeepCollectionEquality().hash(_this.languages),const DeepCollectionEquality().hash(_this.genres),_this.plot,_this.backdrop);
}

@override
String toString() {
  final _this = this as Work;
  return 'Work(key: ${_this.key}, kind: ${_this.kind}, title: ${_this.title}, titleKey: ${_this.titleKey}, versions: ${_this.versions}, year: ${_this.year}, poster: ${_this.poster}, addedAt: ${_this.addedAt}, languages: ${_this.languages}, genres: ${_this.genres}, plot: ${_this.plot}, backdrop: ${_this.backdrop})';
}


}

/// @nodoc
abstract mixin class $WorkCopyWith<$Res>  {
  factory $WorkCopyWith(Work value, $Res Function(Work) _then) = _$WorkCopyWithImpl;
@useResult
$Res call({
 WorkKey key, CatalogKind kind, String title, String titleKey, List<WorkVersion> versions, int? year, Uri? poster, DateTime? addedAt, Set<String> languages, Set<Genre> genres, String? plot, Uri? backdrop
});




}
/// @nodoc
class _$WorkCopyWithImpl<$Res>
    implements $WorkCopyWith<$Res> {
  _$WorkCopyWithImpl(this._self, this._then);

  final Work _self;
  final $Res Function(Work) _then;

/// Create a copy of Work
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? kind = null,Object? title = null,Object? titleKey = null,Object? versions = null,Object? year = freezed,Object? poster = freezed,Object? addedAt = freezed,Object? languages = null,Object? genres = null,Object? plot = freezed,Object? backdrop = freezed,}) {
  return _then(Work(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as WorkKey,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CatalogKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,titleKey: null == titleKey ? _self.titleKey : titleKey // ignore: cast_nullable_to_non_nullable
as String,versions: null == versions ? _self.versions : versions // ignore: cast_nullable_to_non_nullable
as List<WorkVersion>,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,poster: freezed == poster ? _self.poster : poster // ignore: cast_nullable_to_non_nullable
as Uri?,addedAt: freezed == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,languages: null == languages ? _self.languages : languages // ignore: cast_nullable_to_non_nullable
as Set<String>,genres: null == genres ? _self.genres : genres // ignore: cast_nullable_to_non_nullable
as Set<Genre>,plot: freezed == plot ? _self.plot : plot // ignore: cast_nullable_to_non_nullable
as String?,backdrop: freezed == backdrop ? _self.backdrop : backdrop // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}

}



/// @nodoc


class _Work implements Work {
  const _Work({required this.key, required this.kind, required this.title, required this.titleKey, required  List<WorkVersion> versions, this.year, this.poster, this.addedAt,  Set<String> languages = const <String>{},  Set<Genre> genres = const <Genre>{}, this.plot, this.backdrop}): _versions = versions,_languages = languages,_genres = genres;
  

/// Its stable identifier in the catalog of its source.
@override final  WorkKey key;
/// [CatalogKind.movie] or [CatalogKind.series].
@override final  CatalogKind kind;
/// The clean title to show.
@override final  String title;
/// The title reduced to its letters and digits, as [CleanTitle.key]: to
/// compare titles and to sort them from A to Z.
@override final  String titleKey;
/// Its versions, the best first: at least one.
 final  List<WorkVersion> _versions;
/// Its versions, the best first: at least one.
@override List<WorkVersion> get versions {
  if (_versions is EqualUnmodifiableListView) return _versions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_versions);
}

/// Its year, if the provider gives it.
@override final  int? year;
/// The provider's poster, from one of its versions.
@override final  Uri? poster;
/// When the last of its versions was added.
@override final  DateTime? addedAt;
/// The languages of the provider's lists that hold it (ISO 639-1
/// codes): the catalog shows the works of the user's languages.
 final  Set<String> _languages;
/// The languages of the provider's lists that hold it (ISO 639-1
/// codes): the catalog shows the works of the user's languages.
@override@JsonKey() Set<String> get languages {
  if (_languages is EqualUnmodifiableSetView) return _languages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_languages);
}

/// The genres the provider gives (series only).
 final  Set<Genre> _genres;
/// The genres the provider gives (series only).
@override@JsonKey() Set<Genre> get genres {
  if (_genres is EqualUnmodifiableSetView) return _genres;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_genres);
}

/// The provider's summary (series only).
@override final  String? plot;
/// The provider's backdrop (series only, rarely).
@override final  Uri? backdrop;

/// Create a copy of Work
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkCopyWith<_Work> get copyWith => __$WorkCopyWithImpl<_Work>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Work&&(identical(other.key, key) || other.key == key)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&(identical(other.titleKey, titleKey) || other.titleKey == titleKey)&&const DeepCollectionEquality().equals(other.versions, _versions)&&(identical(other.year, year) || other.year == year)&&(identical(other.poster, poster) || other.poster == poster)&&(identical(other.addedAt, addedAt) || other.addedAt == addedAt)&&const DeepCollectionEquality().equals(other.languages, _languages)&&const DeepCollectionEquality().equals(other.genres, _genres)&&(identical(other.plot, plot) || other.plot == plot)&&(identical(other.backdrop, backdrop) || other.backdrop == backdrop));
}


@override
int get hashCode {
    return Object.hash(runtimeType,key,kind,title,titleKey,const DeepCollectionEquality().hash(_versions),year,poster,addedAt,const DeepCollectionEquality().hash(_languages),const DeepCollectionEquality().hash(_genres),plot,backdrop);
}

@override
String toString() {
    return 'Work(key: $key, kind: $kind, title: $title, titleKey: $titleKey, versions: $versions, year: $year, poster: $poster, addedAt: $addedAt, languages: $languages, genres: $genres, plot: $plot, backdrop: $backdrop)';
}


}

/// @nodoc
abstract mixin class _$WorkCopyWith<$Res> implements $WorkCopyWith<$Res> {
  factory _$WorkCopyWith(_Work value, $Res Function(_Work) _then) = __$WorkCopyWithImpl;
@override @useResult
$Res call({
 WorkKey key, CatalogKind kind, String title, String titleKey, List<WorkVersion> versions, int? year, Uri? poster, DateTime? addedAt, Set<String> languages, Set<Genre> genres, String? plot, Uri? backdrop
});




}
/// @nodoc
class __$WorkCopyWithImpl<$Res>
    implements _$WorkCopyWith<$Res> {
  __$WorkCopyWithImpl(this._self, this._then);

  final _Work _self;
  final $Res Function(_Work) _then;

/// Create a copy of Work
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? kind = null,Object? title = null,Object? titleKey = null,Object? versions = null,Object? year = freezed,Object? poster = freezed,Object? addedAt = freezed,Object? languages = null,Object? genres = null,Object? plot = freezed,Object? backdrop = freezed,}) {
  return _then(_Work(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as WorkKey,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CatalogKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,titleKey: null == titleKey ? _self.titleKey : titleKey // ignore: cast_nullable_to_non_nullable
as String,versions: null == versions ? _self._versions : versions // ignore: cast_nullable_to_non_nullable
as List<WorkVersion>,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,poster: freezed == poster ? _self.poster : poster // ignore: cast_nullable_to_non_nullable
as Uri?,addedAt: freezed == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,languages: null == languages ? _self._languages : languages // ignore: cast_nullable_to_non_nullable
as Set<String>,genres: null == genres ? _self._genres : genres // ignore: cast_nullable_to_non_nullable
as Set<Genre>,plot: freezed == plot ? _self.plot : plot // ignore: cast_nullable_to_non_nullable
as String?,backdrop: freezed == backdrop ? _self.backdrop : backdrop // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}


}

// dart format on

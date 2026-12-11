// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'title_metadata.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MetadataLanguage {

/// ISO 639-1 code of the language (`fr`).
 String get language;/// ISO 3166-1 code of the country (`FR`).
 String get country;
/// Create a copy of MetadataLanguage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MetadataLanguageCopyWith<MetadataLanguage> get copyWith => _$MetadataLanguageCopyWithImpl<MetadataLanguage>(this as MetadataLanguage, _$identity);

  /// Serializes this MetadataLanguage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MetadataLanguage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MetadataLanguage&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.country, _this.country) || other.country == _this.country));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MetadataLanguage;
  return Object.hash(runtimeType,_this.language,_this.country);
}

@override
String toString() {
  final _this = this as MetadataLanguage;
  return 'MetadataLanguage(language: ${_this.language}, country: ${_this.country})';
}


}

/// @nodoc
abstract mixin class $MetadataLanguageCopyWith<$Res>  {
  factory $MetadataLanguageCopyWith(MetadataLanguage value, $Res Function(MetadataLanguage) _then) = _$MetadataLanguageCopyWithImpl;
@useResult
$Res call({
 String language, String country
});




}
/// @nodoc
class _$MetadataLanguageCopyWithImpl<$Res>
    implements $MetadataLanguageCopyWith<$Res> {
  _$MetadataLanguageCopyWithImpl(this._self, this._then);

  final MetadataLanguage _self;
  final $Res Function(MetadataLanguage) _then;

/// Create a copy of MetadataLanguage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? language = null,Object? country = null,}) {
  return _then(MetadataLanguage(
language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _MetadataLanguage implements MetadataLanguage {
  const _MetadataLanguage({required this.language, required this.country});
  factory _MetadataLanguage.fromJson(Map<String, dynamic> json) => _$MetadataLanguageFromJson(json);

/// ISO 639-1 code of the language (`fr`).
@override final  String language;
/// ISO 3166-1 code of the country (`FR`).
@override final  String country;

/// Create a copy of MetadataLanguage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MetadataLanguageCopyWith<_MetadataLanguage> get copyWith => __$MetadataLanguageCopyWithImpl<_MetadataLanguage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MetadataLanguageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MetadataLanguage&&(identical(other.language, language) || other.language == language)&&(identical(other.country, country) || other.country == country));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,language,country);
}

@override
String toString() {
    return 'MetadataLanguage(language: $language, country: $country)';
}


}

/// @nodoc
abstract mixin class _$MetadataLanguageCopyWith<$Res> implements $MetadataLanguageCopyWith<$Res> {
  factory _$MetadataLanguageCopyWith(_MetadataLanguage value, $Res Function(_MetadataLanguage) _then) = __$MetadataLanguageCopyWithImpl;
@override @useResult
$Res call({
 String language, String country
});




}
/// @nodoc
class __$MetadataLanguageCopyWithImpl<$Res>
    implements _$MetadataLanguageCopyWith<$Res> {
  __$MetadataLanguageCopyWithImpl(this._self, this._then);

  final _MetadataLanguage _self;
  final $Res Function(_MetadataLanguage) _then;

/// Create a copy of MetadataLanguage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? language = null,Object? country = null,}) {
  return _then(_MetadataLanguage(
language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TitleSummary {

/// Its identifier in the metadata source.
 int get id;/// [CatalogKind.movie] or [CatalogKind.series].
 CatalogKind get kind;/// Its title in the language asked.
 String get title;/// Its original title.
 String? get originalTitle;/// ISO 639-1 code of its original language.
 String? get originalLanguage;/// When it came out (a movie) or first aired (a series).
 DateTime? get releaseDate;/// Its summary in the language asked.
 String? get overview;/// Its genres.
 Set<Genre> get genres;/// Its average rating, out of 10.
 double? get voteAverage;/// How many votes make [voteAverage]. The rating is hidden under 50
/// (DECISIONS.md, point 6).
 int get voteCount;/// How popular it is right now, as the source measures it: the higher,
/// the more popular.
 double get popularity;/// Its poster, in the language asked if there is one.
 Uri? get poster;/// Its backdrop, a wide picture without text.
 Uri? get backdrop;
/// Create a copy of TitleSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TitleSummaryCopyWith<TitleSummary> get copyWith => _$TitleSummaryCopyWithImpl<TitleSummary>(this as TitleSummary, _$identity);

  /// Serializes this TitleSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TitleSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TitleSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.originalTitle, _this.originalTitle) || other.originalTitle == _this.originalTitle)&&(identical(other.originalLanguage, _this.originalLanguage) || other.originalLanguage == _this.originalLanguage)&&(identical(other.releaseDate, _this.releaseDate) || other.releaseDate == _this.releaseDate)&&(identical(other.overview, _this.overview) || other.overview == _this.overview)&&const DeepCollectionEquality().equals(other.genres, _this.genres)&&(identical(other.voteAverage, _this.voteAverage) || other.voteAverage == _this.voteAverage)&&(identical(other.voteCount, _this.voteCount) || other.voteCount == _this.voteCount)&&(identical(other.popularity, _this.popularity) || other.popularity == _this.popularity)&&(identical(other.poster, _this.poster) || other.poster == _this.poster)&&(identical(other.backdrop, _this.backdrop) || other.backdrop == _this.backdrop));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TitleSummary;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.title,_this.originalTitle,_this.originalLanguage,_this.releaseDate,_this.overview,const DeepCollectionEquality().hash(_this.genres),_this.voteAverage,_this.voteCount,_this.popularity,_this.poster,_this.backdrop);
}

@override
String toString() {
  final _this = this as TitleSummary;
  return 'TitleSummary(id: ${_this.id}, kind: ${_this.kind}, title: ${_this.title}, originalTitle: ${_this.originalTitle}, originalLanguage: ${_this.originalLanguage}, releaseDate: ${_this.releaseDate}, overview: ${_this.overview}, genres: ${_this.genres}, voteAverage: ${_this.voteAverage}, voteCount: ${_this.voteCount}, popularity: ${_this.popularity}, poster: ${_this.poster}, backdrop: ${_this.backdrop})';
}


}

/// @nodoc
abstract mixin class $TitleSummaryCopyWith<$Res>  {
  factory $TitleSummaryCopyWith(TitleSummary value, $Res Function(TitleSummary) _then) = _$TitleSummaryCopyWithImpl;
@useResult
$Res call({
 int id, CatalogKind kind, String title, String? originalTitle, String? originalLanguage, DateTime? releaseDate, String? overview, Set<Genre> genres, double? voteAverage, int voteCount, double popularity, Uri? poster, Uri? backdrop
});




}
/// @nodoc
class _$TitleSummaryCopyWithImpl<$Res>
    implements $TitleSummaryCopyWith<$Res> {
  _$TitleSummaryCopyWithImpl(this._self, this._then);

  final TitleSummary _self;
  final $Res Function(TitleSummary) _then;

/// Create a copy of TitleSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? title = null,Object? originalTitle = freezed,Object? originalLanguage = freezed,Object? releaseDate = freezed,Object? overview = freezed,Object? genres = null,Object? voteAverage = freezed,Object? voteCount = null,Object? popularity = null,Object? poster = freezed,Object? backdrop = freezed,}) {
  return _then(TitleSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CatalogKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,originalTitle: freezed == originalTitle ? _self.originalTitle : originalTitle // ignore: cast_nullable_to_non_nullable
as String?,originalLanguage: freezed == originalLanguage ? _self.originalLanguage : originalLanguage // ignore: cast_nullable_to_non_nullable
as String?,releaseDate: freezed == releaseDate ? _self.releaseDate : releaseDate // ignore: cast_nullable_to_non_nullable
as DateTime?,overview: freezed == overview ? _self.overview : overview // ignore: cast_nullable_to_non_nullable
as String?,genres: null == genres ? _self.genres : genres // ignore: cast_nullable_to_non_nullable
as Set<Genre>,voteAverage: freezed == voteAverage ? _self.voteAverage : voteAverage // ignore: cast_nullable_to_non_nullable
as double?,voteCount: null == voteCount ? _self.voteCount : voteCount // ignore: cast_nullable_to_non_nullable
as int,popularity: null == popularity ? _self.popularity : popularity // ignore: cast_nullable_to_non_nullable
as double,poster: freezed == poster ? _self.poster : poster // ignore: cast_nullable_to_non_nullable
as Uri?,backdrop: freezed == backdrop ? _self.backdrop : backdrop // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _TitleSummary implements TitleSummary {
  const _TitleSummary({required this.id, required this.kind, required this.title, this.originalTitle, this.originalLanguage, this.releaseDate, this.overview,  Set<Genre> genres = const <Genre>{}, this.voteAverage, this.voteCount = 0, this.popularity = 0, this.poster, this.backdrop}): _genres = genres;
  factory _TitleSummary.fromJson(Map<String, dynamic> json) => _$TitleSummaryFromJson(json);

/// Its identifier in the metadata source.
@override final  int id;
/// [CatalogKind.movie] or [CatalogKind.series].
@override final  CatalogKind kind;
/// Its title in the language asked.
@override final  String title;
/// Its original title.
@override final  String? originalTitle;
/// ISO 639-1 code of its original language.
@override final  String? originalLanguage;
/// When it came out (a movie) or first aired (a series).
@override final  DateTime? releaseDate;
/// Its summary in the language asked.
@override final  String? overview;
/// Its genres.
 final  Set<Genre> _genres;
/// Its genres.
@override@JsonKey() Set<Genre> get genres {
  if (_genres is EqualUnmodifiableSetView) return _genres;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_genres);
}

/// Its average rating, out of 10.
@override final  double? voteAverage;
/// How many votes make [voteAverage]. The rating is hidden under 50
/// (DECISIONS.md, point 6).
@override@JsonKey() final  int voteCount;
/// How popular it is right now, as the source measures it: the higher,
/// the more popular.
@override@JsonKey() final  double popularity;
/// Its poster, in the language asked if there is one.
@override final  Uri? poster;
/// Its backdrop, a wide picture without text.
@override final  Uri? backdrop;

/// Create a copy of TitleSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TitleSummaryCopyWith<_TitleSummary> get copyWith => __$TitleSummaryCopyWithImpl<_TitleSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TitleSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TitleSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&(identical(other.originalTitle, originalTitle) || other.originalTitle == originalTitle)&&(identical(other.originalLanguage, originalLanguage) || other.originalLanguage == originalLanguage)&&(identical(other.releaseDate, releaseDate) || other.releaseDate == releaseDate)&&(identical(other.overview, overview) || other.overview == overview)&&const DeepCollectionEquality().equals(other.genres, _genres)&&(identical(other.voteAverage, voteAverage) || other.voteAverage == voteAverage)&&(identical(other.voteCount, voteCount) || other.voteCount == voteCount)&&(identical(other.popularity, popularity) || other.popularity == popularity)&&(identical(other.poster, poster) || other.poster == poster)&&(identical(other.backdrop, backdrop) || other.backdrop == backdrop));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,title,originalTitle,originalLanguage,releaseDate,overview,const DeepCollectionEquality().hash(_genres),voteAverage,voteCount,popularity,poster,backdrop);
}

@override
String toString() {
    return 'TitleSummary(id: $id, kind: $kind, title: $title, originalTitle: $originalTitle, originalLanguage: $originalLanguage, releaseDate: $releaseDate, overview: $overview, genres: $genres, voteAverage: $voteAverage, voteCount: $voteCount, popularity: $popularity, poster: $poster, backdrop: $backdrop)';
}


}

/// @nodoc
abstract mixin class _$TitleSummaryCopyWith<$Res> implements $TitleSummaryCopyWith<$Res> {
  factory _$TitleSummaryCopyWith(_TitleSummary value, $Res Function(_TitleSummary) _then) = __$TitleSummaryCopyWithImpl;
@override @useResult
$Res call({
 int id, CatalogKind kind, String title, String? originalTitle, String? originalLanguage, DateTime? releaseDate, String? overview, Set<Genre> genres, double? voteAverage, int voteCount, double popularity, Uri? poster, Uri? backdrop
});




}
/// @nodoc
class __$TitleSummaryCopyWithImpl<$Res>
    implements _$TitleSummaryCopyWith<$Res> {
  __$TitleSummaryCopyWithImpl(this._self, this._then);

  final _TitleSummary _self;
  final $Res Function(_TitleSummary) _then;

/// Create a copy of TitleSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? title = null,Object? originalTitle = freezed,Object? originalLanguage = freezed,Object? releaseDate = freezed,Object? overview = freezed,Object? genres = null,Object? voteAverage = freezed,Object? voteCount = null,Object? popularity = null,Object? poster = freezed,Object? backdrop = freezed,}) {
  return _then(_TitleSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CatalogKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,originalTitle: freezed == originalTitle ? _self.originalTitle : originalTitle // ignore: cast_nullable_to_non_nullable
as String?,originalLanguage: freezed == originalLanguage ? _self.originalLanguage : originalLanguage // ignore: cast_nullable_to_non_nullable
as String?,releaseDate: freezed == releaseDate ? _self.releaseDate : releaseDate // ignore: cast_nullable_to_non_nullable
as DateTime?,overview: freezed == overview ? _self.overview : overview // ignore: cast_nullable_to_non_nullable
as String?,genres: null == genres ? _self._genres : genres // ignore: cast_nullable_to_non_nullable
as Set<Genre>,voteAverage: freezed == voteAverage ? _self.voteAverage : voteAverage // ignore: cast_nullable_to_non_nullable
as double?,voteCount: null == voteCount ? _self.voteCount : voteCount // ignore: cast_nullable_to_non_nullable
as int,popularity: null == popularity ? _self.popularity : popularity // ignore: cast_nullable_to_non_nullable
as double,poster: freezed == poster ? _self.poster : poster // ignore: cast_nullable_to_non_nullable
as Uri?,backdrop: freezed == backdrop ? _self.backdrop : backdrop // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}


}


/// @nodoc
mixin _$CastMember {

/// Their name.
 String get name;/// The character they play, as the source writes it.
 String? get character;/// Their photo.
 Uri? get photo;
/// Create a copy of CastMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CastMemberCopyWith<CastMember> get copyWith => _$CastMemberCopyWithImpl<CastMember>(this as CastMember, _$identity);

  /// Serializes this CastMember to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CastMember;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CastMember&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.character, _this.character) || other.character == _this.character)&&(identical(other.photo, _this.photo) || other.photo == _this.photo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CastMember;
  return Object.hash(runtimeType,_this.name,_this.character,_this.photo);
}

@override
String toString() {
  final _this = this as CastMember;
  return 'CastMember(name: ${_this.name}, character: ${_this.character}, photo: ${_this.photo})';
}


}

/// @nodoc
abstract mixin class $CastMemberCopyWith<$Res>  {
  factory $CastMemberCopyWith(CastMember value, $Res Function(CastMember) _then) = _$CastMemberCopyWithImpl;
@useResult
$Res call({
 String name, String? character, Uri? photo
});




}
/// @nodoc
class _$CastMemberCopyWithImpl<$Res>
    implements $CastMemberCopyWith<$Res> {
  _$CastMemberCopyWithImpl(this._self, this._then);

  final CastMember _self;
  final $Res Function(CastMember) _then;

/// Create a copy of CastMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? character = freezed,Object? photo = freezed,}) {
  return _then(CastMember(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,character: freezed == character ? _self.character : character // ignore: cast_nullable_to_non_nullable
as String?,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _CastMember implements CastMember {
  const _CastMember({required this.name, this.character, this.photo});
  factory _CastMember.fromJson(Map<String, dynamic> json) => _$CastMemberFromJson(json);

/// Their name.
@override final  String name;
/// The character they play, as the source writes it.
@override final  String? character;
/// Their photo.
@override final  Uri? photo;

/// Create a copy of CastMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CastMemberCopyWith<_CastMember> get copyWith => __$CastMemberCopyWithImpl<_CastMember>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CastMemberToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CastMember&&(identical(other.name, name) || other.name == name)&&(identical(other.character, character) || other.character == character)&&(identical(other.photo, photo) || other.photo == photo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,character,photo);
}

@override
String toString() {
    return 'CastMember(name: $name, character: $character, photo: $photo)';
}


}

/// @nodoc
abstract mixin class _$CastMemberCopyWith<$Res> implements $CastMemberCopyWith<$Res> {
  factory _$CastMemberCopyWith(_CastMember value, $Res Function(_CastMember) _then) = __$CastMemberCopyWithImpl;
@override @useResult
$Res call({
 String name, String? character, Uri? photo
});




}
/// @nodoc
class __$CastMemberCopyWithImpl<$Res>
    implements _$CastMemberCopyWith<$Res> {
  __$CastMemberCopyWithImpl(this._self, this._then);

  final _CastMember _self;
  final $Res Function(_CastMember) _then;

/// Create a copy of CastMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? character = freezed,Object? photo = freezed,}) {
  return _then(_CastMember(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,character: freezed == character ? _self.character : character // ignore: cast_nullable_to_non_nullable
as String?,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}


}


/// @nodoc
mixin _$SeasonSummary {

/// Its number; 0 for the specials.
 int get number;/// Its name (« Saison 1 », « Épisodes spéciaux »).
 String? get name;/// How many episodes it has.
 int get episodeCount;/// When it first aired.
 DateTime? get airDate;/// Its poster.
 Uri? get poster;
/// Create a copy of SeasonSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeasonSummaryCopyWith<SeasonSummary> get copyWith => _$SeasonSummaryCopyWithImpl<SeasonSummary>(this as SeasonSummary, _$identity);

  /// Serializes this SeasonSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SeasonSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SeasonSummary&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.episodeCount, _this.episodeCount) || other.episodeCount == _this.episodeCount)&&(identical(other.airDate, _this.airDate) || other.airDate == _this.airDate)&&(identical(other.poster, _this.poster) || other.poster == _this.poster));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SeasonSummary;
  return Object.hash(runtimeType,_this.number,_this.name,_this.episodeCount,_this.airDate,_this.poster);
}

@override
String toString() {
  final _this = this as SeasonSummary;
  return 'SeasonSummary(number: ${_this.number}, name: ${_this.name}, episodeCount: ${_this.episodeCount}, airDate: ${_this.airDate}, poster: ${_this.poster})';
}


}

/// @nodoc
abstract mixin class $SeasonSummaryCopyWith<$Res>  {
  factory $SeasonSummaryCopyWith(SeasonSummary value, $Res Function(SeasonSummary) _then) = _$SeasonSummaryCopyWithImpl;
@useResult
$Res call({
 int number, String? name, int episodeCount, DateTime? airDate, Uri? poster
});




}
/// @nodoc
class _$SeasonSummaryCopyWithImpl<$Res>
    implements $SeasonSummaryCopyWith<$Res> {
  _$SeasonSummaryCopyWithImpl(this._self, this._then);

  final SeasonSummary _self;
  final $Res Function(SeasonSummary) _then;

/// Create a copy of SeasonSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? number = null,Object? name = freezed,Object? episodeCount = null,Object? airDate = freezed,Object? poster = freezed,}) {
  return _then(SeasonSummary(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,episodeCount: null == episodeCount ? _self.episodeCount : episodeCount // ignore: cast_nullable_to_non_nullable
as int,airDate: freezed == airDate ? _self.airDate : airDate // ignore: cast_nullable_to_non_nullable
as DateTime?,poster: freezed == poster ? _self.poster : poster // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _SeasonSummary implements SeasonSummary {
  const _SeasonSummary({required this.number, this.name, this.episodeCount = 0, this.airDate, this.poster});
  factory _SeasonSummary.fromJson(Map<String, dynamic> json) => _$SeasonSummaryFromJson(json);

/// Its number; 0 for the specials.
@override final  int number;
/// Its name (« Saison 1 », « Épisodes spéciaux »).
@override final  String? name;
/// How many episodes it has.
@override@JsonKey() final  int episodeCount;
/// When it first aired.
@override final  DateTime? airDate;
/// Its poster.
@override final  Uri? poster;

/// Create a copy of SeasonSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeasonSummaryCopyWith<_SeasonSummary> get copyWith => __$SeasonSummaryCopyWithImpl<_SeasonSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SeasonSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SeasonSummary&&(identical(other.number, number) || other.number == number)&&(identical(other.name, name) || other.name == name)&&(identical(other.episodeCount, episodeCount) || other.episodeCount == episodeCount)&&(identical(other.airDate, airDate) || other.airDate == airDate)&&(identical(other.poster, poster) || other.poster == poster));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,number,name,episodeCount,airDate,poster);
}

@override
String toString() {
    return 'SeasonSummary(number: $number, name: $name, episodeCount: $episodeCount, airDate: $airDate, poster: $poster)';
}


}

/// @nodoc
abstract mixin class _$SeasonSummaryCopyWith<$Res> implements $SeasonSummaryCopyWith<$Res> {
  factory _$SeasonSummaryCopyWith(_SeasonSummary value, $Res Function(_SeasonSummary) _then) = __$SeasonSummaryCopyWithImpl;
@override @useResult
$Res call({
 int number, String? name, int episodeCount, DateTime? airDate, Uri? poster
});




}
/// @nodoc
class __$SeasonSummaryCopyWithImpl<$Res>
    implements _$SeasonSummaryCopyWith<$Res> {
  __$SeasonSummaryCopyWithImpl(this._self, this._then);

  final _SeasonSummary _self;
  final $Res Function(_SeasonSummary) _then;

/// Create a copy of SeasonSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? number = null,Object? name = freezed,Object? episodeCount = null,Object? airDate = freezed,Object? poster = freezed,}) {
  return _then(_SeasonSummary(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,episodeCount: null == episodeCount ? _self.episodeCount : episodeCount // ignore: cast_nullable_to_non_nullable
as int,airDate: freezed == airDate ? _self.airDate : airDate // ignore: cast_nullable_to_non_nullable
as DateTime?,poster: freezed == poster ? _self.poster : poster // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}


}


/// @nodoc
mixin _$TitleDetails {

/// What a list says of it.
 TitleSummary get summary;/// Its tagline (« Défiez les dieux. »).
 String? get tagline;/// How long a movie lasts, or the usual length of an episode.
 Duration? get runtime;/// Its age rating in the country asked (« 12 », « TV-MA »).
 String? get certification;/// The logo of its title, in the language asked or in English, or
/// without text.
 Uri? get logo;/// The names of its genres, in the language asked.
 List<String> get genreNames;/// The main cast, in the order of the credits.
 List<CastMember> get cast;/// Who directed a movie, or created a series.
 List<String> get directors;/// Titles the source recommends with it: the page keeps those of the
/// catalog.
 List<TitleSummary> get recommendations;/// The seasons of a series.
 List<SeasonSummary> get seasons;
/// Create a copy of TitleDetails
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TitleDetailsCopyWith<TitleDetails> get copyWith => _$TitleDetailsCopyWithImpl<TitleDetails>(this as TitleDetails, _$identity);

  /// Serializes this TitleDetails to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TitleDetails;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TitleDetails&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.tagline, _this.tagline) || other.tagline == _this.tagline)&&(identical(other.runtime, _this.runtime) || other.runtime == _this.runtime)&&(identical(other.certification, _this.certification) || other.certification == _this.certification)&&(identical(other.logo, _this.logo) || other.logo == _this.logo)&&const DeepCollectionEquality().equals(other.genreNames, _this.genreNames)&&const DeepCollectionEquality().equals(other.cast, _this.cast)&&const DeepCollectionEquality().equals(other.directors, _this.directors)&&const DeepCollectionEquality().equals(other.recommendations, _this.recommendations)&&const DeepCollectionEquality().equals(other.seasons, _this.seasons));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TitleDetails;
  return Object.hash(runtimeType,_this.summary,_this.tagline,_this.runtime,_this.certification,_this.logo,const DeepCollectionEquality().hash(_this.genreNames),const DeepCollectionEquality().hash(_this.cast),const DeepCollectionEquality().hash(_this.directors),const DeepCollectionEquality().hash(_this.recommendations),const DeepCollectionEquality().hash(_this.seasons));
}

@override
String toString() {
  final _this = this as TitleDetails;
  return 'TitleDetails(summary: ${_this.summary}, tagline: ${_this.tagline}, runtime: ${_this.runtime}, certification: ${_this.certification}, logo: ${_this.logo}, genreNames: ${_this.genreNames}, cast: ${_this.cast}, directors: ${_this.directors}, recommendations: ${_this.recommendations}, seasons: ${_this.seasons})';
}


}

/// @nodoc
abstract mixin class $TitleDetailsCopyWith<$Res>  {
  factory $TitleDetailsCopyWith(TitleDetails value, $Res Function(TitleDetails) _then) = _$TitleDetailsCopyWithImpl;
@useResult
$Res call({
 TitleSummary summary, String? tagline, Duration? runtime, String? certification, Uri? logo, List<String> genreNames, List<CastMember> cast, List<String> directors, List<TitleSummary> recommendations, List<SeasonSummary> seasons
});


$TitleSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class _$TitleDetailsCopyWithImpl<$Res>
    implements $TitleDetailsCopyWith<$Res> {
  _$TitleDetailsCopyWithImpl(this._self, this._then);

  final TitleDetails _self;
  final $Res Function(TitleDetails) _then;

/// Create a copy of TitleDetails
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? summary = null,Object? tagline = freezed,Object? runtime = freezed,Object? certification = freezed,Object? logo = freezed,Object? genreNames = null,Object? cast = null,Object? directors = null,Object? recommendations = null,Object? seasons = null,}) {
  return _then(TitleDetails(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as TitleSummary,tagline: freezed == tagline ? _self.tagline : tagline // ignore: cast_nullable_to_non_nullable
as String?,runtime: freezed == runtime ? _self.runtime : runtime // ignore: cast_nullable_to_non_nullable
as Duration?,certification: freezed == certification ? _self.certification : certification // ignore: cast_nullable_to_non_nullable
as String?,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as Uri?,genreNames: null == genreNames ? _self.genreNames : genreNames // ignore: cast_nullable_to_non_nullable
as List<String>,cast: null == cast ? _self.cast : cast // ignore: cast_nullable_to_non_nullable
as List<CastMember>,directors: null == directors ? _self.directors : directors // ignore: cast_nullable_to_non_nullable
as List<String>,recommendations: null == recommendations ? _self.recommendations : recommendations // ignore: cast_nullable_to_non_nullable
as List<TitleSummary>,seasons: null == seasons ? _self.seasons : seasons // ignore: cast_nullable_to_non_nullable
as List<SeasonSummary>,
  ));
}
/// Create a copy of TitleDetails
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TitleSummaryCopyWith<$Res> get summary {
  
  return $TitleSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}



/// @nodoc
@JsonSerializable()

class _TitleDetails implements TitleDetails {
  const _TitleDetails({required this.summary, this.tagline, this.runtime, this.certification, this.logo,  List<String> genreNames = const <String>[],  List<CastMember> cast = const <CastMember>[],  List<String> directors = const <String>[],  List<TitleSummary> recommendations = const <TitleSummary>[],  List<SeasonSummary> seasons = const <SeasonSummary>[]}): _genreNames = genreNames,_cast = cast,_directors = directors,_recommendations = recommendations,_seasons = seasons;
  factory _TitleDetails.fromJson(Map<String, dynamic> json) => _$TitleDetailsFromJson(json);

/// What a list says of it.
@override final  TitleSummary summary;
/// Its tagline (« Défiez les dieux. »).
@override final  String? tagline;
/// How long a movie lasts, or the usual length of an episode.
@override final  Duration? runtime;
/// Its age rating in the country asked (« 12 », « TV-MA »).
@override final  String? certification;
/// The logo of its title, in the language asked or in English, or
/// without text.
@override final  Uri? logo;
/// The names of its genres, in the language asked.
 final  List<String> _genreNames;
/// The names of its genres, in the language asked.
@override@JsonKey() List<String> get genreNames {
  if (_genreNames is EqualUnmodifiableListView) return _genreNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_genreNames);
}

/// The main cast, in the order of the credits.
 final  List<CastMember> _cast;
/// The main cast, in the order of the credits.
@override@JsonKey() List<CastMember> get cast {
  if (_cast is EqualUnmodifiableListView) return _cast;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cast);
}

/// Who directed a movie, or created a series.
 final  List<String> _directors;
/// Who directed a movie, or created a series.
@override@JsonKey() List<String> get directors {
  if (_directors is EqualUnmodifiableListView) return _directors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_directors);
}

/// Titles the source recommends with it: the page keeps those of the
/// catalog.
 final  List<TitleSummary> _recommendations;
/// Titles the source recommends with it: the page keeps those of the
/// catalog.
@override@JsonKey() List<TitleSummary> get recommendations {
  if (_recommendations is EqualUnmodifiableListView) return _recommendations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recommendations);
}

/// The seasons of a series.
 final  List<SeasonSummary> _seasons;
/// The seasons of a series.
@override@JsonKey() List<SeasonSummary> get seasons {
  if (_seasons is EqualUnmodifiableListView) return _seasons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_seasons);
}


/// Create a copy of TitleDetails
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TitleDetailsCopyWith<_TitleDetails> get copyWith => __$TitleDetailsCopyWithImpl<_TitleDetails>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TitleDetailsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TitleDetails&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.tagline, tagline) || other.tagline == tagline)&&(identical(other.runtime, runtime) || other.runtime == runtime)&&(identical(other.certification, certification) || other.certification == certification)&&(identical(other.logo, logo) || other.logo == logo)&&const DeepCollectionEquality().equals(other.genreNames, _genreNames)&&const DeepCollectionEquality().equals(other.cast, _cast)&&const DeepCollectionEquality().equals(other.directors, _directors)&&const DeepCollectionEquality().equals(other.recommendations, _recommendations)&&const DeepCollectionEquality().equals(other.seasons, _seasons));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,summary,tagline,runtime,certification,logo,const DeepCollectionEquality().hash(_genreNames),const DeepCollectionEquality().hash(_cast),const DeepCollectionEquality().hash(_directors),const DeepCollectionEquality().hash(_recommendations),const DeepCollectionEquality().hash(_seasons));
}

@override
String toString() {
    return 'TitleDetails(summary: $summary, tagline: $tagline, runtime: $runtime, certification: $certification, logo: $logo, genreNames: $genreNames, cast: $cast, directors: $directors, recommendations: $recommendations, seasons: $seasons)';
}


}

/// @nodoc
abstract mixin class _$TitleDetailsCopyWith<$Res> implements $TitleDetailsCopyWith<$Res> {
  factory _$TitleDetailsCopyWith(_TitleDetails value, $Res Function(_TitleDetails) _then) = __$TitleDetailsCopyWithImpl;
@override @useResult
$Res call({
 TitleSummary summary, String? tagline, Duration? runtime, String? certification, Uri? logo, List<String> genreNames, List<CastMember> cast, List<String> directors, List<TitleSummary> recommendations, List<SeasonSummary> seasons
});


@override $TitleSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class __$TitleDetailsCopyWithImpl<$Res>
    implements _$TitleDetailsCopyWith<$Res> {
  __$TitleDetailsCopyWithImpl(this._self, this._then);

  final _TitleDetails _self;
  final $Res Function(_TitleDetails) _then;

/// Create a copy of TitleDetails
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? summary = null,Object? tagline = freezed,Object? runtime = freezed,Object? certification = freezed,Object? logo = freezed,Object? genreNames = null,Object? cast = null,Object? directors = null,Object? recommendations = null,Object? seasons = null,}) {
  return _then(_TitleDetails(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as TitleSummary,tagline: freezed == tagline ? _self.tagline : tagline // ignore: cast_nullable_to_non_nullable
as String?,runtime: freezed == runtime ? _self.runtime : runtime // ignore: cast_nullable_to_non_nullable
as Duration?,certification: freezed == certification ? _self.certification : certification // ignore: cast_nullable_to_non_nullable
as String?,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as Uri?,genreNames: null == genreNames ? _self._genreNames : genreNames // ignore: cast_nullable_to_non_nullable
as List<String>,cast: null == cast ? _self._cast : cast // ignore: cast_nullable_to_non_nullable
as List<CastMember>,directors: null == directors ? _self._directors : directors // ignore: cast_nullable_to_non_nullable
as List<String>,recommendations: null == recommendations ? _self._recommendations : recommendations // ignore: cast_nullable_to_non_nullable
as List<TitleSummary>,seasons: null == seasons ? _self._seasons : seasons // ignore: cast_nullable_to_non_nullable
as List<SeasonSummary>,
  ));
}

/// Create a copy of TitleDetails
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TitleSummaryCopyWith<$Res> get summary {
  
  return $TitleSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// @nodoc
mixin _$EpisodeDetails {

/// The number of its season.
 int get season;/// Its number in the season.
 int get number;/// Its title.
 String? get title;/// Its summary.
 String? get overview;/// How long it lasts.
 Duration? get runtime;/// When it first aired.
 DateTime? get airDate;/// A picture of the episode.
 Uri? get still;
/// Create a copy of EpisodeDetails
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EpisodeDetailsCopyWith<EpisodeDetails> get copyWith => _$EpisodeDetailsCopyWithImpl<EpisodeDetails>(this as EpisodeDetails, _$identity);

  /// Serializes this EpisodeDetails to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EpisodeDetails;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EpisodeDetails&&(identical(other.season, _this.season) || other.season == _this.season)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.overview, _this.overview) || other.overview == _this.overview)&&(identical(other.runtime, _this.runtime) || other.runtime == _this.runtime)&&(identical(other.airDate, _this.airDate) || other.airDate == _this.airDate)&&(identical(other.still, _this.still) || other.still == _this.still));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EpisodeDetails;
  return Object.hash(runtimeType,_this.season,_this.number,_this.title,_this.overview,_this.runtime,_this.airDate,_this.still);
}

@override
String toString() {
  final _this = this as EpisodeDetails;
  return 'EpisodeDetails(season: ${_this.season}, number: ${_this.number}, title: ${_this.title}, overview: ${_this.overview}, runtime: ${_this.runtime}, airDate: ${_this.airDate}, still: ${_this.still})';
}


}

/// @nodoc
abstract mixin class $EpisodeDetailsCopyWith<$Res>  {
  factory $EpisodeDetailsCopyWith(EpisodeDetails value, $Res Function(EpisodeDetails) _then) = _$EpisodeDetailsCopyWithImpl;
@useResult
$Res call({
 int season, int number, String? title, String? overview, Duration? runtime, DateTime? airDate, Uri? still
});




}
/// @nodoc
class _$EpisodeDetailsCopyWithImpl<$Res>
    implements $EpisodeDetailsCopyWith<$Res> {
  _$EpisodeDetailsCopyWithImpl(this._self, this._then);

  final EpisodeDetails _self;
  final $Res Function(EpisodeDetails) _then;

/// Create a copy of EpisodeDetails
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? season = null,Object? number = null,Object? title = freezed,Object? overview = freezed,Object? runtime = freezed,Object? airDate = freezed,Object? still = freezed,}) {
  return _then(EpisodeDetails(
season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,overview: freezed == overview ? _self.overview : overview // ignore: cast_nullable_to_non_nullable
as String?,runtime: freezed == runtime ? _self.runtime : runtime // ignore: cast_nullable_to_non_nullable
as Duration?,airDate: freezed == airDate ? _self.airDate : airDate // ignore: cast_nullable_to_non_nullable
as DateTime?,still: freezed == still ? _self.still : still // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _EpisodeDetails implements EpisodeDetails {
  const _EpisodeDetails({required this.season, required this.number, this.title, this.overview, this.runtime, this.airDate, this.still});
  factory _EpisodeDetails.fromJson(Map<String, dynamic> json) => _$EpisodeDetailsFromJson(json);

/// The number of its season.
@override final  int season;
/// Its number in the season.
@override final  int number;
/// Its title.
@override final  String? title;
/// Its summary.
@override final  String? overview;
/// How long it lasts.
@override final  Duration? runtime;
/// When it first aired.
@override final  DateTime? airDate;
/// A picture of the episode.
@override final  Uri? still;

/// Create a copy of EpisodeDetails
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EpisodeDetailsCopyWith<_EpisodeDetails> get copyWith => __$EpisodeDetailsCopyWithImpl<_EpisodeDetails>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EpisodeDetailsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EpisodeDetails&&(identical(other.season, season) || other.season == season)&&(identical(other.number, number) || other.number == number)&&(identical(other.title, title) || other.title == title)&&(identical(other.overview, overview) || other.overview == overview)&&(identical(other.runtime, runtime) || other.runtime == runtime)&&(identical(other.airDate, airDate) || other.airDate == airDate)&&(identical(other.still, still) || other.still == still));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,season,number,title,overview,runtime,airDate,still);
}

@override
String toString() {
    return 'EpisodeDetails(season: $season, number: $number, title: $title, overview: $overview, runtime: $runtime, airDate: $airDate, still: $still)';
}


}

/// @nodoc
abstract mixin class _$EpisodeDetailsCopyWith<$Res> implements $EpisodeDetailsCopyWith<$Res> {
  factory _$EpisodeDetailsCopyWith(_EpisodeDetails value, $Res Function(_EpisodeDetails) _then) = __$EpisodeDetailsCopyWithImpl;
@override @useResult
$Res call({
 int season, int number, String? title, String? overview, Duration? runtime, DateTime? airDate, Uri? still
});




}
/// @nodoc
class __$EpisodeDetailsCopyWithImpl<$Res>
    implements _$EpisodeDetailsCopyWith<$Res> {
  __$EpisodeDetailsCopyWithImpl(this._self, this._then);

  final _EpisodeDetails _self;
  final $Res Function(_EpisodeDetails) _then;

/// Create a copy of EpisodeDetails
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? season = null,Object? number = null,Object? title = freezed,Object? overview = freezed,Object? runtime = freezed,Object? airDate = freezed,Object? still = freezed,}) {
  return _then(_EpisodeDetails(
season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,overview: freezed == overview ? _self.overview : overview // ignore: cast_nullable_to_non_nullable
as String?,runtime: freezed == runtime ? _self.runtime : runtime // ignore: cast_nullable_to_non_nullable
as Duration?,airDate: freezed == airDate ? _self.airDate : airDate // ignore: cast_nullable_to_non_nullable
as DateTime?,still: freezed == still ? _self.still : still // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}


}


/// @nodoc
mixin _$SeasonDetails {

/// Its number.
 int get number;/// Its episodes, in order.
 List<EpisodeDetails> get episodes;
/// Create a copy of SeasonDetails
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeasonDetailsCopyWith<SeasonDetails> get copyWith => _$SeasonDetailsCopyWithImpl<SeasonDetails>(this as SeasonDetails, _$identity);

  /// Serializes this SeasonDetails to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SeasonDetails;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SeasonDetails&&(identical(other.number, _this.number) || other.number == _this.number)&&const DeepCollectionEquality().equals(other.episodes, _this.episodes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SeasonDetails;
  return Object.hash(runtimeType,_this.number,const DeepCollectionEquality().hash(_this.episodes));
}

@override
String toString() {
  final _this = this as SeasonDetails;
  return 'SeasonDetails(number: ${_this.number}, episodes: ${_this.episodes})';
}


}

/// @nodoc
abstract mixin class $SeasonDetailsCopyWith<$Res>  {
  factory $SeasonDetailsCopyWith(SeasonDetails value, $Res Function(SeasonDetails) _then) = _$SeasonDetailsCopyWithImpl;
@useResult
$Res call({
 int number, List<EpisodeDetails> episodes
});




}
/// @nodoc
class _$SeasonDetailsCopyWithImpl<$Res>
    implements $SeasonDetailsCopyWith<$Res> {
  _$SeasonDetailsCopyWithImpl(this._self, this._then);

  final SeasonDetails _self;
  final $Res Function(SeasonDetails) _then;

/// Create a copy of SeasonDetails
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? number = null,Object? episodes = null,}) {
  return _then(SeasonDetails(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,episodes: null == episodes ? _self.episodes : episodes // ignore: cast_nullable_to_non_nullable
as List<EpisodeDetails>,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _SeasonDetails implements SeasonDetails {
  const _SeasonDetails({required this.number,  List<EpisodeDetails> episodes = const <EpisodeDetails>[]}): _episodes = episodes;
  factory _SeasonDetails.fromJson(Map<String, dynamic> json) => _$SeasonDetailsFromJson(json);

/// Its number.
@override final  int number;
/// Its episodes, in order.
 final  List<EpisodeDetails> _episodes;
/// Its episodes, in order.
@override@JsonKey() List<EpisodeDetails> get episodes {
  if (_episodes is EqualUnmodifiableListView) return _episodes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_episodes);
}


/// Create a copy of SeasonDetails
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeasonDetailsCopyWith<_SeasonDetails> get copyWith => __$SeasonDetailsCopyWithImpl<_SeasonDetails>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SeasonDetailsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SeasonDetails&&(identical(other.number, number) || other.number == number)&&const DeepCollectionEquality().equals(other.episodes, _episodes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,number,const DeepCollectionEquality().hash(_episodes));
}

@override
String toString() {
    return 'SeasonDetails(number: $number, episodes: $episodes)';
}


}

/// @nodoc
abstract mixin class _$SeasonDetailsCopyWith<$Res> implements $SeasonDetailsCopyWith<$Res> {
  factory _$SeasonDetailsCopyWith(_SeasonDetails value, $Res Function(_SeasonDetails) _then) = __$SeasonDetailsCopyWithImpl;
@override @useResult
$Res call({
 int number, List<EpisodeDetails> episodes
});




}
/// @nodoc
class __$SeasonDetailsCopyWithImpl<$Res>
    implements _$SeasonDetailsCopyWith<$Res> {
  __$SeasonDetailsCopyWithImpl(this._self, this._then);

  final _SeasonDetails _self;
  final $Res Function(_SeasonDetails) _then;

/// Create a copy of SeasonDetails
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? number = null,Object? episodes = null,}) {
  return _then(_SeasonDetails(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,episodes: null == episodes ? _self._episodes : episodes // ignore: cast_nullable_to_non_nullable
as List<EpisodeDetails>,
  ));
}


}

// dart format on

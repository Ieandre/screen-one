// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'clean_title.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VersionTags {

/// ISO 639-1 code of the language of the provider's list (`fr` for
/// « FR| » or « `[FR]` »), `null` when the list has none or several.
 String? get language;/// How the sound is given.
 AudioVersion get audio;/// ISO 639-1 code of the language of the subtitles burnt in, for a
/// subtitled version (`fr` for « VOSTFR », `en` for « VOSTENG »).
 String? get subtitles;/// Whether the provider says the picture is 4K.
 bool get uhd;/// Whether the provider says the picture is HDR.
 bool get hdr;/// How the provider says it was recorded.
 RecordingQuality get recording;
/// Create a copy of VersionTags
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VersionTagsCopyWith<VersionTags> get copyWith => _$VersionTagsCopyWithImpl<VersionTags>(this as VersionTags, _$identity);

  /// Serializes this VersionTags to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VersionTags;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VersionTags&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.audio, _this.audio) || other.audio == _this.audio)&&(identical(other.subtitles, _this.subtitles) || other.subtitles == _this.subtitles)&&(identical(other.uhd, _this.uhd) || other.uhd == _this.uhd)&&(identical(other.hdr, _this.hdr) || other.hdr == _this.hdr)&&(identical(other.recording, _this.recording) || other.recording == _this.recording));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VersionTags;
  return Object.hash(runtimeType,_this.language,_this.audio,_this.subtitles,_this.uhd,_this.hdr,_this.recording);
}

@override
String toString() {
  final _this = this as VersionTags;
  return 'VersionTags(language: ${_this.language}, audio: ${_this.audio}, subtitles: ${_this.subtitles}, uhd: ${_this.uhd}, hdr: ${_this.hdr}, recording: ${_this.recording})';
}


}

/// @nodoc
abstract mixin class $VersionTagsCopyWith<$Res>  {
  factory $VersionTagsCopyWith(VersionTags value, $Res Function(VersionTags) _then) = _$VersionTagsCopyWithImpl;
@useResult
$Res call({
 String? language, AudioVersion audio, String? subtitles, bool uhd, bool hdr, RecordingQuality recording
});




}
/// @nodoc
class _$VersionTagsCopyWithImpl<$Res>
    implements $VersionTagsCopyWith<$Res> {
  _$VersionTagsCopyWithImpl(this._self, this._then);

  final VersionTags _self;
  final $Res Function(VersionTags) _then;

/// Create a copy of VersionTags
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? language = freezed,Object? audio = null,Object? subtitles = freezed,Object? uhd = null,Object? hdr = null,Object? recording = null,}) {
  return _then(VersionTags(
language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,audio: null == audio ? _self.audio : audio // ignore: cast_nullable_to_non_nullable
as AudioVersion,subtitles: freezed == subtitles ? _self.subtitles : subtitles // ignore: cast_nullable_to_non_nullable
as String?,uhd: null == uhd ? _self.uhd : uhd // ignore: cast_nullable_to_non_nullable
as bool,hdr: null == hdr ? _self.hdr : hdr // ignore: cast_nullable_to_non_nullable
as bool,recording: null == recording ? _self.recording : recording // ignore: cast_nullable_to_non_nullable
as RecordingQuality,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _VersionTags implements VersionTags {
  const _VersionTags({this.language, this.audio = AudioVersion.dubbed, this.subtitles, this.uhd = false, this.hdr = false, this.recording = RecordingQuality.normal});
  factory _VersionTags.fromJson(Map<String, dynamic> json) => _$VersionTagsFromJson(json);

/// ISO 639-1 code of the language of the provider's list (`fr` for
/// « FR| » or « `[FR]` »), `null` when the list has none or several.
@override final  String? language;
/// How the sound is given.
@override@JsonKey() final  AudioVersion audio;
/// ISO 639-1 code of the language of the subtitles burnt in, for a
/// subtitled version (`fr` for « VOSTFR », `en` for « VOSTENG »).
@override final  String? subtitles;
/// Whether the provider says the picture is 4K.
@override@JsonKey() final  bool uhd;
/// Whether the provider says the picture is HDR.
@override@JsonKey() final  bool hdr;
/// How the provider says it was recorded.
@override@JsonKey() final  RecordingQuality recording;

/// Create a copy of VersionTags
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VersionTagsCopyWith<_VersionTags> get copyWith => __$VersionTagsCopyWithImpl<_VersionTags>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VersionTagsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VersionTags&&(identical(other.language, language) || other.language == language)&&(identical(other.audio, audio) || other.audio == audio)&&(identical(other.subtitles, subtitles) || other.subtitles == subtitles)&&(identical(other.uhd, uhd) || other.uhd == uhd)&&(identical(other.hdr, hdr) || other.hdr == hdr)&&(identical(other.recording, recording) || other.recording == recording));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,language,audio,subtitles,uhd,hdr,recording);
}

@override
String toString() {
    return 'VersionTags(language: $language, audio: $audio, subtitles: $subtitles, uhd: $uhd, hdr: $hdr, recording: $recording)';
}


}

/// @nodoc
abstract mixin class _$VersionTagsCopyWith<$Res> implements $VersionTagsCopyWith<$Res> {
  factory _$VersionTagsCopyWith(_VersionTags value, $Res Function(_VersionTags) _then) = __$VersionTagsCopyWithImpl;
@override @useResult
$Res call({
 String? language, AudioVersion audio, String? subtitles, bool uhd, bool hdr, RecordingQuality recording
});




}
/// @nodoc
class __$VersionTagsCopyWithImpl<$Res>
    implements _$VersionTagsCopyWith<$Res> {
  __$VersionTagsCopyWithImpl(this._self, this._then);

  final _VersionTags _self;
  final $Res Function(_VersionTags) _then;

/// Create a copy of VersionTags
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? language = freezed,Object? audio = null,Object? subtitles = freezed,Object? uhd = null,Object? hdr = null,Object? recording = null,}) {
  return _then(_VersionTags(
language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,audio: null == audio ? _self.audio : audio // ignore: cast_nullable_to_non_nullable
as AudioVersion,subtitles: freezed == subtitles ? _self.subtitles : subtitles // ignore: cast_nullable_to_non_nullable
as String?,uhd: null == uhd ? _self.uhd : uhd // ignore: cast_nullable_to_non_nullable
as bool,hdr: null == hdr ? _self.hdr : hdr // ignore: cast_nullable_to_non_nullable
as bool,recording: null == recording ? _self.recording : recording // ignore: cast_nullable_to_non_nullable
as RecordingQuality,
  ));
}


}

/// @nodoc
mixin _$CleanTitle {

/// The title to show, without prefixes, tags or year
/// (« `FR| Iron Man 3 - 2013 [VOSTFR]` » gives « Iron Man 3 »).
 String get title;/// The title reduced to its letters and digits, without accents, in
/// lower case and separated by single spaces: to compare titles
/// (« L'Odyssée » gives « l odyssee »).
 String get key;/// The year the name gives, if any.
 int? get year;/// What the name and the category say about the version.
 VersionTags get tags;
/// Create a copy of CleanTitle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CleanTitleCopyWith<CleanTitle> get copyWith => _$CleanTitleCopyWithImpl<CleanTitle>(this as CleanTitle, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CleanTitle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CleanTitle&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.year, _this.year) || other.year == _this.year)&&(identical(other.tags, _this.tags) || other.tags == _this.tags));
}


@override
int get hashCode {
  final _this = this as CleanTitle;
  return Object.hash(runtimeType,_this.title,_this.key,_this.year,_this.tags);
}

@override
String toString() {
  final _this = this as CleanTitle;
  return 'CleanTitle(title: ${_this.title}, key: ${_this.key}, year: ${_this.year}, tags: ${_this.tags})';
}


}

/// @nodoc
abstract mixin class $CleanTitleCopyWith<$Res>  {
  factory $CleanTitleCopyWith(CleanTitle value, $Res Function(CleanTitle) _then) = _$CleanTitleCopyWithImpl;
@useResult
$Res call({
 String title, String key, int? year, VersionTags tags
});


$VersionTagsCopyWith<$Res> get tags;

}
/// @nodoc
class _$CleanTitleCopyWithImpl<$Res>
    implements $CleanTitleCopyWith<$Res> {
  _$CleanTitleCopyWithImpl(this._self, this._then);

  final CleanTitle _self;
  final $Res Function(CleanTitle) _then;

/// Create a copy of CleanTitle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? key = null,Object? year = freezed,Object? tags = null,}) {
  return _then(CleanTitle(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as VersionTags,
  ));
}
/// Create a copy of CleanTitle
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


class _CleanTitle implements CleanTitle {
  const _CleanTitle({required this.title, required this.key, this.year, this.tags = const VersionTags()});
  

/// The title to show, without prefixes, tags or year
/// (« `FR| Iron Man 3 - 2013 [VOSTFR]` » gives « Iron Man 3 »).
@override final  String title;
/// The title reduced to its letters and digits, without accents, in
/// lower case and separated by single spaces: to compare titles
/// (« L'Odyssée » gives « l odyssee »).
@override final  String key;
/// The year the name gives, if any.
@override final  int? year;
/// What the name and the category say about the version.
@override@JsonKey() final  VersionTags tags;

/// Create a copy of CleanTitle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CleanTitleCopyWith<_CleanTitle> get copyWith => __$CleanTitleCopyWithImpl<_CleanTitle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CleanTitle&&(identical(other.title, title) || other.title == title)&&(identical(other.key, key) || other.key == key)&&(identical(other.year, year) || other.year == year)&&(identical(other.tags, tags) || other.tags == tags));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,key,year,tags);
}

@override
String toString() {
    return 'CleanTitle(title: $title, key: $key, year: $year, tags: $tags)';
}


}

/// @nodoc
abstract mixin class _$CleanTitleCopyWith<$Res> implements $CleanTitleCopyWith<$Res> {
  factory _$CleanTitleCopyWith(_CleanTitle value, $Res Function(_CleanTitle) _then) = __$CleanTitleCopyWithImpl;
@override @useResult
$Res call({
 String title, String key, int? year, VersionTags tags
});


@override $VersionTagsCopyWith<$Res> get tags;

}
/// @nodoc
class __$CleanTitleCopyWithImpl<$Res>
    implements _$CleanTitleCopyWith<$Res> {
  __$CleanTitleCopyWithImpl(this._self, this._then);

  final _CleanTitle _self;
  final $Res Function(_CleanTitle) _then;

/// Create a copy of CleanTitle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? key = null,Object? year = freezed,Object? tags = null,}) {
  return _then(_CleanTitle(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as VersionTags,
  ));
}

/// Create a copy of CleanTitle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VersionTagsCopyWith<$Res> get tags {
  
  return $VersionTagsCopyWith<$Res>(_self.tags, (value) {
    return _then(_self.copyWith(tags: value));
  });
}
}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'guide_items.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GuideChannel {

/// Identifier of the channel in the guide, matched against the `guideId`
/// of the catalog entries.
 String get id;/// Names of the channel, the first being the main one.
 List<String> get names; Uri? get logo;
/// Create a copy of GuideChannel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuideChannelCopyWith<GuideChannel> get copyWith => _$GuideChannelCopyWithImpl<GuideChannel>(this as GuideChannel, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GuideChannel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GuideChannel&&(identical(other.id, _this.id) || other.id == _this.id)&&const DeepCollectionEquality().equals(other.names, _this.names)&&(identical(other.logo, _this.logo) || other.logo == _this.logo));
}


@override
int get hashCode {
  final _this = this as GuideChannel;
  return Object.hash(runtimeType,_this.id,const DeepCollectionEquality().hash(_this.names),_this.logo);
}

@override
String toString() {
  final _this = this as GuideChannel;
  return 'GuideChannel(id: ${_this.id}, names: ${_this.names}, logo: ${_this.logo})';
}


}

/// @nodoc
abstract mixin class $GuideChannelCopyWith<$Res>  {
  factory $GuideChannelCopyWith(GuideChannel value, $Res Function(GuideChannel) _then) = _$GuideChannelCopyWithImpl;
@useResult
$Res call({
 String id, List<String> names, Uri? logo
});




}
/// @nodoc
class _$GuideChannelCopyWithImpl<$Res>
    implements $GuideChannelCopyWith<$Res> {
  _$GuideChannelCopyWithImpl(this._self, this._then);

  final GuideChannel _self;
  final $Res Function(GuideChannel) _then;

/// Create a copy of GuideChannel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? names = null,Object? logo = freezed,}) {
  return _then(GuideChannel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,names: null == names ? _self.names : names // ignore: cast_nullable_to_non_nullable
as List<String>,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}

}



/// @nodoc


class _GuideChannel implements GuideChannel {
  const _GuideChannel({required this.id,  List<String> names = const <String>[], this.logo}): _names = names;
  

/// Identifier of the channel in the guide, matched against the `guideId`
/// of the catalog entries.
@override final  String id;
/// Names of the channel, the first being the main one.
 final  List<String> _names;
/// Names of the channel, the first being the main one.
@override@JsonKey() List<String> get names {
  if (_names is EqualUnmodifiableListView) return _names;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_names);
}

@override final  Uri? logo;

/// Create a copy of GuideChannel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GuideChannelCopyWith<_GuideChannel> get copyWith => __$GuideChannelCopyWithImpl<_GuideChannel>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GuideChannel&&(identical(other.id, id) || other.id == id)&&const DeepCollectionEquality().equals(other.names, _names)&&(identical(other.logo, logo) || other.logo == logo));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,const DeepCollectionEquality().hash(_names),logo);
}

@override
String toString() {
    return 'GuideChannel(id: $id, names: $names, logo: $logo)';
}


}

/// @nodoc
abstract mixin class _$GuideChannelCopyWith<$Res> implements $GuideChannelCopyWith<$Res> {
  factory _$GuideChannelCopyWith(_GuideChannel value, $Res Function(_GuideChannel) _then) = __$GuideChannelCopyWithImpl;
@override @useResult
$Res call({
 String id, List<String> names, Uri? logo
});




}
/// @nodoc
class __$GuideChannelCopyWithImpl<$Res>
    implements _$GuideChannelCopyWith<$Res> {
  __$GuideChannelCopyWithImpl(this._self, this._then);

  final _GuideChannel _self;
  final $Res Function(_GuideChannel) _then;

/// Create a copy of GuideChannel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? names = null,Object? logo = freezed,}) {
  return _then(_GuideChannel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,names: null == names ? _self._names : names // ignore: cast_nullable_to_non_nullable
as List<String>,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}


}

/// @nodoc
mixin _$GuideProgram {

/// Identifier of the channel in the guide.
 String get channelId; DateTime get start; String get title;/// Null when the guide does not give it: the program then ends when the
/// next one of the channel starts.
 DateTime? get end;/// The episode title, or a short line about the program.
 String? get subtitle; String? get description;/// Genres, as the guide writes them.
 List<String> get categories; int? get season; int? get episode;/// Year the program was made.
 int? get year;/// Age rating, as the guide writes it (`-12`, `16+`…).
 String? get rating;/// A first broadcast.
 bool get isNew; Uri? get image;
/// Create a copy of GuideProgram
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuideProgramCopyWith<GuideProgram> get copyWith => _$GuideProgramCopyWithImpl<GuideProgram>(this as GuideProgram, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GuideProgram;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GuideProgram&&(identical(other.channelId, _this.channelId) || other.channelId == _this.channelId)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.categories, _this.categories)&&(identical(other.season, _this.season) || other.season == _this.season)&&(identical(other.episode, _this.episode) || other.episode == _this.episode)&&(identical(other.year, _this.year) || other.year == _this.year)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.isNew, _this.isNew) || other.isNew == _this.isNew)&&(identical(other.image, _this.image) || other.image == _this.image));
}


@override
int get hashCode {
  final _this = this as GuideProgram;
  return Object.hash(runtimeType,_this.channelId,_this.start,_this.title,_this.end,_this.subtitle,_this.description,const DeepCollectionEquality().hash(_this.categories),_this.season,_this.episode,_this.year,_this.rating,_this.isNew,_this.image);
}

@override
String toString() {
  final _this = this as GuideProgram;
  return 'GuideProgram(channelId: ${_this.channelId}, start: ${_this.start}, title: ${_this.title}, end: ${_this.end}, subtitle: ${_this.subtitle}, description: ${_this.description}, categories: ${_this.categories}, season: ${_this.season}, episode: ${_this.episode}, year: ${_this.year}, rating: ${_this.rating}, isNew: ${_this.isNew}, image: ${_this.image})';
}


}

/// @nodoc
abstract mixin class $GuideProgramCopyWith<$Res>  {
  factory $GuideProgramCopyWith(GuideProgram value, $Res Function(GuideProgram) _then) = _$GuideProgramCopyWithImpl;
@useResult
$Res call({
 String channelId, DateTime start, String title, DateTime? end, String? subtitle, String? description, List<String> categories, int? season, int? episode, int? year, String? rating, bool isNew, Uri? image
});




}
/// @nodoc
class _$GuideProgramCopyWithImpl<$Res>
    implements $GuideProgramCopyWith<$Res> {
  _$GuideProgramCopyWithImpl(this._self, this._then);

  final GuideProgram _self;
  final $Res Function(GuideProgram) _then;

/// Create a copy of GuideProgram
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? channelId = null,Object? start = null,Object? title = null,Object? end = freezed,Object? subtitle = freezed,Object? description = freezed,Object? categories = null,Object? season = freezed,Object? episode = freezed,Object? year = freezed,Object? rating = freezed,Object? isNew = null,Object? image = freezed,}) {
  return _then(GuideProgram(
channelId: null == channelId ? _self.channelId : channelId // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,end: freezed == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime?,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<String>,season: freezed == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as int?,episode: freezed == episode ? _self.episode : episode // ignore: cast_nullable_to_non_nullable
as int?,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as String?,isNew: null == isNew ? _self.isNew : isNew // ignore: cast_nullable_to_non_nullable
as bool,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}

}



/// @nodoc


class _GuideProgram implements GuideProgram {
  const _GuideProgram({required this.channelId, required this.start, required this.title, this.end, this.subtitle, this.description,  List<String> categories = const <String>[], this.season, this.episode, this.year, this.rating, this.isNew = false, this.image}): _categories = categories;
  

/// Identifier of the channel in the guide.
@override final  String channelId;
@override final  DateTime start;
@override final  String title;
/// Null when the guide does not give it: the program then ends when the
/// next one of the channel starts.
@override final  DateTime? end;
/// The episode title, or a short line about the program.
@override final  String? subtitle;
@override final  String? description;
/// Genres, as the guide writes them.
 final  List<String> _categories;
/// Genres, as the guide writes them.
@override@JsonKey() List<String> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

@override final  int? season;
@override final  int? episode;
/// Year the program was made.
@override final  int? year;
/// Age rating, as the guide writes it (`-12`, `16+`…).
@override final  String? rating;
/// A first broadcast.
@override@JsonKey() final  bool isNew;
@override final  Uri? image;

/// Create a copy of GuideProgram
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GuideProgramCopyWith<_GuideProgram> get copyWith => __$GuideProgramCopyWithImpl<_GuideProgram>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GuideProgram&&(identical(other.channelId, channelId) || other.channelId == channelId)&&(identical(other.start, start) || other.start == start)&&(identical(other.title, title) || other.title == title)&&(identical(other.end, end) || other.end == end)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.categories, _categories)&&(identical(other.season, season) || other.season == season)&&(identical(other.episode, episode) || other.episode == episode)&&(identical(other.year, year) || other.year == year)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.isNew, isNew) || other.isNew == isNew)&&(identical(other.image, image) || other.image == image));
}


@override
int get hashCode {
    return Object.hash(runtimeType,channelId,start,title,end,subtitle,description,const DeepCollectionEquality().hash(_categories),season,episode,year,rating,isNew,image);
}

@override
String toString() {
    return 'GuideProgram(channelId: $channelId, start: $start, title: $title, end: $end, subtitle: $subtitle, description: $description, categories: $categories, season: $season, episode: $episode, year: $year, rating: $rating, isNew: $isNew, image: $image)';
}


}

/// @nodoc
abstract mixin class _$GuideProgramCopyWith<$Res> implements $GuideProgramCopyWith<$Res> {
  factory _$GuideProgramCopyWith(_GuideProgram value, $Res Function(_GuideProgram) _then) = __$GuideProgramCopyWithImpl;
@override @useResult
$Res call({
 String channelId, DateTime start, String title, DateTime? end, String? subtitle, String? description, List<String> categories, int? season, int? episode, int? year, String? rating, bool isNew, Uri? image
});




}
/// @nodoc
class __$GuideProgramCopyWithImpl<$Res>
    implements _$GuideProgramCopyWith<$Res> {
  __$GuideProgramCopyWithImpl(this._self, this._then);

  final _GuideProgram _self;
  final $Res Function(_GuideProgram) _then;

/// Create a copy of GuideProgram
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? channelId = null,Object? start = null,Object? title = null,Object? end = freezed,Object? subtitle = freezed,Object? description = freezed,Object? categories = null,Object? season = freezed,Object? episode = freezed,Object? year = freezed,Object? rating = freezed,Object? isNew = null,Object? image = freezed,}) {
  return _then(_GuideProgram(
channelId: null == channelId ? _self.channelId : channelId // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,end: freezed == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime?,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<String>,season: freezed == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as int?,episode: freezed == episode ? _self.episode : episode // ignore: cast_nullable_to_non_nullable
as int?,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as String?,isNew: null == isNew ? _self.isNew : isNew // ignore: cast_nullable_to_non_nullable
as bool,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}


}

// dart format on

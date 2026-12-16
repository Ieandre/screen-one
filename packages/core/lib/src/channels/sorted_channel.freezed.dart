// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sorted_channel.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChannelSubgroup {

 Object get name;



@override
bool operator ==(Object other) {
  final _this = this as ChannelSubgroup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChannelSubgroup&&const DeepCollectionEquality().equals(other.name, _this.name));
}


@override
int get hashCode {
  final _this = this as ChannelSubgroup;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.name));
}

@override
String toString() {
  final _this = this as ChannelSubgroup;
  return 'ChannelSubgroup(name: ${_this.name})';
}


}

/// @nodoc
class $ChannelSubgroupCopyWith<$Res>  {
$ChannelSubgroupCopyWith(ChannelSubgroup _, $Res Function(ChannelSubgroup) __);
}



/// @nodoc


class BrandSubgroup implements ChannelSubgroup {
  const BrandSubgroup(this.name);
  

@override final  String name;

/// Create a copy of ChannelSubgroup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrandSubgroupCopyWith<BrandSubgroup> get copyWith => _$BrandSubgroupCopyWithImpl<BrandSubgroup>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BrandSubgroup&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name);
}

@override
String toString() {
    return 'ChannelSubgroup.brand(name: $name)';
}


}

/// @nodoc
abstract mixin class $BrandSubgroupCopyWith<$Res> implements $ChannelSubgroupCopyWith<$Res> {
  factory $BrandSubgroupCopyWith(BrandSubgroup value, $Res Function(BrandSubgroup) _then) = _$BrandSubgroupCopyWithImpl;
@useResult
$Res call({
 String name
});




}
/// @nodoc
class _$BrandSubgroupCopyWithImpl<$Res>
    implements $BrandSubgroupCopyWith<$Res> {
  _$BrandSubgroupCopyWithImpl(this._self, this._then);

  final BrandSubgroup _self;
  final $Res Function(BrandSubgroup) _then;

/// Create a copy of ChannelSubgroup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,}) {
  return _then(BrandSubgroup(
null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class NamedSubgroup implements ChannelSubgroup {
  const NamedSubgroup(this.name);
  

@override final  SubgroupName name;

/// Create a copy of ChannelSubgroup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NamedSubgroupCopyWith<NamedSubgroup> get copyWith => _$NamedSubgroupCopyWithImpl<NamedSubgroup>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NamedSubgroup&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name);
}

@override
String toString() {
    return 'ChannelSubgroup.named(name: $name)';
}


}

/// @nodoc
abstract mixin class $NamedSubgroupCopyWith<$Res> implements $ChannelSubgroupCopyWith<$Res> {
  factory $NamedSubgroupCopyWith(NamedSubgroup value, $Res Function(NamedSubgroup) _then) = _$NamedSubgroupCopyWithImpl;
@useResult
$Res call({
 SubgroupName name
});




}
/// @nodoc
class _$NamedSubgroupCopyWithImpl<$Res>
    implements $NamedSubgroupCopyWith<$Res> {
  _$NamedSubgroupCopyWithImpl(this._self, this._then);

  final NamedSubgroup _self;
  final $Res Function(NamedSubgroup) _then;

/// Create a copy of ChannelSubgroup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,}) {
  return _then(NamedSubgroup(
null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as SubgroupName,
  ));
}


}

/// @nodoc
mixin _$ChannelVersion {

/// The provider's stream.
 int get streamId; ChannelQuality get quality;/// Whether the provider marks it as a backup.
 bool get backup;
/// Create a copy of ChannelVersion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChannelVersionCopyWith<ChannelVersion> get copyWith => _$ChannelVersionCopyWithImpl<ChannelVersion>(this as ChannelVersion, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChannelVersion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChannelVersion&&(identical(other.streamId, _this.streamId) || other.streamId == _this.streamId)&&(identical(other.quality, _this.quality) || other.quality == _this.quality)&&(identical(other.backup, _this.backup) || other.backup == _this.backup));
}


@override
int get hashCode {
  final _this = this as ChannelVersion;
  return Object.hash(runtimeType,_this.streamId,_this.quality,_this.backup);
}

@override
String toString() {
  final _this = this as ChannelVersion;
  return 'ChannelVersion(streamId: ${_this.streamId}, quality: ${_this.quality}, backup: ${_this.backup})';
}


}

/// @nodoc
abstract mixin class $ChannelVersionCopyWith<$Res>  {
  factory $ChannelVersionCopyWith(ChannelVersion value, $Res Function(ChannelVersion) _then) = _$ChannelVersionCopyWithImpl;
@useResult
$Res call({
 int streamId, ChannelQuality quality, bool backup
});




}
/// @nodoc
class _$ChannelVersionCopyWithImpl<$Res>
    implements $ChannelVersionCopyWith<$Res> {
  _$ChannelVersionCopyWithImpl(this._self, this._then);

  final ChannelVersion _self;
  final $Res Function(ChannelVersion) _then;

/// Create a copy of ChannelVersion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? streamId = null,Object? quality = null,Object? backup = null,}) {
  return _then(ChannelVersion(
streamId: null == streamId ? _self.streamId : streamId // ignore: cast_nullable_to_non_nullable
as int,quality: null == quality ? _self.quality : quality // ignore: cast_nullable_to_non_nullable
as ChannelQuality,backup: null == backup ? _self.backup : backup // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc


class _ChannelVersion implements ChannelVersion {
  const _ChannelVersion({required this.streamId, required this.quality, this.backup = false});
  

/// The provider's stream.
@override final  int streamId;
@override final  ChannelQuality quality;
/// Whether the provider marks it as a backup.
@override@JsonKey() final  bool backup;

/// Create a copy of ChannelVersion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChannelVersionCopyWith<_ChannelVersion> get copyWith => __$ChannelVersionCopyWithImpl<_ChannelVersion>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChannelVersion&&(identical(other.streamId, streamId) || other.streamId == streamId)&&(identical(other.quality, quality) || other.quality == quality)&&(identical(other.backup, backup) || other.backup == backup));
}


@override
int get hashCode {
    return Object.hash(runtimeType,streamId,quality,backup);
}

@override
String toString() {
    return 'ChannelVersion(streamId: $streamId, quality: $quality, backup: $backup)';
}


}

/// @nodoc
abstract mixin class _$ChannelVersionCopyWith<$Res> implements $ChannelVersionCopyWith<$Res> {
  factory _$ChannelVersionCopyWith(_ChannelVersion value, $Res Function(_ChannelVersion) _then) = __$ChannelVersionCopyWithImpl;
@override @useResult
$Res call({
 int streamId, ChannelQuality quality, bool backup
});




}
/// @nodoc
class __$ChannelVersionCopyWithImpl<$Res>
    implements _$ChannelVersionCopyWith<$Res> {
  __$ChannelVersionCopyWithImpl(this._self, this._then);

  final _ChannelVersion _self;
  final $Res Function(_ChannelVersion) _then;

/// Create a copy of ChannelVersion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? streamId = null,Object? quality = null,Object? backup = null,}) {
  return _then(_ChannelVersion(
streamId: null == streamId ? _self.streamId : streamId // ignore: cast_nullable_to_non_nullable
as int,quality: null == quality ? _self.quality : quality // ignore: cast_nullable_to_non_nullable
as ChannelQuality,backup: null == backup ? _self.backup : backup // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ChannelEvent {

/// The title, such as « Lens – Lille ».
 String get title;/// The competition, such as « Ligue 1 », if the name gives it.
 String? get competition;/// When it starts, if the name gives it.
 DateTime? get start;/// When it is expected to end, from the start and the sport.
 DateTime? get end;
/// Create a copy of ChannelEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChannelEventCopyWith<ChannelEvent> get copyWith => _$ChannelEventCopyWithImpl<ChannelEvent>(this as ChannelEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChannelEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChannelEvent&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.competition, _this.competition) || other.competition == _this.competition)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end));
}


@override
int get hashCode {
  final _this = this as ChannelEvent;
  return Object.hash(runtimeType,_this.title,_this.competition,_this.start,_this.end);
}

@override
String toString() {
  final _this = this as ChannelEvent;
  return 'ChannelEvent(title: ${_this.title}, competition: ${_this.competition}, start: ${_this.start}, end: ${_this.end})';
}


}

/// @nodoc
abstract mixin class $ChannelEventCopyWith<$Res>  {
  factory $ChannelEventCopyWith(ChannelEvent value, $Res Function(ChannelEvent) _then) = _$ChannelEventCopyWithImpl;
@useResult
$Res call({
 String title, String? competition, DateTime? start, DateTime? end
});




}
/// @nodoc
class _$ChannelEventCopyWithImpl<$Res>
    implements $ChannelEventCopyWith<$Res> {
  _$ChannelEventCopyWithImpl(this._self, this._then);

  final ChannelEvent _self;
  final $Res Function(ChannelEvent) _then;

/// Create a copy of ChannelEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? competition = freezed,Object? start = freezed,Object? end = freezed,}) {
  return _then(ChannelEvent(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,competition: freezed == competition ? _self.competition : competition // ignore: cast_nullable_to_non_nullable
as String?,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime?,end: freezed == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}



/// @nodoc


class _ChannelEvent implements ChannelEvent {
  const _ChannelEvent({required this.title, this.competition, this.start, this.end});
  

/// The title, such as « Lens – Lille ».
@override final  String title;
/// The competition, such as « Ligue 1 », if the name gives it.
@override final  String? competition;
/// When it starts, if the name gives it.
@override final  DateTime? start;
/// When it is expected to end, from the start and the sport.
@override final  DateTime? end;

/// Create a copy of ChannelEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChannelEventCopyWith<_ChannelEvent> get copyWith => __$ChannelEventCopyWithImpl<_ChannelEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChannelEvent&&(identical(other.title, title) || other.title == title)&&(identical(other.competition, competition) || other.competition == competition)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,competition,start,end);
}

@override
String toString() {
    return 'ChannelEvent(title: $title, competition: $competition, start: $start, end: $end)';
}


}

/// @nodoc
abstract mixin class _$ChannelEventCopyWith<$Res> implements $ChannelEventCopyWith<$Res> {
  factory _$ChannelEventCopyWith(_ChannelEvent value, $Res Function(_ChannelEvent) _then) = __$ChannelEventCopyWithImpl;
@override @useResult
$Res call({
 String title, String? competition, DateTime? start, DateTime? end
});




}
/// @nodoc
class __$ChannelEventCopyWithImpl<$Res>
    implements _$ChannelEventCopyWith<$Res> {
  __$ChannelEventCopyWithImpl(this._self, this._then);

  final _ChannelEvent _self;
  final $Res Function(_ChannelEvent) _then;

/// Create a copy of ChannelEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? competition = freezed,Object? start = freezed,Object? end = freezed,}) {
  return _then(_ChannelEvent(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,competition: freezed == competition ? _self.competition : competition // ignore: cast_nullable_to_non_nullable
as String?,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime?,end: freezed == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$SortedChannel {

/// The clean name, such as « TF1 » for « FR| TF1 FHD ᴿᴬᵂ ».
 String get name;/// The country or region: an ISO 3166 code, or one of the regions
/// that the sorting reads in the provider's categories (`INT`, `ARB`…).
 String get country; ChannelGenre get genre;/// The versions, the one to play first at the head.
 List<ChannelVersion> get versions; ChannelSubgroup? get subgroup;/// The provider's categories where the channel appears.
 List<String> get categoryIds;/// Identifiers of the channel in the TV guide.
 List<String> get guideIds;/// Number in its country: on the TNT in France, in the official
/// numbering where the country has one, else in the usual order.
 int? get countryNumber;/// The provider's channel number.
 int? get providerNumber; Uri? get logo;/// The match or show that the channel announces.
 ChannelEvent? get event;/// Whether it is the feed of a French channel for the French West
/// Indies: the screens add the region to its name.
 bool get caribbeanFeed;
/// Create a copy of SortedChannel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SortedChannelCopyWith<SortedChannel> get copyWith => _$SortedChannelCopyWithImpl<SortedChannel>(this as SortedChannel, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SortedChannel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SortedChannel&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.country, _this.country) || other.country == _this.country)&&(identical(other.genre, _this.genre) || other.genre == _this.genre)&&const DeepCollectionEquality().equals(other.versions, _this.versions)&&(identical(other.subgroup, _this.subgroup) || other.subgroup == _this.subgroup)&&const DeepCollectionEquality().equals(other.categoryIds, _this.categoryIds)&&const DeepCollectionEquality().equals(other.guideIds, _this.guideIds)&&(identical(other.countryNumber, _this.countryNumber) || other.countryNumber == _this.countryNumber)&&(identical(other.providerNumber, _this.providerNumber) || other.providerNumber == _this.providerNumber)&&(identical(other.logo, _this.logo) || other.logo == _this.logo)&&(identical(other.event, _this.event) || other.event == _this.event)&&(identical(other.caribbeanFeed, _this.caribbeanFeed) || other.caribbeanFeed == _this.caribbeanFeed));
}


@override
int get hashCode {
  final _this = this as SortedChannel;
  return Object.hash(runtimeType,_this.name,_this.country,_this.genre,const DeepCollectionEquality().hash(_this.versions),_this.subgroup,const DeepCollectionEquality().hash(_this.categoryIds),const DeepCollectionEquality().hash(_this.guideIds),_this.countryNumber,_this.providerNumber,_this.logo,_this.event,_this.caribbeanFeed);
}

@override
String toString() {
  final _this = this as SortedChannel;
  return 'SortedChannel(name: ${_this.name}, country: ${_this.country}, genre: ${_this.genre}, versions: ${_this.versions}, subgroup: ${_this.subgroup}, categoryIds: ${_this.categoryIds}, guideIds: ${_this.guideIds}, countryNumber: ${_this.countryNumber}, providerNumber: ${_this.providerNumber}, logo: ${_this.logo}, event: ${_this.event}, caribbeanFeed: ${_this.caribbeanFeed})';
}


}

/// @nodoc
abstract mixin class $SortedChannelCopyWith<$Res>  {
  factory $SortedChannelCopyWith(SortedChannel value, $Res Function(SortedChannel) _then) = _$SortedChannelCopyWithImpl;
@useResult
$Res call({
 String name, String country, ChannelGenre genre, List<ChannelVersion> versions, ChannelSubgroup? subgroup, List<String> categoryIds, List<String> guideIds, int? countryNumber, int? providerNumber, Uri? logo, ChannelEvent? event, bool caribbeanFeed
});


$ChannelSubgroupCopyWith<$Res>? get subgroup;$ChannelEventCopyWith<$Res>? get event;

}
/// @nodoc
class _$SortedChannelCopyWithImpl<$Res>
    implements $SortedChannelCopyWith<$Res> {
  _$SortedChannelCopyWithImpl(this._self, this._then);

  final SortedChannel _self;
  final $Res Function(SortedChannel) _then;

/// Create a copy of SortedChannel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? country = null,Object? genre = null,Object? versions = null,Object? subgroup = freezed,Object? categoryIds = null,Object? guideIds = null,Object? countryNumber = freezed,Object? providerNumber = freezed,Object? logo = freezed,Object? event = freezed,Object? caribbeanFeed = null,}) {
  return _then(SortedChannel(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,genre: null == genre ? _self.genre : genre // ignore: cast_nullable_to_non_nullable
as ChannelGenre,versions: null == versions ? _self.versions : versions // ignore: cast_nullable_to_non_nullable
as List<ChannelVersion>,subgroup: freezed == subgroup ? _self.subgroup : subgroup // ignore: cast_nullable_to_non_nullable
as ChannelSubgroup?,categoryIds: null == categoryIds ? _self.categoryIds : categoryIds // ignore: cast_nullable_to_non_nullable
as List<String>,guideIds: null == guideIds ? _self.guideIds : guideIds // ignore: cast_nullable_to_non_nullable
as List<String>,countryNumber: freezed == countryNumber ? _self.countryNumber : countryNumber // ignore: cast_nullable_to_non_nullable
as int?,providerNumber: freezed == providerNumber ? _self.providerNumber : providerNumber // ignore: cast_nullable_to_non_nullable
as int?,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as Uri?,event: freezed == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as ChannelEvent?,caribbeanFeed: null == caribbeanFeed ? _self.caribbeanFeed : caribbeanFeed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of SortedChannel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChannelSubgroupCopyWith<$Res>? get subgroup {
    if (_self.subgroup == null) {
    return null;
  }

  return $ChannelSubgroupCopyWith<$Res>(_self.subgroup!, (value) {
    return _then(_self.copyWith(subgroup: value));
  });
}/// Create a copy of SortedChannel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChannelEventCopyWith<$Res>? get event {
    if (_self.event == null) {
    return null;
  }

  return $ChannelEventCopyWith<$Res>(_self.event!, (value) {
    return _then(_self.copyWith(event: value));
  });
}
}



/// @nodoc


class _SortedChannel implements SortedChannel {
  const _SortedChannel({required this.name, required this.country, required this.genre, required  List<ChannelVersion> versions, this.subgroup,  List<String> categoryIds = const <String>[],  List<String> guideIds = const <String>[], this.countryNumber, this.providerNumber, this.logo, this.event, this.caribbeanFeed = false}): _versions = versions,_categoryIds = categoryIds,_guideIds = guideIds;
  

/// The clean name, such as « TF1 » for « FR| TF1 FHD ᴿᴬᵂ ».
@override final  String name;
/// The country or region: an ISO 3166 code, or one of the regions
/// that the sorting reads in the provider's categories (`INT`, `ARB`…).
@override final  String country;
@override final  ChannelGenre genre;
/// The versions, the one to play first at the head.
 final  List<ChannelVersion> _versions;
/// The versions, the one to play first at the head.
@override List<ChannelVersion> get versions {
  if (_versions is EqualUnmodifiableListView) return _versions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_versions);
}

@override final  ChannelSubgroup? subgroup;
/// The provider's categories where the channel appears.
 final  List<String> _categoryIds;
/// The provider's categories where the channel appears.
@override@JsonKey() List<String> get categoryIds {
  if (_categoryIds is EqualUnmodifiableListView) return _categoryIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categoryIds);
}

/// Identifiers of the channel in the TV guide.
 final  List<String> _guideIds;
/// Identifiers of the channel in the TV guide.
@override@JsonKey() List<String> get guideIds {
  if (_guideIds is EqualUnmodifiableListView) return _guideIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_guideIds);
}

/// Number in its country: on the TNT in France, in the official
/// numbering where the country has one, else in the usual order.
@override final  int? countryNumber;
/// The provider's channel number.
@override final  int? providerNumber;
@override final  Uri? logo;
/// The match or show that the channel announces.
@override final  ChannelEvent? event;
/// Whether it is the feed of a French channel for the French West
/// Indies: the screens add the region to its name.
@override@JsonKey() final  bool caribbeanFeed;

/// Create a copy of SortedChannel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SortedChannelCopyWith<_SortedChannel> get copyWith => __$SortedChannelCopyWithImpl<_SortedChannel>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SortedChannel&&(identical(other.name, name) || other.name == name)&&(identical(other.country, country) || other.country == country)&&(identical(other.genre, genre) || other.genre == genre)&&const DeepCollectionEquality().equals(other.versions, _versions)&&(identical(other.subgroup, subgroup) || other.subgroup == subgroup)&&const DeepCollectionEquality().equals(other.categoryIds, _categoryIds)&&const DeepCollectionEquality().equals(other.guideIds, _guideIds)&&(identical(other.countryNumber, countryNumber) || other.countryNumber == countryNumber)&&(identical(other.providerNumber, providerNumber) || other.providerNumber == providerNumber)&&(identical(other.logo, logo) || other.logo == logo)&&(identical(other.event, event) || other.event == event)&&(identical(other.caribbeanFeed, caribbeanFeed) || other.caribbeanFeed == caribbeanFeed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,country,genre,const DeepCollectionEquality().hash(_versions),subgroup,const DeepCollectionEquality().hash(_categoryIds),const DeepCollectionEquality().hash(_guideIds),countryNumber,providerNumber,logo,event,caribbeanFeed);
}

@override
String toString() {
    return 'SortedChannel(name: $name, country: $country, genre: $genre, versions: $versions, subgroup: $subgroup, categoryIds: $categoryIds, guideIds: $guideIds, countryNumber: $countryNumber, providerNumber: $providerNumber, logo: $logo, event: $event, caribbeanFeed: $caribbeanFeed)';
}


}

/// @nodoc
abstract mixin class _$SortedChannelCopyWith<$Res> implements $SortedChannelCopyWith<$Res> {
  factory _$SortedChannelCopyWith(_SortedChannel value, $Res Function(_SortedChannel) _then) = __$SortedChannelCopyWithImpl;
@override @useResult
$Res call({
 String name, String country, ChannelGenre genre, List<ChannelVersion> versions, ChannelSubgroup? subgroup, List<String> categoryIds, List<String> guideIds, int? countryNumber, int? providerNumber, Uri? logo, ChannelEvent? event, bool caribbeanFeed
});


@override $ChannelSubgroupCopyWith<$Res>? get subgroup;@override $ChannelEventCopyWith<$Res>? get event;

}
/// @nodoc
class __$SortedChannelCopyWithImpl<$Res>
    implements _$SortedChannelCopyWith<$Res> {
  __$SortedChannelCopyWithImpl(this._self, this._then);

  final _SortedChannel _self;
  final $Res Function(_SortedChannel) _then;

/// Create a copy of SortedChannel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? country = null,Object? genre = null,Object? versions = null,Object? subgroup = freezed,Object? categoryIds = null,Object? guideIds = null,Object? countryNumber = freezed,Object? providerNumber = freezed,Object? logo = freezed,Object? event = freezed,Object? caribbeanFeed = null,}) {
  return _then(_SortedChannel(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,genre: null == genre ? _self.genre : genre // ignore: cast_nullable_to_non_nullable
as ChannelGenre,versions: null == versions ? _self._versions : versions // ignore: cast_nullable_to_non_nullable
as List<ChannelVersion>,subgroup: freezed == subgroup ? _self.subgroup : subgroup // ignore: cast_nullable_to_non_nullable
as ChannelSubgroup?,categoryIds: null == categoryIds ? _self._categoryIds : categoryIds // ignore: cast_nullable_to_non_nullable
as List<String>,guideIds: null == guideIds ? _self._guideIds : guideIds // ignore: cast_nullable_to_non_nullable
as List<String>,countryNumber: freezed == countryNumber ? _self.countryNumber : countryNumber // ignore: cast_nullable_to_non_nullable
as int?,providerNumber: freezed == providerNumber ? _self.providerNumber : providerNumber // ignore: cast_nullable_to_non_nullable
as int?,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as Uri?,event: freezed == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as ChannelEvent?,caribbeanFeed: null == caribbeanFeed ? _self.caribbeanFeed : caribbeanFeed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of SortedChannel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChannelSubgroupCopyWith<$Res>? get subgroup {
    if (_self.subgroup == null) {
    return null;
  }

  return $ChannelSubgroupCopyWith<$Res>(_self.subgroup!, (value) {
    return _then(_self.copyWith(subgroup: value));
  });
}/// Create a copy of SortedChannel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChannelEventCopyWith<$Res>? get event {
    if (_self.event == null) {
    return null;
  }

  return $ChannelEventCopyWith<$Res>(_self.event!, (value) {
    return _then(_self.copyWith(event: value));
  });
}
}

// dart format on

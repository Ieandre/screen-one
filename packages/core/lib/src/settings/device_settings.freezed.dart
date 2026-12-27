// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'device_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DeviceSettings {

/// The language of the interface, as an ISO 639-1 code; null for the
/// device's own, when the app speaks it.
 String? get language;/// The language the sound is chosen in, as an ISO 639-1 code, or
/// [originalAudio]; null for the language of the interface.
 String? get audioLanguage;/// When subtitles show.
 SubtitlesMode get subtitles;/// The language of the subtitles, as an ISO 639-1 code; null for the
/// language of the interface.
 String? get subtitlesLanguage;/// How large the subtitles are drawn.
 SubtitlesSize get subtitlesSize;/// The best picture chosen.
 QualityCap get quality;/// Whether the next episode starts on its own.
 bool get autoNextEpisode;/// When the end of an episode shows.
 EndingScreen get ending;/// What happens to the recap and the intro of an episode.
 SkipMode get skipping;/// Whether the screen switches to the frame rate of the film
/// (DECISIONS.md, point 8).
 bool get frameRateMatching;/// Which way ↑ zaps.
 ZapDirection get zapping;/// The screen the app opens on.
 OpeningScreen get openOn;/// Whether the opening of the app is heard.
 bool get openingSound;/// Whether the chip of the device decodes the picture.
 bool get hardwareDecoding;/// How much of a stream is received before it plays.
 PlaybackReserve get reserve;/// The subscription in use; null for the first one kept.
 SourceId? get activeSource;/// When the catalog of each subscription is imported again; nightly for
/// one not listed.
 Map<SourceId, CatalogUpdate> get updates;/// Where the setup of each subscription stands; one not listed is set
/// up.
 Map<SourceId, SetupStep> get setups;/// Whether the first launch offered an account: it does so once.
 bool get accountOffered;/// Whether the account closed on this device, its password changed
/// elsewhere: the next opening says so.
 bool get accountClosed;
/// Create a copy of DeviceSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeviceSettingsCopyWith<DeviceSettings> get copyWith => _$DeviceSettingsCopyWithImpl<DeviceSettings>(this as DeviceSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DeviceSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeviceSettings&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.audioLanguage, _this.audioLanguage) || other.audioLanguage == _this.audioLanguage)&&(identical(other.subtitles, _this.subtitles) || other.subtitles == _this.subtitles)&&(identical(other.subtitlesLanguage, _this.subtitlesLanguage) || other.subtitlesLanguage == _this.subtitlesLanguage)&&(identical(other.subtitlesSize, _this.subtitlesSize) || other.subtitlesSize == _this.subtitlesSize)&&(identical(other.quality, _this.quality) || other.quality == _this.quality)&&(identical(other.autoNextEpisode, _this.autoNextEpisode) || other.autoNextEpisode == _this.autoNextEpisode)&&(identical(other.ending, _this.ending) || other.ending == _this.ending)&&(identical(other.skipping, _this.skipping) || other.skipping == _this.skipping)&&(identical(other.frameRateMatching, _this.frameRateMatching) || other.frameRateMatching == _this.frameRateMatching)&&(identical(other.zapping, _this.zapping) || other.zapping == _this.zapping)&&(identical(other.openOn, _this.openOn) || other.openOn == _this.openOn)&&(identical(other.openingSound, _this.openingSound) || other.openingSound == _this.openingSound)&&(identical(other.hardwareDecoding, _this.hardwareDecoding) || other.hardwareDecoding == _this.hardwareDecoding)&&(identical(other.reserve, _this.reserve) || other.reserve == _this.reserve)&&(identical(other.activeSource, _this.activeSource) || other.activeSource == _this.activeSource)&&const DeepCollectionEquality().equals(other.updates, _this.updates)&&const DeepCollectionEquality().equals(other.setups, _this.setups)&&(identical(other.accountOffered, _this.accountOffered) || other.accountOffered == _this.accountOffered)&&(identical(other.accountClosed, _this.accountClosed) || other.accountClosed == _this.accountClosed));
}


@override
int get hashCode {
  final _this = this as DeviceSettings;
  return Object.hashAll([runtimeType,_this.language,_this.audioLanguage,_this.subtitles,_this.subtitlesLanguage,_this.subtitlesSize,_this.quality,_this.autoNextEpisode,_this.ending,_this.skipping,_this.frameRateMatching,_this.zapping,_this.openOn,_this.openingSound,_this.hardwareDecoding,_this.reserve,_this.activeSource,const DeepCollectionEquality().hash(_this.updates),const DeepCollectionEquality().hash(_this.setups),_this.accountOffered,_this.accountClosed]);
}

@override
String toString() {
  final _this = this as DeviceSettings;
  return 'DeviceSettings(language: ${_this.language}, audioLanguage: ${_this.audioLanguage}, subtitles: ${_this.subtitles}, subtitlesLanguage: ${_this.subtitlesLanguage}, subtitlesSize: ${_this.subtitlesSize}, quality: ${_this.quality}, autoNextEpisode: ${_this.autoNextEpisode}, ending: ${_this.ending}, skipping: ${_this.skipping}, frameRateMatching: ${_this.frameRateMatching}, zapping: ${_this.zapping}, openOn: ${_this.openOn}, openingSound: ${_this.openingSound}, hardwareDecoding: ${_this.hardwareDecoding}, reserve: ${_this.reserve}, activeSource: ${_this.activeSource}, updates: ${_this.updates}, setups: ${_this.setups}, accountOffered: ${_this.accountOffered}, accountClosed: ${_this.accountClosed})';
}


}

/// @nodoc
abstract mixin class $DeviceSettingsCopyWith<$Res>  {
  factory $DeviceSettingsCopyWith(DeviceSettings value, $Res Function(DeviceSettings) _then) = _$DeviceSettingsCopyWithImpl;
@useResult
$Res call({
 String? language, String? audioLanguage, SubtitlesMode subtitles, String? subtitlesLanguage, SubtitlesSize subtitlesSize, QualityCap quality, bool autoNextEpisode, EndingScreen ending, SkipMode skipping, bool frameRateMatching, ZapDirection zapping, OpeningScreen openOn, bool openingSound, bool hardwareDecoding, PlaybackReserve reserve, SourceId? activeSource, Map<SourceId, CatalogUpdate> updates, Map<SourceId, SetupStep> setups, bool accountOffered, bool accountClosed
});




}
/// @nodoc
class _$DeviceSettingsCopyWithImpl<$Res>
    implements $DeviceSettingsCopyWith<$Res> {
  _$DeviceSettingsCopyWithImpl(this._self, this._then);

  final DeviceSettings _self;
  final $Res Function(DeviceSettings) _then;

/// Create a copy of DeviceSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? language = freezed,Object? audioLanguage = freezed,Object? subtitles = null,Object? subtitlesLanguage = freezed,Object? subtitlesSize = null,Object? quality = null,Object? autoNextEpisode = null,Object? ending = null,Object? skipping = null,Object? frameRateMatching = null,Object? zapping = null,Object? openOn = null,Object? openingSound = null,Object? hardwareDecoding = null,Object? reserve = null,Object? activeSource = freezed,Object? updates = null,Object? setups = null,Object? accountOffered = null,Object? accountClosed = null,}) {
  return _then(DeviceSettings(
language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,audioLanguage: freezed == audioLanguage ? _self.audioLanguage : audioLanguage // ignore: cast_nullable_to_non_nullable
as String?,subtitles: null == subtitles ? _self.subtitles : subtitles // ignore: cast_nullable_to_non_nullable
as SubtitlesMode,subtitlesLanguage: freezed == subtitlesLanguage ? _self.subtitlesLanguage : subtitlesLanguage // ignore: cast_nullable_to_non_nullable
as String?,subtitlesSize: null == subtitlesSize ? _self.subtitlesSize : subtitlesSize // ignore: cast_nullable_to_non_nullable
as SubtitlesSize,quality: null == quality ? _self.quality : quality // ignore: cast_nullable_to_non_nullable
as QualityCap,autoNextEpisode: null == autoNextEpisode ? _self.autoNextEpisode : autoNextEpisode // ignore: cast_nullable_to_non_nullable
as bool,ending: null == ending ? _self.ending : ending // ignore: cast_nullable_to_non_nullable
as EndingScreen,skipping: null == skipping ? _self.skipping : skipping // ignore: cast_nullable_to_non_nullable
as SkipMode,frameRateMatching: null == frameRateMatching ? _self.frameRateMatching : frameRateMatching // ignore: cast_nullable_to_non_nullable
as bool,zapping: null == zapping ? _self.zapping : zapping // ignore: cast_nullable_to_non_nullable
as ZapDirection,openOn: null == openOn ? _self.openOn : openOn // ignore: cast_nullable_to_non_nullable
as OpeningScreen,openingSound: null == openingSound ? _self.openingSound : openingSound // ignore: cast_nullable_to_non_nullable
as bool,hardwareDecoding: null == hardwareDecoding ? _self.hardwareDecoding : hardwareDecoding // ignore: cast_nullable_to_non_nullable
as bool,reserve: null == reserve ? _self.reserve : reserve // ignore: cast_nullable_to_non_nullable
as PlaybackReserve,activeSource: freezed == activeSource ? _self.activeSource : activeSource // ignore: cast_nullable_to_non_nullable
as SourceId?,updates: null == updates ? _self.updates : updates // ignore: cast_nullable_to_non_nullable
as Map<SourceId, CatalogUpdate>,setups: null == setups ? _self.setups : setups // ignore: cast_nullable_to_non_nullable
as Map<SourceId, SetupStep>,accountOffered: null == accountOffered ? _self.accountOffered : accountOffered // ignore: cast_nullable_to_non_nullable
as bool,accountClosed: null == accountClosed ? _self.accountClosed : accountClosed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc


class _DeviceSettings implements DeviceSettings {
  const _DeviceSettings({this.language, this.audioLanguage, this.subtitles = SubtitlesMode.foreignAudio, this.subtitlesLanguage, this.subtitlesSize = SubtitlesSize.medium, this.quality = QualityCap.best, this.autoNextEpisode = true, this.ending = EndingScreen.oneMinuteForty, this.skipping = SkipMode.button, this.frameRateMatching = true, this.zapping = ZapDirection.upIsHigher, this.openOn = OpeningScreen.home, this.openingSound = true, this.hardwareDecoding = true, this.reserve = PlaybackReserve.normal, this.activeSource,  Map<SourceId, CatalogUpdate> updates = const <SourceId, CatalogUpdate>{},  Map<SourceId, SetupStep> setups = const <SourceId, SetupStep>{}, this.accountOffered = false, this.accountClosed = false}): _updates = updates,_setups = setups;
  

/// The language of the interface, as an ISO 639-1 code; null for the
/// device's own, when the app speaks it.
@override final  String? language;
/// The language the sound is chosen in, as an ISO 639-1 code, or
/// [originalAudio]; null for the language of the interface.
@override final  String? audioLanguage;
/// When subtitles show.
@override@JsonKey() final  SubtitlesMode subtitles;
/// The language of the subtitles, as an ISO 639-1 code; null for the
/// language of the interface.
@override final  String? subtitlesLanguage;
/// How large the subtitles are drawn.
@override@JsonKey() final  SubtitlesSize subtitlesSize;
/// The best picture chosen.
@override@JsonKey() final  QualityCap quality;
/// Whether the next episode starts on its own.
@override@JsonKey() final  bool autoNextEpisode;
/// When the end of an episode shows.
@override@JsonKey() final  EndingScreen ending;
/// What happens to the recap and the intro of an episode.
@override@JsonKey() final  SkipMode skipping;
/// Whether the screen switches to the frame rate of the film
/// (DECISIONS.md, point 8).
@override@JsonKey() final  bool frameRateMatching;
/// Which way ↑ zaps.
@override@JsonKey() final  ZapDirection zapping;
/// The screen the app opens on.
@override@JsonKey() final  OpeningScreen openOn;
/// Whether the opening of the app is heard.
@override@JsonKey() final  bool openingSound;
/// Whether the chip of the device decodes the picture.
@override@JsonKey() final  bool hardwareDecoding;
/// How much of a stream is received before it plays.
@override@JsonKey() final  PlaybackReserve reserve;
/// The subscription in use; null for the first one kept.
@override final  SourceId? activeSource;
/// When the catalog of each subscription is imported again; nightly for
/// one not listed.
 final  Map<SourceId, CatalogUpdate> _updates;
/// When the catalog of each subscription is imported again; nightly for
/// one not listed.
@override@JsonKey() Map<SourceId, CatalogUpdate> get updates {
  if (_updates is EqualUnmodifiableMapView) return _updates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_updates);
}

/// Where the setup of each subscription stands; one not listed is set
/// up.
 final  Map<SourceId, SetupStep> _setups;
/// Where the setup of each subscription stands; one not listed is set
/// up.
@override@JsonKey() Map<SourceId, SetupStep> get setups {
  if (_setups is EqualUnmodifiableMapView) return _setups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_setups);
}

/// Whether the first launch offered an account: it does so once.
@override@JsonKey() final  bool accountOffered;
/// Whether the account closed on this device, its password changed
/// elsewhere: the next opening says so.
@override@JsonKey() final  bool accountClosed;

/// Create a copy of DeviceSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeviceSettingsCopyWith<_DeviceSettings> get copyWith => __$DeviceSettingsCopyWithImpl<_DeviceSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeviceSettings&&(identical(other.language, language) || other.language == language)&&(identical(other.audioLanguage, audioLanguage) || other.audioLanguage == audioLanguage)&&(identical(other.subtitles, subtitles) || other.subtitles == subtitles)&&(identical(other.subtitlesLanguage, subtitlesLanguage) || other.subtitlesLanguage == subtitlesLanguage)&&(identical(other.subtitlesSize, subtitlesSize) || other.subtitlesSize == subtitlesSize)&&(identical(other.quality, quality) || other.quality == quality)&&(identical(other.autoNextEpisode, autoNextEpisode) || other.autoNextEpisode == autoNextEpisode)&&(identical(other.ending, ending) || other.ending == ending)&&(identical(other.skipping, skipping) || other.skipping == skipping)&&(identical(other.frameRateMatching, frameRateMatching) || other.frameRateMatching == frameRateMatching)&&(identical(other.zapping, zapping) || other.zapping == zapping)&&(identical(other.openOn, openOn) || other.openOn == openOn)&&(identical(other.openingSound, openingSound) || other.openingSound == openingSound)&&(identical(other.hardwareDecoding, hardwareDecoding) || other.hardwareDecoding == hardwareDecoding)&&(identical(other.reserve, reserve) || other.reserve == reserve)&&(identical(other.activeSource, activeSource) || other.activeSource == activeSource)&&const DeepCollectionEquality().equals(other.updates, _updates)&&const DeepCollectionEquality().equals(other.setups, _setups)&&(identical(other.accountOffered, accountOffered) || other.accountOffered == accountOffered)&&(identical(other.accountClosed, accountClosed) || other.accountClosed == accountClosed));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,language,audioLanguage,subtitles,subtitlesLanguage,subtitlesSize,quality,autoNextEpisode,ending,skipping,frameRateMatching,zapping,openOn,openingSound,hardwareDecoding,reserve,activeSource,const DeepCollectionEquality().hash(_updates),const DeepCollectionEquality().hash(_setups),accountOffered,accountClosed]);
}

@override
String toString() {
    return 'DeviceSettings(language: $language, audioLanguage: $audioLanguage, subtitles: $subtitles, subtitlesLanguage: $subtitlesLanguage, subtitlesSize: $subtitlesSize, quality: $quality, autoNextEpisode: $autoNextEpisode, ending: $ending, skipping: $skipping, frameRateMatching: $frameRateMatching, zapping: $zapping, openOn: $openOn, openingSound: $openingSound, hardwareDecoding: $hardwareDecoding, reserve: $reserve, activeSource: $activeSource, updates: $updates, setups: $setups, accountOffered: $accountOffered, accountClosed: $accountClosed)';
}


}

/// @nodoc
abstract mixin class _$DeviceSettingsCopyWith<$Res> implements $DeviceSettingsCopyWith<$Res> {
  factory _$DeviceSettingsCopyWith(_DeviceSettings value, $Res Function(_DeviceSettings) _then) = __$DeviceSettingsCopyWithImpl;
@override @useResult
$Res call({
 String? language, String? audioLanguage, SubtitlesMode subtitles, String? subtitlesLanguage, SubtitlesSize subtitlesSize, QualityCap quality, bool autoNextEpisode, EndingScreen ending, SkipMode skipping, bool frameRateMatching, ZapDirection zapping, OpeningScreen openOn, bool openingSound, bool hardwareDecoding, PlaybackReserve reserve, SourceId? activeSource, Map<SourceId, CatalogUpdate> updates, Map<SourceId, SetupStep> setups, bool accountOffered, bool accountClosed
});




}
/// @nodoc
class __$DeviceSettingsCopyWithImpl<$Res>
    implements _$DeviceSettingsCopyWith<$Res> {
  __$DeviceSettingsCopyWithImpl(this._self, this._then);

  final _DeviceSettings _self;
  final $Res Function(_DeviceSettings) _then;

/// Create a copy of DeviceSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? language = freezed,Object? audioLanguage = freezed,Object? subtitles = null,Object? subtitlesLanguage = freezed,Object? subtitlesSize = null,Object? quality = null,Object? autoNextEpisode = null,Object? ending = null,Object? skipping = null,Object? frameRateMatching = null,Object? zapping = null,Object? openOn = null,Object? openingSound = null,Object? hardwareDecoding = null,Object? reserve = null,Object? activeSource = freezed,Object? updates = null,Object? setups = null,Object? accountOffered = null,Object? accountClosed = null,}) {
  return _then(_DeviceSettings(
language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,audioLanguage: freezed == audioLanguage ? _self.audioLanguage : audioLanguage // ignore: cast_nullable_to_non_nullable
as String?,subtitles: null == subtitles ? _self.subtitles : subtitles // ignore: cast_nullable_to_non_nullable
as SubtitlesMode,subtitlesLanguage: freezed == subtitlesLanguage ? _self.subtitlesLanguage : subtitlesLanguage // ignore: cast_nullable_to_non_nullable
as String?,subtitlesSize: null == subtitlesSize ? _self.subtitlesSize : subtitlesSize // ignore: cast_nullable_to_non_nullable
as SubtitlesSize,quality: null == quality ? _self.quality : quality // ignore: cast_nullable_to_non_nullable
as QualityCap,autoNextEpisode: null == autoNextEpisode ? _self.autoNextEpisode : autoNextEpisode // ignore: cast_nullable_to_non_nullable
as bool,ending: null == ending ? _self.ending : ending // ignore: cast_nullable_to_non_nullable
as EndingScreen,skipping: null == skipping ? _self.skipping : skipping // ignore: cast_nullable_to_non_nullable
as SkipMode,frameRateMatching: null == frameRateMatching ? _self.frameRateMatching : frameRateMatching // ignore: cast_nullable_to_non_nullable
as bool,zapping: null == zapping ? _self.zapping : zapping // ignore: cast_nullable_to_non_nullable
as ZapDirection,openOn: null == openOn ? _self.openOn : openOn // ignore: cast_nullable_to_non_nullable
as OpeningScreen,openingSound: null == openingSound ? _self.openingSound : openingSound // ignore: cast_nullable_to_non_nullable
as bool,hardwareDecoding: null == hardwareDecoding ? _self.hardwareDecoding : hardwareDecoding // ignore: cast_nullable_to_non_nullable
as bool,reserve: null == reserve ? _self.reserve : reserve // ignore: cast_nullable_to_non_nullable
as PlaybackReserve,activeSource: freezed == activeSource ? _self.activeSource : activeSource // ignore: cast_nullable_to_non_nullable
as SourceId?,updates: null == updates ? _self._updates : updates // ignore: cast_nullable_to_non_nullable
as Map<SourceId, CatalogUpdate>,setups: null == setups ? _self._setups : setups // ignore: cast_nullable_to_non_nullable
as Map<SourceId, SetupStep>,accountOffered: null == accountOffered ? _self.accountOffered : accountOffered // ignore: cast_nullable_to_non_nullable
as bool,accountClosed: null == accountClosed ? _self.accountClosed : accountClosed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on

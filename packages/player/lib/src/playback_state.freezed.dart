// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'playback_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VideoFormat {

/// Width in pixels, pixel shape included.
 int get width;/// Height in pixels.
 int get height;/// Frames per second; null when the stream does not tell.
 double? get frameRate; HdrFormat get hdr;/// The codec, as a MIME type (`video/hevc`).
 String? get codec;
/// Create a copy of VideoFormat
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VideoFormatCopyWith<VideoFormat> get copyWith => _$VideoFormatCopyWithImpl<VideoFormat>(this as VideoFormat, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as VideoFormat;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VideoFormat&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.frameRate, _this.frameRate) || other.frameRate == _this.frameRate)&&(identical(other.hdr, _this.hdr) || other.hdr == _this.hdr)&&(identical(other.codec, _this.codec) || other.codec == _this.codec));
}


@override
int get hashCode {
  final _this = this as VideoFormat;
  return Object.hash(runtimeType,_this.width,_this.height,_this.frameRate,_this.hdr,_this.codec);
}

@override
String toString() {
  final _this = this as VideoFormat;
  return 'VideoFormat(width: ${_this.width}, height: ${_this.height}, frameRate: ${_this.frameRate}, hdr: ${_this.hdr}, codec: ${_this.codec})';
}


}

/// @nodoc
abstract mixin class $VideoFormatCopyWith<$Res>  {
  factory $VideoFormatCopyWith(VideoFormat value, $Res Function(VideoFormat) _then) = _$VideoFormatCopyWithImpl;
@useResult
$Res call({
 int width, int height, double? frameRate, HdrFormat hdr, String? codec
});




}
/// @nodoc
class _$VideoFormatCopyWithImpl<$Res>
    implements $VideoFormatCopyWith<$Res> {
  _$VideoFormatCopyWithImpl(this._self, this._then);

  final VideoFormat _self;
  final $Res Function(VideoFormat) _then;

/// Create a copy of VideoFormat
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? width = null,Object? height = null,Object? frameRate = freezed,Object? hdr = null,Object? codec = freezed,}) {
  return _then(VideoFormat(
width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,frameRate: freezed == frameRate ? _self.frameRate : frameRate // ignore: cast_nullable_to_non_nullable
as double?,hdr: null == hdr ? _self.hdr : hdr // ignore: cast_nullable_to_non_nullable
as HdrFormat,codec: freezed == codec ? _self.codec : codec // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}



/// @nodoc


class _VideoFormat implements VideoFormat {
  const _VideoFormat({required this.width, required this.height, this.frameRate, this.hdr = HdrFormat.none, this.codec});
  

/// Width in pixels, pixel shape included.
@override final  int width;
/// Height in pixels.
@override final  int height;
/// Frames per second; null when the stream does not tell.
@override final  double? frameRate;
@override@JsonKey() final  HdrFormat hdr;
/// The codec, as a MIME type (`video/hevc`).
@override final  String? codec;

/// Create a copy of VideoFormat
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VideoFormatCopyWith<_VideoFormat> get copyWith => __$VideoFormatCopyWithImpl<_VideoFormat>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VideoFormat&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.frameRate, frameRate) || other.frameRate == frameRate)&&(identical(other.hdr, hdr) || other.hdr == hdr)&&(identical(other.codec, codec) || other.codec == codec));
}


@override
int get hashCode {
    return Object.hash(runtimeType,width,height,frameRate,hdr,codec);
}

@override
String toString() {
    return 'VideoFormat(width: $width, height: $height, frameRate: $frameRate, hdr: $hdr, codec: $codec)';
}


}

/// @nodoc
abstract mixin class _$VideoFormatCopyWith<$Res> implements $VideoFormatCopyWith<$Res> {
  factory _$VideoFormatCopyWith(_VideoFormat value, $Res Function(_VideoFormat) _then) = __$VideoFormatCopyWithImpl;
@override @useResult
$Res call({
 int width, int height, double? frameRate, HdrFormat hdr, String? codec
});




}
/// @nodoc
class __$VideoFormatCopyWithImpl<$Res>
    implements _$VideoFormatCopyWith<$Res> {
  __$VideoFormatCopyWithImpl(this._self, this._then);

  final _VideoFormat _self;
  final $Res Function(_VideoFormat) _then;

/// Create a copy of VideoFormat
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? width = null,Object? height = null,Object? frameRate = freezed,Object? hdr = null,Object? codec = freezed,}) {
  return _then(_VideoFormat(
width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,frameRate: freezed == frameRate ? _self.frameRate : frameRate // ignore: cast_nullable_to_non_nullable
as double?,hdr: null == hdr ? _self.hdr : hdr // ignore: cast_nullable_to_non_nullable
as HdrFormat,codec: freezed == codec ? _self.codec : codec // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$MediaTrack {

/// Names the track to choose it, while the stream plays.
 String get id;/// ISO 639 code (`fr`, `en`); null when the stream does not tell.
 String? get language;/// The name the stream gives, such as « Audiodescription ».
 String? get label;/// The codec, as a MIME type (`audio/ac3`).
 String? get codec;/// Number of sound channels: 2 for stereo, 6 for 5.1.
 int? get channels; bool get isSelected;/// Whether the device can play it.
 bool get isSupported;/// Subtitles shown even to those who do not want subtitles: the
/// dialogue in a foreign language within a dubbed film.
 bool get isForced;/// Sound that describes the picture, for the blind.
 bool get isAudioDescription;/// Subtitles made of pictures (PGS, DVB) rather than text.
 bool get isImage;
/// Create a copy of MediaTrack
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaTrackCopyWith<MediaTrack> get copyWith => _$MediaTrackCopyWithImpl<MediaTrack>(this as MediaTrack, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MediaTrack;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaTrack&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.codec, _this.codec) || other.codec == _this.codec)&&(identical(other.channels, _this.channels) || other.channels == _this.channels)&&(identical(other.isSelected, _this.isSelected) || other.isSelected == _this.isSelected)&&(identical(other.isSupported, _this.isSupported) || other.isSupported == _this.isSupported)&&(identical(other.isForced, _this.isForced) || other.isForced == _this.isForced)&&(identical(other.isAudioDescription, _this.isAudioDescription) || other.isAudioDescription == _this.isAudioDescription)&&(identical(other.isImage, _this.isImage) || other.isImage == _this.isImage));
}


@override
int get hashCode {
  final _this = this as MediaTrack;
  return Object.hash(runtimeType,_this.id,_this.language,_this.label,_this.codec,_this.channels,_this.isSelected,_this.isSupported,_this.isForced,_this.isAudioDescription,_this.isImage);
}

@override
String toString() {
  final _this = this as MediaTrack;
  return 'MediaTrack(id: ${_this.id}, language: ${_this.language}, label: ${_this.label}, codec: ${_this.codec}, channels: ${_this.channels}, isSelected: ${_this.isSelected}, isSupported: ${_this.isSupported}, isForced: ${_this.isForced}, isAudioDescription: ${_this.isAudioDescription}, isImage: ${_this.isImage})';
}


}

/// @nodoc
abstract mixin class $MediaTrackCopyWith<$Res>  {
  factory $MediaTrackCopyWith(MediaTrack value, $Res Function(MediaTrack) _then) = _$MediaTrackCopyWithImpl;
@useResult
$Res call({
 String id, String? language, String? label, String? codec, int? channels, bool isSelected, bool isSupported, bool isForced, bool isAudioDescription, bool isImage
});




}
/// @nodoc
class _$MediaTrackCopyWithImpl<$Res>
    implements $MediaTrackCopyWith<$Res> {
  _$MediaTrackCopyWithImpl(this._self, this._then);

  final MediaTrack _self;
  final $Res Function(MediaTrack) _then;

/// Create a copy of MediaTrack
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? language = freezed,Object? label = freezed,Object? codec = freezed,Object? channels = freezed,Object? isSelected = null,Object? isSupported = null,Object? isForced = null,Object? isAudioDescription = null,Object? isImage = null,}) {
  return _then(MediaTrack(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,codec: freezed == codec ? _self.codec : codec // ignore: cast_nullable_to_non_nullable
as String?,channels: freezed == channels ? _self.channels : channels // ignore: cast_nullable_to_non_nullable
as int?,isSelected: null == isSelected ? _self.isSelected : isSelected // ignore: cast_nullable_to_non_nullable
as bool,isSupported: null == isSupported ? _self.isSupported : isSupported // ignore: cast_nullable_to_non_nullable
as bool,isForced: null == isForced ? _self.isForced : isForced // ignore: cast_nullable_to_non_nullable
as bool,isAudioDescription: null == isAudioDescription ? _self.isAudioDescription : isAudioDescription // ignore: cast_nullable_to_non_nullable
as bool,isImage: null == isImage ? _self.isImage : isImage // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc


class _MediaTrack implements MediaTrack {
  const _MediaTrack({required this.id, this.language, this.label, this.codec, this.channels, this.isSelected = false, this.isSupported = true, this.isForced = false, this.isAudioDescription = false, this.isImage = false});
  

/// Names the track to choose it, while the stream plays.
@override final  String id;
/// ISO 639 code (`fr`, `en`); null when the stream does not tell.
@override final  String? language;
/// The name the stream gives, such as « Audiodescription ».
@override final  String? label;
/// The codec, as a MIME type (`audio/ac3`).
@override final  String? codec;
/// Number of sound channels: 2 for stereo, 6 for 5.1.
@override final  int? channels;
@override@JsonKey() final  bool isSelected;
/// Whether the device can play it.
@override@JsonKey() final  bool isSupported;
/// Subtitles shown even to those who do not want subtitles: the
/// dialogue in a foreign language within a dubbed film.
@override@JsonKey() final  bool isForced;
/// Sound that describes the picture, for the blind.
@override@JsonKey() final  bool isAudioDescription;
/// Subtitles made of pictures (PGS, DVB) rather than text.
@override@JsonKey() final  bool isImage;

/// Create a copy of MediaTrack
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MediaTrackCopyWith<_MediaTrack> get copyWith => __$MediaTrackCopyWithImpl<_MediaTrack>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MediaTrack&&(identical(other.id, id) || other.id == id)&&(identical(other.language, language) || other.language == language)&&(identical(other.label, label) || other.label == label)&&(identical(other.codec, codec) || other.codec == codec)&&(identical(other.channels, channels) || other.channels == channels)&&(identical(other.isSelected, isSelected) || other.isSelected == isSelected)&&(identical(other.isSupported, isSupported) || other.isSupported == isSupported)&&(identical(other.isForced, isForced) || other.isForced == isForced)&&(identical(other.isAudioDescription, isAudioDescription) || other.isAudioDescription == isAudioDescription)&&(identical(other.isImage, isImage) || other.isImage == isImage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,language,label,codec,channels,isSelected,isSupported,isForced,isAudioDescription,isImage);
}

@override
String toString() {
    return 'MediaTrack(id: $id, language: $language, label: $label, codec: $codec, channels: $channels, isSelected: $isSelected, isSupported: $isSupported, isForced: $isForced, isAudioDescription: $isAudioDescription, isImage: $isImage)';
}


}

/// @nodoc
abstract mixin class _$MediaTrackCopyWith<$Res> implements $MediaTrackCopyWith<$Res> {
  factory _$MediaTrackCopyWith(_MediaTrack value, $Res Function(_MediaTrack) _then) = __$MediaTrackCopyWithImpl;
@override @useResult
$Res call({
 String id, String? language, String? label, String? codec, int? channels, bool isSelected, bool isSupported, bool isForced, bool isAudioDescription, bool isImage
});




}
/// @nodoc
class __$MediaTrackCopyWithImpl<$Res>
    implements _$MediaTrackCopyWith<$Res> {
  __$MediaTrackCopyWithImpl(this._self, this._then);

  final _MediaTrack _self;
  final $Res Function(_MediaTrack) _then;

/// Create a copy of MediaTrack
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? language = freezed,Object? label = freezed,Object? codec = freezed,Object? channels = freezed,Object? isSelected = null,Object? isSupported = null,Object? isForced = null,Object? isAudioDescription = null,Object? isImage = null,}) {
  return _then(_MediaTrack(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,codec: freezed == codec ? _self.codec : codec // ignore: cast_nullable_to_non_nullable
as String?,channels: freezed == channels ? _self.channels : channels // ignore: cast_nullable_to_non_nullable
as int?,isSelected: null == isSelected ? _self.isSelected : isSelected // ignore: cast_nullable_to_non_nullable
as bool,isSupported: null == isSupported ? _self.isSupported : isSupported // ignore: cast_nullable_to_non_nullable
as bool,isForced: null == isForced ? _self.isForced : isForced // ignore: cast_nullable_to_non_nullable
as bool,isAudioDescription: null == isAudioDescription ? _self.isAudioDescription : isAudioDescription // ignore: cast_nullable_to_non_nullable
as bool,isImage: null == isImage ? _self.isImage : isImage // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$PlaybackState {

 PlaybackPhase get phase;/// Whether the player plays as soon as it can: false when paused.
 bool get playWhenReady;/// Whether the first picture of the stream is on screen: the loading
/// ring stays until then.
 bool get hasPicture; Duration get position;/// How far ahead of [position] the data is already received.
 Duration get buffered;/// Length of the stream; null for a live channel, or when unknown.
 Duration? get duration; List<MediaTrack> get audioTracks; List<MediaTrack> get subtitleTracks; VideoFormat? get video;/// How fast the stream plays, as the engine applies it: 1 unless told
/// otherwise (`MediaPlayer.setSpeed`).
 double get speed;/// Why playing stopped, when [phase] is [PlaybackPhase.failed].
 PlaybackFailure? get failure;
/// Create a copy of PlaybackState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaybackStateCopyWith<PlaybackState> get copyWith => _$PlaybackStateCopyWithImpl<PlaybackState>(this as PlaybackState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlaybackState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaybackState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.playWhenReady, _this.playWhenReady) || other.playWhenReady == _this.playWhenReady)&&(identical(other.hasPicture, _this.hasPicture) || other.hasPicture == _this.hasPicture)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.buffered, _this.buffered) || other.buffered == _this.buffered)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&const DeepCollectionEquality().equals(other.audioTracks, _this.audioTracks)&&const DeepCollectionEquality().equals(other.subtitleTracks, _this.subtitleTracks)&&(identical(other.video, _this.video) || other.video == _this.video)&&(identical(other.speed, _this.speed) || other.speed == _this.speed)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as PlaybackState;
  return Object.hash(runtimeType,_this.phase,_this.playWhenReady,_this.hasPicture,_this.position,_this.buffered,_this.duration,const DeepCollectionEquality().hash(_this.audioTracks),const DeepCollectionEquality().hash(_this.subtitleTracks),_this.video,_this.speed,_this.failure);
}

@override
String toString() {
  final _this = this as PlaybackState;
  return 'PlaybackState(phase: ${_this.phase}, playWhenReady: ${_this.playWhenReady}, hasPicture: ${_this.hasPicture}, position: ${_this.position}, buffered: ${_this.buffered}, duration: ${_this.duration}, audioTracks: ${_this.audioTracks}, subtitleTracks: ${_this.subtitleTracks}, video: ${_this.video}, speed: ${_this.speed}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $PlaybackStateCopyWith<$Res>  {
  factory $PlaybackStateCopyWith(PlaybackState value, $Res Function(PlaybackState) _then) = _$PlaybackStateCopyWithImpl;
@useResult
$Res call({
 PlaybackPhase phase, bool playWhenReady, bool hasPicture, Duration position, Duration buffered, Duration? duration, List<MediaTrack> audioTracks, List<MediaTrack> subtitleTracks, VideoFormat? video, double speed, PlaybackFailure? failure
});


$VideoFormatCopyWith<$Res>? get video;$PlaybackFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$PlaybackStateCopyWithImpl<$Res>
    implements $PlaybackStateCopyWith<$Res> {
  _$PlaybackStateCopyWithImpl(this._self, this._then);

  final PlaybackState _self;
  final $Res Function(PlaybackState) _then;

/// Create a copy of PlaybackState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? playWhenReady = null,Object? hasPicture = null,Object? position = null,Object? buffered = null,Object? duration = freezed,Object? audioTracks = null,Object? subtitleTracks = null,Object? video = freezed,Object? speed = null,Object? failure = freezed,}) {
  return _then(PlaybackState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as PlaybackPhase,playWhenReady: null == playWhenReady ? _self.playWhenReady : playWhenReady // ignore: cast_nullable_to_non_nullable
as bool,hasPicture: null == hasPicture ? _self.hasPicture : hasPicture // ignore: cast_nullable_to_non_nullable
as bool,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Duration,buffered: null == buffered ? _self.buffered : buffered // ignore: cast_nullable_to_non_nullable
as Duration,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,audioTracks: null == audioTracks ? _self.audioTracks : audioTracks // ignore: cast_nullable_to_non_nullable
as List<MediaTrack>,subtitleTracks: null == subtitleTracks ? _self.subtitleTracks : subtitleTracks // ignore: cast_nullable_to_non_nullable
as List<MediaTrack>,video: freezed == video ? _self.video : video // ignore: cast_nullable_to_non_nullable
as VideoFormat?,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as PlaybackFailure?,
  ));
}
/// Create a copy of PlaybackState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VideoFormatCopyWith<$Res>? get video {
    if (_self.video == null) {
    return null;
  }

  return $VideoFormatCopyWith<$Res>(_self.video!, (value) {
    return _then(_self.copyWith(video: value));
  });
}/// Create a copy of PlaybackState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaybackFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $PlaybackFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}



/// @nodoc


class _PlaybackState implements PlaybackState {
  const _PlaybackState({this.phase = PlaybackPhase.idle, this.playWhenReady = false, this.hasPicture = false, this.position = Duration.zero, this.buffered = Duration.zero, this.duration,  List<MediaTrack> audioTracks = const <MediaTrack>[],  List<MediaTrack> subtitleTracks = const <MediaTrack>[], this.video, this.speed = 1.0, this.failure}): _audioTracks = audioTracks,_subtitleTracks = subtitleTracks;
  

@override@JsonKey() final  PlaybackPhase phase;
/// Whether the player plays as soon as it can: false when paused.
@override@JsonKey() final  bool playWhenReady;
/// Whether the first picture of the stream is on screen: the loading
/// ring stays until then.
@override@JsonKey() final  bool hasPicture;
@override@JsonKey() final  Duration position;
/// How far ahead of [position] the data is already received.
@override@JsonKey() final  Duration buffered;
/// Length of the stream; null for a live channel, or when unknown.
@override final  Duration? duration;
 final  List<MediaTrack> _audioTracks;
@override@JsonKey() List<MediaTrack> get audioTracks {
  if (_audioTracks is EqualUnmodifiableListView) return _audioTracks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_audioTracks);
}

 final  List<MediaTrack> _subtitleTracks;
@override@JsonKey() List<MediaTrack> get subtitleTracks {
  if (_subtitleTracks is EqualUnmodifiableListView) return _subtitleTracks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_subtitleTracks);
}

@override final  VideoFormat? video;
/// How fast the stream plays, as the engine applies it: 1 unless told
/// otherwise (`MediaPlayer.setSpeed`).
@override@JsonKey() final  double speed;
/// Why playing stopped, when [phase] is [PlaybackPhase.failed].
@override final  PlaybackFailure? failure;

/// Create a copy of PlaybackState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaybackStateCopyWith<_PlaybackState> get copyWith => __$PlaybackStateCopyWithImpl<_PlaybackState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaybackState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.playWhenReady, playWhenReady) || other.playWhenReady == playWhenReady)&&(identical(other.hasPicture, hasPicture) || other.hasPicture == hasPicture)&&(identical(other.position, position) || other.position == position)&&(identical(other.buffered, buffered) || other.buffered == buffered)&&(identical(other.duration, duration) || other.duration == duration)&&const DeepCollectionEquality().equals(other.audioTracks, _audioTracks)&&const DeepCollectionEquality().equals(other.subtitleTracks, _subtitleTracks)&&(identical(other.video, video) || other.video == video)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,playWhenReady,hasPicture,position,buffered,duration,const DeepCollectionEquality().hash(_audioTracks),const DeepCollectionEquality().hash(_subtitleTracks),video,speed,failure);
}

@override
String toString() {
    return 'PlaybackState(phase: $phase, playWhenReady: $playWhenReady, hasPicture: $hasPicture, position: $position, buffered: $buffered, duration: $duration, audioTracks: $audioTracks, subtitleTracks: $subtitleTracks, video: $video, speed: $speed, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$PlaybackStateCopyWith<$Res> implements $PlaybackStateCopyWith<$Res> {
  factory _$PlaybackStateCopyWith(_PlaybackState value, $Res Function(_PlaybackState) _then) = __$PlaybackStateCopyWithImpl;
@override @useResult
$Res call({
 PlaybackPhase phase, bool playWhenReady, bool hasPicture, Duration position, Duration buffered, Duration? duration, List<MediaTrack> audioTracks, List<MediaTrack> subtitleTracks, VideoFormat? video, double speed, PlaybackFailure? failure
});


@override $VideoFormatCopyWith<$Res>? get video;@override $PlaybackFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$PlaybackStateCopyWithImpl<$Res>
    implements _$PlaybackStateCopyWith<$Res> {
  __$PlaybackStateCopyWithImpl(this._self, this._then);

  final _PlaybackState _self;
  final $Res Function(_PlaybackState) _then;

/// Create a copy of PlaybackState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? playWhenReady = null,Object? hasPicture = null,Object? position = null,Object? buffered = null,Object? duration = freezed,Object? audioTracks = null,Object? subtitleTracks = null,Object? video = freezed,Object? speed = null,Object? failure = freezed,}) {
  return _then(_PlaybackState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as PlaybackPhase,playWhenReady: null == playWhenReady ? _self.playWhenReady : playWhenReady // ignore: cast_nullable_to_non_nullable
as bool,hasPicture: null == hasPicture ? _self.hasPicture : hasPicture // ignore: cast_nullable_to_non_nullable
as bool,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Duration,buffered: null == buffered ? _self.buffered : buffered // ignore: cast_nullable_to_non_nullable
as Duration,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,audioTracks: null == audioTracks ? _self._audioTracks : audioTracks // ignore: cast_nullable_to_non_nullable
as List<MediaTrack>,subtitleTracks: null == subtitleTracks ? _self._subtitleTracks : subtitleTracks // ignore: cast_nullable_to_non_nullable
as List<MediaTrack>,video: freezed == video ? _self.video : video // ignore: cast_nullable_to_non_nullable
as VideoFormat?,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as PlaybackFailure?,
  ));
}

/// Create a copy of PlaybackState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VideoFormatCopyWith<$Res>? get video {
    if (_self.video == null) {
    return null;
  }

  return $VideoFormatCopyWith<$Res>(_self.video!, (value) {
    return _then(_self.copyWith(video: value));
  });
}/// Create a copy of PlaybackState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaybackFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $PlaybackFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

/// @nodoc
mixin _$Subtitles {

 List<String> get lines;
/// Create a copy of Subtitles
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubtitlesCopyWith<Subtitles> get copyWith => _$SubtitlesCopyWithImpl<Subtitles>(this as Subtitles, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Subtitles;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Subtitles&&const DeepCollectionEquality().equals(other.lines, _this.lines));
}


@override
int get hashCode {
  final _this = this as Subtitles;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.lines));
}

@override
String toString() {
  final _this = this as Subtitles;
  return 'Subtitles(lines: ${_this.lines})';
}


}

/// @nodoc
abstract mixin class $SubtitlesCopyWith<$Res>  {
  factory $SubtitlesCopyWith(Subtitles value, $Res Function(Subtitles) _then) = _$SubtitlesCopyWithImpl;
@useResult
$Res call({
 List<String> lines
});




}
/// @nodoc
class _$SubtitlesCopyWithImpl<$Res>
    implements $SubtitlesCopyWith<$Res> {
  _$SubtitlesCopyWithImpl(this._self, this._then);

  final Subtitles _self;
  final $Res Function(Subtitles) _then;

/// Create a copy of Subtitles
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lines = null,}) {
  return _then(Subtitles(
null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}



/// @nodoc


class _Subtitles implements Subtitles {
  const _Subtitles( List<String> lines): _lines = lines;
  

 final  List<String> _lines;
@override List<String> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}


/// Create a copy of Subtitles
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubtitlesCopyWith<_Subtitles> get copyWith => __$SubtitlesCopyWithImpl<_Subtitles>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Subtitles&&const DeepCollectionEquality().equals(other.lines, _lines));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_lines));
}

@override
String toString() {
    return 'Subtitles(lines: $lines)';
}


}

/// @nodoc
abstract mixin class _$SubtitlesCopyWith<$Res> implements $SubtitlesCopyWith<$Res> {
  factory _$SubtitlesCopyWith(_Subtitles value, $Res Function(_Subtitles) _then) = __$SubtitlesCopyWithImpl;
@override @useResult
$Res call({
 List<String> lines
});




}
/// @nodoc
class __$SubtitlesCopyWithImpl<$Res>
    implements _$SubtitlesCopyWith<$Res> {
  __$SubtitlesCopyWithImpl(this._self, this._then);

  final _Subtitles _self;
  final $Res Function(_Subtitles) _then;

/// Create a copy of Subtitles
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lines = null,}) {
  return _then(_Subtitles(
null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc
mixin _$PlaybackSetup {

/// Whether the chip of the device decodes the picture. Without it, the
/// processor does, slower but sometimes surer.
 bool get hardwareDecoding;/// How much of a stream is received before it plays.
 PlaybackReserve get reserve;/// The tallest picture chosen among the renditions of a stream, in
/// lines (720 for HD); null for the best the device plays.
 int? get maxHeight;
/// Create a copy of PlaybackSetup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaybackSetupCopyWith<PlaybackSetup> get copyWith => _$PlaybackSetupCopyWithImpl<PlaybackSetup>(this as PlaybackSetup, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlaybackSetup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaybackSetup&&(identical(other.hardwareDecoding, _this.hardwareDecoding) || other.hardwareDecoding == _this.hardwareDecoding)&&(identical(other.reserve, _this.reserve) || other.reserve == _this.reserve)&&(identical(other.maxHeight, _this.maxHeight) || other.maxHeight == _this.maxHeight));
}


@override
int get hashCode {
  final _this = this as PlaybackSetup;
  return Object.hash(runtimeType,_this.hardwareDecoding,_this.reserve,_this.maxHeight);
}

@override
String toString() {
  final _this = this as PlaybackSetup;
  return 'PlaybackSetup(hardwareDecoding: ${_this.hardwareDecoding}, reserve: ${_this.reserve}, maxHeight: ${_this.maxHeight})';
}


}

/// @nodoc
abstract mixin class $PlaybackSetupCopyWith<$Res>  {
  factory $PlaybackSetupCopyWith(PlaybackSetup value, $Res Function(PlaybackSetup) _then) = _$PlaybackSetupCopyWithImpl;
@useResult
$Res call({
 bool hardwareDecoding, PlaybackReserve reserve, int? maxHeight
});




}
/// @nodoc
class _$PlaybackSetupCopyWithImpl<$Res>
    implements $PlaybackSetupCopyWith<$Res> {
  _$PlaybackSetupCopyWithImpl(this._self, this._then);

  final PlaybackSetup _self;
  final $Res Function(PlaybackSetup) _then;

/// Create a copy of PlaybackSetup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? hardwareDecoding = null,Object? reserve = null,Object? maxHeight = freezed,}) {
  return _then(PlaybackSetup(
hardwareDecoding: null == hardwareDecoding ? _self.hardwareDecoding : hardwareDecoding // ignore: cast_nullable_to_non_nullable
as bool,reserve: null == reserve ? _self.reserve : reserve // ignore: cast_nullable_to_non_nullable
as PlaybackReserve,maxHeight: freezed == maxHeight ? _self.maxHeight : maxHeight // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}



/// @nodoc


class _PlaybackSetup implements PlaybackSetup {
  const _PlaybackSetup({this.hardwareDecoding = true, this.reserve = PlaybackReserve.normal, this.maxHeight});
  

/// Whether the chip of the device decodes the picture. Without it, the
/// processor does, slower but sometimes surer.
@override@JsonKey() final  bool hardwareDecoding;
/// How much of a stream is received before it plays.
@override@JsonKey() final  PlaybackReserve reserve;
/// The tallest picture chosen among the renditions of a stream, in
/// lines (720 for HD); null for the best the device plays.
@override final  int? maxHeight;

/// Create a copy of PlaybackSetup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaybackSetupCopyWith<_PlaybackSetup> get copyWith => __$PlaybackSetupCopyWithImpl<_PlaybackSetup>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaybackSetup&&(identical(other.hardwareDecoding, hardwareDecoding) || other.hardwareDecoding == hardwareDecoding)&&(identical(other.reserve, reserve) || other.reserve == reserve)&&(identical(other.maxHeight, maxHeight) || other.maxHeight == maxHeight));
}


@override
int get hashCode {
    return Object.hash(runtimeType,hardwareDecoding,reserve,maxHeight);
}

@override
String toString() {
    return 'PlaybackSetup(hardwareDecoding: $hardwareDecoding, reserve: $reserve, maxHeight: $maxHeight)';
}


}

/// @nodoc
abstract mixin class _$PlaybackSetupCopyWith<$Res> implements $PlaybackSetupCopyWith<$Res> {
  factory _$PlaybackSetupCopyWith(_PlaybackSetup value, $Res Function(_PlaybackSetup) _then) = __$PlaybackSetupCopyWithImpl;
@override @useResult
$Res call({
 bool hardwareDecoding, PlaybackReserve reserve, int? maxHeight
});




}
/// @nodoc
class __$PlaybackSetupCopyWithImpl<$Res>
    implements _$PlaybackSetupCopyWith<$Res> {
  __$PlaybackSetupCopyWithImpl(this._self, this._then);

  final _PlaybackSetup _self;
  final $Res Function(_PlaybackSetup) _then;

/// Create a copy of PlaybackSetup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? hardwareDecoding = null,Object? reserve = null,Object? maxHeight = freezed,}) {
  return _then(_PlaybackSetup(
hardwareDecoding: null == hardwareDecoding ? _self.hardwareDecoding : hardwareDecoding // ignore: cast_nullable_to_non_nullable
as bool,reserve: null == reserve ? _self.reserve : reserve // ignore: cast_nullable_to_non_nullable
as PlaybackReserve,maxHeight: freezed == maxHeight ? _self.maxHeight : maxHeight // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on

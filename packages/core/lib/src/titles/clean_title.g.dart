// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clean_title.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VersionTags _$VersionTagsFromJson(Map<String, dynamic> json) => _VersionTags(
  language: json['language'] as String?,
  audio:
      $enumDecodeNullable(_$AudioVersionEnumMap, json['audio']) ??
      AudioVersion.dubbed,
  subtitles: json['subtitles'] as String?,
  uhd: json['uhd'] as bool? ?? false,
  hdr: json['hdr'] as bool? ?? false,
  recording:
      $enumDecodeNullable(_$RecordingQualityEnumMap, json['recording']) ??
      RecordingQuality.normal,
);

Map<String, dynamic> _$VersionTagsToJson(_VersionTags instance) =>
    <String, dynamic>{
      'language': ?instance.language,
      'audio': _$AudioVersionEnumMap[instance.audio]!,
      'subtitles': ?instance.subtitles,
      'uhd': instance.uhd,
      'hdr': instance.hdr,
      'recording': _$RecordingQualityEnumMap[instance.recording]!,
    };

const _$AudioVersionEnumMap = {
  AudioVersion.dubbed: 'dubbed',
  AudioVersion.original: 'original',
  AudioVersion.subtitled: 'subtitled',
  AudioVersion.multi: 'multi',
};

const _$RecordingQualityEnumMap = {
  RecordingQuality.normal: 'normal',
  RecordingQuality.camera: 'camera',
  RecordingQuality.telesync: 'telesync',
};

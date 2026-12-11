// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'work.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkVersion _$WorkVersionFromJson(Map<String, dynamic> json) => _WorkVersion(
  id: (json['id'] as num).toInt(),
  tags: json['tags'] == null
      ? const VersionTags()
      : VersionTags.fromJson(json['tags'] as Map<String, dynamic>),
  categoryId: json['categoryId'] as String?,
  poster: json['poster'] == null ? null : Uri.parse(json['poster'] as String),
  addedAt: json['addedAt'] == null
      ? null
      : DateTime.parse(json['addedAt'] as String),
  extension: json['extension'] as String?,
);

Map<String, dynamic> _$WorkVersionToJson(_WorkVersion instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tags': instance.tags.toJson(),
      'categoryId': ?instance.categoryId,
      'poster': ?instance.poster?.toString(),
      'addedAt': ?instance.addedAt?.toIso8601String(),
      'extension': ?instance.extension,
    };

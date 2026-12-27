// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'title_ratings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PressRatings _$PressRatingsFromJson(Map<String, dynamic> json) =>
    _PressRatings(
      rottenTomatoes: (json['rottenTomatoes'] as num?)?.toInt(),
      metacritic: (json['metacritic'] as num?)?.toInt(),
    );

Map<String, dynamic> _$PressRatingsToJson(_PressRatings instance) =>
    <String, dynamic>{
      'rottenTomatoes': ?instance.rottenTomatoes,
      'metacritic': ?instance.metacritic,
    };

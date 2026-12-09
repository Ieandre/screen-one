import 'package:freezed_annotation/freezed_annotation.dart';

part 'catalog_entries.freezed.dart';

/// The three parts of a provider's catalog.
enum CatalogKind {
  /// Live channels.
  live,

  /// Movies.
  movie,

  /// Series.
  series,
}

/// A live channel, a movie or a series of the provider's catalog.
sealed class CatalogEntry {
  /// The name, as the provider writes it.
  String get name;

  /// The provider's category, if any.
  String? get categoryId;
}

/// A category of the provider's catalog, as the provider names it.
@freezed
abstract class CatalogCategory with _$CatalogCategory {
  /// Creates a category.
  const factory({
    required String id,
    required String name,
    required CatalogKind kind,
  }) = _CatalogCategory;
}

/// A live channel, as the provider lists it, before sorting.
@freezed
abstract class LiveEntry with _$LiveEntry implements CatalogEntry {
  /// Creates a live channel entry.
  const factory({
    required int streamId,
    required String name,
    String? categoryId,

    /// The provider's channel number.
    int? number,
    Uri? logo,

    /// Identifier of the channel in the TV guide.
    String? guideId,
    DateTime? addedAt,

    /// Days of past programs the provider keeps, 0 when it keeps none.
    @Default(0) int archiveDays,
  }) = _LiveEntry;
}

/// A movie, as the provider lists it.
@freezed
abstract class MovieEntry with _$MovieEntry implements CatalogEntry {
  /// Creates a movie entry.
  const factory({
    required int streamId,
    required String name,
    String? categoryId,
    Uri? poster,

    /// The provider's rating, out of 10.
    double? rating,
    DateTime? addedAt,

    /// File extension of the video (`mkv`, `mp4`…), needed to play it.
    String? containerExtension,
  }) = _MovieEntry;
}

/// A series, as the provider lists it. Seasons and episodes come separately.
@freezed
abstract class SeriesEntry with _$SeriesEntry implements CatalogEntry {
  /// Creates a series entry.
  const factory({
    required int seriesId,
    required String name,
    String? categoryId,
    Uri? cover,
    String? plot,
    String? genre,
    DateTime? releaseDate,

    /// The provider's rating, out of 10.
    double? rating,

    /// Last time the provider changed the series (new episode…).
    DateTime? updatedAt,
  }) = _SeriesEntry;
}

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:screen_one_core/src/catalog/catalog_entries.dart';
import 'package:screen_one_core/src/titles/clean_title.dart';
import 'package:screen_one_core/src/titles/genre.dart';

part 'work.freezed.dart';
part 'work.g.dart';

/// The stable identifier of a work in the catalog of a source.
///
/// It is made from the clean title and the year, never from the provider's
/// identifiers, which can change: what is kept about a work (progress, My
/// list, chosen version) survives every import of the catalog.
extension type const WorkKey(String value);

/// One version of a work: one entry of the provider's catalog.
@freezed
abstract class WorkVersion with _$WorkVersion {
  /// Creates a version.
  const factory({
    /// The provider's identifier of the entry: a stream identifier for a
    /// movie, a series identifier for a series.
    required int id,

    /// What the name and the category say about the version.
    @Default(VersionTags()) VersionTags tags,

    /// The provider's category.
    String? categoryId,

    /// The provider's poster.
    Uri? poster,

    /// When the provider added the entry, or last updated a series.
    DateTime? addedAt,

    /// The file extension of a movie (`mkv`, `mp4`…).
    String? extension,
  }) = _WorkVersion;

  /// Reads the JSON written by [WorkVersion.toJson].
  factory fromJson(Map<String, Object?> json) => _$WorkVersionFromJson(json);
}

/// A movie or a series of the catalog, with every version the provider
/// gives of it, under one clean title (DECISIONS.md, point 4: « regroupement
/// des versions »).
@freezed
abstract class Work with _$Work {
  /// Creates a work.
  const factory({
    /// Its stable identifier in the catalog of its source.
    required WorkKey key,

    /// [CatalogKind.movie] or [CatalogKind.series].
    required CatalogKind kind,

    /// The clean title to show.
    required String title,

    /// The title reduced to its letters and digits, as [CleanTitle.key]: to
    /// compare titles and to sort them from A to Z.
    required String titleKey,

    /// Its versions, the best first: at least one.
    required List<WorkVersion> versions,

    /// Its year, if the provider gives it.
    int? year,

    /// The provider's poster, from one of its versions.
    Uri? poster,

    /// When the last of its versions was added.
    DateTime? addedAt,

    /// The languages of the provider's lists that hold it (ISO 639-1
    /// codes): the catalog shows the works of the user's languages.
    @Default(<String>{}) Set<String> languages,

    /// The genres the provider gives (series only).
    @Default(<Genre>{}) Set<Genre> genres,

    /// The provider's summary (series only).
    String? plot,

    /// The provider's backdrop (series only, rarely).
    Uri? backdrop,
  }) = _Work;
}

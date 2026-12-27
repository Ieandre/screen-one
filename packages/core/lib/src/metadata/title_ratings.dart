import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:screen_one_core/src/catalog/catalog_entries.dart';
import 'package:screen_one_core/src/sources/xtream_source.dart';
import 'package:screen_one_core/src/titles/work.dart';

part 'title_ratings.freezed.dart';
part 'title_ratings.g.dart';

/// The rating of a title by the viewers of IMDb.
@freezed
abstract class ImdbRating with _$ImdbRating {
  /// Creates a rating of IMDb.
  const factory({
    /// The average, out of 10.
    required double average,

    /// How many votes make it.
    required int votes,
  }) = _ImdbRating;
}

/// The ratings of a title by the press; each is null when it is not known.
@freezed
abstract class PressRatings with _$PressRatings {
  /// Creates the ratings of the press.
  const factory({
    /// The share of good reviews on Rotten Tomatoes, out of 100.
    int? rottenTomatoes,

    /// The score of Metacritic, out of 100.
    int? metacritic,
  }) = _PressRatings;

  /// Reads the JSON written by [PressRatings.toJson].
  factory fromJson(Map<String, Object?> json) => _$PressRatingsFromJson(json);
}

/// A title of the metadata source, matched with a work of the catalog, and
/// what IMDb knows of it.
@freezed
abstract class ImdbTitle with _$ImdbTitle {
  /// Creates a title.
  const factory({
    /// [CatalogKind.movie] or [CatalogKind.series].
    required CatalogKind kind,

    /// Its identifier in the metadata source.
    required int id,

    /// The work of the catalog matched with it.
    required WorkKey work,

    /// The number of its identifier on IMDb (`tt0110912` is 110912); null
    /// when it is not known, or when IMDb does not have the title.
    int? imdb,

    /// Its rating on IMDb, if any.
    ImdbRating? rating,
  }) = _ImdbTitle;
}

/// The ratings of IMDb, behind an interface: they can come from elsewhere
/// without touching the rest of the app (DECISIONS.md, point 5).
abstract interface class ImdbRatingService {
  /// When the ratings kept on the device were downloaded; null without any.
  Future<DateTime?> downloadedAt();

  /// Downloads the ratings of every title, in place of those kept.
  ///
  /// Throws a `MetadataFailure` when they cannot be had: those kept stay.
  Future<void> download();

  /// The ratings kept of the titles numbered [ids] on IMDb; those without
  /// one are left out.
  Future<Map<int, ImdbRating>> ratings(Set<int> ids);
}

/// The ratings of the press, behind an interface (DECISIONS.md, point 5).
abstract interface class PressRatingService {
  /// The ratings of the movie or series [id] of the metadata source.
  ///
  /// Throws a `MetadataFailure` when the source cannot answer.
  Future<PressRatings> ratings(CatalogKind kind, int id);
}

/// What the device keeps of IMDb about the titles of the catalog: shared by
/// every source and profile.
abstract interface class ImdbRatingRepository {
  /// What was kept of the title [id] of [kind]; null when it was never
  /// looked up.
  Future<({int? imdb, ImdbRating? rating})?> of(CatalogKind kind, int id);

  /// Keeps [titles], in place of what was kept of them, and ranks their
  /// works again.
  Future<void> save(List<ImdbTitle> titles, {required DateTime at});

  /// The titles to look up on IMDb among the next [among] works of [kind] of
  /// [source] after [after], the most popular first: those never looked up,
  /// and those IMDb did not have when last asked, before [retryBefore]. Only
  /// works in one of [languages], all when empty.
  ///
  /// `reached` is the last work gone through, null at the end: each call
  /// reads as little of a large catalog, whatever is left to find.
  Future<({List<ImdbTitle> titles, WorkKey? reached})> unlinked(
    SourceId source,
    CatalogKind kind, {
    required Set<String> languages,
    required DateTime retryBefore,
    WorkKey? after,
    int among = 200,
  });

  /// Up to [limit] titles of [source] IMDb has, those after [after] in a
  /// stable order, to rate them again.
  Future<List<ImdbTitle>> linked(
    SourceId source, {
    ImdbTitle? after,
    int limit = 500,
  });
}

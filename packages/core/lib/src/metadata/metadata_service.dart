import 'package:screen_one_core/src/catalog/catalog_entries.dart';
import 'package:screen_one_core/src/metadata/people.dart';
import 'package:screen_one_core/src/metadata/title_metadata.dart';

/// The source of the metadata of movies and series (TMDB, DECISIONS.md,
/// point 5), behind an interface: it can be replaced without touching the
/// rest of the app.
///
/// Every method throws a `MetadataFailure` when the source cannot answer.
abstract interface class MetadataService {
  /// Whether the source can be asked at all: it needs a key, given with the
  /// official builds.
  bool get isAvailable;

  /// The movies or the series ([kind]) whose title looks like [title], the
  /// most relevant first. [year] narrows the search when it is known.
  Future<List<TitleSummary>> search(
    CatalogKind kind,
    String title, {
    required MetadataLanguage language,
    int? year,
  });

  /// The details of the movie or series [id], for its page.
  Future<TitleDetails> details(
    CatalogKind kind,
    int id, {
    required MetadataLanguage language,
  });

  /// The age rating of the movie or series [id] in [country] (ISO 3166-1),
  /// as the country writes it (« 12 », « PG-13 »); null when it has none.
  Future<String?> certification(
    CatalogKind kind,
    int id, {
    required String country,
  });

  /// The number of the movie or series [id] on IMDb (`tt0110912` is
  /// 110912); null when the source does not know it.
  Future<int?> imdbId(CatalogKind kind, int id);

  /// The episodes of season [season] of the series [seriesId].
  Future<SeasonDetails> season(
    int seriesId,
    int season, {
    required MetadataLanguage language,
  });

  /// The movies or the series most watched this week, [page] by page of
  /// about 20, from 1.
  Future<List<TitleSummary>> trending(
    CatalogKind kind, {
    required MetadataLanguage language,
    int page = 1,
  });

  /// The people whose name answers [name], the most known first: for the
  /// search, adults left out.
  Future<List<PersonSummary>> searchPeople(
    String name, {
    required MetadataLanguage language,
  });

  /// The movies and series the person [personId] played in, directed or
  /// created, adults left out.
  Future<List<PersonCredit>> credits(
    int personId, {
    required MetadataLanguage language,
  });
}

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:screen_one_core/src/catalog/catalog_entries.dart';
import 'package:screen_one_core/src/titles/genre.dart';

part 'title_metadata.freezed.dart';
part 'title_metadata.g.dart';

/// The language and the country the metadata is asked in: the language of
/// the interface, and the country of the user for age ratings (DECISIONS.md,
/// point 5).
@freezed
abstract class MetadataLanguage with _$MetadataLanguage {
  /// Creates a language of the metadata.
  const factory({
    /// ISO 639-1 code of the language (`fr`).
    required String language,

    /// ISO 3166-1 code of the country (`FR`).
    required String country,
  }) = _MetadataLanguage;

  /// Reads the JSON written by [MetadataLanguage.toJson].
  factory fromJson(Map<String, Object?> json) =>
      _$MetadataLanguageFromJson(json);
}

/// What the metadata source says of a movie or a series, in a list or a
/// search: enough to show it in a row and to match it with the catalog.
@freezed
abstract class TitleSummary with _$TitleSummary {
  /// Creates the summary of a title.
  const factory({
    /// Its identifier in the metadata source.
    required int id,

    /// [CatalogKind.movie] or [CatalogKind.series].
    required CatalogKind kind,

    /// Its title in the language asked.
    required String title,

    /// Its original title.
    String? originalTitle,

    /// ISO 639-1 code of its original language.
    String? originalLanguage,

    /// When it came out (a movie) or first aired (a series).
    DateTime? releaseDate,

    /// Its summary in the language asked.
    String? overview,

    /// Its genres.
    @Default(<Genre>{}) Set<Genre> genres,

    /// Its average rating, out of 10.
    double? voteAverage,

    /// How many votes make [voteAverage]. The rating is hidden under 50
    /// (DECISIONS.md, point 6).
    @Default(0) int voteCount,

    /// How popular it is right now, as the source measures it: the higher,
    /// the more popular.
    @Default(0) double popularity,

    /// Its poster, in the language asked if there is one.
    Uri? poster,

    /// Its backdrop, a wide picture without text.
    Uri? backdrop,
  }) = _TitleSummary;

  /// Reads the JSON written by [TitleSummary.toJson].
  factory fromJson(Map<String, Object?> json) => _$TitleSummaryFromJson(json);
}

/// Someone in the cast.
@freezed
abstract class CastMember with _$CastMember {
  /// Creates a member of the cast.
  const factory({
    /// Their name.
    required String name,

    /// The character they play, as the source writes it.
    String? character,

    /// Their photo.
    Uri? photo,
  }) = _CastMember;

  /// Reads the JSON written by [CastMember.toJson].
  factory fromJson(Map<String, Object?> json) => _$CastMemberFromJson(json);
}

/// A season of a series, as the details of the series list it.
@freezed
abstract class SeasonSummary with _$SeasonSummary {
  /// Creates the summary of a season.
  const factory({
    /// Its number; 0 for the specials.
    required int number,

    /// Its name (« Saison 1 », « Épisodes spéciaux »).
    String? name,

    /// How many episodes it has.
    @Default(0) int episodeCount,

    /// When it first aired.
    DateTime? airDate,

    /// Its poster.
    Uri? poster,
  }) = _SeasonSummary;

  /// Reads the JSON written by [SeasonSummary.toJson].
  factory fromJson(Map<String, Object?> json) => _$SeasonSummaryFromJson(json);
}

/// Everything the page of a movie or a series shows from the metadata
/// source.
@freezed
abstract class TitleDetails with _$TitleDetails {
  /// Creates the details of a title.
  const factory({
    /// What a list says of it.
    required TitleSummary summary,

    /// Its tagline (« Défiez les dieux. »).
    String? tagline,

    /// How long a movie lasts, or the usual length of an episode.
    Duration? runtime,

    /// Its age rating in the country asked (« 12 », « TV-MA »).
    String? certification,

    /// The logo of its title, in the language asked or in English, or
    /// without text.
    Uri? logo,

    /// The names of its genres, in the language asked.
    @Default(<String>[]) List<String> genreNames,

    /// The main cast, in the order of the credits.
    @Default(<CastMember>[]) List<CastMember> cast,

    /// Who directed a movie, or created a series.
    @Default(<String>[]) List<String> directors,

    /// Titles the source recommends with it: the page keeps those of the
    /// catalog.
    @Default(<TitleSummary>[]) List<TitleSummary> recommendations,

    /// The seasons of a series.
    @Default(<SeasonSummary>[]) List<SeasonSummary> seasons,
  }) = _TitleDetails;

  /// Reads the JSON written by [TitleDetails.toJson].
  factory fromJson(Map<String, Object?> json) => _$TitleDetailsFromJson(json);
}

/// An episode, as the details of its season give it.
@freezed
abstract class EpisodeDetails with _$EpisodeDetails {
  /// Creates the details of an episode.
  const factory({
    /// The number of its season.
    required int season,

    /// Its number in the season.
    required int number,

    /// Its title.
    String? title,

    /// Its summary.
    String? overview,

    /// How long it lasts.
    Duration? runtime,

    /// When it first aired.
    DateTime? airDate,

    /// A picture of the episode.
    Uri? still,
  }) = _EpisodeDetails;

  /// Reads the JSON written by [EpisodeDetails.toJson].
  factory fromJson(Map<String, Object?> json) => _$EpisodeDetailsFromJson(json);
}

/// The episodes of a season.
@freezed
abstract class SeasonDetails with _$SeasonDetails {
  /// Creates the details of a season.
  const factory({
    /// Its number.
    required int number,

    /// Its episodes, in order.
    @Default(<EpisodeDetails>[]) List<EpisodeDetails> episodes,
  }) = _SeasonDetails;

  /// Reads the JSON written by [SeasonDetails.toJson].
  factory fromJson(Map<String, Object?> json) => _$SeasonDetailsFromJson(json);
}

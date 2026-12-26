import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:screen_one_core/src/catalog/catalog_entries.dart';
import 'package:screen_one_core/src/metadata/title_metadata.dart';
import 'package:screen_one_core/src/metadata/title_ratings.dart';
import 'package:screen_one_core/src/titles/work.dart';

part 'watching.freezed.dart';

/// A work of the catalog, with what the metadata source says of it when it
/// has been matched.
@freezed
abstract class CatalogTitle with _$CatalogTitle {
  /// Creates a title of the catalog.
  const factory({
    /// The work, with its versions.
    required Work work,

    /// What the metadata source says of it, if it has been matched.
    TitleSummary? metadata,

    /// Its rating on IMDb, if it is known.
    ImdbRating? imdb,
  }) = _CatalogTitle;
}

/// What is watched: a movie, or an episode of a series.
@freezed
abstract class WatchKey with _$WatchKey {
  /// Creates the key of a movie, or of an episode when [season] and
  /// [episode] are given.
  const factory({
    /// [CatalogKind.movie] or [CatalogKind.series].
    required CatalogKind kind,

    /// The work.
    required WorkKey work,

    /// The season of an episode; 0 for a movie.
    @Default(0) int season,

    /// The number of an episode in its season; 0 for a movie.
    @Default(0) int episode,
  }) = _WatchKey;
}

/// How far a movie or an episode has been watched.
@freezed
abstract class WatchProgress with _$WatchProgress {
  /// Creates the progress of [key].
  const factory({
    /// What was watched.
    required WatchKey key,

    /// Where the playback stopped.
    required Duration position,

    /// How long the video lasts; zero when it is not known.
    required Duration duration,

    /// Whether it has been watched to the end, or marked as watched.
    required bool finished,

    /// When it was last watched or marked.
    required DateTime modifiedAt,
  }) = _WatchProgress;
}

/// Subtitles found online: their language (ISO 639-1), and their identifier
/// at the service.
typedef OnlineSubtitleChoice = ({String language, int id});

/// What the user chose for a work, kept for the next time.
@freezed
abstract class TitleChoice with _$TitleChoice {
  /// Creates the choices for a work.
  const factory({
    /// When a choice was last made.
    required DateTime modifiedAt,

    /// The provider's identifier of the version chosen, if one was.
    int? version,

    /// How much later than the provider's timing the subtitles are shown
    /// (negative: earlier), for the movie or the whole series.
    @Default(Duration.zero) Duration subtitleDelay,

    /// The subtitles found online last chosen, if any still are: for a
    /// series, those of an episode, whose language the others follow.
    OnlineSubtitleChoice? onlineSubtitles,
  }) = _TitleChoice;
}

/// How a work was matched with the metadata source.
enum MatchMethod {
  /// With the identifier the provider gives: exact.
  provider,

  /// By a search on the title and the year.
  search,

  /// By the user, with « Corriger la fiche ».
  manual,
}

/// The match of a work with the metadata source.
@freezed
abstract class WorkMatch with _$WorkMatch {
  /// Creates a match.
  const factory({
    /// How it was matched.
    required MatchMethod method,

    /// How sure the match is, from 0 to 1.
    required double confidence,

    /// When it was matched.
    required DateTime matchedAt,

    /// The identifier in the metadata source; null when the source was
    /// searched and nothing close enough was found.
    int? metadataId,
  }) = _WorkMatch;
}

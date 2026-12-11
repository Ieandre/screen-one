import 'package:freezed_annotation/freezed_annotation.dart';

part 'provider_details.freezed.dart';
part 'provider_details.g.dart';

/// What the provider says of the picture and the sound of a video file.
@freezed
abstract class MediaDetails with _$MediaDetails {
  /// Creates the details of a video file.
  const factory({
    /// Width of the picture, in pixels.
    int? width,

    /// Height of the picture, in pixels.
    int? height,

    /// Codec of the picture (`h264`, `hevc`…).
    String? videoCodec,

    /// Codec of the sound (`aac`, `eac3`…).
    String? audioCodec,

    /// Number of channels of the sound.
    int? audioChannels,

    /// ISO 639 code of the language of the sound, when the file says it.
    String? audioLanguage,

    /// Bit rate of the whole file, in kilobits per second.
    int? bitrate,
  }) = _MediaDetails;

  /// Reads the JSON written by [MediaDetails.toJson].
  factory fromJson(Map<String, Object?> json) => _$MediaDetailsFromJson(json);
}

/// The detailed page of a movie, as the provider gives it.
@freezed
abstract class MovieInfo with _$MovieInfo {
  /// Creates the details of a movie.
  const factory({
    /// The provider's stream identifier.
    required int streamId,

    /// The TMDB identifier, when the provider gives it: it makes the match
    /// with the metadata exact (DECISIONS.md, point 6).
    int? tmdbId,

    /// The provider's title.
    String? title,

    /// The original title.
    String? originalTitle,

    /// The summary.
    String? plot,

    /// How long it lasts.
    Duration? duration,

    /// When it came out.
    DateTime? releaseDate,

    /// Who directed it, as the provider writes it.
    String? director,

    /// The cast, as the provider writes it.
    String? cast,

    /// The names of its genres.
    @Default(<String>[]) List<String> genres,

    /// The age rating, as the provider writes it.
    String? certification,

    /// The poster.
    Uri? poster,

    /// A wide picture.
    Uri? backdrop,

    /// The file extension (`mkv`, `mp4`…).
    String? extension,

    /// The picture and the sound of the file.
    @Default(MediaDetails()) MediaDetails media,
  }) = _MovieInfo;

  /// Reads the JSON written by [MovieInfo.toJson].
  factory fromJson(Map<String, Object?> json) => _$MovieInfoFromJson(json);
}

/// An episode of a series, as the provider gives it.
@freezed
abstract class ProviderEpisode with _$ProviderEpisode {
  /// Creates an episode.
  const factory({
    /// The provider's stream identifier of the episode.
    required int id,

    /// The number of its season.
    required int season,

    /// Its number in the season.
    required int number,

    /// Its title, as the provider writes it.
    String? title,

    /// The file extension (`mkv`, `mp4`…).
    String? extension,

    /// How long it lasts.
    Duration? duration,

    /// Its summary.
    String? plot,

    /// A picture of the episode.
    Uri? picture,

    /// The TMDB identifier of the episode, when the provider gives it.
    int? tmdbId,

    /// When it first aired.
    DateTime? releaseDate,

    /// When the provider added it.
    DateTime? addedAt,

    /// The picture and the sound of the file.
    @Default(MediaDetails()) MediaDetails media,
  }) = _ProviderEpisode;

  /// Reads the JSON written by [ProviderEpisode.toJson].
  factory fromJson(Map<String, Object?> json) =>
      _$ProviderEpisodeFromJson(json);
}

/// A season of a series, as the provider gives it.
@freezed
abstract class ProviderSeason with _$ProviderSeason {
  /// Creates a season.
  const factory({
    /// Its number.
    required int number,

    /// Its name, as the provider writes it.
    String? name,

    /// Its summary.
    String? overview,

    /// Its poster.
    Uri? poster,

    /// When it first aired.
    DateTime? airDate,
  }) = _ProviderSeason;

  /// Reads the JSON written by [ProviderSeason.toJson].
  factory fromJson(Map<String, Object?> json) => _$ProviderSeasonFromJson(json);
}

/// The detailed page of a series, as the provider gives it: its seasons and
/// its episodes.
@freezed
abstract class SeriesInfo with _$SeriesInfo {
  /// Creates the details of a series.
  const factory({
    /// The provider's series identifier.
    required int seriesId,

    /// The provider's title.
    String? title,

    /// The summary.
    String? plot,

    /// The cast, as the provider writes it.
    String? cast,

    /// Who created it, as the provider writes it.
    String? director,

    /// The names of its genres.
    @Default(<String>[]) List<String> genres,

    /// When it first aired.
    DateTime? releaseDate,

    /// The poster.
    Uri? poster,

    /// A wide picture.
    Uri? backdrop,

    /// The usual length of an episode.
    Duration? episodeRuntime,

    /// The seasons the provider describes. Some providers describe none:
    /// the episodes still tell which seasons there are.
    @Default(<ProviderSeason>[]) List<ProviderSeason> seasons,

    /// Every episode, by season then by number.
    @Default(<ProviderEpisode>[]) List<ProviderEpisode> episodes,
  }) = _SeriesInfo;

  /// Reads the JSON written by [SeriesInfo.toJson].
  factory fromJson(Map<String, Object?> json) => _$SeriesInfoFromJson(json);
}

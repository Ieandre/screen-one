import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/database.dart';

/// Seconds since 1970 of [time], as stored.
int? toSeconds(DateTime? time) =>
    time == null ? null : time.millisecondsSinceEpoch ~/ 1000;

/// The time stored as [seconds] since 1970, UTC.
DateTime? fromSeconds(int? seconds) => seconds == null
    ? null
    : DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);

/// The address stored as [text].
Uri? uriOf(String? text) => text == null ? null : Uri.tryParse(text);

/// The values of a staged row, in the order of the staging table's columns:
/// kind, item id, name, category, image, added at, rating, number, guide
/// id, archive days, extension, genre, released at.
List<Object?> stagedRow(CatalogEntry entry) => switch (entry) {
  LiveEntry() => [
    CatalogKind.live.index,
    entry.streamId,
    entry.name,
    entry.categoryId,
    entry.logo?.toString(),
    toSeconds(entry.addedAt),
    null,
    entry.number,
    entry.guideId,
    entry.archiveDays,
    null,
    null,
    null,
  ],
  MovieEntry() => [
    CatalogKind.movie.index,
    entry.streamId,
    entry.name,
    entry.categoryId,
    entry.poster?.toString(),
    toSeconds(entry.addedAt),
    entry.rating,
    null,
    null,
    0,
    entry.containerExtension,
    null,
    null,
  ],
  SeriesEntry() => [
    CatalogKind.series.index,
    entry.seriesId,
    entry.name,
    entry.categoryId,
    entry.cover?.toString(),
    toSeconds(entry.updatedAt),
    entry.rating,
    null,
    null,
    0,
    null,
    entry.genre,
    toSeconds(entry.releaseDate),
  ],
};

/// The values of the staged row of [video], in the order of the columns of
/// the staging table: kind, item id, place, file, series, season, number,
/// title, picture.
List<Object?> stagedVideo(ListedVideo video) => switch (video) {
  ListedChannel(:final entry, :final spot) => [
    CatalogKind.live.index,
    entry.streamId,
    spot.place,
    spot.file,
    ...[null, null, null, null, null],
  ],
  ListedMovie(:final entry, :final spot) => [
    CatalogKind.movie.index,
    entry.streamId,
    spot.place,
    spot.file,
    ...[null, null, null, null, null],
  ],
  ListedEpisode(:final seriesId, :final episode, :final spot) => [
    CatalogKind.series.index,
    episode.id,
    spot.place,
    spot.file,
    seriesId,
    episode.season,
    episode.number,
    episode.title,
    episode.picture?.toString(),
  ],
};

/// The entry stored in [row].
CatalogEntry entryOf(CatalogItemRow row) => switch (row.kind) {
  CatalogKind.live => liveOf(row),
  CatalogKind.movie => movieOf(row),
  CatalogKind.series => seriesOf(row),
};

/// The live channel stored in [row].
LiveEntry liveOf(CatalogItemRow row) => LiveEntry(
  streamId: row.itemId,
  name: row.name,
  categoryId: row.categoryId,
  number: row.number,
  logo: uriOf(row.image),
  guideId: row.guideId,
  addedAt: fromSeconds(row.addedAt),
  archiveDays: row.archiveDays,
);

/// The movie stored in [row].
MovieEntry movieOf(CatalogItemRow row) => MovieEntry(
  streamId: row.itemId,
  name: row.name,
  categoryId: row.categoryId,
  poster: uriOf(row.image),
  rating: row.rating,
  addedAt: fromSeconds(row.addedAt),
  containerExtension: row.extension,
);

/// The series stored in [row], without its summary: it comes with the
/// details of the series.
SeriesEntry seriesOf(CatalogItemRow row) => SeriesEntry(
  seriesId: row.itemId,
  name: row.name,
  categoryId: row.categoryId,
  cover: uriOf(row.image),
  genre: row.genre,
  releaseDate: fromSeconds(row.releasedAt),
  rating: row.rating,
  updatedAt: fromSeconds(row.addedAt),
);

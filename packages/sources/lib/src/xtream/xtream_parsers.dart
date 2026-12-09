import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sources/src/xtream/xtream_values.dart';

/// Reads a category. Returns `null` without an id or a name.
CatalogCategory? parseCategory(Map<String, Object?> json, CatalogKind kind) {
  final id = readString(json['category_id']);
  final name = readString(json['category_name']);
  if (id == null || name == null) return null;
  return CatalogCategory(id: id, name: name, kind: kind);
}

/// Reads a live channel. Returns `null` without a stream id or a name.
LiveEntry? parseLiveEntry(Map<String, Object?> json) {
  final streamId = readInt(json['stream_id']);
  final name = readString(json['name']);
  if (streamId == null || name == null) return null;
  final archiveDays = readInt(json['tv_archive']) == 1
      ? readInt(json['tv_archive_duration']) ?? 0
      : 0;
  return LiveEntry(
    streamId: streamId,
    name: name,
    categoryId: readString(json['category_id']),
    number: readInt(json['num']),
    logo: readWebUri(json['stream_icon']),
    guideId: readString(json['epg_channel_id']),
    addedAt: readEpochSeconds(json['added']),
    archiveDays: archiveDays < 0 ? 0 : archiveDays,
  );
}

/// Reads a movie. Returns `null` without a stream id or a name.
MovieEntry? parseMovieEntry(Map<String, Object?> json) {
  final streamId = readInt(json['stream_id']);
  final name = readString(json['name']);
  if (streamId == null || name == null) return null;
  return MovieEntry(
    streamId: streamId,
    name: name,
    categoryId: readString(json['category_id']),
    poster: readWebUri(json['stream_icon']),
    rating: _rating(json),
    addedAt: readEpochSeconds(json['added']),
    containerExtension: readString(json['container_extension']),
  );
}

/// Reads a series. Returns `null` without a series id or a name.
SeriesEntry? parseSeriesEntry(Map<String, Object?> json) {
  final seriesId = readInt(json['series_id']);
  final name = readString(json['name']);
  if (seriesId == null || name == null) return null;
  return SeriesEntry(
    seriesId: seriesId,
    name: name,
    categoryId: readString(json['category_id']),
    cover: readWebUri(json['cover']),
    plot: readString(json['plot']),
    genre: readString(json['genre']),
    releaseDate: readDate(json['releaseDate'] ?? json['release_date']),
    rating: _rating(json),
    updatedAt: readEpochSeconds(json['last_modified']),
  );
}

/// Reads the answer of the account request.
///
/// Throws [InvalidCredentials] when the provider refuses the credentials, and
/// [UnexpectedResponse] when the answer has no account information.
AccountInfo parseAccount(Map<String, Object?> json) {
  final user = json['user_info'];
  if (user is! Map<String, Object?>) {
    throw const SourceFailure.unexpectedResponse(
      'The answer has no account information.',
    );
  }
  if (readInt(user['auth']) != 1) {
    throw const SourceFailure.invalidCredentials();
  }
  return AccountInfo(
    status: switch (readString(user['status'])?.toLowerCase()) {
      'active' => AccountStatus.active,
      'expired' => AccountStatus.expired,
      'banned' || 'disabled' => AccountStatus.suspended,
      _ => AccountStatus.unknown,
    },
    expiresAt: readEpochSeconds(user['exp_date']),
    maxConnections: readInt(user['max_connections']),
    activeConnections: readInt(user['active_cons']),
    isTrial: readInt(user['is_trial']) == 1,
    createdAt: readEpochSeconds(user['created_at']),
  );
}

/// The rating out of 10: `rating` when usable, else `rating_5based` doubled.
/// A zero means "not rated" on these servers.
double? _rating(Map<String, Object?> json) {
  final outOf10 = readDouble(json['rating']);
  if (outOf10 != null && outOf10 > 0 && outOf10 <= 10) return outOf10;
  final outOf5 = readDouble(json['rating_5based']);
  if (outOf5 != null && outOf5 > 0 && outOf5 <= 5) return outOf5 * 2;
  return null;
}

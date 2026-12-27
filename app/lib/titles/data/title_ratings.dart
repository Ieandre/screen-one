import 'dart:convert';

import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';

final _log = Logger('TitleRatings');

/// The ratings the page of a title shows besides that of the metadata
/// source, through what the device keeps.
final class TitleRatings {
  /// Reads the ratings of IMDb and of the press.
  new({
    required this._metadata,
    required this._imdb,
    required this._kept,
    required this._press,
    required this._cache,
    required this._clock,
  });

  final MetadataService _metadata;
  final ImdbRatingService _imdb;
  final ImdbRatingRepository _kept;
  final PressRatingService _press;
  final MetadataCache _cache;
  final Clock _clock;

  /// How long the ratings of the press are used again.
  static const pressAge = Duration(days: 7);

  /// How long the press is left alone once it asked to wait.
  static const pressRest = Duration(minutes: 1);

  DateTime? _pressAfter;

  /// The rating of IMDb of the title [id] of [kind], matched with the work
  /// [work]: the one kept, else the one of the file of IMDb, then kept.
  /// Null when it has none, or when it cannot be known now.
  Future<ImdbRating?> imdb(CatalogKind kind, int id, WorkKey work) async {
    final kept = await _kept.of(kind, id);
    if (kept != null) return kept.rating;
    if (!_metadata.isAvailable) return null;
    final int? number;
    try {
      number = await _metadata.imdbId(kind, id);
    } on MetadataFailure catch (failure) {
      _log.warning('The metadata source did not answer: $failure');
      return null;
    }
    final rating = number == null
        ? null
        : (await _imdb.ratings({number}))[number];
    await _kept.save([
      ImdbTitle(kind: kind, id: id, work: work, imdb: number, rating: rating),
    ], at: _clock.now());
    return rating;
  }

  /// The ratings of the press of the title [id] of [kind], if they are kept
  /// and still recent.
  Future<PressRatings?> keptPress(CatalogKind kind, int id) async {
    final kept = await _cache.read(_key(kind, id));
    if (kept == null || _clock.now().difference(kept.savedAt) >= pressAge) {
      return null;
    }
    return _read(kept);
  }

  /// The ratings of the press of the title [id] of [kind], asked again: the
  /// last ones kept, else none, when the source cannot answer.
  Future<PressRatings> askPress(CatalogKind kind, int id) async {
    final key = _key(kind, id);
    final after = _pressAfter;
    if (after == null || !_clock.now().isBefore(after)) {
      try {
        final ratings = await _press.ratings(kind, id);
        await _cache.write(key, jsonEncode(ratings.toJson()), at: _clock.now());
        return ratings;
      } on MetadataFailure catch (failure) {
        _log.warning('The ratings of the press did not come: $failure');
        _pressAfter = _clock.now().add(pressRest);
      }
    }
    final kept = await _cache.read(key);
    return kept == null ? const PressRatings() : _read(kept);
  }

  static String _key(CatalogKind kind, int id) => 'press|${kind.name}|$id';

  static PressRatings _read(CachedText kept) =>
      PressRatings.fromJson(jsonDecode(kept.text) as Map<String, Object?>);
}

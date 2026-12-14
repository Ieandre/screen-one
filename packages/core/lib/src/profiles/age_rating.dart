import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:screen_one_core/src/catalog/catalog_entries.dart';
import 'package:screen_one_core/src/sources/xtream_source.dart';

part 'age_rating.freezed.dart';

/// What a child's profile shows of the movies and series: those rated
/// [maxAge] at most in [country]. A title whose rating is not known does
/// not show.
@freezed
abstract class AgeLimit with _$AgeLimit {
  /// The titles rated [maxAge] at most in [country].
  const factory({
    /// The oldest rating shown.
    required int maxAge,

    /// The country of the ratings (ISO 3166-1): the device's.
    required String country,
  }) = _AgeLimit;
}

/// The age from which the [certification] given in [country] lets a title
/// be watched: 0 for every age; null when it says nothing of an age
/// (« NR », nothing at all).
///
/// Most ratings say the age (« 12 », « -12 », « 16+ », « TV-14 »,
/// « PG-13 »); the others are read from what each country means by them.
int? minimumAge(String certification, String country) {
  final rating = certification.trim().toUpperCase();
  if (rating.isEmpty) return null;
  if (_digits.firstMatch(rating) case final number?) {
    return int.parse(number[0]!);
  }
  return _ofCountry[country.toUpperCase()]?[rating] ?? _anywhere[rating];
}

final _digits = RegExp(r'\d+');

/// The ratings without an age that mean the same everywhere they are used.
const Map<String, int> _anywhere = {
  'U': 0,
  'TP': 0,
  'G': 0,
  'TV-G': 0,
  'TV-Y': 0,
  'AL': 0,
  'L': 0,
  'PG': 8,
  'TV-PG': 8,
  'R': 17,
  'TV-MA': 17,
  'X': 18,
};

/// The ratings without an age that only some countries use, or use their
/// own way.
const Map<String, Map<String, int>> _ofCountry = {
  'ES': {'A': 0, 'APTA': 0},
  'IT': {'T': 0},
  'AU': {'M': 15},
  'IN': {'UA': 12, 'A': 18},
};

/// The age ratings of the titles of the metadata source, in each country,
/// as far as they were looked up.
abstract interface class AgeRatingRepository {
  /// Keeps the [age] (see [minimumAge]) of the title [id] of [kind] in
  /// [country], looked up [at] that time; null when the metadata source has
  /// none.
  Future<void> save(
    CatalogKind kind,
    int id,
    String country, {
    required int? age,
    required DateTime at,
  });

  /// The titles of the works of [source] in [languages] (all when empty)
  /// whose rating in [country] was never looked up, or was not found when
  /// last looked up before [retryBefore]: [limit] at most, the most popular
  /// first.
  Future<List<({CatalogKind kind, int id})>> unrated(
    SourceId source,
    String country, {
    required Set<String> languages,
    required DateTime retryBefore,
    int limit = 50,
  });
}

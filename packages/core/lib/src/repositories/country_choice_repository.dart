import 'package:screen_one_core/src/sources/xtream_source.dart';

/// The countries and regions that the user shows, for each source: the
/// genres list only their channels (DECISIONS.md, point 8, « Premier
/// rangement »).
///
/// Countries are named by the codes of the sorting (`FR`, `INT`…). The
/// choice is personal data: each country keeps when it was last shown or
/// left, under the identifier of its source (DECISIONS.md, point 7).
abstract interface class CountryChoiceRepository {
  /// The countries and regions shown for [source], or null before the user
  /// chose any.
  Future<Set<String>?> shown(SourceId source);

  /// Shows [countries] for [source], and no other, as chosen [at].
  Future<void> choose(
    SourceId source,
    Set<String> countries, {
    required DateTime at,
  });
}

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/src/similarity.dart';
import 'package:screen_one_sorting/src/titles.dart';

/// A title of the metadata source chosen for a work of the catalog.
final class TitleMatch {
  /// Creates a match.
  const new(this.candidate, this.confidence);

  /// The title chosen.
  final TitleSummary candidate;

  /// How sure the match is, from [minimumMatchConfidence] to 1.
  final double confidence;

  @override
  String toString() => 'TitleMatch(${candidate.id}, $confidence)';
}

/// The lowest confidence [bestMatch] accepts.
///
/// The confidence is the product of a title score and a year score:
/// - title: 1 when the work's title key equals the key of the candidate's
///   title or original title; else 0.9 times their [similarity], which must
///   reach [minimumSimilarity], with the same numbers in both titles (« 2 »
///   or « II » never matches « 3 »). A work without a year needs the same
///   key;
/// - year: 1 for the same year, 0.9 for one year apart, none beyond (the
///   candidate is left out, as one without a date when the work has a
///   year); 0.85 when the work has no year.
///
/// So the same title and year give 1, the same title one year apart 0.9,
/// the same title without a year 0.85, a close title of the same year 0.81
/// to 0.9. A close title one year apart passes only when nearly the same.
const double minimumMatchConfidence = 0.8;

/// The lowest [similarity] of two different title keys that can match.
const double minimumSimilarity = 0.9;

/// Chooses among [candidates], the results of a search of the metadata
/// source, the one that is [work], or `null` when none is sure enough:
/// better no match than a wrong one (DECISIONS.md, point 5).
///
/// The candidates of another kind are left out. When several candidates
/// reach nearly the same confidence (0.05 apart at most), the most popular
/// wins only if it is at least twice as popular as the next one: a work
/// without a year and two movies of that title give no match, unless one of
/// them is far better known.
TitleMatch? bestMatch(Work work, List<TitleSummary> candidates) {
  final seen = <int>{};
  final scored = <(TitleSummary, double)>[
    for (final candidate in candidates)
      if (seen.add(candidate.id))
        if (_confidence(work, candidate) case final confidence
            when confidence >= minimumMatchConfidence)
          (candidate, confidence),
  ];
  if (scored.isEmpty) return null;
  final top = scored.map((score) => score.$2).reduce((a, b) => a > b ? a : b);
  final close = [
    for (final score in scored)
      if (top - score.$2 <= _closeConfidence) score,
  ]..sort((a, b) => b.$1.popularity.compareTo(a.$1.popularity));
  final (best, confidence) = close.first;
  if (close.length > 1) {
    final rival = close[1].$1.popularity;
    if (best.popularity <= 0 || best.popularity < 2 * rival) return null;
  }
  return TitleMatch(best, confidence);
}

const _closeConfidence = 0.05;

/// Whether [candidate], a title of the metadata source (a trend…), is
/// [work]: same kind, same title key as its title or original title, and
/// years at most one apart when both are known.
bool sameWork(Work work, TitleSummary candidate) {
  if (candidate.kind != work.kind || work.titleKey.isEmpty) return false;
  if (_cameOutLater(work, candidate)) return false;
  if (!_keysOf(candidate).contains(work.titleKey)) return false;
  final year = work.year;
  final other = candidate.releaseDate?.year;
  return year == null || other == null || (year - other).abs() <= 1;
}

/// Whether [candidate] came out well after [work] was added to the
/// catalog: it cannot be that work. A work without a year is otherwise
/// taken for a remake of the same title, years later.
bool _cameOutLater(Work work, TitleSummary candidate) {
  final added = work.addedAt;
  final released = candidate.releaseDate;
  return added != null &&
      released != null &&
      released.isAfter(added.add(_releaseMargin));
}

/// How long before its release a work may be in the catalog: the dates of
/// the metadata source differ from one country to the next.
const _releaseMargin = Duration(days: 60);

Set<String> _keysOf(TitleSummary candidate) => {
  titleKeyOf(candidate.title),
  if (candidate.originalTitle case final original?) titleKeyOf(original),
};

double _confidence(Work work, TitleSummary candidate) {
  final key = work.titleKey;
  if (candidate.kind != work.kind || key.isEmpty) return 0;
  if (_cameOutLater(work, candidate)) return 0;
  final keys = _keysOf(candidate);
  final year = work.year;
  double title;
  if (keys.contains(key)) {
    title = 1;
  } else {
    if (year == null) return 0;
    final numbers = _numbers(key);
    var best = 0.0;
    for (final other in keys) {
      if (!_sameNumbers(numbers, _numbers(other))) continue;
      final score = similarity(key, other);
      if (score > best) best = score;
    }
    if (best < minimumSimilarity) return 0;
    title = 0.9 * best;
  }
  if (year == null) return title * 0.85;
  final other = candidate.releaseDate?.year;
  if (other == null) return 0;
  return switch ((year - other).abs()) {
    0 => title,
    1 => title * 0.9,
    _ => 0,
  };
}

final RegExp _number = RegExp(r'^(\d+|i{2,3}|iv|vi{0,3}|ix|xi{0,3})$');

/// The numbers of a title key, in Arabic or Roman figures (« ii » to
/// « xiii »; « i », « v » and « x » alone are often words).
List<String> _numbers(String key) => [
  for (final word in key.split(' '))
    if (_number.hasMatch(word) && word != 'v' && word != 'x') word,
];

bool _sameNumbers(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

import 'package:screen_one_core/screen_one_core.dart';

/// The fewest votes for a rating to be shown (DECISIONS.md, point 6).
const int minimumVotes = 50;

/// From this share of good reviews, Rotten Tomatoes shows its tomato; under
/// it, its green splat.
const int freshTomatoes = 60;

/// The index, in [versions] (best first), of the version recommended to
/// someone who speaks [language] (ISO 639-1):
/// 1. the best one that speaks it: dubbed in it, or with several tracks in
///    a list of that language;
/// 2. else the best one subtitled in it;
/// 3. else the best one.
///
/// For someone who chose the [original] sound (Paramètres › Lecture), the
/// best one in its original language subtitled in [language] comes first,
/// then the best one in its original language.
///
/// 4K copies come after the others when [avoided4k], the quality being
/// capped. Copies recorded in a theatre (camera, telesync) come
/// after every other one, in the same order.
int recommendedVersion(
  List<WorkVersion> versions,
  String language, {
  bool original = false,
  bool avoided4k = false,
}) {
  var best = 0;
  int? bestRank;
  for (final (index, version) in versions.indexed) {
    final rank = _rank(
      version.tags,
      language,
      original: original,
      avoided4k: avoided4k,
    );
    if (bestRank == null || rank < bestRank) {
      best = index;
      bestRank = rank;
    }
  }
  return best;
}

int _rank(
  VersionTags tags,
  String language, {
  required bool original,
  required bool avoided4k,
}) {
  final speaks =
      tags.language == language &&
      (tags.audio == AudioVersion.dubbed || tags.audio == AudioVersion.multi);
  final reads =
      tags.subtitles == language ||
      (tags.language == language && tags.audio == AudioVersion.subtitled);
  final int rank;
  if (original) {
    final inOriginal = tags.audio != AudioVersion.dubbed;
    rank = inOriginal && reads
        ? 0
        : inOriginal
        ? 1
        : 2;
  } else {
    rank = speaks
        ? 0
        : reads
        ? 1
        : 2;
  }
  final sharp = avoided4k && tags.uhd ? 3 : 0;
  final recorded = tags.recording == RecordingQuality.normal ? 0 : 6;
  return rank + sharp + recorded;
}

/// Orders seasons as they are watched: 1, 2, 3…, then the specials
/// (season 0).
int compareSeasons(int a, int b) {
  if (a == b) return 0;
  if (a == 0) return 1;
  if (b == 0) return -1;
  return a.compareTo(b);
}

/// The episodes of [series], in the order they are watched: season after
/// season, the specials last.
List<ProviderEpisode> episodesInOrder(SeriesInfo series) => [...series.episodes]
  ..sort((a, b) => comparePlaces((a.season, a.number), (b.season, b.number)));

/// Orders episodes, by their seasons and numbers, as they are watched:
/// season after season, the specials last.
int comparePlaces((int, int) a, (int, int) b) {
  final season = compareSeasons(a.$1, b.$1);
  return season != 0 ? season : a.$2.compareTo(b.$2);
}

/// The seasons that hold [episodes], in the order of [compareSeasons].
List<int> seasonsOf(List<ProviderEpisode> episodes) =>
    {for (final episode in episodes) episode.season}.toList()
      ..sort(compareSeasons);

/// The key under which the progress of [episode] of the work [work] is
/// kept.
WatchKey episodeKey(WorkKey work, ProviderEpisode episode) => WatchKey(
  kind: CatalogKind.series,
  work: work,
  season: episode.season,
  episode: episode.number,
);

/// The progress of each episode, by its season and number.
Map<(int, int), WatchProgress> progressByEpisode(List<WatchProgress> kept) => {
  for (final progress in kept)
    (progress.key.season, progress.key.episode): progress,
};

/// The progress of [episode] in [kept], if it was watched.
WatchProgress? progressOf(
  Map<(int, int), WatchProgress> kept,
  ProviderEpisode episode,
) => kept[(episode.season, episode.number)];

/// Where a series resumes, as an index in [episodes] (in order): the
/// episode watched last when it is not finished; the one after it when it
/// is; the first one when none was watched, or when the last one watched
/// ends the series.
int resumeEpisode(List<ProviderEpisode> episodes, List<WatchProgress> kept) {
  final last = lastWatched(placesOf(episodes), kept);
  if (last == null) return 0;
  if (!last.progress.finished) return last.index;
  return last.index + 1 < episodes.length ? last.index + 1 : 0;
}

/// The episode a series goes on with, among [episodes] (their seasons and
/// numbers, in order): the one after the episode watched last, when that
/// one was finished. Null when none was watched, when the last one watched
/// was not finished, or when it ends the series.
(int, int)? episodeAfterLast(
  List<(int, int)> episodes,
  List<WatchProgress> kept,
) {
  final last = lastWatched(episodes, kept);
  if (last == null || !last.progress.finished) return null;
  final next = last.index + 1;
  return next < episodes.length ? episodes[next] : null;
}

/// The episode watched last among [episodes] (their seasons and numbers,
/// in order): its index, and its progress in [kept]. Of episodes watched at
/// the same time, as those of a season marked as watched, the last in
/// order. Null when none was watched.
({int index, WatchProgress progress})? lastWatched(
  List<(int, int)> episodes,
  List<WatchProgress> kept,
) {
  final byEpisode = progressByEpisode(kept);
  ({int index, WatchProgress progress})? last;
  for (final (index, place) in episodes.indexed) {
    final progress = byEpisode[place];
    if (progress == null || !watchedAtAll(progress)) continue;
    if (last == null ||
        !progress.modifiedAt.isBefore(last.progress.modifiedAt)) {
      last = (index: index, progress: progress);
    }
  }
  return last;
}

/// The seasons and numbers of [episodes], in their order.
List<(int, int)> placesOf(List<ProviderEpisode> episodes) => [
  for (final episode in episodes) (episode.season, episode.number),
];

/// [places] (seasons and numbers of episodes), in the order they are
/// watched.
List<(int, int)> placesInOrder(List<(int, int)> places) =>
    [...places]..sort(comparePlaces);

/// Whether [progress] says something was watched: finished, or started.
bool watchedAtAll(WatchProgress progress) =>
    progress.finished || progress.position > Duration.zero;

/// Whether [progress] can be resumed: started, and not finished.
bool resumable(WatchProgress? progress) =>
    progress != null && !progress.finished && progress.position > Duration.zero;

/// How far [progress] went, from 0 to 1; null when its length is not known.
double? shareWatched(WatchProgress progress) {
  if (progress.finished) return 1;
  final length = progress.duration.inMilliseconds;
  if (length <= 0) return null;
  return (progress.position.inMilliseconds / length).clamp(0, 1);
}

/// What is left to watch of [progress]; null when its length is not known.
Duration? remainingOf(WatchProgress progress) {
  if (progress.duration <= Duration.zero) return null;
  final left = progress.duration - progress.position;
  return left.isNegative ? Duration.zero : left;
}

/// The title of an episode as the provider writes it, without the name of
/// the series and its number: « FR| Le Joyau - S01E01 - Le Départ » gives
/// « Le Départ »; null when nothing is left.
String? episodeTitleOf(String? name) {
  final text = name?.trim();
  if (text == null || text.isEmpty) return null;
  final numbered = _episodeNumber.firstMatch(text);
  final title = numbered == null ? text : text.substring(numbered.end);
  final cleaned = title.replaceFirst(_leadingSeparators, '').trim();
  return cleaned.isEmpty ? null : cleaned;
}

final RegExp _episodeNumber = RegExp(
  r'\bS\d{1,3}\s*[-.]?\s*E\d{1,4}\b',
  caseSensitive: false,
);

final RegExp _leadingSeparators = RegExp(r'^[\s\-–—:|·.]+');

/// The kind of age limit a certification is: a number of years (« 12 »,
/// « 12+ », « -12 »), for every age (« U », « TP », « 0 »), or something
/// else (« PG-13 »), shown as it is.
sealed class Certification {
  const new();

  /// Reads [text]; null when it says nothing.
  static Certification? of(String? text) {
    final value = text?.trim();
    if (value == null || value.isEmpty) return null;
    if (_everyAge.contains(value.toUpperCase())) return const EveryAge();
    final age = int.tryParse(value.replaceAll(RegExp('[+-]'), ''));
    if (age != null) return age == 0 ? const EveryAge() : MinimumAge(age);
    return OtherCertification(value);
  }

  static const _everyAge = {'U', 'TP', 'ALL', 'G', 'TOUS PUBLICS'};
}

/// From [age] years.
final class MinimumAge extends Certification {
  /// From [age] years.
  const new(this.age);

  /// The age.
  final int age;
}

/// For every age.
final class EveryAge extends Certification {
  /// For every age.
  const new();
}

/// A certification of another kind, shown as it is.
final class OtherCertification extends Certification {
  /// The certification [text].
  const new(this.text);

  /// What it says: « PG-13 ».
  final String text;
}

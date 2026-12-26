import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:screen_one_core/src/catalog/catalog_entries.dart';

/// Subtitles made by viewers, that a service offers for a movie or an
/// episode.
@immutable
final class OnlineSubtitle {
  /// The subtitles [id], in [language].
  const new({
    required this.id,
    required this.language,
    this.length,
    this.frameRate,
    this.lines = 0,
    this.isHearingImpaired = false,
    this.isMachineMade = false,
  });

  /// Names them at the service.
  final int id;

  /// ISO 639-1 code (`fr`).
  final String language;

  /// When their last line ends: it tells the cuts of a video apart.
  final Duration? length;

  /// The frames per second of the video they were made for.
  final double? frameRate;

  /// How many lines they have; 0 when it is not told.
  final int lines;

  /// They also tell the sounds, for the hard of hearing.
  final bool isHearingImpaired;

  /// Written or translated by a machine.
  final bool isMachineMade;

  @override
  bool operator ==(Object other) => other is OnlineSubtitle && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'OnlineSubtitle($id, $language)';
}

/// What a service has for a movie or an episode: the `files` in the language
/// asked, and the `languages` (ISO 639-1) it has for the title. For a series,
/// they are those of all its episodes.
typedef FoundSubtitles = ({List<OnlineSubtitle> files, Set<String> languages});

/// A line of subtitles, shown from [start] to [end].
@immutable
final class SubtitleCue {
  /// Shows [text] from [start] to [end].
  const new(this.start, this.end, this.text);

  /// When it shows.
  final Duration start;

  /// When it goes.
  final Duration end;

  /// What it says, on one line or more.
  final String text;

  @override
  bool operator ==(Object other) =>
      other is SubtitleCue &&
      other.start == start &&
      other.end == end &&
      other.text == text;

  @override
  int get hashCode => Object.hash(start, end, text);

  @override
  String toString() => 'SubtitleCue($start, $end, $text)';
}

/// Where the subtitles missing from a video are found (DECISIONS.md, point
/// 5), behind an interface: it can be replaced without touching the rest of
/// the app.
///
/// Every method throws a `MetadataFailure` when the service cannot answer.
abstract interface class OnlineSubtitleService {
  /// The subtitles in [language] of the movie [id] of the metadata source,
  /// or of an episode of the series [id].
  Future<FoundSubtitles> find(
    CatalogKind kind,
    int id, {
    required String language,
    int? season,
    int? episode,
  });

  /// The lines of [subtitle], in order. Fails with `MetadataUnreadable` when
  /// the file holds none, or is in another language than it says.
  Future<List<SubtitleCue>> read(OnlineSubtitle subtitle);
}

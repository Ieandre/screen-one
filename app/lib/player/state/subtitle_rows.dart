import 'package:flutter/foundation.dart';
import 'package:screen_one/player/state/online_subtitles.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';

/// A row of the column « Sous-titres ».
@immutable
sealed class SubtitleRow {
  const new();
}

/// « Désactivés ».
final class NoSubtitlesRow extends SubtitleRow {
  /// Shows none.
  const new();

  @override
  bool operator ==(Object other) => other is NoSubtitlesRow;

  @override
  int get hashCode => 0;
}

/// Subtitles of the video.
final class VideoSubtitlesRow extends SubtitleRow {
  /// Shows [track], the [number]th.
  const new(this.track, this.number);

  /// The track.
  final MediaTrack track;

  /// Its number among those of the video, from 1.
  final int number;

  @override
  bool operator ==(Object other) =>
      other is VideoSubtitlesRow && other.track.id == track.id;

  @override
  int get hashCode => track.id.hashCode;
}

/// Subtitles found online.
final class OnlineSubtitlesRow extends SubtitleRow {
  /// Shows the best of [files], the [number]th in their language.
  const new(this.files, {required this.number, required this.isOnly});

  /// Files with the same timings, the best first.
  final List<OnlineSubtitle> files;

  /// Its number among those of its language, from 1.
  final int number;

  /// There is no other in its language.
  final bool isOnly;

  /// Their language (ISO 639-1).
  String get language => files.first.language;

  @override
  bool operator ==(Object other) =>
      other is OnlineSubtitlesRow && other.files.first == files.first;

  @override
  int get hashCode => files.first.hashCode;
}

/// « Autres langues »: shows or hides them.
final class OtherLanguagesRow extends SubtitleRow {
  /// Opens the other languages.
  const new();

  @override
  bool operator ==(Object other) => other is OtherLanguagesRow;

  @override
  int get hashCode => 1;
}

/// A language to search subtitles in.
final class OnlineLanguageRow extends SubtitleRow {
  /// Searches in [language] (ISO 639-1).
  const new(this.language);

  /// The language.
  final String language;

  @override
  bool operator ==(Object other) =>
      other is OnlineLanguageRow && other.language == language;

  @override
  int get hashCode => language.hashCode;
}

/// « Synchroniser ».
final class SyncSubtitlesRow extends SubtitleRow {
  /// Opens the synchronisation.
  const new();

  @override
  bool operator ==(Object other) => other is SyncSubtitlesRow;

  @override
  int get hashCode => 2;
}

/// The most subtitles of a language offered: each has its own timings, and
/// past a few, none is likely to be better.
const mostOnlineSubtitles = 3;

/// The rows of the column « Sous-titres »: none, the [tracks] of the video,
/// those found [online], then « Synchroniser » while some show.
/// [othersOpen]: the other languages show.
List<SubtitleRow> subtitleRows(
  List<MediaTrack> tracks,
  OnlineSubtitles online, {
  required bool othersOpen,
}) => [
  const NoSubtitlesRow(),
  for (final (index, track) in tracks.indexed)
    VideoSubtitlesRow(track, index + 1),
  for (final groups in online.found.values)
    for (final (index, group) in groups.take(mostOnlineSubtitles).indexed)
      OnlineSubtitlesRow(group, number: index + 1, isOnly: groups.length == 1),
  if (online.others.isNotEmpty) const OtherLanguagesRow(),
  if (othersOpen)
    for (final language in online.others) OnlineLanguageRow(language),
  if (online.shown != null || tracks.any((track) => track.isSelected))
    const SyncSubtitlesRow(),
];

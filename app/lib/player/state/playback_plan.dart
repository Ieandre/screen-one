import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';

part 'playback_plan.g.dart';

/// One video the player can play: a movie, or an episode of a series.
@immutable
final class PlayItem {
  /// The video of [request], kept under [key].
  const new({
    required this.key,
    required this.request,
    required this.title,
    this.season,
    this.episode,
    this.episodeTitle,
    this.overview,
    this.picture,
    this.duration,
  });

  /// Where its progress is kept.
  final WatchKey key;

  /// What to ask the player for, without the position to start at: the
  /// player sets it, from the progress kept.
  final MediaRequest request;

  /// The movie, or the series: « Les Anneaux de pouvoir ».
  final String title;

  /// The season of an episode.
  final int? season;

  /// The number of an episode in its season.
  final int? episode;

  /// The title of an episode: « L’Étranger ».
  final String? episodeTitle;

  /// Its summary, for the card of the next episode.
  final String? overview;

  /// A still or a backdrop, for the card of the next episode and the
  /// drawer of the episodes.
  final Uri? picture;

  /// How long it lasts, when known before playing.
  final Duration? duration;

  @override
  bool operator ==(Object other) => other is PlayItem && other.key == key;

  @override
  int get hashCode => key.hashCode;

  /// Without its address: it names the provider's server, and holds the
  /// credentials.
  @override
  String toString() => 'PlayItem($key)';
}

/// What the player plays: a movie, or an episode followed by the next ones.
@immutable
final class PlaybackPlan {
  /// Plays [items] of the work [work], from [start].
  const new({
    required this.source,
    required this.kind,
    required this.work,
    required this.items,
    required this.language,
    this.start = 0,
    this.fromStart = false,
    this.logo,
    this.metadataId,
  });

  /// The source of the videos.
  final SourceId source;

  /// [CatalogKind.movie] or [CatalogKind.series].
  final CatalogKind kind;

  /// The work: its delay of the subtitles is one per movie or per series.
  final WorkKey work;

  /// The identifier of the work in the metadata source, when it is matched:
  /// the subtitles found online, and the segments of its episodes, are
  /// asked with it.
  final int? metadataId;

  /// The logo of the title, at the top left; its name without it.
  final Uri? logo;

  /// A movie: one item. A series: every episode, in order.
  final List<PlayItem> items;

  /// The item to play first.
  final int start;

  /// « Revoir depuis le début »: the progress kept is not used.
  final bool fromStart;

  /// The language of the interface (ISO 639-1): the tracks in it are
  /// chosen first.
  final String language;

  /// Without the addresses of its items.
  @override
  String toString() => 'PlaybackPlan($kind, $work, ${items.length} items)';
}

/// What the player plays next: the pages of the movies and the series set
/// it, then open the player.
@Riverpod(keepAlive: true)
class PlayerQueue extends _$PlayerQueue {
  @override
  PlaybackPlan? build() => null;

  /// Plays [plan]: the player, opened next, reads it.
  // A method rather than a setter: the pages call it, then open the player.
  // ignore: use_setters_to_change_properties
  void play(PlaybackPlan plan) => state = plan;
}

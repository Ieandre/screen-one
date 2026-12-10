import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';

part 'live_options.g.dart';

/// The options of a live channel, in the order of their panel
/// (`Direct.dc.html`).
enum LiveOption {
  /// In « Mes chaînes », or not.
  mine,

  /// The version played: automatic, or chosen.
  version,

  /// The audio track.
  audio,

  /// The subtitles.
  subtitles,

  /// How the picture fills the screen.
  picture,

  /// The technical information, over the picture.
  technical,
}

/// The option selected in the panel of the options of the live channel;
/// null while the panel is closed.
@riverpod
class LiveOptionsFocus extends _$LiveOptionsFocus {
  @override
  LiveOption? build() => null;

  /// Opens the panel, on its first option.
  void open() => state = LiveOption.values.first;

  /// Closes the panel.
  void close() => state = null;

  /// Selects [option], tapped: true when it already was, and the tap
  /// presses it.
  bool tap(LiveOption option) {
    final pressed = state == option;
    state = option;
    return pressed;
  }

  /// Selects the option [step] away from the selected one: ↓ is `1`. The
  /// selection stops at the ends.
  void step(int step) {
    final selected = state;
    if (selected == null) return;
    const options = LiveOption.values;
    state = options[(selected.index + step).clamp(0, options.length - 1)];
  }

  /// Adds [channel] to « Mes chaînes », after the last number, or takes it
  /// out; null when the channels are not known yet.
  Future<MineChange?> toggleMine(SortedChannel channel) =>
      toggleMineOf(ref, channel);

  /// Plays the audio track after the one played, round the list; null
  /// when there is no other.
  Future<MediaTrack?> nextAudio() async {
    final player = ref.read(mediaPlayerProvider);
    final next = nextAudioOf(player.state.audioTracks);
    if (next == null) return null;
    await player.selectAudio(next.id);
    return next;
  }

  /// Shows the subtitles after those shown: the first ones after none, none
  /// after the last ones. Null when the stream has no subtitles to show.
  Future<({MediaTrack? shown})?> nextSubtitles() async {
    final player = ref.read(mediaPlayerProvider);
    final tracks = subtitlesOf(player.state.subtitleTracks);
    if (tracks.isEmpty) return null;
    final next = nextSubtitlesOf(tracks);
    await player.selectSubtitles(next?.id);
    return (shown: next);
  }
}

/// How the picture of the live channel fills the screen: the whole picture
/// each time the live channel is opened.
@riverpod
class LivePicture extends _$LivePicture {
  @override
  PictureFit build() {
    const fit = PictureFit.original;
    unawaited(ref.read(mediaPlayerProvider).setPictureFit(fit));
    return fit;
  }

  /// The next way to fill the screen, round: the whole picture, the whole
  /// screen, the picture stretched.
  void next() {
    const fits = PictureFit.values;
    final fit = state = fits[(state.index + 1) % fits.length];
    unawaited(ref.read(mediaPlayerProvider).setPictureFit(fit));
  }
}

/// The audio track after the one played among [tracks], round the list,
/// among those the device plays; null when there is no other.
MediaTrack? nextAudioOf(List<MediaTrack> tracks) {
  final playable = [
    for (final track in tracks)
      if (track.isSupported) track,
  ];
  if (playable.length < 2) return null;
  final played = playable.indexWhere((track) => track.isSelected);
  return playable[(played + 1) % playable.length];
}

/// The subtitles of [tracks] that the app shows: in text, which it draws
/// itself.
List<MediaTrack> subtitlesOf(List<MediaTrack> tracks) => [
  for (final track in tracks)
    if (track.isSupported && !track.isImage) track,
];

/// The subtitles after those shown among [tracks]: the first ones when
/// none are shown, none after the last ones.
MediaTrack? nextSubtitlesOf(List<MediaTrack> tracks) {
  final shown = tracks.indexWhere((track) => track.isSelected);
  final next = shown + 1;
  return next < tracks.length ? tracks[next] : null;
}

/// The subtitles of the stream played, each time they change.
@riverpod
Stream<List<String>> liveSubtitles(Ref ref) => ref
    .watch(mediaPlayerProvider)
    .subtitles
    .map((subtitles) => subtitles.lines);

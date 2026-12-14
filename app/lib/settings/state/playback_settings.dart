import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';

part 'playback_settings.g.dart';

/// The most lines of the picture under [QualityCap.hd]: 720, as the
/// « HD » of the versions of a channel.
const hdLines = 720;

/// The most lines of the picture under [QualityCap.sd].
const sdLines = 576;

/// How the engine of the player is set up by [settings] (Paramètres ›
/// Lecture, Avancé).
PlaybackSetup playbackSetupOf(DeviceSettings settings) => PlaybackSetup(
  hardwareDecoding: settings.hardwareDecoding,
  reserve: settings.reserve,
  maxHeight: switch (settings.quality) {
    QualityCap.best => null,
    QualityCap.hd => hdLines,
    QualityCap.sd => sdLines,
  },
);

/// Sets [player] up as [settings] say: it holds from the next stream
/// opened.
Future<void> setUpPlayer(MediaPlayer player, DeviceSettings settings) async {
  await player.setPlaybackSetup(playbackSetupOf(settings));
  await player.setFrameRateMatching(enabled: settings.frameRateMatching);
}

/// Whether [cap] lets a version of a channel of [quality] play first. A
/// version whose quality is not known may.
bool qualityAllows(QualityCap cap, ChannelQuality quality) => switch (cap) {
  QualityCap.best => true,
  QualityCap.hd =>
    quality == ChannelQuality.hd ||
        quality == ChannelQuality.sd ||
        quality == ChannelQuality.unknown,
  QualityCap.sd =>
    quality == ChannelQuality.sd || quality == ChannelQuality.unknown,
};

/// [channel] with its versions in the order they are tried under [cap]:
/// those it allows first, then the others, each in their order. When none
/// answers, the others still play rather than nothing.
SortedChannel underQuality(SortedChannel channel, QualityCap cap) {
  if (cap == QualityCap.best) return channel;
  final versions = channel.versions;
  final allowed = [
    for (final version in versions)
      if (qualityAllows(cap, version.quality)) version,
  ];
  if (allowed.isEmpty || allowed.length == versions.length) return channel;
  return channel.copyWith(
    versions: [
      ...allowed,
      for (final version in versions)
        if (!qualityAllows(cap, version.quality)) version,
    ],
  );
}

/// How large the subtitles are drawn, on a channel and in the player.
@riverpod
SubtitlesSize subtitlesSize(Ref ref) => ref.watch(
  appSettingsProvider.select(
    (settings) => settings.value?.subtitlesSize ?? SubtitlesSize.medium,
  ),
);

/// Which way ↑ zaps on a channel.
@riverpod
ZapDirection zapDirection(Ref ref) => ref.watch(
  appSettingsProvider.select(
    (settings) => settings.value?.zapping ?? ZapDirection.upIsHigher,
  ),
);

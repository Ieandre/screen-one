import 'package:flutter/foundation.dart';
import 'package:screen_one_player/src/exo/exo_media_player.dart';
import 'package:screen_one_player/src/media_player.dart';
import 'package:screen_one_player/src/mpv/mpv_media_player.dart';

/// The player of the system the app runs on: ExoPlayer on Android, mpv on
/// Windows.
MediaPlayer platformMediaPlayer() => switch (defaultTargetPlatform) {
  TargetPlatform.android => ExoMediaPlayer(),
  TargetPlatform.windows => MpvMediaPlayer(),
  final platform => throw UnsupportedError('No player on $platform.'),
};

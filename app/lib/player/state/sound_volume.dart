import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';

part 'sound_volume.g.dart';

/// The volume of the videos: from 0 to 1, or muted.
typedef Sound = ({double level, bool muted});

/// What is heard of a [Sound].
extension SoundHeard on Sound {
  /// The volume, from 0 to 1: nothing when muted.
  double get heard => muted ? 0 : level;
}

/// The volume of the videos on a computer, whose other apps have their own
/// sound. It holds from one video to the next until the app is closed.
@Riverpod(keepAlive: true)
class SoundVolume extends _$SoundVolume {
  @override
  Sound build() => (level: 1, muted: false);

  /// Another volume, from 0 to 1.
  void choose(double level) =>
      _keep((level: level.clamp(0.0, 1.0), muted: false));

  /// [by] louder, or quieter when negative.
  void change(double by) => choose(state.heard + by);

  /// Mutes, or gives the sound back.
  void toggleMute() {
    final silent = state.heard == 0;
    _keep((
      // Turned down to nothing, the sound comes back whole.
      level: silent && state.level == 0 ? 1 : state.level,
      muted: !silent,
    ));
  }

  void _keep(Sound sound) {
    state = sound;
    unawaited(ref.read(mediaPlayerProvider).setVolume(sound.heard));
  }
}

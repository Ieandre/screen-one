import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/player/state/sound_volume.dart';

import '../support/live.dart';

void main() {
  late FakePlayer player;
  late ProviderContainer container;

  setUp(() {
    player = FakePlayer();
    container = ProviderContainer.test(
      overrides: [mediaPlayerProvider.overrideWithValue(player)],
    );
  });

  Sound sound() => container.read(soundVolumeProvider);
  SoundVolume volume() => container.read(soundVolumeProvider.notifier);

  test('stays between nothing and the whole sound', () {
    volume().change(0.5);
    expect(sound(), (level: 1.0, muted: false));
    volume().choose(-1);
    expect(sound(), (level: 0.0, muted: false));
    expect(player.volumes, [1, 0]);
  });

  test('comes back as it was once muted', () {
    volume()
      ..choose(0.4)
      ..toggleMute();
    expect(sound().heard, 0);
    volume().toggleMute();
    expect(sound().heard, 0.4);
    expect(player.volumes, [0.4, 0, 0.4]);
  });

  test('turned down to nothing, comes back whole', () {
    volume()
      ..choose(0)
      ..toggleMute();
    expect(sound().heard, 1);
  });

  test('louder from the silence of a mute, starts from nothing', () {
    volume()
      ..toggleMute()
      ..change(0.05);
    expect(sound(), (level: 0.05, muted: false));
  });
}

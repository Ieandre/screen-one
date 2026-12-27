// The sound of the opening on the system it runs on: a machine without a
// sound output must open the app in silence, not stop it.
//
// From app/:
//   flutter test integration_test/opening_sound_test.dart -d windows

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:screen_one/device/data/opening_sound.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  test('the system answers for each cue', () async {
    // Not optional, as in the app: the channel must be there.
    const channel = MethodChannel('org.screenone.app/sound');
    await channel.invokeMethod<void>('release');

    final sound = DeviceOpeningSound();
    final heard = await sound.prepare();
    // Told in the log of the run: nothing listens to these machines.
    // ignore: avoid_print
    print('Sound output: $heard, latency: ${sound.latency.inMilliseconds} ms');
    for (final cue in OpeningCue.values) {
      await sound.play(cue);
      await Future<void>.delayed(const Duration(milliseconds: 700));
    }
    expect(sound.latency, lessThan(const Duration(seconds: 1)));
    await sound.release();
    await sound.release();
  });
}

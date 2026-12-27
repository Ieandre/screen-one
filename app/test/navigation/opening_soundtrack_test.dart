import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/navigation/opening_soundtrack.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/opening.dart';

void main() {
  Future<OpeningSoundtrack> ready(FakeOpeningSound sound) async {
    final soundtrack = OpeningSoundtrack(sound);
    addTearDown(soundtrack.stop);
    await soundtrack.prepare();
    return soundtrack;
  }

  Duration play(OpeningSoundtrack soundtrack, CurtainMove move) =>
      soundtrack.play(move, silent: false);

  testWidgets('plays the breath with the name, the hit with the logo, then '
      'lets the sound go', (tester) async {
    final sound = FakeOpeningSound();
    final soundtrack = await ready(sound);
    play(soundtrack, CurtainMove.name);
    await tester.pump(const Duration(milliseconds: 700));
    play(soundtrack, CurtainMove.lift);
    await tester.pump(const Duration(seconds: 3));
    expect(sound.asked, ['prepare', 'breath', 'hit']);
    await tester.pump(const Duration(seconds: 1));
    expect(sound.asked, ['prepare', 'breath', 'hit', 'release']);
  });

  testWidgets('holds the picture back for a sound that is late', (
    tester,
  ) async {
    final sound = FakeOpeningSound();
    final soundtrack = await ready(sound);
    // Sooner than the picture: nothing to wait for.
    sound.latency = const Duration(milliseconds: 10);
    expect(play(soundtrack, CurtainMove.name), Duration.zero);

    sound.latency = const Duration(milliseconds: 120);
    expect(
      play(soundtrack, CurtainMove.lift),
      const Duration(milliseconds: 80),
    );
    sound.latency = const Duration(milliseconds: 900);
    expect(play(soundtrack, CurtainMove.lift), OpeningSoundtrack.longestLead);
  });

  testWidgets('drops the hit when the first screen takes too long', (
    tester,
  ) async {
    final sound = FakeOpeningSound();
    final soundtrack = await ready(sound);
    play(soundtrack, CurtainMove.name);
    await tester.pump(OpeningSoundtrack.suspense);
    expect(play(soundtrack, CurtainMove.lift), Duration.zero);
    expect(sound.asked, ['prepare', 'breath', 'release']);
  });

  testWidgets('never plays the hit without the breath', (tester) async {
    final sound = FakeOpeningSound();
    final soundtrack = OpeningSoundtrack(sound);
    final preparing = soundtrack.prepare();
    // The name is out before the sound is there: the opening is silent.
    play(soundtrack, CurtainMove.name);
    await preparing;
    play(soundtrack, CurtainMove.lift);
    expect(sound.asked, ['prepare', 'release']);
  });

  testWidgets('stays silent when told, or without a sound output', (
    tester,
  ) async {
    final quiet = FakeOpeningSound();
    (await ready(quiet)).play(CurtainMove.name, silent: true);
    expect(quiet.asked, ['prepare', 'release']);

    final deaf = FakeOpeningSound(available: false);
    play(await ready(deaf), CurtainMove.name);
    expect(deaf.asked, ['prepare']);
  });

  testWidgets('serves one opening only', (tester) async {
    final sound = FakeOpeningSound();
    final soundtrack = await ready(sound);
    soundtrack.stop();
    await soundtrack.prepare();
    expect(sound.asked, ['prepare', 'release']);
  });
}

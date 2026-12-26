import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/player/state/subtitle_playhead.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/live.dart';

Duration _ms(int milliseconds) => Duration(milliseconds: milliseconds);

void main() {
  late FakePlayer player;
  late ManualClock clock;

  setUp(() {
    player = FakePlayer()..playsVideo(position: const Duration(seconds: 10));
    clock = ManualClock(DateTime(2026, 12, 26, 21));
  });

  /// The player says it is at [position].
  Future<void> says(WidgetTester tester, Duration position) async {
    player.emit(player.state.copyWith(position: position));
    await tester.pump();
  }

  SubtitlePlayhead follow() {
    final playhead = SubtitlePlayhead(player, clock);
    addTearDown(playhead.dispose);
    return playhead;
  }

  testWidgets('goes on between two words of the player', (tester) async {
    final playhead = follow();
    clock.advance(_ms(300));
    expect(playhead.position, _ms(10300));
    expect(playhead.until(_ms(11300)), _ms(1000));

    player.emit(player.state.copyWith(speed: 1.5));
    await tester.pump();
    await says(tester, _ms(20000));
    clock.advance(_ms(200));
    expect(playhead.position, _ms(20300));
    expect(playhead.until(_ms(21800)), _ms(1000));
  });

  testWidgets('leaves small gaps alone, and follows a jump', (tester) async {
    final playhead = follow();
    var moves = 0;
    playhead.moves.listen((_) => moves++);
    clock.advance(_ms(500));
    await says(tester, _ms(10440));
    expect(playhead.position, _ms(10500));
    // The place said last again, with something else.
    clock.advance(_ms(300));
    player.emit(player.state.copyWith(buffered: _ms(60000)));
    await tester.pump();
    expect(playhead.position, _ms(10800));
    expect(moves, 0);

    await says(tester, _ms(60000));
    expect(playhead.position, _ms(60000));
    expect(moves, 1);
  });

  testWidgets('stops with the video', (tester) async {
    final playhead = follow();
    await player.pause();
    player.emit(player.state.copyWith(playWhenReady: false));
    await tester.pump();
    clock.advance(_ms(5000));
    expect(playhead.position, _ms(10000));
    expect(playhead.until(_ms(11000)), isNull);
  });

  testWidgets('the lines come in time, without waiting for the player', (
    tester,
  ) async {
    final said = <List<String>>[];
    final lines = subtitlesInTime(
      SubtitleTimeline.of([SubtitleCue(_ms(11000), _ms(12000), 'Hello')]),
      follow(),
      delay: _ms(200),
    ).listen(said.add);
    addTearDown(lines.cancel);
    Future<void> wait(int milliseconds) async {
      clock.advance(_ms(milliseconds));
      await tester.pump(_ms(milliseconds));
    }

    await wait(1100);
    expect(said, [isEmpty]);
    await wait(100);
    expect(said.last, ['Hello']);
    await wait(1000);
    expect(said, hasLength(3));
    expect(said.last, isEmpty);
  });
}

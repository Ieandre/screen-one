import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';
import 'package:screen_one_player/src/exo/exo_events.dart';

void main() {
  group('failureOf', () {
    PlaybackFailure failure(int code, {int? status, bool stuck = false}) =>
        failureOf(code: code, name: 'CODE_$code', status: status, stuck: stuck);

    test('tells a refused stream from a missing one', () {
      expect(
        failure(2004, status: 403),
        const PlaybackFailure.refused(status: 403),
      );
      expect(
        failure(2004, status: 401),
        const PlaybackFailure.refused(status: 401),
      );
      expect(failure(2004), const PlaybackFailure.refused());
      expect(failure(2004, status: 404), const PlaybackFailure.notFound());
      expect(failure(2004, status: 410), const PlaybackFailure.notFound());
      expect(failure(2005), const PlaybackFailure.notFound());
    });

    test('blames the server when it does not answer', () {
      expect(
        failure(2004, status: 503),
        const PlaybackFailure.unreachable(detail: 'HTTP 503'),
      );
      for (final code in [2001, 2002, 1003]) {
        expect(
          failure(code),
          PlaybackFailure.unreachable(detail: 'CODE_$code'),
        );
      }
    });

    test('blames the stream when the device cannot read it', () {
      for (final code in [
        2003,
        3001,
        3003,
        4001,
        4003,
        4005,
        5001,
        5002,
        6001,
      ]) {
        expect(failure(code), PlaybackFailure.unplayable(detail: 'CODE_$code'));
      }
    });

    test('a stuck player was interrupted', () {
      expect(
        failure(1000, stuck: true),
        const PlaybackFailure.interrupted(detail: 'CODE_1000'),
      );
    });

    test('keeps the name of any other code', () {
      for (final code in [1000, 1001, 2000, 4006, 7000]) {
        expect(failure(code), PlaybackFailure.other('CODE_$code'));
      }
    });
  });

  test('an unknown message or phase is a fault of the module', () {
    const state = PlaybackState();

    expect(
      () => applyEvent(state, {'type': 'unknown'}, live: false),
      throwsFormatException,
    );
    expect(
      () => applyEvent(state, {
        'type': 'state',
        'state': 9,
        'playWhenReady': true,
      }, live: false),
      throwsFormatException,
    );
  });

  test('a stream started again without the tunnel keeps its phase', () {
    const playing = PlaybackState(
      phase: PlaybackPhase.ready,
      playWhenReady: true,
      hasPicture: true,
    );
    Map<Object?, Object?> phase(int state) => {
      'type': 'state',
      'state': state,
      'playWhenReady': true,
    };

    final resting = applyEvent(playing, phase(1), live: false);
    final again = applyEvent(resting, phase(2), live: false);

    expect(resting.phase, PlaybackPhase.ready);
    expect(again.phase, PlaybackPhase.buffering);
  });

  test('a failed stream stays failed until the next one', () {
    const failed = PlaybackState(
      phase: PlaybackPhase.failed,
      failure: PlaybackFailure.notFound(),
    );

    final after = applyEvent(failed, {
      'type': 'state',
      'state': 3,
      'playWhenReady': false,
    }, live: false);

    expect(after.phase, PlaybackPhase.failed);
    expect(after.playWhenReady, isFalse);
  });
}

import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/device/data/opening_sound.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('org.screenone.app/sound');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test(
    'hands the samples to the system, and keeps the latency it tells',
    () async {
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return switch (call.method) {
          'prepare' => 80,
          'play' => 45,
          _ => null,
        };
      });
      final sound = DeviceOpeningSound();

      expect(await sound.prepare(), isTrue);
      expect(sound.latency, const Duration(milliseconds: 80));
      await sound.play(OpeningCue.hit);
      expect(sound.latency, const Duration(milliseconds: 45));
      await sound.release();
      expect(sound.latency, const Duration(milliseconds: 45));

      expect(
        [for (final it in calls) it.method],
        ['prepare', 'play', 'release'],
      );
      expect(calls[1].arguments, 'hit');
      final samples = calls.first.arguments as Map<Object?, Object?>;
      expect(samples.keys, ['breath', 'hit']);
      for (final it in samples.values) {
        // Whole frames of two samples of 16 bits, and a sound, not silence.
        final bytes = it! as Uint8List;
        expect(bytes.length % 4, 0);
        expect(bytes.any((byte) => byte != 0), isTrue);
      }
    },
  );

  test('starts each recording [openingCueAttack] before it is heard', () async {
    final hit = samplesOf(await rootBundle.load(OpeningCue.hit.asset));
    final samples = Int16List.sublistView(hit);
    final loudest = samples
        .map((it) => it.abs())
        .reduce((a, b) => a > b ? a : b);
    final attack = samples.indexWhere((it) => it.abs() > loudest / 2) ~/ 2;
    expect(
      attack / 48,
      closeTo(openingCueAttack.inMilliseconds, 5),
      reason: 'in milliseconds',
    );
  });

  test('is silent when the system refuses, or has no sound', () async {
    final sound = DeviceOpeningSound();
    expect(await sound.prepare(), isFalse);

    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'refused'),
    );
    expect(await sound.prepare(), isFalse);
    await sound.play(OpeningCue.breath);
  });

  test('refuses a recording without samples', () {
    expect(() => samplesOf(ByteData(44)), throwsFormatException);
  });
}

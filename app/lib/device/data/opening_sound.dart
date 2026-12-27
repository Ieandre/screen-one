import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:logging/logging.dart';

final _log = Logger('OpeningSound');

/// The two parts of the sound of the opening. They are apart for the hit to
/// fall as the logo leaves, however long the first screen takes.
enum OpeningCue {
  /// The breath, as the name comes out.
  breath('assets/sounds/opening_breath.wav'),

  /// The hit, as the logo leaves for its place.
  hit('assets/sounds/opening_hit.wav');

  new(this.asset);

  /// Its recording: 16 bits, stereo, 48 kHz.
  final String asset;
}

/// How long after the start of its recording each [OpeningCue] is heard.
const Duration openingCueAttack = Duration(milliseconds: 20);

/// Plays the sound of the opening.
abstract interface class OpeningSound {
  /// Loads the sound and wakes the sound output up, which would otherwise
  /// be late for the first cue. Tells whether there is anything to play it.
  Future<bool> prepare();

  /// Plays [cue] now.
  Future<void> play(OpeningCue cue);

  /// How long the device takes to let a sound out, as last measured.
  Duration get latency;

  /// Lets the sound output go.
  Future<void> release();
}

/// The sound of the opening, through the system: `OpeningSound.kt` on
/// Android, `MainFlutterWindow.swift` on macOS, `opening_sound.cpp` on
/// Windows.
///
/// The app opens without its sound when the system refuses it.
final class DeviceOpeningSound implements OpeningSound {
  // Optional: the tests have no system behind the channel.
  static const _channel = OptionalMethodChannel('org.screenone.app/sound');

  @override
  Duration get latency => _latency;
  Duration _latency = Duration.zero;

  @override
  Future<bool> prepare() async {
    final samples = {
      for (final cue in OpeningCue.values)
        cue.name: samplesOf(await rootBundle.load(cue.asset)),
    };
    return await _measure(() => _channel.invokeMethod<int>('prepare', samples));
  }

  @override
  Future<void> play(OpeningCue cue) =>
      _measure(() => _channel.invokeMethod<int>('play', cue.name));

  @override
  Future<void> release() => _measure(() => _channel.invokeMethod('release'));

  /// Asks [call] of the system, which answers with its latency in
  /// milliseconds, or null without a sound output.
  Future<bool> _measure(Future<int?> Function() call) async {
    try {
      final latency = await call();
      if (latency != null) _latency = Duration(milliseconds: latency);
      return latency != null;
    } on PlatformException catch (error) {
      _log.warning('No sound for the opening: ${error.code}');
      return false;
    }
  }
}

/// The samples of [wav], without its headers.
Uint8List samplesOf(ByteData wav) {
  const riffHeader = 12;
  const chunkHeader = 8;
  var at = riffHeader;
  while (at + chunkHeader <= wav.lengthInBytes) {
    final size = wav.getUint32(at + 4, Endian.little);
    // « data », the chunk of the samples.
    if (wav.getUint32(at) == 0x64617461) {
      return Uint8List.sublistView(
        wav,
        at + chunkHeader,
        at + chunkHeader + size,
      );
    }
    at += chunkHeader + size;
  }
  throw const FormatException('A recording without samples.');
}

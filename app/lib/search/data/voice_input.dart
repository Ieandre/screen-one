import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/services.dart';
import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';

final _log = Logger('VoiceInput');

/// What is heard while the device listens.
@immutable
sealed class VoiceEvent {
  const new();
}

/// How loud the voice is.
final class VoiceLevel extends VoiceEvent {
  /// A [level] from 0, a silence, to 1.
  const new(this.level);

  /// From 0 to 1.
  final double level;
}

/// What the device understood.
final class VoiceWords extends VoiceEvent {
  /// All the [words] so far: they replace the ones told before.
  const new(this.words);

  /// The words, as the device writes them.
  final String words;
}

/// Has the system listen to the viewer, and write what they say: the app
/// only gets the words.
abstract interface class VoiceInput {
  /// Whether this device can listen for an app. The Fire TV keeps its
  /// microphone for Alexa.
  Future<bool> isAvailable();

  /// Listens to a search spoken in [language] (« fr »), until the viewer
  /// stops speaking: the last [VoiceWords] are then what they said; there
  /// are none when nothing was understood. Cancelled, it stops listening.
  ///
  /// The first time, the system asks the viewer to allow the microphone.
  /// The stream fails with a [VoiceFailure] when the device cannot listen.
  Stream<VoiceEvent> listen({required String language});
}

/// Through `MainActivity` (`VoiceSearch.kt`), on Android.
final class AndroidVoiceInput implements VoiceInput {
  /// The speech service of Android.
  const new();

  static const _methods = MethodChannel('org.screenone.app/voice');
  static const _events = EventChannel('org.screenone.app/voice/events');

  @override
  Future<bool> isAvailable() async =>
      await _methods.invokeMethod<bool>('available') ?? false;

  @override
  Stream<VoiceEvent> listen({required String language}) => _events
      .receiveBroadcastStream(language)
      .map<VoiceEvent>(
        (event) => event is String
            ? VoiceWords(event.trim())
            : VoiceLevel((event as num).toDouble()),
      )
      .handleError((Object error) {
        _log.warning('The system could not listen: $error');
        throw switch (error) {
          PlatformException(code: 'offline') => const VoiceFailure.offline(),
          PlatformException(code: 'refused') => const VoiceFailure.refused(),
          _ => const VoiceFailure.unavailable(),
        };
      });
}

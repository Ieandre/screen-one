import 'package:flutter/services.dart';
import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';

final _log = Logger('VoiceInput');

/// Has the system listen to the viewer, and write what they say: the app
/// never hears the voice.
abstract interface class VoiceInput {
  /// Whether this device can listen for an app. The Fire TV keeps its
  /// microphone for Alexa.
  Future<bool> isAvailable();

  /// What the viewer said, spoken in [language] (« fr »), while the system
  /// shows [prompt]; null when they said nothing, or nothing understood.
  ///
  /// Throws a [VoiceFailure] when the system could not listen.
  Future<String?> listen({required String language, required String prompt});
}

/// Through `MainActivity` (`VoiceSearch.kt`), on Android.
final class AndroidVoiceInput implements VoiceInput {
  /// The voice screen of Android.
  const new();

  static const _channel = MethodChannel('org.screenone.app/voice');

  @override
  Future<bool> isAvailable() async =>
      await _channel.invokeMethod<bool>('available') ?? false;

  @override
  Future<String?> listen({
    required String language,
    required String prompt,
  }) async {
    final String? heard;
    try {
      heard = await _channel.invokeMethod<String>('listen', {
        'language': language,
        'prompt': prompt,
      });
    } on PlatformException catch (error) {
      _log.warning('The system could not listen: $error');
      throw error.code == 'offline'
          ? const VoiceFailure.offline()
          : const VoiceFailure.unavailable();
    }
    return heard == null || heard.trim().isEmpty ? null : heard.trim();
  }
}

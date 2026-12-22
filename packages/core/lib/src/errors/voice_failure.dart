import 'package:freezed_annotation/freezed_annotation.dart';

part 'voice_failure.freezed.dart';

/// An expected failure of the search by voice: the search says it in plain
/// words, never as a code.
@freezed
sealed class VoiceFailure with _$VoiceFailure implements Exception {
  /// The system understands speech over the network, and could not reach it.
  const factory offline() = VoiceOffline;

  /// The system could not listen, or did not answer.
  const factory unavailable() = VoiceUnavailable;
}

import 'package:freezed_annotation/freezed_annotation.dart';

part 'playback_failure.freezed.dart';

/// An expected failure while playing a stream.
///
/// The player tells what went wrong with the stream. The app adds what it
/// knows, the network of the device and the account of the source, to choose
/// one of the "When it goes wrong" screens (DECISIONS.md, point 6).
///
/// None of them carries a URL, a credential or a server name. A `detail`
/// names the technical cause for the "Details" panel, never for the screen.
@freezed
sealed class PlaybackFailure with _$PlaybackFailure implements Exception {
  /// The server did not answer: no connection, or no reply in time.
  const factory unreachable({String? detail}) = StreamUnreachable;

  /// The server refused the stream: the subscription has ended, or another
  /// device holds the only connection allowed. [status] is the HTTP status.
  const factory refused({int? status}) = StreamRefused;

  /// The server says the stream does not exist, or no longer does.
  const factory notFound() = StreamNotFound;

  /// The device cannot play the stream: a format it does not read, or a
  /// codec it lacks.
  const factory unplayable({String? detail}) = StreamUnplayable;

  /// The stream stopped while playing: it ended although it is live, or no
  /// data came for too long.
  const factory interrupted({String? detail}) = StreamInterrupted;

  /// Anything else.
  const factory other(String detail) = PlaybackFailed;
}

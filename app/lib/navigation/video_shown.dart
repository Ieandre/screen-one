import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'video_shown.g.dart';

/// Whether a live channel or the player is on the whole screen: what would
/// stop the video waits.
@Riverpod(keepAlive: true)
class VideoShown extends _$VideoShown {
  @override
  bool build() => false;

  /// A video shows.
  void begin() => state = true;

  /// It no longer does.
  void end() => state = false;
}

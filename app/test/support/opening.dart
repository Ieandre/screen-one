import 'package:screen_one/device/data/opening_sound.dart';

/// The sound of the opening, for tests: it notes what it is asked.
final class FakeOpeningSound implements OpeningSound {
  /// A sound output, or none when not [available].
  new({this.available = true});

  /// Whether there is anything to play the sound.
  final bool available;

  /// What it was asked, in order.
  final List<String> asked = [];

  @override
  Duration latency = Duration.zero;

  @override
  Future<bool> prepare() async {
    asked.add('prepare');
    return available;
  }

  @override
  Future<void> play(OpeningCue cue) async => asked.add(cue.name);

  @override
  Future<void> release() async => asked.add('release');
}

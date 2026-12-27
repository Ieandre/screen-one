// Everything the CI checks on Windows, in one app: run one by one, each file
// builds and starts its own.
//
// From app/:
//   flutter test integration_test/windows_suite.dart -d windows

import 'package:flutter_test/flutter_test.dart';

import 'opening_sound_test.dart' as opening_sound;
import 'player_test.dart' as player;

void main() {
  group('opening sound', opening_sound.main);
  group('player', player.main);
}

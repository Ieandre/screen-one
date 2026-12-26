// Everything the CI checks on macOS, in one app: run one by one, each file
// builds and starts its own.
//
// From app/:
//   flutter test integration_test/macos_suite.dart -d macos

import 'package:flutter_test/flutter_test.dart';

import 'player_test.dart' as player;
import 'secure_storage_test.dart' as secure_storage;

void main() {
  group('secure storage', secure_storage.main);
  group('player', player.main);
}

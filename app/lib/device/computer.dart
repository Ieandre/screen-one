import 'package:flutter/foundation.dart';

/// Whether the app runs in a window of a computer, with a mouse and a
/// keyboard, rather than on a TV.
bool get onComputer => switch (defaultTargetPlatform) {
  TargetPlatform.windows ||
  TargetPlatform.macOS ||
  TargetPlatform.linux => true,
  _ => false,
};

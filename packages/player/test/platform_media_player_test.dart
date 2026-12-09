import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_player/screen_one_player.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The Android side of the player, which answers every call.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('org.screenone.player'),
        (_) async => null,
      );
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('plays with ExoPlayer on Android, under the app', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final player = platformMediaPlayer();

    expect(player, isA<ExoMediaPlayer>());
    expect(player.view(), isA<SizedBox>());
    await player.dispose();
  });

  test('has no player on other systems', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;

    expect(platformMediaPlayer, throwsUnsupportedError);
  });
}

import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// Every test of the package runs with the fonts of the app, and the
/// reference images are made and compared under Linux only, in the CI
/// (DECISIONS.md, point 9): the rendering of other systems differs.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _loadFonts();
  await AlchemistConfig.runWithConfig(
    config: AlchemistConfig(
      goldenTestTheme: GoldenTestTheme(
        backgroundColor: ScreenOneColors.background,
        borderColor: const Color(0x1FFFFFFF),
        nameTextStyle: ScreenOneText.label,
        padding: const EdgeInsets.all(32),
      ),
      platformGoldensConfig: PlatformGoldensConfig(
        platforms: {HostPlatform.linux},
      ),
      ciGoldensConfig: const CiGoldensConfig(enabled: false),
    ),
    run: testMain,
  );
}

/// The styles ask for the fonts of the package by their full name; in its
/// own tests, the package declares them without it.
Future<void> _loadFonts() async {
  for (final family in [
    ScreenOneFonts.text,
    ScreenOneFonts.titles,
    ScreenOneFonts.code,
  ]) {
    final loader = FontLoader('packages/screen_one_design_system/$family')
      ..addFont(rootBundle.load('fonts/$family.ttf'));
    await loader.load();
  }
}

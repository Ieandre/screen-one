import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screen_one/app.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

void main() {
  registerFontLicenses();
  runApp(const ProviderScope(child: ScreenOneApp()));
}

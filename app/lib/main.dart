import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screen_one/app.dart';
import 'package:screen_one/app_log.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The pictures decoded, kept in memory: 48 MB, within the 50 MB of the
/// budget (DECISIONS.md, point 9).
const int pictureMemory = 48 * 1024 * 1024;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  PaintingBinding.instance.imageCache.maximumSizeBytes = pictureMemory;
  registerFontLicenses();
  final services = ProviderContainer(observers: const [FailureLog()]);
  writeLog(services.read(redactorProvider));
  runApp(
    UncontrolledProviderScope(container: services, child: const ScreenOneApp()),
  );
}

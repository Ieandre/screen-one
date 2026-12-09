import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'app_services.g.dart';

/// The time, for the logic: never `DateTime.now()` itself.
@Riverpod(keepAlive: true)
Clock clock(Ref ref) => const SystemClock();

/// Hides addresses, credentials and server names from logs and errors. The
/// sources register what to hide in it.
@Riverpod(keepAlive: true)
Redactor redactor(Ref ref) => Redactor();

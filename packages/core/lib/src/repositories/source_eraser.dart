import 'package:screen_one_core/src/sources/xtream_source.dart';

/// Erases what the device stores for a source, once its subscription is
/// deleted: its catalog, its TV guide, its sorted channels and works, and
/// what was kept under it (Mes chaînes, Ma liste, progress, history).
abstract interface class SourceEraser {
  /// Erases everything stored for [source]. Nothing stored for another
  /// source changes.
  Future<void> erase(SourceId source);
}

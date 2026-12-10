import 'package:screen_one_core/src/sources/xtream_source.dart';

/// The notices the app gives now and then for each source, as « Votre
/// abonnement expire dans 5 jours » once a day (DECISIONS.md, point 6):
/// when each was last given, so that it does not come back too often.
abstract interface class NoticeRepository {
  /// When the notice named [notice] was last given for [source]; null
  /// when it never was.
  Future<DateTime?> givenAt(SourceId source, String notice);

  /// Notes that the notice named [notice] was given for [source] at [at].
  Future<void> given(SourceId source, String notice, {required DateTime at});
}

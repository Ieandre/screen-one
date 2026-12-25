import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// The wording of a source.
extension SourceWording on AppLocalizations {
  /// How [source] is reached, for the technical information.
  String sourceKindOf(Subscription? source) =>
      source is PlaylistSubscription ? liveTechPlaylist : liveTechXtream;
}

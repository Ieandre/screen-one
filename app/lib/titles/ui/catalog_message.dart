import 'package:flutter/widgets.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/subscriptions/state/catalog_import.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// What a page of titles says while the device has nothing of the [parts]
/// it shows: they are on their way, or did not come, as [import] tells.
/// Null when they are there, or when nothing is known.
Widget? catalogMessageOf(
  AppLocalizations text,
  ImportProgress? import,
  Set<ImportPart> parts,
) {
  if (import == null) return null;
  if (parts.any(import.awaits)) {
    return ShowcaseMessage(
      title: text.catalogComingTitle,
      text: text.catalogComing,
    );
  }
  if (parts.any(import.lacks)) {
    return ShowcaseMessage(
      title: text.catalogFailedTitle,
      text: text.catalogFailed,
    );
  }
  return null;
}

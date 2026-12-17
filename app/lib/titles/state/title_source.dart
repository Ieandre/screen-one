import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/settings/state/app_language.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one/settings/state/device_region.dart';
import 'package:screen_one/subscriptions/state/active_subscription.dart';
import 'package:screen_one/titles/state/title_logic.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'title_source.g.dart';

/// The source whose movies and series are shown: the subscription in use.
/// Null before one is added; read again after each import.
@Riverpod(keepAlive: true)
Future<XtreamSource?> titleSource(Ref ref) {
  ref.watch(catalogRevisionProvider);
  return ref.watch(activeXtreamSourceProvider.future);
}

/// The language of the interface, as the app speaks it: the one chosen, or
/// the device's own when the app speaks it.
@Riverpod(keepAlive: true)
Locale interfaceLocale(Ref ref) {
  final chosen = ref.watch(appLanguageProvider);
  if (chosen != null) return chosen;
  return basicLocaleListResolution(
    WidgetsBinding.instance.platformDispatcher.locales,
    AppLocalizations.supportedLocales,
  );
}

/// The languages offered for the sound and the subtitles (ISO 639-1):
/// those of the interface, then the main ones of the providers' lists.
const trackLanguages = [
  'fr',
  'en',
  'de',
  'es',
  'it',
  'pt',
  'nl',
  'ar',
  'tr',
  'pl',
  'el',
  'sv',
  'da',
  'no',
];

/// The language of the interface (ISO 639-1): the texts and pictures of
/// the metadata source are in it.
@Riverpod(keepAlive: true)
String titleLanguage(Ref ref) =>
    ref.watch(interfaceLocaleProvider).languageCode;

/// The language of the viewer (ISO 639-1), whose tracks are chosen first:
/// the device's own when the interface cannot speak it but the sound and
/// the subtitles can (Spanish on a device in Spanish), else the language
/// of the interface.
@Riverpod(keepAlive: true)
String viewerLanguage(Ref ref) {
  final device = ref.watch(deviceRegionProvider).language;
  final spoken = AppLocalizations.supportedLocales.any(
    (locale) => locale.languageCode == device,
  );
  return trackLanguages.contains(device) && !spoken
      ? device
      : ref.watch(titleLanguageProvider);
}

/// The language whose movies and series are shown, and whose versions are
/// recommended (ISO 639-1): the language of the sound chosen in the
/// settings, else the one of the viewer (DECISIONS.md, point 8, « Au-delà
/// de la France »).
@Riverpod(keepAlive: true)
String preferredLanguage(Ref ref) {
  final sound = ref.watch(
    appSettingsProvider.select((settings) => settings.value?.audioLanguage),
  );
  return sound == null || sound == originalAudio
      ? ref.watch(viewerLanguageProvider)
      : sound;
}

/// How the version of a title is recommended: in the preferred language
/// (`preferredLanguage`); in its original language, when chosen; 4K after
/// the others, when the quality is capped.
typedef VersionChoice = ({String language, bool original, bool avoided4k});

/// How the version of a title is recommended (see `recommendedVersion`).
@riverpod
VersionChoice versionChoice(Ref ref) {
  final settings = ref.watch(appSettingsProvider).value;
  return (
    language: ref.watch(preferredLanguageProvider),
    original: settings?.audioLanguage == originalAudio,
    avoided4k: (settings?.quality ?? QualityCap.best) != QualityCap.best,
  );
}

/// The index, in [versions] (best first), of the version recommended as
/// [how] says.
int recommendedAs(List<WorkVersion> versions, VersionChoice how) =>
    recommendedVersion(
      versions,
      how.language,
      original: how.original,
      avoided4k: how.avoided4k,
    );

/// The version of [versions] (best first, not empty) shown and played: the
/// one [chosen] by the user (its provider identifier), else the one
/// recommended as [how] says.
WorkVersion shownVersion(
  List<WorkVersion> versions,
  int? chosen,
  VersionChoice how,
) {
  for (final version in versions) {
    if (version.id == chosen) return version;
  }
  return versions[recommendedAs(versions, how)];
}

/// The language of the texts and pictures asked of the metadata source:
/// the one of the interface, with the country of the device when it speaks
/// it, for the certifications.
@Riverpod(keepAlive: true)
MetadataLanguage metadataLanguage(Ref ref) {
  final language = ref.watch(titleLanguageProvider);
  final device = WidgetsBinding.instance.platformDispatcher.locale;
  final country = device.languageCode == language ? device.countryCode : null;
  return MetadataLanguage(
    language: language,
    country: country ?? _countries[language] ?? language.toUpperCase(),
  );
}

/// The country of a language, when the device does not say it.
const _countries = {'fr': 'FR', 'en': 'US'};

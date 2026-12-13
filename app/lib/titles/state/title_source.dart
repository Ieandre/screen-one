import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/settings/state/app_language.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'title_source.g.dart';

/// The source whose movies and series are shown: the subscription kept.
/// Null before one is added; read again after each import.
@Riverpod(keepAlive: true)
Future<XtreamSource?> titleSource(Ref ref) async {
  ref.watch(catalogRevisionProvider);
  final kept = await ref.watch(subscriptionVaultProvider).read();
  return kept.whereType<XtreamSubscription>().firstOrNull?.source;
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

/// The language whose versions are shown, and whose tracks are chosen
/// first: the one of the interface (ISO 639-1).
@Riverpod(keepAlive: true)
String titleLanguage(Ref ref) =>
    ref.watch(interfaceLocaleProvider).languageCode;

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

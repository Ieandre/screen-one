import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/settings/state/app_settings.dart';

part 'app_language.g.dart';

/// The language of the app: the device's own, until one is chosen, in
/// « Bienvenue » or in the settings. The device keeps it.
@Riverpod(keepAlive: true)
class AppLanguage extends _$AppLanguage {
  @override
  Locale? build() {
    final code = ref.watch(
      appSettingsProvider.select((settings) => settings.value?.language),
    );
    return AppLocalizations.supportedLocales
        .where((it) => it.languageCode == code)
        .firstOrNull;
  }

  /// Speaks the language of the app that comes after [current]: the button
  /// of « Bienvenue » goes through them in turn.
  void next(Locale current) {
    const languages = AppLocalizations.supportedLocales;
    final index = languages.indexWhere(
      (it) => it.languageCode == current.languageCode,
    );
    choose(languages[(index + 1) % languages.length]);
  }

  /// Speaks [language], and keeps it.
  void choose(Locale language) {
    state = language;
    unawaited(
      ref
          .read(appSettingsProvider.notifier)
          .change(
            (settings) => settings.copyWith(language: language.languageCode),
          ),
    );
  }
}

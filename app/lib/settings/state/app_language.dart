import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/l10n/app_localizations.dart';

part 'app_language.g.dart';

/// The language of the app: the device's own, until one is chosen.
@Riverpod(keepAlive: true)
class AppLanguage extends _$AppLanguage {
  @override
  Locale? build() => null;

  /// Speaks the language of the app that comes after [current]: the button
  /// of « Bienvenue » goes through them in turn.
  void next(Locale current) {
    const languages = AppLocalizations.supportedLocales;
    final index = languages.indexWhere(
      (it) => it.languageCode == current.languageCode,
    );
    state = languages[(index + 1) % languages.length];
  }
}

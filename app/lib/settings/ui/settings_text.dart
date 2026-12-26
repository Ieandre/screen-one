import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// The choices of « Langue de l'audio », in order: French, the original
/// version, then the other languages (`trackLanguages`).
final List<String> audioChoices = [
  trackLanguages.first,
  originalAudio,
  ...trackLanguages.skip(1),
];

/// The texts of the settings.
extension SettingsText on AppLocalizations {
  /// The name of the language [code], or « Version originale ».
  String soundName(String code) => code == originalAudio
      ? settingsAudioOriginal
      : settingsLanguageName(code);

  /// What a notification says of [failure], in a line.
  String updateFailureOf(UpdateFailure failure) => switch (failure) {
    UpdateUnreachable() => updateUnreachable,
    UpdateDamaged() => updateDamaged,
    UpdateNoRoom() => updateNoRoom,
    UpdateRefused() => updateRefused,
    UpdateUnofficial() => updateUnofficial,
  };

  /// What the panel of a newer version says of [failure], and what to do;
  /// [code] is the Downloader code.
  String updateFailureTextOf(UpdateFailure failure, {required String code}) =>
      switch (failure) {
        UpdateUnreachable() => updateUnreachableText,
        UpdateDamaged() => updateDamagedText,
        UpdateNoRoom() => updateNoRoomText,
        UpdateRefused() => updateRefusedText(code),
        UpdateUnofficial() => updateUnofficialText,
      };

  /// What « Mise à jour automatique » says of [update].
  String updateName(CatalogUpdate update) => switch (update) {
    CatalogUpdate.nightly => settingsUpdateNightly,
    CatalogUpdate.everyLaunch => settingsUpdateEveryLaunch,
    CatalogUpdate.onDemand => settingsUpdateOnDemand,
  };

  /// What « Sous-titres » says of [mode], for subtitles in [language].
  String subtitlesName(SubtitlesMode mode, String language) => switch (mode) {
    SubtitlesMode.never => settingsSubtitlesNever,
    SubtitlesMode.foreignAudio => settingsSubtitlesForeign(language),
    SubtitlesMode.always => settingsSubtitlesAlways,
  };

  /// What « Taille des sous-titres » says of [size].
  String sizeName(SubtitlesSize size) => switch (size) {
    SubtitlesSize.small => settingsSizeSmall,
    SubtitlesSize.medium => settingsSizeMedium,
    SubtitlesSize.large => settingsSizeLarge,
  };

  /// What « Qualité » says of [cap].
  String qualityName(QualityCap cap) => switch (cap) {
    QualityCap.best => settingsQualityBest,
    QualityCap.hd => settingsQualityHd,
    QualityCap.sd => settingsQualitySd,
  };

  /// What « Écran de fin d'épisode » says of [ending].
  String endingName(EndingScreen ending) => switch (ending) {
    EndingScreen.oneMinute => settingsEndingOneMinute,
    EndingScreen.oneMinuteForty => settingsEndingOneForty,
    EndingScreen.twoMinutesThirty => settingsEndingTwoThirty,
    EndingScreen.off => settingsEndingOff,
  };

  /// What « Intro et résumé » says of [mode].
  String skipName(SkipMode mode) => switch (mode) {
    SkipMode.button => settingsSkipButton,
    SkipMode.automatic => settingsSkipAutomatic,
    SkipMode.off => settingsSkipOff,
  };

  /// What « Sens du zapping » says of [direction].
  String zapName(ZapDirection direction) => switch (direction) {
    ZapDirection.upIsHigher => settingsZapHigher,
    ZapDirection.upIsLower => settingsZapLower,
  };

  /// What « Ouvrir Screen One sur » says of [screen].
  String openName(OpeningScreen screen) => switch (screen) {
    OpeningScreen.home => settingsOpenHome,
    OpeningScreen.lastChannel => settingsOpenLastChannel,
  };

  /// What « Réserve avant lecture » says of [reserve], on its row.
  String reserveName(PlaybackReserve reserve) => switch (reserve) {
    PlaybackReserve.short => settingsReserveShort,
    PlaybackReserve.normal => settingsReserveNormal,
    PlaybackReserve.long => settingsReserveLong,
  };

  /// [reserve], as it is chosen in its panel.
  String reserveChoice(PlaybackReserve reserve) => switch (reserve) {
    PlaybackReserve.short => settingsReserveShortChoice,
    PlaybackReserve.normal => settingsReserveNormal,
    PlaybackReserve.long => settingsReserveLongChoice,
  };

  /// [bytes], in megabytes; « Vide » for none when [empty] is given.
  String sizeOf(int bytes, {String? empty}) => bytes == 0 && empty != null
      ? empty
      : settingsMegabytes((bytes / (1024 * 1024)).ceil());

  /// When the list was last imported, seen at [now]: « Mis à jour il y a
  /// 2 h »; « Pas encore importé » before.
  String updatedOf(DateTime? at, DateTime now) {
    if (at == null) return settingsNeverUpdated;
    final since = now.difference(at);
    if (since.inMinutes < 1) return settingsUpdatedNow;
    if (since.inHours < 1) return settingsUpdatedMinutes(since.inMinutes);
    if (since.inDays < 1) return settingsUpdatedHours(since.inHours);
    return settingsUpdatedDays(since.inDays);
  }
}

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:screen_one_core/src/sources/xtream_source.dart';

part 'device_settings.freezed.dart';

/// When subtitles show, unless the viewer chooses otherwise in the player
/// (Paramètres › Lecture).
enum SubtitlesMode {
  /// Never: only the forced ones, which tell the lines in a foreign
  /// language within a dubbed film.
  never,

  /// When the sound is not in the language of the subtitles.
  foreignAudio,

  /// Always, whatever the sound.
  always,
}

/// How large subtitles are drawn.
enum SubtitlesSize {
  /// Smaller than usual.
  small,

  /// The usual size.
  medium,

  /// Larger than usual, to read from far.
  large,
}

/// The best picture the app chooses, among the versions of a channel or a
/// film, and among the renditions of a stream.
enum QualityCap {
  /// The best the device can play.
  best,

  /// HD at most: no 4K.
  hd,

  /// Standard definition at most, for a slow connection.
  sd,
}

/// When the end of an episode shows, with the next one, unless the segments
/// of the episode tell where its credits start (DECISIONS.md, point 6).
enum EndingScreen {
  /// One minute before the end.
  oneMinute(Duration(minutes: 1)),

  /// 1 min 40 before the end: the usual.
  oneMinuteForty(Duration(seconds: 100)),

  /// 2 min 30 before the end, for long credits.
  twoMinutesThirty(Duration(seconds: 150)),

  /// Never: the episode plays to its end.
  off(null);

  new(this.lead);

  /// How long before the end it shows; null when it never does.
  final Duration? lead;
}

/// What the player does of the recap and the intro of an episode.
enum SkipMode {
  /// A button skips them.
  button,

  /// They are skipped on their own.
  automatic,

  /// Nothing: where they are is not even asked.
  off,
}

/// Which way ↑ zaps, on a live channel.
enum ZapDirection {
  /// ↑ goes to the next number, as on the remote of a TV.
  upIsHigher,

  /// ↑ goes to the number before.
  upIsLower,
}

/// The screen the app opens on, once a subscription is kept.
enum OpeningScreen {
  /// Home.
  home,

  /// The live channel last watched, on the whole screen.
  lastChannel,
}

/// How much of a stream the player receives before it starts to play.
enum PlaybackReserve {
  /// Little: the stream starts sooner.
  short,

  /// The usual reserve.
  normal,

  /// Much: for an unsteady connection, which would stop the picture.
  long,
}

/// When the catalog of a subscription is imported again, on its own.
enum CatalogUpdate {
  /// Each night, at 4 a.m., or at the next opening of the app after it.
  nightly,

  /// At each launch of the app.
  everyLaunch,

  /// Only when asked: « Mettre à jour maintenant ».
  onDemand,
}

/// The value of [DeviceSettings.audioLanguage] that keeps the sound the
/// stream plays first: its original version.
const String originalAudio = 'original';

/// Where the setup of a subscription stands, for the app to go on from
/// there when it was closed before the end.
enum SetupStep {
  /// The import is followed, and the profiles are made.
  profiles,

  /// « Dernière étape », and what the sorting did.
  sorting,

  /// The countries to show.
  countries,

  /// « Mes chaînes ».
  channels,

  /// Left for later, as the channels did not come: it goes on once they
  /// are there.
  later,
}

/// The settings of the device (Paramètres), with their defaults
/// (DECISIONS.md, point 6, « Maquette des paramètres »).
///
/// They belong to the device, not to a profile. Each is stored under a
/// stable key, with when it was last changed (DECISIONS.md, point 7): see
/// [DeviceSettingsEntries.entries] and [DeviceSettings.fromEntries].
@freezed
abstract class DeviceSettings with _$DeviceSettings {
  /// Settings, each with its default unless given.
  const factory({
    /// The language of the interface, as an ISO 639-1 code; null for the
    /// device's own, when the app speaks it.
    String? language,

    /// The language the sound is chosen in, as an ISO 639-1 code, or
    /// [originalAudio]; null for the language of the interface.
    String? audioLanguage,

    /// When subtitles show.
    @Default(SubtitlesMode.foreignAudio) SubtitlesMode subtitles,

    /// The language of the subtitles, as an ISO 639-1 code; null for the
    /// language of the interface.
    String? subtitlesLanguage,

    /// How large the subtitles are drawn.
    @Default(SubtitlesSize.medium) SubtitlesSize subtitlesSize,

    /// The best picture chosen.
    @Default(QualityCap.best) QualityCap quality,

    /// Whether the next episode starts on its own.
    @Default(true) bool autoNextEpisode,

    /// When the end of an episode shows.
    @Default(EndingScreen.oneMinuteForty) EndingScreen ending,

    /// What happens to the recap and the intro of an episode.
    @Default(SkipMode.button) SkipMode skipping,

    /// Whether the screen switches to the frame rate of the film
    /// (DECISIONS.md, point 8).
    @Default(true) bool frameRateMatching,

    /// Which way ↑ zaps.
    @Default(ZapDirection.upIsHigher) ZapDirection zapping,

    /// The screen the app opens on.
    @Default(OpeningScreen.home) OpeningScreen openOn,

    /// Whether the opening of the app is heard.
    @Default(true) bool openingSound,

    /// Whether the chip of the device decodes the picture.
    @Default(true) bool hardwareDecoding,

    /// How much of a stream is received before it plays.
    @Default(PlaybackReserve.normal) PlaybackReserve reserve,

    /// The subscription in use; null for the first one kept.
    SourceId? activeSource,

    /// When the catalog of each subscription is imported again; nightly for
    /// one not listed.
    @Default(<SourceId, CatalogUpdate>{}) Map<SourceId, CatalogUpdate> updates,

    /// Where the setup of each subscription stands; one not listed is set
    /// up.
    @Default(<SourceId, SetupStep>{}) Map<SourceId, SetupStep> setups,

    /// Whether the first launch offered an account: it does so once.
    @Default(false) bool accountOffered,

    /// Whether the account closed on this device, its password changed
    /// elsewhere: the next opening says so.
    @Default(false) bool accountClosed,
  }) = _DeviceSettings;

  /// The settings stored as [entries]: a setting missing, or that cannot
  /// be read, keeps its default.
  factory fromEntries(Map<String, String> entries) {
    T? named<T extends Enum>(List<T> values, String key) =>
        values.asNameMap()[entries[key]];
    bool? flag(String key) => switch (entries[key]) {
      'true' => true,
      'false' => false,
      _ => null,
    };
    String? text(String key) => switch (entries[key]) {
      final value? when value.isNotEmpty => value,
      _ => null,
    };
    const defaults = DeviceSettings();
    return DeviceSettings(
      language: text(SettingKeys.language),
      audioLanguage: text(SettingKeys.audioLanguage),
      subtitles:
          named(SubtitlesMode.values, SettingKeys.subtitles) ??
          defaults.subtitles,
      subtitlesLanguage: text(SettingKeys.subtitlesLanguage),
      subtitlesSize:
          named(SubtitlesSize.values, SettingKeys.subtitlesSize) ??
          defaults.subtitlesSize,
      quality:
          named(QualityCap.values, SettingKeys.quality) ?? defaults.quality,
      autoNextEpisode:
          flag(SettingKeys.autoNextEpisode) ?? defaults.autoNextEpisode,
      ending: named(EndingScreen.values, SettingKeys.ending) ?? defaults.ending,
      skipping:
          named(SkipMode.values, SettingKeys.skipping) ?? defaults.skipping,
      frameRateMatching:
          flag(SettingKeys.frameRateMatching) ?? defaults.frameRateMatching,
      zapping:
          named(ZapDirection.values, SettingKeys.zapping) ?? defaults.zapping,
      openOn:
          named(OpeningScreen.values, SettingKeys.openOn) ?? defaults.openOn,
      openingSound: flag(SettingKeys.openingSound) ?? defaults.openingSound,
      hardwareDecoding:
          flag(SettingKeys.hardwareDecoding) ?? defaults.hardwareDecoding,
      reserve:
          named(PlaybackReserve.values, SettingKeys.reserve) ??
          defaults.reserve,
      activeSource: switch (text(SettingKeys.activeSource)) {
        final id? => SourceId(id),
        null => null,
      },
      updates: {
        for (final MapEntry(:key, :value) in entries.entries)
          ?SettingKeys.updateSource(key): ?CatalogUpdate.values
              .asNameMap()[value],
      },
      setups: {
        for (final MapEntry(:key, :value) in entries.entries)
          ?SettingKeys.setupSource(key): ?SetupStep.values.asNameMap()[value],
      },
      accountOffered:
          flag(SettingKeys.accountOffered) ?? defaults.accountOffered,
      accountClosed: flag(SettingKeys.accountClosed) ?? defaults.accountClosed,
    );
  }
}

/// The stable keys the settings are stored under: never rename one.
abstract final class SettingKeys {
  /// [DeviceSettings.language].
  static const language = 'interface.language';

  /// [DeviceSettings.audioLanguage].
  static const audioLanguage = 'playback.audio-language';

  /// [DeviceSettings.subtitles].
  static const subtitles = 'playback.subtitles';

  /// [DeviceSettings.subtitlesLanguage].
  static const subtitlesLanguage = 'playback.subtitles-language';

  /// [DeviceSettings.subtitlesSize].
  static const subtitlesSize = 'playback.subtitles-size';

  /// [DeviceSettings.quality].
  static const quality = 'playback.quality';

  /// [DeviceSettings.autoNextEpisode].
  static const autoNextEpisode = 'playback.auto-next-episode';

  /// [DeviceSettings.ending].
  static const ending = 'playback.ending';

  /// [DeviceSettings.skipping].
  static const skipping = 'playback.skipping';

  /// [DeviceSettings.frameRateMatching].
  static const frameRateMatching = 'playback.frame-rate-matching';

  /// [DeviceSettings.zapping].
  static const zapping = 'live.zapping';

  /// [DeviceSettings.openOn].
  static const openOn = 'interface.open-on';

  /// [DeviceSettings.openingSound].
  static const openingSound = 'interface.opening-sound';

  /// [DeviceSettings.hardwareDecoding].
  static const hardwareDecoding = 'advanced.hardware-decoding';

  /// [DeviceSettings.reserve].
  static const reserve = 'advanced.reserve';

  /// [DeviceSettings.activeSource].
  static const activeSource = 'subscriptions.active';

  /// [DeviceSettings.accountOffered].
  static const accountOffered = 'account.offered';

  /// [DeviceSettings.accountClosed].
  static const accountClosed = 'account.closed';

  static const _sourcePrefix = 'subscription.';
  static const _updateSuffix = '.update';
  static const _setupSuffix = '.setup';

  /// The key of when the catalog of [source] is imported again.
  static String update(SourceId source) =>
      '$_sourcePrefix${source.value}$_updateSuffix';

  /// The source whose update [key] tells, if it is the key of one.
  static SourceId? updateSource(String key) => _sourceOf(key, _updateSuffix);

  /// The key of where the setup of [source] stands.
  static String setup(SourceId source) =>
      '$_sourcePrefix${source.value}$_setupSuffix';

  /// The source whose setup [key] tells, if it is the key of one.
  static SourceId? setupSource(String key) => _sourceOf(key, _setupSuffix);

  static SourceId? _sourceOf(String key, String suffix) {
    if (!key.startsWith(_sourcePrefix) || !key.endsWith(suffix)) return null;
    // The two may overlap, in a key that names no source.
    final end = key.length - suffix.length;
    return end <= _sourcePrefix.length
        ? null
        : SourceId(key.substring(_sourcePrefix.length, end));
  }
}

/// The settings, as the device stores them.
extension DeviceSettingsEntries on DeviceSettings {
  /// When the catalog of [source] is imported again.
  CatalogUpdate updateOf(SourceId source) =>
      updates[source] ?? CatalogUpdate.nightly;

  /// Each setting that has a value, under its key: enumerations by name,
  /// switches as `true` or `false`.
  Map<String, String> get entries => {
    SettingKeys.language: ?language,
    SettingKeys.audioLanguage: ?audioLanguage,
    SettingKeys.subtitles: subtitles.name,
    SettingKeys.subtitlesLanguage: ?subtitlesLanguage,
    SettingKeys.subtitlesSize: subtitlesSize.name,
    SettingKeys.quality: quality.name,
    SettingKeys.autoNextEpisode: '$autoNextEpisode',
    SettingKeys.ending: ending.name,
    SettingKeys.skipping: skipping.name,
    SettingKeys.frameRateMatching: '$frameRateMatching',
    SettingKeys.zapping: zapping.name,
    SettingKeys.openOn: openOn.name,
    SettingKeys.openingSound: '$openingSound',
    SettingKeys.hardwareDecoding: '$hardwareDecoding',
    SettingKeys.reserve: reserve.name,
    SettingKeys.activeSource: ?activeSource?.value,
    SettingKeys.accountOffered: '$accountOffered',
    SettingKeys.accountClosed: '$accountClosed',
    for (final MapEntry(:key, :value) in updates.entries)
      SettingKeys.update(key): value.name,
    for (final MapEntry(:key, :value) in setups.entries)
      SettingKeys.setup(key): value.name,
  };

  /// What changes from these settings to [next], by key: the new value, or
  /// null for a setting that no longer has one.
  Map<String, String?> changesTo(DeviceSettings next) {
    final before = entries;
    final after = next.entries;
    return {
      for (final MapEntry(:key, :value) in after.entries)
        if (before[key] != value) key: value,
      for (final key in before.keys)
        if (!after.containsKey(key)) key: null,
    };
  }
}

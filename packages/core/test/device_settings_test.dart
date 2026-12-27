import 'package:screen_one_core/screen_one_core.dart';
import 'package:test/test.dart';

const _source = SourceId('source-1');
const _other = SourceId('source-2');

void main() {
  group('DeviceSettings', () {
    test('has the defaults of the mock-up', () {
      const settings = DeviceSettings();

      expect(settings.language, isNull);
      expect(settings.audioLanguage, isNull);
      expect(settings.subtitles, SubtitlesMode.foreignAudio);
      expect(settings.subtitlesLanguage, isNull);
      expect(settings.subtitlesSize, SubtitlesSize.medium);
      expect(settings.quality, QualityCap.best);
      expect(settings.autoNextEpisode, isTrue);
      expect(settings.ending, EndingScreen.oneMinuteForty);
      expect(settings.skipping, SkipMode.button);
      expect(settings.frameRateMatching, isTrue);
      expect(settings.zapping, ZapDirection.upIsHigher);
      expect(settings.openOn, OpeningScreen.home);
      expect(settings.openingSound, isTrue);
      expect(settings.hardwareDecoding, isTrue);
      expect(settings.reserve, PlaybackReserve.normal);
      expect(settings.activeSource, isNull);
      expect(settings.updateOf(_source), CatalogUpdate.nightly);
    });

    test('tells how long before the end each ending shows', () {
      expect(EndingScreen.oneMinute.lead, const Duration(minutes: 1));
      expect(EndingScreen.oneMinuteForty.lead, const Duration(seconds: 100));
      expect(EndingScreen.twoMinutesThirty.lead, const Duration(seconds: 150));
      expect(EndingScreen.off.lead, isNull);
    });

    test('are read back from what they store', () {
      const settings = DeviceSettings(
        language: 'en',
        audioLanguage: originalAudio,
        subtitles: SubtitlesMode.always,
        subtitlesLanguage: 'fr',
        subtitlesSize: SubtitlesSize.large,
        quality: QualityCap.hd,
        autoNextEpisode: false,
        ending: EndingScreen.off,
        skipping: SkipMode.automatic,
        frameRateMatching: false,
        zapping: ZapDirection.upIsLower,
        openOn: OpeningScreen.lastChannel,
        openingSound: false,
        hardwareDecoding: false,
        reserve: PlaybackReserve.long,
        activeSource: _source,
        updates: {_source: CatalogUpdate.onDemand},
        setups: {_other: SetupStep.countries},
        accountOffered: true,
        accountClosed: true,
      );

      expect(DeviceSettings.fromEntries(settings.entries), settings);
      expect(settings.updateOf(_source), CatalogUpdate.onDemand);
      expect(settings.updateOf(_other), CatalogUpdate.nightly);
    });

    test('are stored under stable keys', () {
      const settings = DeviceSettings(
        language: 'fr',
        activeSource: _source,
        updates: {_source: CatalogUpdate.everyLaunch},
        setups: {_source: SetupStep.sorting},
      );

      expect(settings.entries, {
        'interface.language': 'fr',
        'playback.subtitles': 'foreignAudio',
        'playback.subtitles-size': 'medium',
        'playback.quality': 'best',
        'playback.auto-next-episode': 'true',
        'playback.ending': 'oneMinuteForty',
        'playback.skipping': 'button',
        'playback.frame-rate-matching': 'true',
        'live.zapping': 'upIsHigher',
        'interface.open-on': 'home',
        'interface.opening-sound': 'true',
        'advanced.hardware-decoding': 'true',
        'advanced.reserve': 'normal',
        'subscriptions.active': 'source-1',
        'account.offered': 'false',
        'account.closed': 'false',
        'subscription.source-1.update': 'everyLaunch',
        'subscription.source-1.setup': 'sorting',
      });
    });

    test('keep their defaults for what cannot be read', () {
      final settings = DeviceSettings.fromEntries({
        'interface.language': '',
        'playback.subtitles': 'sometimes',
        'playback.auto-next-episode': 'maybe',
        'playback.ending': '',
        'subscriptions.active': '',
        'subscription.source-1.update': 'hourly',
        'subscription.source-1.setup': 'almost',
        'subscription..update': 'nightly',
        'subscription.source-2': 'onDemand',
        'something.else': 'value',
      });

      expect(settings, const DeviceSettings());
    });

    test('tell what changes from one to the other', () {
      const before = DeviceSettings(
        language: 'fr',
        updates: {_source: CatalogUpdate.onDemand},
      );
      const after = DeviceSettings(
        quality: QualityCap.sd,
        activeSource: _other,
      );

      expect(before.changesTo(after), {
        'interface.language': null,
        'playback.quality': 'sd',
        'subscriptions.active': 'source-2',
        'subscription.source-1.update': null,
      });
      expect(before.changesTo(before), isEmpty);
    });
  });

  group('SettingKeys', () {
    test('tell the source of the key of its update', () {
      expect(SettingKeys.update(_source), 'subscription.source-1.update');
      expect(SettingKeys.updateSource('subscription.source-1.update'), _source);
      expect(SettingKeys.updateSource('playback.quality'), isNull);
      expect(SettingKeys.updateSource('subscription.source-1'), isNull);
      expect(SettingKeys.updateSource('subscription..update'), isNull);
      expect(SettingKeys.updateSource('subscription.update'), isNull);
      expect(SettingKeys.updateSource('subscription.source-1.setup'), isNull);
    });

    test('tell the source of the key of its setup', () {
      expect(SettingKeys.setup(_source), 'subscription.source-1.setup');
      expect(SettingKeys.setupSource('subscription.source-1.setup'), _source);
      expect(SettingKeys.setupSource('subscription.source-1.update'), isNull);
    });
  });
}

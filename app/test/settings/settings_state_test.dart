import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_launch/data/entry_reading.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/settings/data/app_version.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one/settings/state/opening_channel.dart';
import 'package:screen_one/settings/state/own_api_key.dart';
import 'package:screen_one/settings/state/playback_settings.dart';
import 'package:screen_one/settings/state/subscription_admin.dart';
import 'package:screen_one/settings/ui/licenses_page.dart';
import 'package:screen_one/settings/ui/settings_entry_page.dart';
import 'package:screen_one/settings/ui/settings_text.dart';
import 'package:screen_one/settings/ui/subtitle_size.dart';
import 'package:screen_one/subscriptions/state/active_subscription.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';
import 'package:screen_one_player/screen_one_player.dart';

import '../support/importing.dart';
import '../support/kept.dart';
import '../support/live.dart';
import '../support/settings.dart';

/// A second subscription, invented for the tests.
final Subscription _other = Subscription.xtream(
  XtreamSource(
    id: const SourceId('other'),
    servers: [Uri.parse('http://other.example.net')],
    username: 'bob',
    password: 'pa55',
  ),
  modifiedAt: DateTime.utc(2026, 12, 9),
);

/// A playlist, invented for the tests.
final Subscription _playlist = Subscription.playlist(
  PlaylistSource(
    id: const SourceId('playlist'),
    playlists: [Uri.parse('http://lists.example.org/fr.m3u')],
  ),
  modifiedAt: DateTime.utc(2026, 12, 9),
);

void main() {
  group('the player', () {
    test('is set up as the settings say', () {
      expect(playbackSetupOf(const DeviceSettings()), const PlaybackSetup());
      expect(
        playbackSetupOf(
          const DeviceSettings(
            hardwareDecoding: false,
            reserve: PlaybackReserve.long,
            quality: QualityCap.hd,
          ),
        ),
        const PlaybackSetup(
          hardwareDecoding: false,
          reserve: PlaybackReserve.long,
          maxHeight: hdLines,
        ),
      );
      expect(
        playbackSetupOf(const DeviceSettings(quality: QualityCap.sd)).maxHeight,
        sdLines,
      );
    });

    test('is told the setup and the frame rate', () async {
      final player = FakePlayer();
      await setUpPlayer(
        player,
        const DeviceSettings(
          frameRateMatching: false,
          reserve: PlaybackReserve.short,
        ),
      );
      expect(player.setup.reserve, PlaybackReserve.short);
      expect(player.frameRateMatching, isFalse);
    });

    test('draws the subtitles at the size chosen', () {
      expect(subtitleSizeOf(SubtitlesSize.small), SubtitleSize.small);
      expect(subtitleSizeOf(SubtitlesSize.medium), SubtitleSize.medium);
      expect(subtitleSizeOf(SubtitlesSize.large), SubtitleSize.large);
    });
  });

  group('the quality', () {
    test('lets play first the versions it allows', () {
      for (final quality in ChannelQuality.values) {
        expect(qualityAllows(QualityCap.best, quality), isTrue);
      }
      expect(qualityAllows(QualityCap.hd, ChannelQuality.hd), isTrue);
      expect(qualityAllows(QualityCap.hd, ChannelQuality.unknown), isTrue);
      expect(qualityAllows(QualityCap.hd, ChannelQuality.fullHd), isFalse);
      expect(qualityAllows(QualityCap.sd, ChannelQuality.sd), isTrue);
      expect(qualityAllows(QualityCap.sd, ChannelQuality.hd), isFalse);
    });

    test('puts the versions allowed first, the others after', () {
      const channel = SortedChannel(
        name: 'TF1',
        country: 'FR',
        genre: ChannelGenre.general,
        versions: [
          ChannelVersion(streamId: 1, quality: ChannelQuality.uhd),
          ChannelVersion(streamId: 2, quality: ChannelQuality.fullHd),
          ChannelVersion(streamId: 3, quality: ChannelQuality.hd),
          ChannelVersion(streamId: 4, quality: ChannelQuality.sd),
        ],
      );
      List<int> order(QualityCap cap) => [
        for (final version in underQuality(channel, cap).versions)
          version.streamId,
      ];

      expect(order(QualityCap.best), [1, 2, 3, 4]);
      expect(order(QualityCap.hd), [3, 4, 1, 2]);
      expect(order(QualityCap.sd), [4, 1, 2, 3]);
      // None allowed: the channel stays as it is.
      final uhd = channel.copyWith(versions: [channel.versions.first]);
      expect(underQuality(uhd, QualityCap.sd), uhd);
    });
  });

  group('what is typed', () {
    test('is kept as its kind asks', () {
      expect(
        readSettingsEntry(SettingsEntryKind.server, 'backup.example.net:8080'),
        'http://backup.example.net:8080',
      );
      expect(readSettingsEntry(SettingsEntryKind.server, 'nothing'), isNull);
      expect(
        readSettingsEntry(SettingsEntryKind.link, 'epg.example.org/guide.xml'),
        'http://epg.example.org/guide.xml',
      );
      expect(readSettingsEntry(SettingsEntryKind.link, ''), isNull);
      expect(
        readSettingsEntry(SettingsEntryKind.link, 'ftp://epg.example.org'),
        isNull,
      );
      expect(
        readSettingsEntry(SettingsEntryKind.text, '  VLC/3.0.20 (Linux) '),
        'VLC/3.0.20 (Linux)',
      );
      const key = '0123456789ABCDEF0123456789abcdef';
      expect(
        readSettingsEntry(SettingsEntryKind.apiKey, ' $key '),
        key.toLowerCase(),
      );
      expect(readSettingsEntry(SettingsEntryKind.apiKey, 'abc'), isNull);
    });

    test('reads a server or a link alone', () {
      expect(
        readServerAddress('https://tv.example.net')?.toString(),
        'https://tv.example.net',
      );
      expect(readServerAddress('not a server'), isNull);
      expect(readLink('  '), isNull);
      expect(
        readLink('https://epg.example.org/a.xml')?.toString(),
        'https://epg.example.org/a.xml',
      );
    });

    test('a key of TMDB has 32 digits and letters', () {
      expect(looksLikeApiKey('0123456789abcdef0123456789abcdef'), isTrue);
      expect(looksLikeApiKey('0123456789abcdef0123456789abcde'), isFalse);
      expect(looksLikeApiKey('0123456789abcdef0123456789abcdeg'), isFalse);
    });
  });

  group('the texts', () {
    final text = lookupAppLocalizations(const Locale('fr'));
    final now = DateTime(2026, 12, 10, 21, 47);

    test('say when the list was last updated', () {
      expect(text.updatedOf(null, now), text.settingsNeverUpdated);
      expect(
        text.updatedOf(now.subtract(const Duration(seconds: 20)), now),
        text.settingsUpdatedNow,
      );
      expect(
        text.updatedOf(now.subtract(const Duration(minutes: 12)), now),
        text.settingsUpdatedMinutes(12),
      );
      expect(
        text.updatedOf(now.subtract(const Duration(hours: 3)), now),
        text.settingsUpdatedHours(3),
      );
      expect(
        text.updatedOf(now.subtract(const Duration(days: 2)), now),
        text.settingsUpdatedDays(2),
      );
    });

    test('give sizes in megabytes', () {
      expect(text.sizeOf(0, empty: 'Vide'), 'Vide');
      expect(text.sizeOf(0), text.settingsMegabytes(0));
      expect(text.sizeOf(1), text.settingsMegabytes(1));
      expect(text.sizeOf(5 * 1024 * 1024), text.settingsMegabytes(5));
    });

    test('name every choice', () {
      final names = [
        for (final code in audioChoices) text.soundName(code),
        for (final update in CatalogUpdate.values) text.updateName(update),
        for (final mode in SubtitlesMode.values) text.subtitlesName(mode, 'fr'),
        for (final size in SubtitlesSize.values) text.sizeName(size),
        for (final cap in QualityCap.values) text.qualityName(cap),
        for (final ending in EndingScreen.values) text.endingName(ending),
        for (final mode in SkipMode.values) text.skipName(mode),
        for (final zap in ZapDirection.values) text.zapName(zap),
        for (final screen in OpeningScreen.values) text.openName(screen),
        for (final reserve in PlaybackReserve.values) ...[
          text.reserveName(reserve),
          text.reserveChoice(reserve),
        ],
      ];
      expect(names, everyElement(isNotEmpty));
      expect(text.soundName(originalAudio), text.settingsAudioOriginal);
    });
  });

  group('the own key of TMDB', () {
    test('is read, kept, and forgotten', () async {
      final keys = MemoryKeyVault();
      final container = ProviderContainer.test(
        overrides: settingsOverrides(keys: keys),
      );
      final own = container.read(ownApiKeyProvider.notifier);
      expect(await container.read(ownApiKeyProvider.future), isNull);

      await own.keep('0123456789abcdef0123456789abcdef');
      expect(keys.key, '0123456789abcdef0123456789abcdef');
      expect(
        container.read(ownApiKeyProvider).value,
        '0123456789abcdef0123456789abcdef',
      );

      await own.keep(null);
      expect(keys.key, isNull);
    });

    test(
      'is none when it cannot be read, and says when it cannot be kept',
      () async {
        final keys = MemoryKeyVault('0123456789abcdef0123456789abcdef')
          ..readFailure = const VaultFailure.unreadable()
          ..writeFailure = const VaultFailure.unwritable();
        final container = ProviderContainer.test(
          overrides: settingsOverrides(keys: keys),
        );
        expect(await container.read(ownApiKeyProvider.future), isNull);
        await expectLater(
          container.read(ownApiKeyProvider.notifier).keep('x'),
          throwsA(isA<VaultFailure>()),
        );
      },
    );
  });

  group('the settings', () {
    test('are read, changed, and kept with when they changed', () async {
      final settings = MemorySettings({SettingKeys.quality: 'sd'});
      final clock = ManualClock(DateTime.utc(2026, 12, 13, 20));
      final container = ProviderContainer.test(
        overrides: [
          ...settingsOverrides(settings: settings),
          clockProvider.overrideWithValue(clock),
        ],
      );
      final read = await container.read(appSettingsProvider.future);
      expect(read.quality, QualityCap.sd);

      await container
          .read(appSettingsProvider.notifier)
          .change((it) => it.copyWith(autoNextEpisode: false));
      expect(container.read(appSettingsProvider).value?.autoNextEpisode, false);
      expect(settings.values[SettingKeys.autoNextEpisode], 'false');
      expect(settings.changedAt[SettingKeys.autoNextEpisode], clock.now());

      // Nothing changed: nothing is written.
      settings.changedAt.clear();
      await container
          .read(appSettingsProvider.notifier)
          .change((it) => it.copyWith(autoNextEpisode: false));
      expect(settings.changedAt, isEmpty);
    });

    test('hold their defaults while they cannot be read or kept', () async {
      final settings = MemorySettings()..failure = Exception('no database');
      final container = ProviderContainer.test(
        overrides: settingsOverrides(settings: settings),
      );
      expect(
        await container.read(appSettingsProvider.future),
        const DeviceSettings(),
      );
      await container
          .read(appSettingsProvider.notifier)
          .change((it) => it.copyWith(quality: QualityCap.hd));
      expect(container.read(appSettingsProvider).value?.quality, QualityCap.hd);
    });
  });

  group('the subscriptions', () {
    late MemoryVault vault;
    late MemorySettings settings;
    late RecordingEraser eraser;
    late FakeImporter importer;
    final clock = ManualClock(DateTime.utc(2026, 12, 13, 20));

    ProviderContainer containerWith(List<Subscription> kept) {
      vault = MemoryVault(kept);
      settings = MemorySettings();
      eraser = RecordingEraser();
      importer = FakeImporter();
      return ProviderContainer.test(
        overrides: [
          ...settingsOverrides(settings: settings, eraser: eraser),
          subscriptionVaultProvider.overrideWithValue(vault),
          clockProvider.overrideWithValue(clock),
          ...importing(importer, catalog: ImportedCatalog()),
        ],
      );
    }

    test('the one in use is chosen, else the first one', () async {
      final container = containerWith([_playlist, aSubscription, _other]);
      expect(
        (await container.read(activeSubscriptionProvider.future))?.id,
        _playlist.id,
      );

      await container.read(subscriptionAdminProvider.notifier).use(_other.id);
      await pumpEventQueue();
      expect(settings.values[SettingKeys.activeSource], 'other');
      expect(
        (await container.read(activeSubscriptionProvider.future))?.id,
        _other.id,
      );
      expect(
        (await container.read(activeSubscriptionProvider.future))?.id,
        _other.id,
      );
    });

    test('a deleted one goes with what the device stores for it', () async {
      final container = containerWith([aSubscription, _other]);
      final admin = container.read(subscriptionAdminProvider.notifier);
      await admin.use(_other.id);
      await container
          .read(appSettingsProvider.notifier)
          .change(
            (it) => it.copyWith(updates: {_other.id: CatalogUpdate.onDemand}),
          );

      expect(await admin.delete(_other.id), 1);
      await pumpEventQueue();
      expect(vault.kept.map((it) => it.id), [aSubscription.id]);
      expect(eraser.erased, [_other.id]);
      expect(settings.values[SettingKeys.activeSource], isNull);
      expect(settings.values[SettingKeys.update(_other.id)], isNull);
      expect(
        (await container.read(activeSubscriptionProvider.future))?.id,
        aSubscription.id,
      );

      expect(await admin.delete(aSubscription.id), 0);
      await pumpEventQueue();
      expect(vault.kept, isEmpty);
      expect(eraser.erased, [_other.id, aSubscription.id]);
    });

    test('a deletion that cannot be kept changes nothing', () async {
      final container = containerWith([aSubscription]);
      vault.writeFailure = const VaultFailure.unwritable();
      await expectLater(
        container
            .read(subscriptionAdminProvider.notifier)
            .delete(aSubscription.id),
        throwsA(isA<VaultFailure>()),
      );
      expect(vault.kept, hasLength(1));
      expect(eraser.erased, isEmpty);
    });

    test('backup servers are added after the others, and taken out', () async {
      final container = containerWith([aSubscription, _playlist]);
      final admin = container.read(subscriptionAdminProvider.notifier);
      final backup = Uri.parse('http://backup.example.net:8080');
      XtreamSource source() => (vault.kept.firstWhere(
        (it) => it.id == aSubscription.id,
      ) as XtreamSubscription).source;

      await admin.addBackup(aSubscription.id, backup);
      await admin.addBackup(aSubscription.id, backup);
      expect(source().servers, [
        Uri.parse('http://tv.example.net:8080'),
        backup,
      ]);
      expect(
        vault.kept.firstWhere((it) => it.id == aSubscription.id).modifiedAt,
        clock.now(),
      );

      await admin.removeBackup(aSubscription.id, backup);
      // The main server stays.
      await admin.removeBackup(aSubscription.id, source().servers.first);
      expect(source().servers, [Uri.parse('http://tv.example.net:8080')]);

      await admin.addBackup(_playlist.id, backup);
      final playlist = (vault.kept.firstWhere(
        (it) => it.id == _playlist.id,
      ) as PlaylistSubscription).source;
      expect(playlist.playlists.last, backup);
      await admin.removeBackup(_playlist.id, backup);
      expect(
        (vault.kept.firstWhere(
          (it) => it.id == _playlist.id,
        ) as PlaylistSubscription).source.playlists,
        hasLength(1),
      );
    });

    test('the User-Agent and the TV guide are kept with them', () async {
      final container = containerWith([aSubscription, _playlist]);
      final admin = container.read(subscriptionAdminProvider.notifier);
      final guide = Uri.parse('http://epg.example.org/guide.xml');

      await admin.setUserAgent(aSubscription.id, 'VLC/3.0.20');
      await admin.setGuides(aSubscription.id, [guide]);
      final source = (vault.kept.firstWhere(
        (it) => it.id == aSubscription.id,
      ) as XtreamSubscription).source;
      expect(source.userAgent, 'VLC/3.0.20');
      expect(source.guides, [guide]);

      await admin.setUserAgent(_playlist.id, 'VLC/3.0.20');
      await admin.setGuides(_playlist.id, [guide]);
      final playlist = (vault.kept.firstWhere(
        (it) => it.id == _playlist.id,
      ) as PlaylistSubscription).source;
      expect(playlist.userAgent, 'VLC/3.0.20');
      expect(playlist.guides, [guide]);

      // Unknown, or unchanged: nothing is written.
      vault.writeFailure = const VaultFailure.unwritable();
      await admin.setUserAgent(const SourceId('gone'), null);
      await admin.setUserAgent(_playlist.id, 'VLC/3.0.20');
    });
  });

  group('the opening', () {
    late MemoryRecentChannels recent;

    ProviderContainer containerWith(OpeningScreen openOn) {
      recent = MemoryRecentChannels();
      return ProviderContainer.test(
        overrides: [
          ...settingsOverrides(
            settings: MemorySettings({SettingKeys.openOn: openOn.name}),
          ),
          subscriptionVaultProvider.overrideWithValue(
            MemoryVault([aSubscription]),
          ),
          recentChannelsRepositoryProvider.overrideWith((ref) => recent),
        ],
      );
    }

    test('is on the last channel watched, when chosen', () async {
      final container = containerWith(OpeningScreen.lastChannel);
      expect(await container.read(openingChannelProvider.future), isNull);

      await recent.watched(
        aSubscription.id,
        'FR/TF1',
        list: 'mine',
        at: DateTime.utc(2026, 12, 13),
      );
      container.invalidate(openingChannelProvider);
      expect(
        await container.read(openingChannelProvider.future),
        watchLocation(list: 'mine', channel: 'FR/TF1'),
      );
    });

    test('is on the page of the menu by default', () async {
      final container = containerWith(OpeningScreen.home);
      await recent.watched(
        aSubscription.id,
        'FR/TF1',
        list: 'mine',
        at: DateTime.utc(2026, 12, 13),
      );
      expect(await container.read(openingChannelProvider.future), isNull);
    });
  });

  test('the software are gathered by package, in the order of their '
      'names', () {
    final licenses = licensesByPackage([
      const LicenseEntryWithLineBreaks(['riverpod'], 'MIT'),
      const LicenseEntryWithLineBreaks(['Dio', 'cookie'], 'BSD'),
      const LicenseEntryWithLineBreaks(['riverpod'], 'Apache'),
    ]);
    expect(
      [for (final it in licenses) it.package],
      ['cookie', 'Dio', 'riverpod'],
    );
    expect(licenses.last.text, 'MIT\n\nApache');
  });

  test('the version shown is the one of the app', () {
    final pubspec = File('pubspec.yaml').readAsLinesSync();
    final version = pubspec
        .firstWhere((line) => line.startsWith('version:'))
        .substring('version:'.length)
        .trim()
        .split('+')
        .first;
    expect(appVersion, version);
  });
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/live_session.dart';
import 'package:screen_one/live/state/live_trouble.dart';
import 'package:screen_one/settings/state/playback_settings.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';

import '../support/kept.dart';
import '../support/live.dart';
import '../support/profiles.dart';
import '../support/settings.dart';
import '../support/sorting.dart';

/// A French channel named [name], whose streams are [streams], the best
/// first.
SortedChannel channel(String name, List<int> streams) => SortedChannel(
  name: name,
  country: 'FR',
  genre: ChannelGenre.general,
  versions: [
    for (final (index, stream) in streams.indexed)
      ChannelVersion(
        streamId: stream,
        quality: index == 0 ? ChannelQuality.fullHd : ChannelQuality.hd,
      ),
  ],
);

/// The channels of a playlist, by identifier, given once [held] is over.
final class _HeldVideos implements PlaylistVideoRepository {
  new(this.files);

  final Map<int, String> files;
  Completer<void>? held;

  @override
  Future<Map<int, VideoSpot>> spots(
    SourceId source,
    CatalogKind kind,
    Iterable<int> ids,
  ) async {
    await held?.future;
    return {
      for (final id in ids)
        if (files[id] case final file?) id: (place: 0, file: file),
    };
  }

  @override
  Future<List<ProviderEpisode>> episodes(SourceId source, int seriesId) async =>
      const [];
}

final SourceId _source = aSubscription.id;
final _at = DateTime.utc(2026, 12, 10, 20, 30);

void main() {
  final tf1 = channel('TF1', [11, 12, 13]);
  final france2 = channel('France 2', [21]);
  final m6 = channel('M6', [61, 62]);
  final arte = channel('Arte', [71]);
  late FakePlayer player;
  late FakeNetwork network;
  late FakeAccount account;
  late MemoryMyChannels mine;
  late MemoryRecentChannels recent;
  late MemorySettings settings;
  late ProviderContainer container;

  setUp(() {
    settings = MemorySettings();
    player = FakePlayer();
    network = FakeNetwork();
    account = FakeAccount();
    mine = MemoryMyChannels();
    recent = MemoryRecentChannels();
    mine.kept[_source] = {
      tf1.key: 1,
      france2.key: 2,
      m6.key: 6,
      // Gone from the source since.
      'FR/Gulli': 18,
    };
    container = ProviderContainer(
      overrides: [
        ...settingsOverrides(settings: settings),
        titleLanguageProvider.overrideWithValue('fr'),
        ...profiled(),
        subscriptionVaultProvider.overrideWithValue(
          MemoryVault([aSubscription]),
        ),
        ...sorted(SortedSource(sortedChannels: [tf1, france2, m6, arte])),
        myChannelsRepositoryProvider.overrideWith((ref) => mine),
        recentChannelsRepositoryProvider.overrideWith((ref) => recent),
        mediaPlayerProvider.overrideWithValue(player),
        clockProvider.overrideWithValue(ManualClock(_at)),
        ...troubleOverrides(network, account),
      ],
    );
    addTearDown(container.dispose);
  });

  Future<void> watch(LiveList list, {String? channel}) async {
    final start = (list: list, channel: channel);
    container.listen(liveSessionProvider(start), (_, _) {});
    await container.read(liveSessionProvider(start).future);
  }

  LiveSession sessionOf(LiveList list, {String? channel}) => container.read(
    liveSessionProvider((list: list, channel: channel)).notifier,
  );

  LiveTuning tuning(LiveList list, {String? channel}) => container
      .read(liveSessionProvider((list: list, channel: channel)))
      .requireValue!;

  Future<void> settle() async {
    for (var i = 0; i < 10; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  group('the lists', () {
    test('« Mes chaînes » goes by number, without the channels gone', () async {
      final channels = await container.read(
        liveChannelsProvider(const MineList()).future,
      );

      expect(
        [for (final c in channels) (c.channel.name, c.number)],
        [('TF1', 1), ('France 2', 2), ('M6', 6)],
      );
    });

    test('« Récentes » goes from the last watched', () async {
      recent.kept[_source] = [
        (channel: arte.key, list: 'mine', watchedAt: _at),
        (channel: tf1.key, list: 'mine', watchedAt: _at),
      ];

      final channels = await container.read(
        liveChannelsProvider(const RecentList()).future,
      );

      expect(
        [for (final c in channels) (c.channel.name, c.number)],
        [('Arte', null), ('TF1', 1)],
      );
    });

    test('are empty without a subscription', () async {
      container.updateOverrides([
        ...settingsOverrides(),
        titleLanguageProvider.overrideWithValue('fr'),
        ...profiled(),
        subscriptionVaultProvider.overrideWithValue(MemoryVault()),
        ...sorted(SortedSource()),
        myChannelsRepositoryProvider.overrideWith((ref) => mine),
        recentChannelsRepositoryProvider.overrideWith((ref) => recent),
        mediaPlayerProvider.overrideWithValue(player),
        clockProvider.overrideWithValue(ManualClock(_at)),
        ...troubleOverrides(network, account),
      ]);

      expect(
        await container.read(liveChannelsProvider(const MineList()).future),
        isEmpty,
      );
      expect(
        await container.read(
          liveSessionProvider((list: const MineList(), channel: null)).future,
        ),
        isNull,
      );
    });

    test('are named for the recent channels, « Mes chaînes » else', () {
      expect(LiveList.parse('recent'), const RecentList());
      expect(LiveList.parse('mine'), const MineList());
      expect(LiveList.parse(null), const MineList());
      expect(const MineList().hashCode, const MineList().hashCode);
    });

    test('show the countries chosen, or those by default', () async {
      expect(await container.read(liveCountriesProvider.future), {'FR', 'INT'});
    });
  });

  group('the settings', () {
    test('set the player up before the first channel', () async {
      settings.values.addAll({
        SettingKeys.hardwareDecoding: 'false',
        SettingKeys.reserve: 'long',
        SettingKeys.frameRateMatching: 'false',
      });
      await watch(const MineList(), channel: france2.key);

      expect(player.setup.hardwareDecoding, isFalse);
      expect(player.setup.reserve, PlaybackReserve.long);
      expect(player.frameRateMatching, isFalse);
    });

    test('try first the versions of the quality chosen', () async {
      settings.values[SettingKeys.quality] = 'hd';
      await watch(const MineList(), channel: tf1.key);
      await settle();

      expect(player.streamId, 12);
      expect(player.setup.maxHeight, hdLines);
    });

    test('choose the sound and the subtitles once a version plays', () async {
      settings.values.addAll({
        SettingKeys.audioLanguage: 'en',
        SettingKeys.subtitles: 'always',
      });
      await watch(const MineList(), channel: france2.key);
      const playing = PlaybackState(
        phase: PlaybackPhase.ready,
        playWhenReady: true,
        hasPicture: true,
        audioTracks: [
          MediaTrack(id: 'a-fr', language: 'fr', isSelected: true),
          MediaTrack(id: 'a-en', language: 'en'),
        ],
        subtitleTracks: [MediaTrack(id: 's-fr', language: 'fr')],
      );
      player.emit(playing);
      await settle();
      expect(player.audioChosen, ['a-en']);
      expect(player.subtitlesChosen, ['s-fr']);

      // Once per version.
      player.emit(playing);
      await settle();
      expect(player.audioChosen, hasLength(1));
    });

    test('keep the sound of the channel by default', () async {
      await watch(const MineList(), channel: france2.key);
      player.emit(
        const PlaybackState(
          phase: PlaybackPhase.ready,
          playWhenReady: true,
          hasPicture: true,
          audioTracks: [
            MediaTrack(id: 'a-de', language: 'de', isSelected: true),
            MediaTrack(id: 'a-fr', language: 'fr'),
          ],
        ),
      );
      await settle();
      expect(player.audioChosen, isEmpty);
    });
  });

  group('watching', () {
    test(
      'plays the channel asked for, and keeps it among « Récentes »',
      () async {
        await watch(const MineList(), channel: france2.key);
        await settle();

        expect(player.streamId, 21);
        expect(player.opened.single.live, isTrue);
        expect(tuning(const MineList(), channel: france2.key).position, 1);
        expect(recent.kept[_source], [
          (channel: france2.key, list: 'mine', watchedAt: _at),
        ]);
      },
    );

    test('starts on the channel last watched, or the first', () async {
      await watch(const MineList());
      expect(player.streamId, 11);
      await settle();

      recent.kept[_source] = [(channel: m6.key, list: 'mine', watchedAt: _at)];
      container.invalidate(liveSessionProvider);
      await watch(const MineList());
      expect(player.streamId, 61);
    });

    test('has nothing to watch in an empty list', () async {
      mine.kept.clear();

      expect(
        await container.read(
          liveSessionProvider((list: const MineList(), channel: null)).future,
        ),
        isNull,
      );
      expect(player.opened, isEmpty);
    });

    test('zaps round the list, and back to the channel before', () async {
      await watch(const MineList());
      final session = sessionOf(const MineList())..zap(1);
      await settle();
      expect(player.streamId, 21);
      session
        ..zap(-1)
        ..zap(-1);
      await settle();
      expect(player.streamId, 61);
      // Zapped past before it could open: TF1 never took the connection.
      expect(player.opened, hasLength(3));
      session.zap(1);
      await settle();
      expect(player.streamId, 11);
      expect(tuning(const MineList()).previous?.channel, m6);

      session.back();
      await settle();
      expect(player.streamId, 61);
      expect(tuning(const MineList()).previous?.channel, tf1);
    });

    test('goes to a number of « Mes chaînes », or says none has it', () async {
      recent.kept[_source] = [
        (channel: arte.key, list: 'mine', watchedAt: _at),
      ];
      await watch(const RecentList());
      final session = sessionOf(const RecentList());
      expect(player.streamId, 71);

      await session.tuneNumber(4);
      expect(player.opened, hasLength(1));
      expect(tuning(const RecentList()).notice, isA<NumberMissing>());

      await session.tuneNumber(6);
      await settle();
      expect(player.streamId, 61);
      final now = tuning(const RecentList());
      expect(now.list, const MineList());
      expect(now.position, 2);
      expect(now.notice, isNull);

      // Arte is not in « Mes chaînes »: ↑ goes back to its first channel.
      session.back();
      expect(tuning(const RecentList()).position, isNull);
      session.zap(1);
      await settle();
      expect(player.streamId, 11);
    });

    test('stays on a channel asked for again', () async {
      await watch(const MineList());
      final session = sessionOf(const MineList());

      await session.tuneNumber(1);

      expect(player.opened, hasLength(1));
      expect(tuning(const MineList()).previous, isNull);
    });

    test('switches to the next version of a channel that fails', () async {
      await watch(const MineList());
      final session = sessionOf(const MineList());

      player.fails();
      await settle();
      expect(player.streamId, 12);
      final switched = tuning(const MineList()).notice! as VersionSwitched;
      expect(switched.from.streamId, 11);
      expect(switched.to.streamId, 12);

      player.fails();
      await settle();
      player.fails();
      await settle();
      final down = tuning(const MineList());
      expect(down.failed, isTrue);
      final trouble = down.trouble! as ChannelTrouble;
      expect([for (final t in trouble.tried) t.version.streamId], [11, 12, 13]);
      expect(trouble.at, _at);
      expect(trouble.retryEvery, const Duration(seconds: 30));
      expect(player.opened, hasLength(3));

      // Nothing more until it is asked again.
      player.fails();
      await settle();
      expect(player.opened, hasLength(3));
      await session.tuneNumber(1);
      await settle();
      expect(player.streamId, 11);
      expect(tuning(const MineList()).failed, isFalse);
    });

    test('lets the viewer choose the version, then the best again', () async {
      await watch(const MineList());
      final session = sessionOf(const MineList());
      LiveTuning now() => tuning(const MineList());

      // The first version, chosen: it plays already.
      session.chooseVersion();
      expect(now().manual, isTrue);
      expect(now().version, 0);
      expect((now().notice! as VersionChosen).version?.streamId, 11);
      expect(player.opened, hasLength(1));

      session.chooseVersion();
      await settle();
      expect(now().version, 1);
      expect(player.streamId, 12);

      session.chooseVersion();
      await settle();
      expect(player.streamId, 13);

      // After the last one, the automatic choice, from the best.
      session.chooseVersion();
      await settle();
      expect(now().manual, isFalse);
      expect((now().notice! as VersionChosen).version, isNull);
      expect(player.streamId, 11);
      expect(player.opened, hasLength(4));
    });

    test(
      'puts the next version in place of the one chosen, if it fails',
      () async {
        await watch(const MineList());
        final session = sessionOf(const MineList())
          ..chooseVersion()
          ..chooseVersion();
        await settle();

        player.fails();
        await settle();

        final replaced = tuning(const MineList());
        expect(replaced.manual, isTrue);
        expect(replaced.version, 2);
        final notice = replaced.notice! as VersionSwitched;
        expect(notice.manual, isTrue);
        expect(notice.from.streamId, 12);
        expect(player.streamId, 13);

        // Another channel: the automatic choice again.
        session.zap(1);
        await settle();
        expect(tuning(const MineList()).manual, isFalse);
      },
    );

    test('has no version to choose on a channel with one', () async {
      await watch(const MineList(), channel: france2.key);

      sessionOf(const MineList(), channel: france2.key).chooseVersion();

      final single = tuning(const MineList(), channel: france2.key);
      expect(single.notice, isA<SingleVersion>());
      expect(single.manual, isFalse);
      expect(player.opened, hasLength(1));
    });

    test('plays the version chosen of a channel down', () async {
      await watch(const MineList(), channel: m6.key);
      final session = sessionOf(const MineList(), channel: m6.key);
      player.fails();
      await settle();
      player.fails();
      await settle();
      expect(tuning(const MineList(), channel: m6.key).failed, isTrue);

      session.chooseVersion();
      await settle();

      expect(tuning(const MineList(), channel: m6.key).failed, isFalse);
      expect(player.streamId, 61);
      expect(player.opened, hasLength(3));
    });

    test('lets go of the stream out of sight, and plays it again', () async {
      await watch(const MineList());
      final session = sessionOf(const MineList());
      player.fails();
      await settle();

      await session.suspend();
      expect(player.stops, 1);
      session.resume();
      await settle();

      expect(player.streamId, 11);
      expect(recent.kept[_source], hasLength(1));
    });

    test('stops the stream when watching ends', () async {
      const start = (list: MineList(), channel: null);
      final subscription = container.listen(
        liveSessionProvider(start),
        (_, _) {},
      );
      await container.read(liveSessionProvider(start).future);

      subscription.close();
      await settle();

      expect(player.stops, 1);
    });

    test('follows the player', () async {
      final states = container.listen(livePlaybackProvider, (_, _) {});
      await settle();
      expect(states.read().value?.phase, PlaybackPhase.idle);

      player.plays();
      await settle();

      expect(states.read().value?.hasPicture, isTrue);
    });
  });

  group('a playlist', () {
    late _HeldVideos videos;
    late MemoryPlaces places;

    setUp(() {
      videos = _HeldVideos({11: '11.ts', 12: '12.ts', 21: '21.ts'});
      places = MemoryPlaces()
        ..kept[aPlaylist.id] = {
          0: const VideoPlace(before: 'http://tv.example.net/a/'),
        };
      mine.kept[aPlaylist.id] = mine.kept[_source]!;
      container = ProviderContainer(
        overrides: [
          ...settingsOverrides(settings: settings),
          titleLanguageProvider.overrideWithValue('fr'),
          ...profiled(),
          subscriptionVaultProvider.overrideWithValue(MemoryVault([aPlaylist])),
          videoPlaceVaultProvider.overrideWithValue(places),
          playlistVideoRepositoryProvider.overrideWith((ref) => videos),
          ...sorted(SortedSource(sortedChannels: [tf1, france2, m6, arte])),
          myChannelsRepositoryProvider.overrideWith((ref) => mine),
          recentChannelsRepositoryProvider.overrideWith((ref) => recent),
          mediaPlayerProvider.overrideWithValue(player),
          clockProvider.overrideWithValue(ManualClock(_at)),
          ...troubleOverrides(network, account),
        ],
      );
      addTearDown(container.dispose);
    });

    test('plays its channels, from their address', () async {
      await watch(const MineList());
      await settle();
      expect(
        '${player.opened.single.address}',
        'http://tv.example.net/a/11.ts',
      );
    });

    test('says when no version is in the list any more', () async {
      videos.files.clear();
      await watch(const MineList());
      await settle();

      expect(player.opened, isEmpty);
      expect(tuning(const MineList()).failed, isTrue);
    });

    test('goes on with the next version when one left the list', () async {
      videos.files.remove(11);
      await watch(const MineList());
      await settle();
      expect(player.opened.single.address.path, '/a/12.ts');
    });

    test('does not take a failure of the channel left for the next', () async {
      await watch(const MineList());
      await settle();
      final held = videos.held = Completer<void>();
      sessionOf(const MineList()).zap(1);
      player.fails();
      await settle();
      expect(tuning(const MineList()).failed, isFalse);

      held.complete();
      await settle();
      expect(player.opened.last.address.path, '/a/21.ts');
      expect(tuning(const MineList()).failed, isFalse);
    });
  });

  group('the troubles', () {
    LiveTuning now() => tuning(const MineList());

    test('a version not found gives way to the next, unasked', () async {
      await watch(const MineList());

      player.fails(const PlaybackFailure.notFound());
      await settle();

      expect(player.streamId, 12);
      expect(account.asked, 0);
      expect(now().tried.single.failure, const PlaybackFailure.notFound());
    });

    test('without internet, the connection is lost at once', () async {
      await watch(const MineList());
      network.internet = false;

      player.fails();
      await settle();

      expect(now().trouble, isA<ConnectionTrouble>());
      expect(now().trouble!.retryEvery, const Duration(seconds: 6));
      expect(player.opened, hasLength(1));
      expect(account.asked, 0);
    });

    test('a silent server is the server, or the connection when the device '
        'cannot tell', () async {
      await watch(const MineList());
      account.failure = const SourceFailure.serverUnreachable();

      player.fails();
      await settle();
      expect(now().trouble, isA<ServerTrouble>());

      sessionOf(const MineList()).retry();
      expect(now().failed, isFalse);
      network.internet = null;
      player.fails();
      await settle();
      expect(now().trouble, isA<ConnectionTrouble>());
    });

    test('a subscription stopped says why', () async {
      await watch(const MineList());
      final end = DateTime.utc(2026, 12, 6);
      account.info = AccountInfo(status: AccountStatus.expired, expiresAt: end);

      player.fails(const PlaybackFailure.refused(status: 403));
      await settle();
      final expired = now().trouble! as AccountTrouble;
      expect(expired.problem, AccountProblem.expired);
      expect(expired.endedAt, end);
      expect(expired.retryEvery, isNull);

      sessionOf(const MineList()).retry();
      account.failure = const SourceFailure.invalidCredentials();
      player.fails(const PlaybackFailure.refused(status: 401));
      await settle();
      expect(
        (now().trouble! as AccountTrouble).problem,
        AccountProblem.refused,
      );
    });

    test('a suspended subscription, or one past its end, is stopped', () async {
      await watch(const MineList());
      account.info = const AccountInfo(status: AccountStatus.suspended);

      player.fails(const PlaybackFailure.refused(status: 403));
      await settle();
      expect(
        (now().trouble! as AccountTrouble).problem,
        AccountProblem.suspended,
      );

      sessionOf(const MineList()).retry();
      account.info = AccountInfo(
        status: AccountStatus.active,
        expiresAt: _at.subtract(const Duration(days: 1)),
      );
      player.fails(const PlaybackFailure.refused(status: 403));
      await settle();
      expect(
        (now().trouble! as AccountTrouble).problem,
        AccountProblem.expired,
      );
    });

    test(
      'another device takes the screens: cut while playing, or refused',
      () async {
        await watch(const MineList());
        account.info = const AccountInfo(
          status: AccountStatus.active,
          maxConnections: 1,
          activeConnections: 1,
        );

        player
          ..plays()
          ..fails(const PlaybackFailure.interrupted());
        await settle();
        final cut = now().trouble! as ScreensTrouble;
        expect((cut.allowed, cut.used, cut.cut), (1, 1, true));

        sessionOf(const MineList()).retry();
        await settle();
        player.fails(const PlaybackFailure.refused(status: 403));
        await settle();
        expect((now().trouble! as ScreensTrouble).cut, isFalse);
      },
    );

    test(
      'trying again tells when the trouble remains, then when it ends',
      () async {
        await watch(const MineList());
        final session = sessionOf(const MineList());
        network.internet = false;
        player.fails();
        await settle();
        expect(now().notice, isNull);

        session.retry();
        await settle();
        expect(now().failed, isFalse);
        expect(player.opened, hasLength(2));
        player.fails();
        await settle();
        expect(
          (now().notice! as TroubleRemains).trouble,
          isA<ConnectionTrouble>(),
        );

        // Tried again by the app itself: nothing said, until it plays.
        session.retry(byViewer: false);
        await settle();
        player.fails();
        await settle();
        expect(now().notice, isNull);
        network.internet = true;
        session.retry(byViewer: false);
        await settle();
        player.plays();
        await settle();
        expect(
          (now().notice! as TroubleEnded).trouble,
          isA<ConnectionTrouble>(),
        );
      },
    );

    test('a failure seen after zapping is forgotten', () async {
      await watch(const MineList());
      account.failure = const SourceFailure.serverUnreachable();
      final wait = network.wait = Completer<void>();

      player.fails();
      await settle();
      sessionOf(const MineList()).zap(1);
      wait.complete();
      await settle();

      expect(now().channel.channel.name, 'France 2');
      expect(now().failed, isFalse);
    });

    test('nothing is tried again while the app is out of sight', () async {
      await watch(const MineList());
      final session = sessionOf(const MineList());
      network.internet = false;
      player.fails();
      await settle();

      await session.suspend();
      session.retry();
      await settle();
      expect(player.opened, hasLength(1));
      expect(now().failed, isTrue);

      session.resume();
      await settle();
      expect(player.opened, hasLength(2));
      expect(now().failed, isFalse);
    });

    test('retrying without a trouble does nothing', () async {
      await watch(const MineList());

      sessionOf(const MineList()).retry();

      expect(player.opened, hasLength(1));
    });
  });
}

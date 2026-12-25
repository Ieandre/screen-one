import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/subscriptions/data/subscription_client.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/kept.dart';
import '../support/provider.dart';

/// The videos of a playlist: a channel, a movie and two episodes, the
/// second without its place.
final class _Videos implements PlaylistVideoRepository {
  final Map<(CatalogKind, int), VideoSpot> stored = {
    (CatalogKind.live, 1): (place: 0, file: '1.ts'),
    (CatalogKind.movie, 2): (place: 1, file: ''),
    (CatalogKind.series, 3): (place: 0, file: '3.mkv'),
    (CatalogKind.series, 4): (place: 9, file: '4.mkv'),
  };

  @override
  Future<Map<int, VideoSpot>> spots(
    SourceId source,
    CatalogKind kind,
    Iterable<int> ids,
  ) async => {for (final id in ids) id: ?stored[(kind, id)]};

  @override
  Future<List<ProviderEpisode>> episodes(SourceId source, int seriesId) async =>
      const [
        ProviderEpisode(id: 3, season: 1, number: 1),
        ProviderEpisode(id: 4, season: 1, number: 2),
      ];
}

ChannelVersion _version(int id) =>
    ChannelVersion(streamId: id, quality: ChannelQuality.hd);

void main() {
  group('of a playlist', () {
    late FakeProvider provider;
    late MemoryPlaces vault;
    late Redactor redactor;
    late _Videos videos;
    late PlaylistSubscriptionClient client;

    setUp(() async {
      provider = await FakeProvider.start()
        ..playlist = '#EXTM3U\n#EXTINF:-1,TF1\nSERVER/1.ts\n';
      vault = MemoryPlaces();
      vault.kept[const SourceId('list')] = {
        0: const VideoPlace(
          before: 'http://tv.example.net/live/alice/s3cret/',
          after: '?t=t0ken',
        ),
        1: const VideoPlace(
          before: 'http://tv.example.net/play/whole',
          headers: {'User-Agent': 'Box/1.0', 'Referer': 'http://r.example'},
        ),
      };
      redactor = Redactor();
      videos = _Videos();
      client = PlaylistSubscriptionClient(
        provider.playlistSubscription.source,
        videos: videos,
        vault: vault,
        redactor: redactor,
      );
      addTearDown(client.close);
    });

    test('puts the addresses together, and hides them from the logs', () async {
      final request = (await client.live(_version(1)))!;

      expect(
        '${request.address}',
        'http://tv.example.net/live/alice/s3cret/1.ts?t=t0ken',
      );
      expect(request.live, isTrue);
      expect(request.userAgent, 'ScreenOne');
      expect(request.headers, isEmpty);
      expect(redactor.redact('alice s3cret t0ken'), '*** *** ***');
    });

    test('sends the headers the playlist asks for', () async {
      final request = (await client.movie(2))!;

      expect('${request.address}', 'http://tv.example.net/play/whole');
      expect(request.live, isFalse);
      expect(request.userAgent, 'Box/1.0');
      expect(request.headers, {'Referer': 'http://r.example'});
    });

    test('gives the episodes that can be played', () async {
      final info = await client.seriesInfo(7);
      expect(info.seriesId, 7);
      expect(info.episodes, hasLength(2));
      expect((await client.episodes(info.episodes)).keys, [3]);
      expect(client.pagesOnDevice, isTrue);
      expect(await client.movieInfo(2), const MovieInfo(streamId: 2));
    });

    test('gives nothing for what left the playlist', () async {
      expect(await client.live(_version(99)), isNull);
      expect(await client.movie(99), isNull);
    });

    test('reads again the places an import added', () async {
      await client.live(_version(1));
      vault.kept[const SourceId('list')] = {
        9: const VideoPlace(before: 'http://new.example.net/'),
      };
      videos.stored[(CatalogKind.live, 1)] = (place: 9, file: '1.ts');

      final request = (await client.live(_version(1)))!;
      expect(request.address.host, 'new.example.net');
    });

    test('gives nothing while the vault cannot be read', () async {
      vault.failure = const VaultFailure.unreadable();
      expect(await client.live(_version(1)), isNull);

      vault.failure = null;
      expect(await client.live(_version(1)), isNotNull);
    });

    test('knows of its account only whether it answers', () async {
      expect((await client.account()).status, AccountStatus.unknown);

      provider.failing.add(FakeProvider.playlistPath);
      await expectLater(client.account(), throwsA(isA<ServerUnreachable>()));
    });
  });

  test('of credentials, makes the addresses', () async {
    final provider = await FakeProvider.start();
    final client = XtreamSubscriptionClient(
      provider.source,
      redactor: Redactor(),
      clock: ManualClock(providerNow),
    );
    addTearDown(client.close);

    expect(
      (await client.live(_version(1))).address.path,
      '/live/alice/s3cret/1.ts',
    );
    expect(
      (await client.movie(2, extension: 'mkv')).address.path,
      '/movie/alice/s3cret/2.mkv',
    );
    final episodes = await client.episodes(const [
      ProviderEpisode(id: 3, season: 1, number: 1, extension: 'avi'),
    ]);
    expect(episodes[3]!.address.path, '/series/alice/s3cret/3.avi');
    expect(client.pagesOnDevice, isFalse);
  });
}

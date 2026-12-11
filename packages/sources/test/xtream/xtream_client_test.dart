import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sources/screen_one_sources.dart';
import 'package:test/test.dart';

import '../support/fake_network.dart';

// Every value below is invented for the tests.
const _username = 'alice';
const _password = 's3cret';
final Uri _main = Uri.parse('http://tv.example.net:8080');
final Uri _backup = Uri.parse('https://backup.example.org');
final _now = DateTime.utc(2026, 12, 9, 12);

/// Seconds since 1970 of [time], as Xtream Codes servers write them.
String _epoch(DateTime time) => '${time.millisecondsSinceEpoch ~/ 1000}';

Map<String, Object?> _accountJson({
  Object? auth = 1,
  String status = 'Active',
  Object? expires,
}) => {
  'user_info': {
    'username': _username,
    'password': _password,
    'auth': auth,
    'status': status,
    'exp_date': expires ?? _epoch(DateTime.utc(2027, 3)),
    'is_trial': '0',
    'active_cons': '1',
    'max_connections': '2',
    'created_at': _epoch(DateTime.utc(2025, 3)),
  },
  'server_info': {'url': 'tv.example.net', 'port': '8080'},
};

void main() {
  late FakeNetwork network;
  late Redactor redactor;

  XtreamClient client({List<Uri>? servers, String? userAgent}) {
    final dio = Dio()..httpClientAdapter = network;
    return XtreamClient(
      source: XtreamSource(
        id: const SourceId('source-1'),
        servers: servers ?? [_main],
        username: _username,
        password: _password,
        userAgent: userAgent,
      ),
      redactor: redactor,
      clock: ManualClock(_now),
      userAgent: 'ScreenOne/0.1.0',
      dio: dio,
    );
  }

  setUp(() {
    network = FakeNetwork((request) => jsonAnswer(_accountJson()));
    redactor = Redactor();
  });

  group('requests', () {
    test('call the API with the credentials', () async {
      await client().account();

      final url = network.requests.single.uri;
      expect(url.origin, 'http://tv.example.net:8080');
      expect(url.path, '/player_api.php');
      expect(url.queryParameters, {
        'username': _username,
        'password': _password,
      });
    });

    test('ask for a list with its action', () async {
      network.answer = (request) => jsonAnswer(<Object?>[]);

      await client().liveEntries().toList();

      expect(
        network.requests.single.uri.queryParameters['action'],
        'get_live_streams',
      );
    });

    test('keep a path prefix of the server', () async {
      await client(servers: [Uri.parse('http://tv.example.net/iptv')])
          .account();

      expect(network.requests.single.uri.path, '/iptv/player_api.php');
    });

    test("send the app's User-Agent, or the source's own", () async {
      await client().account();
      await client(userAgent: 'VLC/3.0.21').account();

      expect(network.requests[0].headers['User-Agent'], 'ScreenOne/0.1.0');
      expect(network.requests[1].headers['User-Agent'], 'VLC/3.0.21');
    });
  });

  group('account', () {
    test('reads what the provider says', () async {
      final info = await client().account();

      expect(
        info,
        AccountInfo(
          status: AccountStatus.active,
          expiresAt: DateTime.utc(2027, 3),
          maxConnections: 2,
          activeConnections: 1,
          createdAt: DateTime.utc(2025, 3),
        ),
      );
    });

    test('reads a subscription without an end date', () async {
      final json = _accountJson();
      (json['user_info']! as Map<String, Object?>)
        ..['exp_date'] = null
        ..['is_trial'] = 1;
      network.answer = (request) => jsonAnswer(json);

      final info = await client().account();

      expect(info.expiresAt, isNull);
      expect(info.isTrial, isTrue);
    });

    test("reads how far the server's clock is from UTC", () async {
      for (final (time, expected) in [
        ('2026-12-07 22:30:41', const Duration(hours: 2)),
        ('2026-12-07 20:30:00', Duration.zero),
        ('2026-12-07T16:00', const Duration(hours: -4, minutes: -30)),
        ('2026-12-08 02:15:00', const Duration(hours: 5, minutes: 45)),
        ('2026-12-08 12:30:00', null),
        ('7 December, 22:30', null),
        (null, null),
      ]) {
        final json = _accountJson();
        json['server_info'] = {
          'timestamp_now': _epoch(DateTime.utc(2026, 12, 7, 20, 30)),
          'time_now': time,
        };
        network.answer = (request) => jsonAnswer(json);

        final info = await client().account();

        expect(info.serverUtcOffset, expected, reason: time);
      }
    });

    test('has no offset without server information', () async {
      final json = _accountJson()..remove('server_info');
      network.answer = (request) => jsonAnswer(json);

      expect((await client().account()).serverUtcOffset, isNull);
    });

    test('reads the other states of a subscription', () async {
      for (final (status, expected) in [
        ('Expired', AccountStatus.expired),
        ('Banned', AccountStatus.suspended),
        ('Disabled', AccountStatus.suspended),
        ('Paused', AccountStatus.unknown),
      ]) {
        network.answer = (request) => jsonAnswer(_accountJson(status: status));

        expect((await client().account()).status, expected, reason: status);
      }
    });

    test('fails when the provider refuses the credentials', () async {
      network.answer = (request) => jsonAnswer({
        'user_info': {'auth': 0},
      });

      await expectLater(client().account(), throwsA(isA<InvalidCredentials>()));
    });

    test('fails when the answer is not JSON, without leaking', () async {
      network.answer = (request) => textAnswer(
        '<html><body>Access denied for $_username on '
        'http://tv.example.net:8080</body></html>',
      );

      final failure = await client().account().then<Object?>(
        (_) => null,
        onError: (Object error) => error,
      );

      expect(failure, isA<UnexpectedResponse>());
      final detail = (failure! as UnexpectedResponse).detail;
      expect(detail, contains('<html>'));
      expect(detail, isNot(contains(_username)));
      expect(detail, isNot(contains('tv.example.net')));
    });

    test('hides a secret cut in two by the end of the excerpt', () async {
      // The excerpt keeps 120 characters: each secret below starts before
      // the cut and ends after it.
      for (final secret in [_password, 'tv.example.net']) {
        final half = secret.length ~/ 2;
        network.answer = (request) =>
            textAnswer('<p>${'x' * (117 - half)}$secret and more</p>');

        final failure = await client().account().then<Object?>(
          (_) => null,
          onError: (Object error) => error,
        );

        final detail = (failure! as UnexpectedResponse).detail;
        expect(detail, contains('<p>x'), reason: secret);
        expect(detail, isNot(contains(secret.substring(0, half))));
        expect(detail, isNot(contains('and more')), reason: 'cut');
      }
    });

    test('fails when the answer is not an object', () async {
      network.answer = (request) => jsonAnswer([1, 2]);

      await expectLater(client().account(), throwsA(isA<UnexpectedResponse>()));
    });

    test('fails when the answer has no account', () async {
      network.answer = (request) => jsonAnswer({'user_info': 'yes'});

      await expectLater(client().account(), throwsA(isA<UnexpectedResponse>()));
    });
  });

  group('ensureAccess', () {
    test('returns the information of a usable subscription', () async {
      expect((await client().ensureAccess()).status, AccountStatus.active);
    });

    test('fails when the provider says the subscription ended', () async {
      final end = DateTime.utc(2026, 11, 30);
      network.answer = (request) =>
          jsonAnswer(_accountJson(status: 'Expired', expires: _epoch(end)));

      await expectLater(
        client().ensureAccess(),
        throwsA(
          isA<SubscriptionExpired>().having((f) => f.endedAt, 'endedAt', end),
        ),
      );
    });

    test('fails when the end date has passed, whatever the status', () async {
      network.answer = (request) => jsonAnswer(
        _accountJson(expires: _epoch(_now.subtract(const Duration(hours: 1)))),
      );

      await expectLater(
        client().ensureAccess(),
        throwsA(isA<SubscriptionExpired>()),
      );
    });

    test('fails when the subscription is suspended', () async {
      network.answer = (request) => jsonAnswer(_accountJson(status: 'Banned'));

      await expectLater(
        client().ensureAccess(),
        throwsA(isA<SubscriptionSuspended>()),
      );
    });
  });

  group('servers', () {
    test('switch to a backup when the main one does not answer', () async {
      network.answer = (request) => request.uri.host == _main.host
          ? noAnswer(request)
          : jsonAnswer(_accountJson());

      await client(servers: [_main, _backup]).account();

      expect(network.requests.map((r) => r.uri.host), [
        'tv.example.net',
        'backup.example.org',
      ]);
    });

    test('try first the last one that answered', () async {
      network.answer = (request) => request.uri.host == _main.host
          ? noAnswer(request)
          : jsonAnswer(_accountJson());
      final xtream = client(servers: [_main, _backup]);

      await xtream.account();
      await xtream.account();

      expect(network.requests.last.uri.host, 'backup.example.org');
      expect(network.requests, hasLength(3));
    });

    test('switch to a backup when the main one is broken', () async {
      network.answer = (request) => request.uri.host == _main.host
          ? textAnswer('Bad gateway', status: 502)
          : jsonAnswer(_accountJson());

      await client(servers: [_main, _backup]).account();

      expect(network.requests.last.uri.host, 'backup.example.org');
    });

    test('fail when no server answers', () async {
      network.answer = noAnswer;

      await expectLater(
        client(servers: [_main, _backup]).account(),
        throwsA(isA<ServerUnreachable>()),
      );
      expect(network.requests, hasLength(2));
    });

    test('do not switch when the server refuses the request', () async {
      network.answer = (request) => textAnswer('Not found', status: 404);

      await expectLater(
        client(servers: [_main, _backup]).account(),
        throwsA(
          isA<UnexpectedResponse>().having(
            (f) => f.detail,
            'detail',
            'HTTP 404',
          ),
        ),
      );
      expect(network.requests, hasLength(1));
    });

    test('a source needs at least one server', () {
      expect(() => client(servers: []), throwsArgumentError);
    });
  });

  group('lists', () {
    test('read the categories of each part of the catalog', () async {
      network.answer = (request) => jsonAnswer([
        {'category_id': '12', 'category_name': 'FR| SPORTS', 'parent_id': 0},
        {'category_id': 13, 'category_name': ' FR| CINEMA '},
        {'category_id': '', 'category_name': 'No id'},
      ]);
      final xtream = client();

      expect(await xtream.categories(CatalogKind.live).toList(), const [
        CatalogCategory(id: '12', name: 'FR| SPORTS', kind: CatalogKind.live),
        CatalogCategory(id: '13', name: 'FR| CINEMA', kind: CatalogKind.live),
      ]);
      await xtream.categories(CatalogKind.movie).drain<void>();
      await xtream.categories(CatalogKind.series).drain<void>();
      expect(network.requests.map((r) => r.uri.queryParameters['action']), [
        'get_live_categories',
        'get_vod_categories',
        'get_series_categories',
      ]);
    });

    test('read live channels, whatever the types of their fields', () async {
      network.answer = (request) => jsonAnswer([
        {
          'num': 1,
          'name': 'FR| TF1 FHD',
          'stream_type': 'live',
          'stream_id': 101,
          'stream_icon': 'http://img.example.net/tf1.png',
          'epg_channel_id': 'TF1.fr',
          'added': _epoch(DateTime.utc(2025, 6)),
          'category_id': '12',
          'tv_archive': 1,
          'tv_archive_duration': '7',
        },
        {
          'num': '2',
          'name': 'FR| ARTE',
          'stream_id': '102',
          'stream_icon': '',
          'epg_channel_id': null,
          'added': '',
          'category_id': 12,
          'tv_archive': 0,
          'tv_archive_duration': 0,
        },
        {'name': 'No stream id'},
        {'stream_id': 104, 'name': ''},
      ]);

      expect(await client().liveEntries().toList(), [
        LiveEntry(
          streamId: 101,
          name: 'FR| TF1 FHD',
          categoryId: '12',
          number: 1,
          logo: Uri.parse('http://img.example.net/tf1.png'),
          guideId: 'TF1.fr',
          addedAt: DateTime.utc(2025, 6),
          archiveDays: 7,
        ),
        const LiveEntry(
          streamId: 102,
          name: 'FR| ARTE',
          categoryId: '12',
          number: 2,
        ),
      ]);
    });

    test('read movies, with their rating out of 10', () async {
      network.answer = (request) => jsonAnswer([
        {
          'name': 'Dune (2021)',
          'stream_id': 201,
          'stream_icon': 'https://img.example.net/dune.jpg',
          'rating': '8.1',
          'added': _epoch(DateTime.utc(2025, 1, 2)),
          'category_id': '40',
          'container_extension': 'mkv',
        },
        {
          'name': 'Five-based',
          'stream_id': 202,
          'rating': 0,
          'rating_5based': 3.5,
        },
        {
          'name': 'Not rated',
          'stream_id': 203,
          'rating': '',
          'rating_5based': 0,
        },
      ]);

      expect(await client().movies().toList(), [
        MovieEntry(
          streamId: 201,
          name: 'Dune (2021)',
          categoryId: '40',
          poster: Uri.parse('https://img.example.net/dune.jpg'),
          rating: 8.1,
          addedAt: DateTime.utc(2025, 1, 2),
          containerExtension: 'mkv',
        ),
        const MovieEntry(streamId: 202, name: 'Five-based', rating: 7),
        const MovieEntry(streamId: 203, name: 'Not rated'),
      ]);
    });

    test('read series', () async {
      network.answer = (request) => jsonAnswer([
        {
          'name': 'Lupin',
          'series_id': 301,
          'cover': 'https://img.example.net/lupin.jpg',
          'plot': 'Assane Diop…',
          'genre': 'Crime, Drama',
          'releaseDate': '2021-01-08',
          'last_modified': _epoch(DateTime.utc(2025, 10, 5)),
          'rating': '7.5',
          'category_id': '70',
        },
        {'name': 'Old field name', 'series_id': '302', 'release_date': '2019'},
      ]);

      expect(await client().series().toList(), [
        SeriesEntry(
          seriesId: 301,
          name: 'Lupin',
          categoryId: '70',
          cover: Uri.parse('https://img.example.net/lupin.jpg'),
          plot: 'Assane Diop…',
          genre: 'Crime, Drama',
          releaseDate: DateTime.utc(2021, 1, 8),
          rating: 7.5,
          updatedAt: DateTime.utc(2025, 10, 5),
        ),
        SeriesEntry(
          seriesId: 302,
          name: 'Old field name',
          releaseDate: DateTime.utc(2019),
        ),
      ]);
    });

    test('fail when the list is not JSON', () async {
      network.answer = (request) => textAnswer('<html>Error</html>');

      await expectLater(
        client().movies().toList(),
        throwsA(isA<UnexpectedResponse>()),
      );
    });

    test('fail when the list is cut short', () async {
      network.answer = (request) => textAnswer('[{"stream_id":1,"name":"A"},{');

      await expectLater(
        client().movies().toList(),
        throwsA(isA<UnexpectedResponse>()),
      );
    });

    test('fail when the connection drops in the middle', () async {
      network.answer = (request) async => ResponseBody(
        Stream.error(
          DioException.connectionError(
            requestOptions: request,
            reason: 'Connection reset',
          ),
        ),
        200,
      );

      await expectLater(
        client().movies().toList(),
        throwsA(isA<ServerUnreachable>()),
      );
    });
  });

  test('a list fails when the connection drops at the system level', () async {
    network.answer = (request) async => ResponseBody(
      Stream.error(const SocketException('Connection reset by peer')),
      200,
    );

    await expectLater(
      client().movies().toList(),
      throwsA(isA<ServerUnreachable>()),
    );
  });

  group('details', () {
    test('of a movie, asked with its stream id', () async {
      network.answer = (request) => jsonAnswer({
        'info': {
          'tmdb_id': '1001',
          'name': 'FR| Le Grand Voyage - 2024',
          'duration_secs': 8160,
          'video': {'codec_name': 'h264', 'width': 1280, 'height': 532},
        },
        'movie_data': {
          'stream_id': 501,
          'container_extension': 'mkv',
          'direct_source': 'http://$_username:$_password@cdn.example.net/1',
        },
      });

      final movie = await client().movieInfo(501);

      expect(
        movie,
        const MovieInfo(
          streamId: 501,
          tmdbId: 1001,
          title: 'FR| Le Grand Voyage - 2024',
          duration: Duration(hours: 2, minutes: 16),
          extension: 'mkv',
          media: MediaDetails(width: 1280, height: 532, videoCodec: 'h264'),
        ),
      );
      expect(network.requests.single.uri.queryParameters, {
        'username': _username,
        'password': _password,
        'action': 'get_vod_info',
        'vod_id': '501',
      });
    });

    test('of a series, asked with its series id', () async {
      network.answer = (request) => jsonAnswer({
        'seasons': <Object?>[],
        'info': {'name': 'FR| Les Voisins'},
        'episodes': {
          '1': [
            {'id': '9001', 'episode_num': 1, 'season': 1},
          ],
        },
      });

      final series = await client().seriesInfo(301);

      expect(
        series,
        const SeriesInfo(
          seriesId: 301,
          title: 'FR| Les Voisins',
          episodes: [ProviderEpisode(id: 9001, season: 1, number: 1)],
        ),
      );
      expect(network.requests.single.uri.queryParameters, {
        'username': _username,
        'password': _password,
        'action': 'get_series_info',
        'series_id': '301',
      });
    });

    test('are empty when the provider has nothing', () async {
      for (final body in ['', ' \r\n', '[]', '{}', 'null']) {
        network.answer = (request) => textAnswer(body);
        final xtream = client();

        expect(
          await xtream.movieInfo(7),
          const MovieInfo(streamId: 7),
          reason: body,
        );
        expect(
          await xtream.seriesInfo(8),
          const SeriesInfo(seriesId: 8),
          reason: body,
        );
      }
    });

    test('of a long series are read all the same', () async {
      final episodes = [
        for (var number = 1; number <= 400; number++)
          {
            'id': 10000 + number,
            'episode_num': number,
            'season': 1,
            'title': 'Episode $number',
            'info': {'plot': 'A rather long summary of the episode. ' * 4},
          },
      ];
      final answer = {
        'info': {'name': 'FR| Feuilleton'},
        'episodes': {'1': episodes.reversed.toList()},
      };
      // Long enough to be read on another isolate.
      expect(jsonEncode(answer).length, greaterThan(64 * 1024));
      network.answer = (request) => jsonAnswer(answer);

      final series = await client().seriesInfo(302);

      expect(series.title, 'FR| Feuilleton');
      expect(series.episodes, hasLength(400));
      expect(series.episodes.first.number, 1);
      expect(series.episodes.last.number, 400);
    });

    test('fail when the answer is not JSON, without leaking', () async {
      network.answer = (request) =>
          textAnswer('<html>No access for $_username on tv.example.net</html>');

      for (final details in [client().movieInfo(7), client().seriesInfo(8)]) {
        final failure = await details.then<Object?>(
          (_) => null,
          onError: (Object error) => error,
        );

        expect(failure, isA<UnexpectedResponse>());
        final detail = (failure! as UnexpectedResponse).detail;
        expect(detail, contains('<html>'));
        expect(detail, isNot(contains(_username)));
        expect(detail, isNot(contains('tv.example.net')));
      }
    });

    test('fail when a long answer is not JSON', () async {
      network.answer = (request) =>
          textAnswer('{"episodes": [${'"$_password", ' * 10000}');

      final failure = await client()
          .seriesInfo(8)
          .then<Object?>((_) => null, onError: (Object error) => error);

      expect(failure, isA<UnexpectedResponse>());
      expect(
        (failure! as UnexpectedResponse).detail,
        isNot(contains(_password)),
      );
    });

    test('fail when the answer is not an object', () async {
      for (final answer in <Object?>[
        [1, 2],
        'Access denied for $_username',
        42,
      ]) {
        network.answer = (request) => jsonAnswer(answer);

        final failure = await client()
            .movieInfo(7)
            .then<Object?>((_) => null, onError: (Object error) => error);

        expect(failure, isA<UnexpectedResponse>(), reason: '$answer');
        expect(
          (failure! as UnexpectedResponse).detail,
          isNot(contains(_username)),
        );
      }
    });

    test('switch to a backup when the main server does not answer', () async {
      network.answer = (request) => request.uri.host == _main.host
          ? noAnswer(request)
          : jsonAnswer({'info': <Object?>[]});
      final xtream = client(servers: [_main, _backup]);

      await xtream.movieInfo(7);

      expect(network.requests.map((r) => r.uri.host), [
        'tv.example.net',
        'backup.example.org',
      ]);
      expect(
        xtream
            .episodeUrl(const ProviderEpisode(id: 1, season: 1, number: 1))
            .host,
        'backup.example.org',
      );
    });

    test('fail when no server answers', () async {
      network.answer = noAnswer;

      await expectLater(
        client().seriesInfo(8),
        throwsA(isA<ServerUnreachable>()),
      );
    });

    test('give a cancelled failure when cancelled', () async {
      final token = CancelToken()..cancel();

      await expectLater(
        client().movieInfo(7, cancelToken: token),
        throwsA(isA<SourceRequestCancelled>()),
      );
      await expectLater(
        client().seriesInfo(8, cancelToken: token),
        throwsA(isA<SourceRequestCancelled>()),
      );
    });
  });

  group('cancelling', () {
    test('a list being received gives a cancelled failure', () async {
      network.answer = (request) async => ResponseBody(
        Stream.error(
          DioException.requestCancelled(
            requestOptions: request,
            reason: 'Zapping',
          ),
        ),
        200,
      );

      await expectLater(
        client().movies().toList(),
        throwsA(isA<SourceRequestCancelled>()),
      );
    });

    test('a request gives a cancelled failure', () async {
      final token = CancelToken()..cancel();

      await expectLater(
        client().account(cancelToken: token),
        throwsA(isA<SourceRequestCancelled>()),
      );
      await expectLater(
        client().movies(cancelToken: token).toList(),
        throwsA(isA<SourceRequestCancelled>()),
      );
    });
  });

  group('video addresses', () {
    test('of a live channel, in MPEG-TS by default', () {
      expect(
        client().liveUrl(101),
        Uri.parse('http://tv.example.net:8080/live/alice/s3cret/101.ts'),
      );
      expect(
        client().liveUrl(101, extension: 'm3u8').path,
        '/live/alice/s3cret/101.m3u8',
      );
    });

    test('of a movie, with its file extension', () {
      expect(
        client()
            .movieUrl(
              const MovieEntry(
                streamId: 201,
                name: 'Dune',
                containerExtension: 'mkv',
              ),
            )
            .path,
        '/movie/alice/s3cret/201.mkv',
      );
      expect(
        client().movieUrl(const MovieEntry(streamId: 202, name: 'X')).path,
        '/movie/alice/s3cret/202.mp4',
      );
    });

    test('of an episode, with its file extension', () {
      expect(
        client()
            .episodeUrl(
              const ProviderEpisode(
                id: 9001,
                season: 1,
                number: 1,
                extension: 'mkv',
              ),
            )
            .toString(),
        'http://tv.example.net:8080/series/alice/s3cret/9001.mkv',
      );
      expect(
        client()
            .episodeUrl(const ProviderEpisode(id: 9002, season: 1, number: 2))
            .path,
        '/series/alice/s3cret/9002.mp4',
      );
    });

    test('on the last server that answered', () async {
      network.answer = (request) => request.uri.host == _main.host
          ? noAnswer(request)
          : jsonAnswer(_accountJson());
      final xtream = client(servers: [_main, _backup]);

      await xtream.account();

      expect(xtream.liveUrl(101).host, 'backup.example.org');
    });

    test('of the TV guide, on each server, last that answered first', () async {
      network.answer = (request) => request.uri.host == _main.host
          ? noAnswer(request)
          : jsonAnswer(_accountJson());
      final xtream = client(servers: [_main, _backup]);

      await xtream.account();

      expect(xtream.guideUrls, [
        Uri.parse(
          'https://backup.example.org/xmltv.php?username=alice&password=s3cret',
        ),
        Uri.parse(
          'http://tv.example.net:8080/xmltv.php?username=alice&password=s3cret',
        ),
      ]);
    });

    test('with credentials encoded in the path', () {
      final xtream = XtreamClient(
        source: XtreamSource(
          id: const SourceId('source-2'),
          servers: [_main],
          username: 'a b',
          password: 'p/w',
        ),
        redactor: redactor,
        clock: ManualClock(_now),
      );

      expect(
        xtream.liveUrl(1).toString(),
        'http://tv.example.net:8080/live/a%20b/p%2Fw/1.ts',
      );
    });
  });

  test('registers the credentials and the servers for redaction', () {
    client(servers: [_main, _backup]);

    expect(
      redactor.redact('alice s3cret tv.example.net backup.example.org'),
      '*** *** *** ***',
    );
  });

  test('closes its network connections', () {
    client().close();

    expect(network.closed, isTrue);
  });
}

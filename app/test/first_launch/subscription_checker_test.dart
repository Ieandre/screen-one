import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/first_launch/data/entry_reading.dart';
import 'package:screen_one/first_launch/data/subscription_checker.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

/// A provider on this machine, that answers with [answer].
Future<Uri> _provider(Response Function(Request request) answer) async {
  final server = await shelf_io.serve(answer, InternetAddress.loopbackIPv4, 0);
  addTearDown(() => server.close(force: true));
  return Uri.parse('http://localhost:${server.port}');
}

Response _json(Object value) => Response.ok(
  jsonEncode(value),
  headers: {'content-type': 'application/json'},
);

Map<String, Object?> _account({int auth = 1, String status = 'Active'}) => {
  'user_info': {
    'username': 'alice',
    'password': 's3cret',
    'auth': auth,
    'status': status,
    'exp_date': '${DateTime.utc(2027, 3, 14).millisecondsSinceEpoch ~/ 1000}',
    'max_connections': '1',
    'active_cons': '0',
  },
  'server_info': {'url': 'localhost', 'port': '80'},
};

void main() {
  final clock = ManualClock(DateTime.utc(2026, 12, 7));
  late SourcesChecker checker;

  setUp(() {
    checker = SourcesChecker(redactor: Redactor(), clock: clock);
    addTearDown(checker.close);
  });

  XtreamPlan xtream(Uri server) => XtreamPlan(
    server: server,
    username: 'alice',
    password: 's3cret',
    addedScheme: false,
  );

  group('credentials', () {
    test('read the account', () async {
      final server = await _provider((request) => _json(_account()));

      final account = await checker.account(xtream(server));

      expect(account.status, AccountStatus.active);
      expect(account.expiresAt, DateTime.utc(2027, 3, 14));
      expect(account.maxConnections, 1);
    });

    test('refused', () async {
      final server = await _provider((request) => _json(_account(auth: 0)));

      await expectLater(
        checker.account(xtream(server)),
        throwsA(isA<InvalidCredentials>()),
      );
    });

    test('of a subscription ended', () async {
      final server = await _provider(
        (request) => _json(_account(status: 'Expired')),
      );

      await expectLater(
        checker.account(xtream(server)),
        throwsA(isA<SubscriptionExpired>()),
      );
    });

    test('on a server that does not answer', () async {
      // A port that was just given back: nothing listens there.
      final gone = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final closed = Uri.parse('http://localhost:${gone.port}');
      await gone.close();

      await expectLater(
        checker.account(xtream(closed)),
        throwsA(isA<ServerUnreachable>()),
      );
    });

    test('find what the subscription holds', () async {
      final server = await _provider(
        (request) => _json(switch (request.url.queryParameters['action']) {
          'get_live_categories' => [
            {'category_id': '1', 'category_name': 'FR| SPORTS'},
          ],
          'get_vod_categories' => [
            {'category_id': '2', 'category_name': 'FR| FILMS'},
          ],
          _ => <Object>[],
        }),
      );

      expect(await checker.content(xtream(server)), {
        CatalogKind.live,
        CatalogKind.movie,
      });
    });
  });

  group('a playlist', () {
    PlaylistPlan playlist(Uri server) => PlaylistPlan(
      playlist: server.replace(path: '/fr.m3u'),
      addedScheme: false,
    );

    test('is read up to its first entry', () async {
      final server = await _provider(
        (request) => Response.ok(
          '#EXTM3U\n'
          '#EXTINF:-1 group-title="FR",TF1\n'
          'http://lists.example.org/live/1.ts\n',
        ),
      );

      await checker.readPlaylist(playlist(server));
    });

    test('that is empty is not one', () async {
      final server = await _provider((request) => Response.ok('#EXTM3U\n'));

      await expectLater(
        checker.readPlaylist(playlist(server)),
        throwsA(isA<UnexpectedResponse>()),
      );
    });

    test('that is something else is not one', () async {
      final server = await _provider(
        (request) => Response.ok('<html>Hello</html>'),
      );

      await expectLater(
        checker.readPlaylist(playlist(server)),
        throwsA(isA<UnexpectedResponse>()),
      );
    });
  });

  test('a new source gets an identifier of its own', () {
    final id = newSourceId(Random(1));

    expect(id.value, matches(RegExp(r'^[0-9a-f]{32}$')));
    expect(newSourceId(), isNot(newSourceId()));
  });

  test('what was checked becomes a subscription to keep', () {
    final at = DateTime.utc(2026, 12, 10);
    const id = SourceId('abc');

    expect(
      subscriptionOf(
        XtreamPlan(
          server: Uri.parse('http://tv.example.net'),
          username: 'alice',
          password: 's3cret',
          addedScheme: true,
        ),
        id,
        at,
      ),
      Subscription.xtream(
        XtreamSource(
          id: id,
          servers: [Uri.parse('http://tv.example.net')],
          username: 'alice',
          password: 's3cret',
        ),
        modifiedAt: at,
      ),
    );
    expect(
      subscriptionOf(
        PlaylistPlan(
          playlist: Uri.parse('http://lists.example.org/fr.m3u'),
          guide: Uri.parse('http://lists.example.org/fr.xml'),
          addedScheme: false,
        ),
        id,
        at,
      ),
      Subscription.playlist(
        PlaylistSource(
          id: id,
          playlists: [Uri.parse('http://lists.example.org/fr.m3u')],
          guides: [Uri.parse('http://lists.example.org/fr.xml')],
        ),
        modifiedAt: at,
      ),
    );
  });
}

import 'package:dio/dio.dart';
import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sources/screen_one_sources.dart';
import 'package:test/test.dart';

import '../support/fake_network.dart';

// Every value below is invented for the tests.
final Uri _main = Uri.parse(
  'http://tv.example.net:8080/get.php?username=alice&password=s3cret',
);
final Uri _backup = Uri.parse(
  'https://bob:pa55@lists.example.org/token/9f8e7d6c5b/fr.m3u',
);

const _playlist = '''
#EXTM3U url-tvg="http://epg.example.net/guide.xml.gz"
#EXTINF:-1 tvg-id="TF1.fr" group-title="FR| GENERAL",TF1
http://tv.example.net:8080/live/alice/s3cret/101.ts
#EXTINF:-1 group-title="FR| FILMS",Dune (2021)
http://tv.example.net:8080/movie/alice/s3cret/201.mkv
''';

void main() {
  late FakeNetwork network;
  late Redactor redactor;

  PlaylistClient client({List<Uri>? playlists, String? userAgent}) =>
      PlaylistClient(
        source: PlaylistSource(
          id: const SourceId('source-1'),
          playlists: playlists ?? [_main],
          guides: [Uri.parse('http://epg.example.net/mine.xml?key=k3y')],
          userAgent: userAgent,
        ),
        redactor: redactor,
        userAgent: 'ScreenOne/0.1.0',
        dio: Dio()..httpClientAdapter = network,
      );

  setUp(() {
    network = FakeNetwork((request) => textAnswer(_playlist));
    redactor = Redactor();
  });

  test('downloads and reads the playlist', () async {
    final entries = await client().entries().toList();

    expect(entries.map((e) => (e.name, e.kind, e.group)), [
      ('TF1', CatalogKind.live, 'FR| GENERAL'),
      ('Dune (2021)', CatalogKind.movie, 'FR| FILMS'),
    ]);
    expect(network.requests.single.uri, _main);
  });

  test("sends the app's User-Agent, or the source's own", () async {
    await client().entries().drain<void>();
    await client(userAgent: 'VLC/3.0.21').entries().drain<void>();

    expect(network.requests[0].headers['User-Agent'], 'ScreenOne/0.1.0');
    expect(network.requests[1].headers['User-Agent'], 'VLC/3.0.21');
  });

  test('reads only the head of the playlist for its guide links', () async {
    network = FakeNetwork(
      (request) => textAnswer('$_playlist#EXTINF:-1,Broken\nnot an address\n'),
    );
    final logged = <LogRecord>[];
    final logs = Logger.root.onRecord.listen(logged.add);
    addTearDown(logs.cancel);

    expect(await client().guideUrls(), [
      Uri.parse('http://epg.example.net/guide.xml.gz'),
    ]);
    expect(logged, isEmpty, reason: 'the broken entry was not reached');
  });

  test('gives the TV guide links announced by the playlist', () async {
    List<Uri>? guides;

    await client().entries(onGuideUrls: (urls) => guides = urls).drain<void>();

    expect(guides, [Uri.parse('http://epg.example.net/guide.xml.gz')]);
  });

  test('switches to a backup link, and tries it first next time', () async {
    network.answer = (request) => request.uri.host == _main.host
        ? noAnswer(request)
        : textAnswer(_playlist);
    final playlist = client(playlists: [_main, _backup]);

    await playlist.entries().drain<void>();
    await playlist.entries().drain<void>();

    expect(network.requests.map((r) => r.uri.host), [
      'tv.example.net',
      'lists.example.org',
      'lists.example.org',
    ]);
  });

  test('fails when no link answers', () async {
    network.answer = noAnswer;

    await expectLater(
      client(playlists: [_main, _backup]).entries().toList(),
      throwsA(isA<ServerUnreachable>()),
    );
  });

  test('fails when the provider refuses the link', () async {
    network.answer = (request) => textAnswer('Forbidden', status: 403);

    await expectLater(
      client().entries().toList(),
      throwsA(
        isA<UnexpectedResponse>().having((f) => f.detail, 'detail', 'HTTP 403'),
      ),
    );
  });

  test('fails when the answer is not a playlist', () async {
    network.answer = (request) => textAnswer('<html>Expired</html>');

    await expectLater(
      client().entries().toList(),
      throwsA(isA<UnexpectedResponse>()),
    );
  });

  test('fails when the connection drops in the middle', () async {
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
      client().entries().toList(),
      throwsA(isA<ServerUnreachable>()),
    );
  });

  test('gives a cancelled failure when cancelled', () async {
    await expectLater(
      client().entries(cancelToken: CancelToken()..cancel()).toList(),
      throwsA(isA<SourceRequestCancelled>()),
    );
  });

  test('registers servers and credentials of its links for redaction', () {
    client(playlists: [_main, _backup]);

    expect(
      redactor.redact(
        'tv.example.net alice s3cret lists.example.org bob pa55 9f8e7d6c5b '
        'epg.example.net k3y fr.m3u',
      ),
      '*** *** *** *** *** *** *** *** *** fr.m3u',
    );
  });

  test('logs the number of unreadable entries, without any address', () async {
    network.answer = (request) => textAnswer('''
#EXTM3U
#EXTINF:-1,Broken
not an address
#EXTINF:-1,Fine
http://tv.example.net:8080/live/alice/s3cret/1.ts
''');
    final records = <LogRecord>[];
    final subscription = Logger.root.onRecord.listen(records.add);
    addTearDown(subscription.cancel);

    final entries = await client().entries().toList();

    expect(entries, hasLength(1));
    final warning = records.singleWhere((r) => r.level == Level.WARNING);
    expect(warning.message, 'playlist: 1 entries skipped (unreadable).');
  });

  test('creates its own network access when none is given', () {
    PlaylistClient(
      source: PlaylistSource(id: const SourceId('s'), playlists: [_main]),
      redactor: redactor,
    ).close();
  });

  test('a source needs at least one link', () {
    expect(() => client(playlists: []), throwsArgumentError);
  });

  test('closes its network connections', () {
    client().close();

    expect(network.closed, isTrue);
  });
}

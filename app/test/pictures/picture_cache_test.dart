import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/pictures/data/picture_cache.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

import '../support/pictures.dart';

/// Pictures of the web, on this machine: `/<name>.png` gives [onePixel],
/// with 400 more bytes when the name starts with `big`.
final class PictureServer {
  new _(this._server);

  static Future<PictureServer> start() async {
    late final PictureServer pictures;
    final server = await shelf_io.serve(
      (request) => pictures._answer(request),
      InternetAddress.loopbackIPv4,
      0,
    );
    addTearDown(() => server.close(force: true));
    return pictures = PictureServer._(server);
  }

  final HttpServer _server;

  /// The paths asked, in order.
  final List<String> asked = [];

  /// Holds the answers back until it completes.
  Completer<void>? hold;

  Uri url(String path) => Uri.parse('http://127.0.0.1:${_server.port}/$path');

  Future<Response> _answer(Request request) async {
    final path = request.url.path;
    asked.add(path);
    await hold?.future;
    return switch (path) {
      'page.html' => Response.ok('<html>Not found</html>'),
      'missing.png' => Response.notFound('Not found'),
      'huge.png' => Response.ok(
        Uint8List.fromList([...onePixel, ...List.filled(4096, 0)]),
      ),
      _ when path.startsWith('big') => Response.ok(
        Uint8List.fromList([...onePixel, ...List.filled(400, 0)]),
      ),
      _ => Response.ok(onePixel),
    };
  }
}

void main() {
  late PictureServer server;
  late Directory folder;
  late ScreenOneDatabase database;
  late PictureIndex index;
  late ManualClock clock;

  setUp(() async {
    server = await PictureServer.start();
    folder = await Directory.systemTemp.createTemp('pictures');
    addTearDown(() => folder.delete(recursive: true));
    database = ScreenOneDatabase.inMemory();
    addTearDown(database.close);
    index = PictureIndex(database);
    clock = ManualClock(DateTime.utc(2026, 12, 10, 9));
  });

  PictureCache cacheOf({int capacity = 1 << 20, int parallel = 4}) {
    final cache = PictureCache(
      folder: folder,
      index: index,
      clock: clock,
      capacity: capacity,
      largest: 2048,
      parallel: parallel,
    );
    addTearDown(() async {
      // What is still being written goes before the folder.
      await cache.settled();
      cache.close();
    });
    return cache;
  }

  test('downloads a picture once, then reads it from the disk', () async {
    final cache = cacheOf();
    final url = server.url('logo.png');

    expect(await cache.bytes(url), onePixel);
    expect(await cache.bytes(url), onePixel);
    await cache.settled();
    // Kept between two openings of the app.
    expect(await cacheOf().bytes(url), onePixel);

    expect(server.asked, ['logo.png']);
    final kept = (await index.find(pictureKey(url)))!;
    expect(kept.url, url);
    expect(kept.bytes, onePixel.length);
    expect(File('${folder.path}/${pictureKey(url)}').existsSync(), isTrue);
  });

  test('downloads a picture asked twice at once only once', () async {
    final cache = cacheOf();
    final url = server.url('logo.png');

    final both = await Future.wait([cache.bytes(url), cache.bytes(url)]);

    expect(both, [onePixel, onePixel]);
    expect(server.asked, ['logo.png']);
  });

  test('notes a picture as shown again once a day at most', () async {
    final cache = cacheOf();
    final url = server.url('logo.png');
    final key = pictureKey(url);
    final first = clock.time;
    await cache.bytes(url);
    await cache.settled();

    clock.advance(const Duration(hours: 23));
    await cache.bytes(url);
    await cache.settled();
    expect((await index.find(key))!.usedAt, first);

    clock.advance(const Duration(hours: 2));
    await cache.bytes(url);
    await cache.settled();
    expect((await index.find(key))!.usedAt, clock.time);
  });

  test('downloads again a picture whose file is gone', () async {
    final cache = cacheOf();
    final url = server.url('logo.png');
    await cache.bytes(url);
    await cache.settled();
    File('${folder.path}/${pictureKey(url)}').deleteSync();

    expect(await cache.bytes(url), onePixel);
    expect(server.asked, ['logo.png', 'logo.png']);
  });

  test(
    'deletes the pictures shown the longest ago past its capacity',
    () async {
      final big = onePixel.length + 400;
      final cache = cacheOf(capacity: big * 3);
      for (final name in ['big1', 'big2', 'big3']) {
        await cache.bytes(server.url('$name.png'));
        await cache.settled();
        clock.advance(const Duration(days: 2));
      }
      // The first is shown again: the second is now the oldest shown.
      await cache.bytes(server.url('big1.png'));
      await cache.settled();
      clock.advance(const Duration(days: 2));

      await cache.bytes(server.url('big4.png'));
      await cache.settled();

      String file(String name) =>
          '${folder.path}/${pictureKey(server.url(name))}';
      // Down to a tenth below the cap: the second, then the third, go.
      for (final name in ['big2.png', 'big3.png']) {
        expect(File(file(name)).existsSync(), isFalse, reason: name);
        expect(await index.find(pictureKey(server.url(name))), isNull);
      }
      for (final name in ['big1.png', 'big4.png']) {
        expect(File(file(name)).existsSync(), isTrue, reason: name);
      }
      expect(await index.size(), big * 2);
    },
  );

  test('deletes every picture kept', () async {
    final cache = cacheOf();
    await cache.bytes(server.url('logo.png'));
    await cache.bytes(server.url('other.png'));
    await cache.settled();
    expect(await cache.size(), await index.size());
    expect(await cache.size(), greaterThan(0));
    // The system emptied part of the folder.
    File('${folder.path}/${pictureKey(server.url('other.png'))}').deleteSync();

    await cache.clear();

    expect(folder.listSync(), isEmpty);
    expect(await index.size(), 0);
    expect(await cache.size(), 0);
  });

  test('downloads at most so many pictures at once', () async {
    final cache = cacheOf(parallel: 1);
    server.hold = Completer();

    final first = cache.bytes(server.url('one.png'));
    final second = cache.bytes(server.url('two.png'));
    // The cache looks on the disk first, which takes as long as it takes.
    while (server.asked.isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    await pumpEventQueue();
    expect(server.asked, ['one.png']);

    server.hold!.complete();
    expect(await Future.wait([first, second]), [onePixel, onePixel]);
    expect(server.asked, ['one.png', 'two.png']);
  });

  test('downloads the last picture asked first', () async {
    final cache = cacheOf(parallel: 1);
    server.hold = Completer();

    final all = [
      for (final name in ['one', 'two', 'three', 'four'])
        cache.bytes(server.url('$name.png')),
    ];
    while (server.asked.isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    // The others are looked for on the disk too, then wait their turn.
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await pumpEventQueue();
    server.hold!.complete();
    await Future.wait(all);

    // The remote moved on: the last card is the one on the screen.
    expect(server.asked, ['one.png', 'four.png', 'three.png', 'two.png']);
  });

  test('gives a picture before noting it in the index', () async {
    final cache = cacheOf();
    final url = server.url('logo.png');
    await cache.bytes(url);
    await cache.settled();
    // The database is busy with the catalog: the kept picture does not
    // wait for it.
    final busy = database.transaction(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );

    final watch = Stopwatch()..start();
    expect(await cache.bytes(url), onePixel);
    expect(watch.elapsed, lessThan(const Duration(milliseconds: 200)));
    await busy;
  });

  group('cannot have', () {
    Future<String> failure(PictureCache cache, Uri url) async {
      try {
        await cache.bytes(url);
      } on PictureUnavailable catch (failure) {
        expect('$failure', isNot(contains('127.0.0.1')));
        return failure.reason;
      }
      fail('The picture was had');
    }

    test('a picture of an address that does not answer it', () async {
      expect(
        await failure(cacheOf(), server.url('missing.png')),
        'no answer: badResponse 404',
      );
    });

    test('a picture of a server that does not answer', () async {
      final cache = cacheOf();
      final url = server.url('logo.png');
      final gone = url.replace(port: await _freePort());

      expect(await failure(cache, gone), 'no answer: connectionError');
    });

    test('what is not a picture, and keeps nothing', () async {
      final cache = cacheOf();

      expect(await failure(cache, server.url('page.html')), 'not a picture');
      expect(await failure(cache, server.url('huge.png')), 'too large');
      expect(
        await failure(cache, Uri.parse('file:///logo.png')),
        'not a web address',
      );
      expect(folder.listSync(), isEmpty);
      expect(await index.size(), 0);
    });
  });

  test('tells the pictures from their first bytes', () {
    Uint8List bytes(List<int> start) =>
        Uint8List.fromList([...start, ...List.filled(12, 0)]);

    expect(isPicture(onePixel), isTrue);
    expect(isPicture(bytes([0xff, 0xd8, 0xff])), isTrue);
    expect(isPicture(bytes(ascii.encode('GIF89a'))), isTrue);
    expect(isPicture(bytes(ascii.encode('BM'))), isTrue);
    expect(
      isPicture(Uint8List.fromList(ascii.encode('RIFF\x00\x00\x00\x00WEBP'))),
      isTrue,
    );
    expect(
      isPicture(Uint8List.fromList(ascii.encode('RIFF\x00\x00\x00\x00WAVE'))),
      isFalse,
    );
    expect(isPicture(bytes(ascii.encode('<svg'))), isFalse);
    expect(isPicture(Uint8List(0)), isFalse);
  });

  test('names the file of a picture after its address', () {
    final key = pictureKey(Uri.parse('http://logos.example.org/tf1.png'));

    expect(key, matches(RegExp(r'^[0-9a-f]{16}$')));
    expect(pictureKey(Uri.parse('http://logos.example.org/tf1.png')), key);
    expect(
      pictureKey(Uri.parse('http://logos.example.org/tf2.png')),
      isNot(key),
    );
  });
}

/// A port of this machine nothing listens on.
Future<int> _freePort() async {
  final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final port = socket.port;
  await socket.close();
  return port;
}

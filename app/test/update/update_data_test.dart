import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/settings/data/app_version.dart';
import 'package:screen_one/update/data/app_release.dart';
import 'package:screen_one/update/data/release_feed.dart';
import 'package:screen_one/update/data/update_downloads.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// Answers every request with [status] and [body], in small parts, or
/// fails to connect; keeps the requests.
final class _Server implements HttpClientAdapter {
  new({this.status = 200, this.body = const [], this.json});

  final int status;
  final List<int> body;
  final Object? json;

  /// The size of the parts of the body.
  static const _part = 3;

  /// Fails to connect, as without a network.
  bool down = false;

  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (down) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'refused',
      );
    }
    if (json case final json?) {
      return ResponseBody.fromString(
        jsonEncode(json),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return ResponseBody(
      Stream.fromIterable([
        for (var start = 0; start < body.length; start += _part)
          Uint8List.fromList(
            body.sublist(start, (start + _part).clamp(0, body.length)),
          ),
      ]),
      status,
      headers: {
        Headers.contentLengthHeader: ['${body.length}'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _through(_Server server) => Dio()..httpClientAdapter = server;

void main() {
  group('GitHubReleaseFeed', () {
    test('asks the latest release, and reads it', () async {
      final server = _Server(
        json: {
          'tag_name': 'v0.2.0',
          'draft': false,
          'prerelease': false,
          'assets': [
            {
              'name': 'screen-one.apk',
              'size': 20,
              'browser_download_url': 'https://example.org/screen-one.apk',
            },
          ],
        },
      );

      final release = await GitHubReleaseFeed(dio: _through(server)).latest();

      expect(release?.version, '0.2.0');
      expect(server.requests.single.uri, latestReleaseAddress);
      expect(
        server.requests.single.headers['user-agent'],
        'ScreenOne/$appVersion',
        reason: 'nothing else is sent',
      );
    });

    test('knows no version before one is published', () async {
      final server = _Server(status: 404, json: {'message': 'Not Found'});

      expect(await GitHubReleaseFeed(dio: _through(server)).latest(), isNull);
    });

    test('cannot be asked without a network, or when GitHub fails', () async {
      final down = _Server()..down = true;
      final failing = _Server(status: 503, json: {'message': 'Unavailable'});

      for (final server in [down, failing]) {
        await expectLater(
          GitHubReleaseFeed(dio: _through(server)).latest(),
          throwsA(isA<UpdateUnreachable>()),
        );
      }
    });
  });

  group('FolderUpdateDownloads', () {
    late Directory temporary;
    late Directory folder;
    final apk = utf8.encode('the new version of the app');
    final release = AppRelease(
      version: '0.2.0',
      apk: Uri.parse('https://example.org/screen-one.apk'),
      size: apk.length,
    );

    setUp(() async {
      temporary = await Directory.systemTemp.createTemp('update_test');
      folder = Directory('${temporary.path}${Platform.pathSeparator}update');
    });

    tearDown(() => temporary.delete(recursive: true));

    test('downloads the APK, telling how much came', () async {
      final server = _Server(body: apk);
      final steps = <double>[];

      final file = await FolderUpdateDownloads(
        folder,
        dio: _through(server),
      ).download(release, onProgress: steps.add);

      expect(await file.readAsBytes(), apk);
      expect(file.parent.path, folder.path);
      expect(server.requests.single.uri, release.apk);
      expect(steps, isNotEmpty);
      expect(steps, orderedEquals([...steps]..sort()));
      expect(steps.last, 1);
    });

    test('does not download again an APK already whole', () async {
      final server = _Server(body: apk);
      final downloads = FolderUpdateDownloads(folder, dio: _through(server));
      await downloads.download(release, onProgress: (_) {});

      final again = await downloads.download(release, onProgress: (_) {});

      expect(await again.readAsBytes(), apk);
      expect(server.requests, hasLength(1));
    });

    test('deletes a file that is not of the size published', () async {
      final server = _Server(body: apk.sublist(5));

      await expectLater(
        FolderUpdateDownloads(
          folder,
          dio: _through(server),
        ).download(release, onProgress: (_) {}),
        throwsA(isA<UpdateDamaged>()),
      );
      expect(folder.existsSync(), isFalse);
    });

    test('cannot download without a network, or when refused', () async {
      final down = _Server()..down = true;
      final refused = _Server(status: 404, body: utf8.encode('Not Found'));

      for (final server in [down, refused]) {
        await expectLater(
          FolderUpdateDownloads(
            folder,
            dio: _through(server),
          ).download(release, onProgress: (_) {}),
          throwsA(isA<UpdateUnreachable>()),
        );
        expect(folder.existsSync(), isFalse);
      }
    });

    test('deletes an earlier version, and what it is told to', () async {
      final downloads = FolderUpdateDownloads(
        folder,
        dio: _through(_Server(body: apk)),
      );
      await folder.create();
      final earlier = File('${folder.path}${Platform.pathSeparator}old.apk');
      await earlier.writeAsString('an earlier version');

      final file = await downloads.download(release, onProgress: (_) {});

      expect(earlier.existsSync(), isFalse);
      await downloads.clear();
      expect(file.existsSync(), isFalse);
      expect(folder.existsSync(), isFalse);
      await downloads.clear();
    });
  });
}

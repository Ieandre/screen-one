import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_metadata/screen_one_metadata.dart';
import 'package:test/test.dart';

import 'support/fake_network.dart';

const _header = 'tconst\taverageRating\tnumVotes';

/// The file of IMDb with [lines], as it is published.
Answer _published(List<String> lines) => (request) async {
  final packed = gzip.encode(utf8.encode('${lines.join('\n')}\n'));
  return ResponseBody(Stream.value(Uint8List.fromList(packed)), 200);
};

void main() {
  late Directory folder;
  late File file;
  late FakeNetwork network;
  late ImdbRatingFile service;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('imdb_ratings');
    file = File('${folder.path}/ratings.bin');
    network = FakeNetwork(
      // The numbers are sorted as text, as IMDb does. The titles are
      // invented.
      _published([
        _header,
        'tt0000005\t6.2\t3129',
        'tt0000009\t9.9\t49',
        'tt10000000\t10.0\t50',
        'tt2000000\t8.3\t642854',
        'tt53908042\t0.0\t3278123',
      ]),
    );
    service = ImdbRatingFile(file, dio: Dio()..httpClientAdapter = network);
  });

  tearDown(() => folder.deleteSync(recursive: true));

  test('downloads the ratings, and gives those asked', () async {
    expect(await service.downloadedAt(), isNull);
    expect(await service.ratings({5}), isEmpty);

    await service.download();

    expect(
      network.requests.single.uri,
      Uri.parse('https://datasets.imdbws.com/title.ratings.tsv.gz'),
    );
    expect(await service.downloadedAt(), isNotNull);
    expect(
      await service.ratings({5, 9, 10000000, 2000000, 53908042, 53908043}),
      const {
        5: ImdbRating(average: 6.2, votes: 3129),
        10000000: ImdbRating(average: 10, votes: 50),
        2000000: ImdbRating(average: 8.3, votes: 642854),
        53908042: ImdbRating(average: 0, votes: 3278123),
      },
    );
    // Only what is kept stays on the disk.
    expect(folder.listSync().map((it) => it.path), [file.path]);
  });

  test('skips the lines it cannot read', () async {
    network.answer = _published([
      _header,
      '',
      'tt1\t7.0',
      'nm2\t7.0\t100',
      'ttx\t7.0\t100',
      'tt3\t-\t100',
      'tt4\t11.0\t100',
      'tt5\t7.0\tmany',
      'tt6\t7.0\t100',
    ]);

    await service.download();

    expect(await service.ratings({1, 2, 3, 4, 5, 6}), const {
      6: ImdbRating(average: 7, votes: 100),
    });
  });

  group('keeps the last ratings when', () {
    setUp(() => service.download());

    Future<void> refuses(Matcher failure) async {
      await expectLater(service.download(), throwsA(failure));
      expect(await service.ratings({5}), hasLength(1));
      expect(folder.listSync().map((it) => it.path), [file.path]);
    }

    test('the columns changed', () async {
      network.answer = _published(['id\trating', 'tt0000005\t1.0\t3129']);
      await refuses(isA<MetadataUnreadable>());
    });

    test('the file is empty', () async {
      network.answer = _published([_header]);
      await refuses(isA<MetadataUnreadable>());
    });

    test('the file is not packed', () async {
      network.answer = (request) => textAnswer('<html></html>');
      await refuses(isA<MetadataUnreadable>());
    });

    test('IMDb does not answer', () async {
      network.answer = noAnswer;
      await refuses(isA<MetadataUnreachable>());
    });

    for (final (status, failure) in [
      (404, isA<MetadataNotFound>()),
      (429, isA<MetadataTooManyRequests>()),
      (403, isA<MetadataUnreadable>()),
      (500, isA<MetadataUnreachable>()),
    ]) {
      test('it answers $status', () async {
        network.answer = (request) => textAnswer('', status: status);
        await refuses(failure);
      });
    }
  });

  test('closes the network', () {
    service.close();
    expect(network.closed, isTrue);
  });
}

import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_metadata/screen_one_metadata.dart';
import 'package:test/test.dart';

import 'support/fake_network.dart';

/// A file, as the service lists it. Its values are invented.
Map<String, Object?> _item(int id, [Map<String, Object?> more = const {}]) => {
  'id': id,
  'language': 'fr',
  'format': 'srt',
  'cues': 900,
  'duration_s': 5400,
  'bytes': 80000,
  'fps': 23.976,
  'hearing_impaired': false,
  'ai_transcribed': false,
  'ai': null,
  ...more,
};

const _french = OnlineSubtitle(id: 7, language: 'fr');

/// Enough lines to tell their language.
String _srt(String line) =>
    [
          for (var i = 0; i < 20; i++)
            '${i + 1}\n00:00:$i,000 --> 00:00:$i,900\n$line\n',
        ]
        .join('\n')
        .replaceAllMapped(
          RegExp(r'00:00:(\d),'),
          (match) => '00:00:0${match[1]},',
        );

void main() {
  late FakeNetwork network;
  late TheSubtitleDbService service;

  setUp(() {
    network = FakeNetwork((request) => jsonAnswer(const <String, Object?>{}));
    service = TheSubtitleDbService(dio: Dio()..httpClientAdapter = network);
  });

  Future<FoundSubtitles> find({String language = 'fr'}) =>
      service.find(CatalogKind.movie, 501, language: language);

  test('asks for a movie, and for an episode', () async {
    await find();
    await service.find(
      CatalogKind.series,
      802,
      language: 'pt',
      season: 2,
      episode: 3,
    );

    final [movie, episode] = [for (final it in network.requests) it.uri];
    expect(movie.scheme, 'https');
    expect(movie.host, 'api.thesubtitledb.org');
    expect(movie.path, '/v1/by-tmdb/movie/501');
    expect(movie.queryParameters, {'lang': 'fr', 'limit': '100'});
    expect(episode.path, '/v1/by-tmdb/tv/802/season/2/episode/3');
    expect(episode.queryParameters['lang'], 'pt,pb');
  });

  test('reads the files it can show, and the languages', () async {
    network.answer = (request) => jsonAnswer({
      'title': {
        'subtitle_languages': {'fr': 3, 'pb': 2, 'en': 9},
      },
      'subtitles': {
        'items': [
          _item(1, {'hearing_impaired': true}),
          _item(2, {'format': 'sub'}),
          _item(3, {'bytes': 90000000}),
          _item(4, {'id': null}),
          _item(5, {
            'language': 'pb',
            'duration_s': 0,
            'fps': null,
            'ai_transcribed': true,
          }),
          'nothing',
        ],
      },
    });

    final found = await find();
    expect(found.languages, {'fr', 'pt', 'en'});
    expect([for (final file in found.files) file.id], [1, 5]);
    final [first, last] = found.files;
    expect(first.length, const Duration(minutes: 90));
    expect(first.frameRate, 23.976);
    expect(first.lines, 900);
    expect(first.isHearingImpaired, isTrue);
    expect(first.isMachineMade, isFalse);
    expect(last.language, 'pt');
    expect(last.length, isNull);
    expect(last.isMachineMade, isTrue);
  });

  test('a title it does not know has none', () async {
    network.answer = (request) => jsonAnswer(const {}, status: 404);

    final found = await find();
    expect(found.files, isEmpty);
    expect(found.languages, isEmpty);
  });

  test('tells why it cannot answer', () async {
    Future<void> fails(Answer answer, MetadataFailure failure) async {
      network.answer = answer;
      await expectLater(find(), throwsA(failure));
    }

    await fails(noAnswer, const MetadataFailure.unreachable());
    await fails(tooSlow, const MetadataFailure.unreachable());
    await fails(
      (_) => jsonAnswer(const {}, status: 503),
      const MetadataFailure.unreachable(),
    );
    await fails(
      (_) => jsonAnswer(const {}, status: 429),
      const MetadataFailure.tooManyRequests(),
    );
    await fails(
      (_) => jsonAnswer(const {}, status: 400),
      const MetadataFailure.unreadable('HTTP 400'),
    );
    await fails(
      (_) => textAnswer('<html>'),
      const MetadataFailure.unreadable('Not valid JSON'),
    );
  });

  group('a file', () {
    test('is read, without the lines that credit the service', () async {
      const line = 'Je ne sais pas, mais nous avons une idée pour vous.';
      network.answer = (request) => textAnswer(_srt(line));

      final cues = await service.read(_french);
      expect(cues, hasLength(20));
      expect(cues.first.text, line);
      final url = network.requests.single.uri;
      expect(url.path, '/get/7');
      expect(url.queryParameters, {'remove_watermark': 'true'});
    });

    test('in another language than it says is refused', () async {
      network.answer = (request) => textAnswer(
        _srt('What is this? You are with the others, and I know.'),
      );

      await expectLater(
        service.read(_french),
        throwsA(isA<MetadataUnreadable>()),
      );
    });

    test('that holds no line, or is not text, is refused', () async {
      network.answer = (request) => textAnswer('Not found');
      await expectLater(
        service.read(_french),
        throwsA(isA<MetadataUnreadable>()),
      );

      network.answer = (request) async => ResponseBody.fromBytes(
        Uint8List.fromList([0x50, 0x4B, 0xFF, 0xFE]),
        200,
      );
      await expectLater(
        service.read(_french),
        throwsA(isA<MetadataUnreadable>()),
      );
    });

    test('that is gone says so', () async {
      network.answer = (request) => jsonAnswer(const {}, status: 404);
      await expectLater(
        service.read(_french),
        throwsA(const MetadataFailure.notFound()),
      );
    });
  });

  test('closes the network', () {
    service.close();
    expect(network.closed, isTrue);
  });
}

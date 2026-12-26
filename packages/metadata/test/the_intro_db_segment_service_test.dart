import 'package:dio/dio.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_metadata/screen_one_metadata.dart';
import 'package:test/test.dart';

import 'support/fake_network.dart';

/// A segment, as the source gives it. The timings are invented.
Map<String, Object?> _segment(int? start, int? end, {int submissions = 4}) => {
  'start_ms': start,
  'end_ms': end,
  'confidence': 0.9,
  'submission_count': submissions,
};

void main() {
  late FakeNetwork network;
  late TheIntroDbSegmentService service;

  setUp(() {
    network = FakeNetwork((request) => jsonAnswer(const <String, Object?>{}));
    service = TheIntroDbSegmentService(dio: Dio()..httpClientAdapter = network);
  });

  Future<EpisodeSegments> ask() => service.episode(
    802,
    season: 2,
    episode: 3,
    duration: const Duration(minutes: 45),
  );

  Future<EpisodeSegments> read(Map<String, Object?> json) {
    network.answer = (request) => jsonAnswer(json);
    return ask();
  }

  test('asks for the episode, and the cut closest to the video', () async {
    await ask();

    final url = network.requests.single.uri;
    expect(url.scheme, 'https');
    expect(url.host, 'api.theintrodb.org');
    expect(url.path, '/v4/media');
    expect(url.queryParameters, {
      'tmdb_id': '802',
      'season': '2',
      'episode': '3',
      'duration_ms': '2700000',
      'details': 'true',
    });
  });

  test('reads what to skip, in order, and the credits', () async {
    final segments = await read({
      'group_duration_ms': 2701000,
      'intro': [_segment(90000, 150000)],
      'recap': [_segment(null, 60000)],
      'credits': [_segment(2640000, null)],
    });

    expect(
      segments,
      const EpisodeSegments(
        duration: Duration(milliseconds: 2701000),
        skips: [
          SkipSegment(
            kind: SkipKind.recap,
            start: Duration.zero,
            end: Duration(minutes: 1),
          ),
          SkipSegment(
            kind: SkipKind.intro,
            start: Duration(seconds: 90),
            end: Duration(seconds: 150),
          ),
        ],
        credits: Duration(minutes: 44),
      ),
    );
  });

  test('leaves out what one person sent, is empty, or has no end', () async {
    final segments = await read({
      'group_duration_ms': 0,
      'intro': [
        _segment(90000, 150000, submissions: 1),
        _segment(0, 0),
        _segment(90000, null),
        _segment(-5, 3000),
        'nothing',
      ],
      'recap': 'nothing',
      'credits': [_segment(2640000, null, submissions: 1)],
    });

    expect(segments, const EpisodeSegments());
  });

  test('keeps the last credits', () async {
    final segments = await read({
      'credits': [_segment(2640000, null), _segment(0, 17000)],
    });
    expect(segments.credits, const Duration(minutes: 44));
  });

  test('an episode nobody timed has no segment', () async {
    network.answer = (request) =>
        jsonAnswer({'error': 'Not found'}, status: 404);
    expect(await ask(), const EpisodeSegments());
  });

  test('tells why it cannot answer', () async {
    Future<Object?> failure(Answer answer) {
      network.answer = answer;
      return ask().then<Object?>((_) => null, onError: (Object it) => it);
    }

    expect(await failure(noAnswer), const MetadataFailure.unreachable());
    expect(await failure(tooSlow), const MetadataFailure.unreachable());
    expect(
      await failure((_) => jsonAnswer(null, status: 503)),
      const MetadataFailure.unreachable(),
    );
    expect(
      await failure((_) => jsonAnswer(null, status: 429)),
      const MetadataFailure.tooManyRequests(),
    );
    expect(
      await failure((_) => jsonAnswer(null, status: 400)),
      isA<MetadataUnreadable>(),
    );
    expect(
      await failure((_) => textAnswer('<html>')),
      isA<MetadataUnreadable>(),
    );
  });

  test('closes its connections', () {
    service.close();
    expect(network.closed, isTrue);
  });
}

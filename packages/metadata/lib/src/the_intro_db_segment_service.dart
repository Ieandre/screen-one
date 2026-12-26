import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_metadata/src/tmdb_json.dart';

final _log = Logger('TheIntroDbSegmentService');

/// The segments of the episodes from TheIntroDB (DECISIONS.md, point 5).
///
/// Its terms allow a free app that asks from the device of the viewer, and
/// keeps an answer no longer than it plays the episode: never store them.
final class TheIntroDbSegmentService implements SegmentService {
  /// Creates the service. It owns [dio] and closes it in [close].
  new({
    Dio? dio,
    Duration connectTimeout = const Duration(seconds: 10),
    Duration receiveTimeout = const Duration(seconds: 10),
  }) : _dio = dio ?? Dio() {
    _dio.options = _dio.options.copyWith(
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
      responseType: ResponseType.bytes,
    );
  }

  static const _host = 'api.theintrodb.org';
  static const _path = '/v4/media';

  /// A segment only one person timed is often wrong: it takes two.
  static const _leastSubmissions = 2;

  /// Under this, there is nothing worth skipping.
  static const _shortest = Duration(seconds: 5);

  final Dio _dio;

  @override
  Future<EpisodeSegments> episode(
    int seriesId, {
    required int season,
    required int episode,
    required Duration duration,
  }) async {
    final Response<List<int>> response;
    try {
      response = await _dio.getUri<List<int>>(
        Uri.https(_host, _path, {
          'tmdb_id': '$seriesId',
          'season': '$season',
          'episode': '$episode',
          'duration_ms': '${duration.inMilliseconds}',
          'details': 'true',
        }),
      );
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 404) return const EpisodeSegments();
      _log.info(status == null ? error.type.name : 'HTTP $status');
      throw switch (status) {
        429 => const MetadataFailure.tooManyRequests(),
        final int code when code < 500 => MetadataFailure.unreadable(
          'HTTP $code',
        ),
        _ => const MetadataFailure.unreachable(),
      };
    }
    try {
      final json = const Utf8Decoder(allowMalformed: true)
          .fuse(const JsonDecoder())
          .convert(response.data ?? const <int>[]);
      return _segments(readObject(json));
    } on FormatException {
      _log.info('Not valid JSON');
      throw const MetadataFailure.unreadable('Not valid JSON');
    }
  }

  /// Closes the network connections. The service cannot be used afterwards.
  void close() => _dio.close(force: true);

  static EpisodeSegments _segments(Map<String, Object?> json) {
    final skips = [
      for (final (key, kind) in const [
        ('recap', SkipKind.recap),
        ('intro', SkipKind.intro),
      ])
        for (final segment in _trusted(json[key]))
          // Without a start, it starts with the episode; without an end, it
          // leads nowhere.
          if ((
                _time(segment['start_ms']) ?? Duration.zero,
                _time(segment['end_ms']),
              )
              case (final start, final end?) when end - start >= _shortest)
            SkipSegment(kind: kind, start: start, end: end),
    ]..sort((a, b) => a.start.compareTo(b.start));
    final credits = [
      for (final segment in _trusted(json['credits']))
        ?_time(segment['start_ms']),
    ]..sort();
    final duration = _time(json['group_duration_ms']);
    return EpisodeSegments(
      duration: duration == Duration.zero ? null : duration,
      skips: skips,
      // Some episodes also have credits after their opening scene.
      credits: credits.lastOrNull,
    );
  }

  static Iterable<Map<String, Object?>> _trusted(Object? segments) =>
      readObjects(segments).where(
        (it) => (readInt(it['submission_count']) ?? 0) >= _leastSubmissions,
      );

  static Duration? _time(Object? milliseconds) =>
      switch (readInt(milliseconds)) {
        final int time when time >= 0 => Duration(milliseconds: time),
        _ => null,
      };
}

import 'dart:convert';
import 'dart:isolate';

import 'package:dio/dio.dart';
import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_metadata/src/subtitle_file.dart';
import 'package:screen_one_metadata/src/subtitle_language.dart';
import 'package:screen_one_metadata/src/tmdb_json.dart';

final _log = Logger('TheSubtitleDbService');

/// The subtitles of The Subtitle Database (DECISIONS.md, point 5): neither a
/// key nor an account, and 1,000 files an hour.
final class TheSubtitleDbService implements OnlineSubtitleService {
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

  static const _host = 'api.thesubtitledb.org';

  /// The most files an answer holds.
  static const _limit = 100;

  /// The formats the app reads: those in text, timed in seconds.
  static const _formats = {'srt', 'vtt', 'ass', 'ssa'};

  /// The largest file read: the usual ones hold 150 KB.
  static const int _largest = 2 * 1024 * 1024;

  /// The codes the service has for a language besides its own: Brazilian
  /// Portuguese is apart.
  static const _variants = {'pb': 'pt'};

  final Dio _dio;

  @override
  Future<FoundSubtitles> find(
    CatalogKind kind,
    int id, {
    required String language,
    int? season,
    int? episode,
  }) async {
    final path = kind == CatalogKind.series
        ? '/v1/by-tmdb/tv/$id/season/$season/episode/$episode'
        : '/v1/by-tmdb/movie/$id';
    final List<int> body;
    try {
      body = await _get(path, {
        'lang': [
          language,
          for (final MapEntry(:key, :value) in _variants.entries)
            if (value == language) key,
        ].join(','),
        'limit': '$_limit',
      });
    } on MetadataNotFound {
      return (files: const <OnlineSubtitle>[], languages: const <String>{});
    }
    final Map<String, Object?> json;
    try {
      json = readObject(
        const Utf8Decoder(allowMalformed: true)
            .fuse(const JsonDecoder())
            .convert(body),
      );
    } on FormatException {
      _log.info('Not valid JSON');
      throw const MetadataFailure.unreadable('Not valid JSON');
    }
    return (
      files: [
        for (final item in readObjects(readObject(json['subtitles'])['items']))
          ?_subtitle(item),
      ],
      languages: {
        for (final code in readObject(
          readObject(json['title'])['subtitle_languages'],
        ).keys)
          _variants[code] ?? code,
      },
    );
  }

  @override
  Future<List<SubtitleCue>> read(OnlineSubtitle subtitle) async {
    final body = await _get('/get/${subtitle.id}', const {
      // The lines that credit the service: « À propos » does.
      'remove_watermark': 'true',
    });
    final cues = await _read(body, subtitle.language);
    if (cues == null) {
      _log.info('Subtitles that cannot be shown: ${subtitle.id}');
      throw const MetadataFailure.unreadable('No line in the language told');
    }
    return cues;
  }

  /// Closes the network connections. The service cannot be used afterwards.
  void close() => _dio.close(force: true);

  static OnlineSubtitle? _subtitle(Map<String, Object?> item) {
    final id = readInt(item['id']);
    final language = readText(item['language']);
    if (id == null ||
        language == null ||
        !_formats.contains(item['format']) ||
        (readInt(item['bytes']) ?? 0) > _largest) {
      return null;
    }
    final length = readInt(item['duration_s']) ?? 0;
    return OnlineSubtitle(
      id: id,
      language: _variants[language] ?? language,
      length: length > 0 ? Duration(seconds: length) : null,
      frameRate: readDouble(item['fps']),
      lines: readInt(item['cues']) ?? 0,
      isHearingImpaired: item['hearing_impaired'] == true,
      isMachineMade: item['ai_transcribed'] == true || item['ai'] != null,
    );
  }

  /// The body the service answers for [path].
  Future<List<int>> _get(String path, Map<String, String> query) async {
    try {
      final response = await _dio.getUri<List<int>>(
        Uri.https(_host, path, query),
      );
      return response.data ?? const [];
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 404) throw const MetadataFailure.notFound();
      _log.info(status == null ? error.type.name : 'HTTP $status');
      throw switch (status) {
        429 => const MetadataFailure.tooManyRequests(),
        final int code when code < 500 => MetadataFailure.unreadable(
          'HTTP $code',
        ),
        _ => const MetadataFailure.unreachable(),
      };
    }
  }

  /// Reads a file away from the interface, which goes on moving. Static: the
  /// function sent holds nothing else.
  static Future<List<SubtitleCue>?> _read(List<int> body, String language) =>
      Isolate.run(() {
        final String text;
        try {
          text = utf8.decode(body);
        } on FormatException {
          return null;
        }
        final cues = readSubtitleFile(text);
        return cues.isEmpty || isOtherLanguage(cues, language) ? null : cues;
      });
}

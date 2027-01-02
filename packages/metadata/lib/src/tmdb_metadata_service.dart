import 'dart:convert';
import 'dart:isolate';

import 'package:dio/dio.dart';
import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_metadata/src/tmdb_parsers.dart';
import 'package:screen_one_metadata/src/tmdb_people.dart';

final _log = Logger('TmdbMetadataService');

/// The metadata of movies and series from TMDB (DECISIONS.md, point 5).
///
/// - Every request carries the key of the app and the language asked; the
///   age ratings are those of its country.
/// - Pictures come at a size fit for a TV screen (`TmdbImageSize`); the
///   logo of a title is always a PNG.
/// - Failures are [MetadataFailure]s; none of them carries the key, which is
///   registered in the [Redactor] given to the constructor.
/// - No retry and no pacing here: the app paces its own requests.
/// - A long answer, as the details of a title, is decoded on another
///   isolate; the others, where the methods are called: the app calls them
///   away from the interface when it asks for many.
final class TmdbMetadataService implements MetadataService {
  /// Creates the service, with the TMDB (v3) [apiKey] of the app.
  ///
  /// Without a key, the service is not [isAvailable] and never goes to the
  /// network. The service owns [dio] and closes it in [close].
  new({
    required String apiKey,
    required this._redactor,
    Dio? dio,
    Duration connectTimeout = const Duration(seconds: 10),
    Duration receiveTimeout = const Duration(seconds: 20),
  }) : _apiKey = apiKey.trim(),
       _dio = dio ?? Dio() {
    _redactor.addSecret(_apiKey);
    _dio.options = _dio.options.copyWith(
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
      responseType: ResponseType.bytes,
    );
  }

  static const _host = 'api.themoviedb.org';
  static const _version = '/3';

  /// The highest page of a list that TMDB gives.
  static const _lastPage = 500;

  final String _apiKey;
  final Redactor _redactor;
  final Dio _dio;

  @override
  bool get isAvailable => _apiKey.isNotEmpty;

  @override
  Future<List<TitleSummary>> search(
    CatalogKind kind,
    String title, {
    required MetadataLanguage language,
    int? year,
  }) async {
    _checkAvailable();
    final type = tmdbType(kind);
    final query = title.trim();
    if (query.isEmpty) return const [];
    final json = await _get('/search/$type', {
      'query': query,
      'include_adult': 'false',
      'language': _languageTag(language),
      if (year != null)
        kind == CatalogKind.movie ? 'year' : 'first_air_date_year': '$year',
    });
    return parseTitleList(json, kind, 'search');
  }

  @override
  Future<TitleDetails> details(
    CatalogKind kind,
    int id, {
    required MetadataLanguage language,
  }) async {
    _checkAvailable();
    final type = tmdbType(kind);
    final json = await _get('/$type/$id', {
      'language': _languageTag(language),
      // A series has the cast of all its seasons, not only of the last one.
      'append_to_response': kind == CatalogKind.movie
          ? 'credits,images,release_dates,recommendations'
          : 'aggregate_credits,images,content_ratings,recommendations',
      // The logos and posters in the language asked, in English and without
      // text: the others are never shown.
      'include_image_language': {
        language.language.toLowerCase(),
        'en',
        'null',
      }.join(','),
    });
    return parseDetails(json, kind, language);
  }

  /// Asks only the age ratings, of every country, which TMDB gives apart
  /// from the details: a few hundred bytes.
  @override
  Future<String?> certification(
    CatalogKind kind,
    int id, {
    required String country,
  }) async {
    _checkAvailable();
    final type = tmdbType(kind);
    final ratings = kind == CatalogKind.movie
        ? 'release_dates'
        : 'content_ratings';
    final json = await _get('/$type/$id/$ratings', const {});
    return parseCertification(json, kind, country);
  }

  @override
  Future<int?> imdbId(CatalogKind kind, int id) async {
    _checkAvailable();
    final json = await _get('/${tmdbType(kind)}/$id/external_ids', const {});
    return parseImdbId(json);
  }

  @override
  Future<SeasonDetails> season(
    int seriesId,
    int season, {
    required MetadataLanguage language,
  }) async {
    _checkAvailable();
    final json = await _get('/tv/$seriesId/season/$season', {
      'language': _languageTag(language),
    });
    return parseSeason(json, season);
  }

  @override
  Future<List<TitleSummary>> trending(
    CatalogKind kind, {
    required MetadataLanguage language,
    int page = 1,
  }) async {
    _checkAvailable();
    final type = tmdbType(kind);
    if (page < 1) throw RangeError.value(page, 'page', 'Pages start at 1');
    // TMDB refuses the pages past the last one, which hold nothing anyway.
    if (page > _lastPage) return const [];
    final json = await _get('/trending/$type/week', {
      'language': _languageTag(language),
      'page': '$page',
    });
    return parseTitleList(json, kind, 'trending');
  }

  @override
  Future<List<PersonSummary>> searchPeople(
    String name, {
    required MetadataLanguage language,
  }) async {
    _checkAvailable();
    final query = name.trim();
    if (query.isEmpty) return const [];
    final json = await _get('/search/person', {
      'query': query,
      'include_adult': 'false',
      'language': _languageTag(language),
    });
    return parsePeople(json);
  }

  @override
  Future<List<PersonCredit>> credits(
    int personId, {
    required MetadataLanguage language,
  }) async {
    _checkAvailable();
    final json = await _get('/person/$personId/combined_credits', {
      'language': _languageTag(language),
    });
    return parseCredits(json);
  }

  /// Closes the network connections. The service cannot be used afterwards.
  void close() => _dio.close(force: true);

  void _checkAvailable() {
    if (!isAvailable) throw const MetadataFailure.unavailable();
  }

  /// `fr-FR`: the language, and the country for the titles of releases.
  static String _languageTag(MetadataLanguage language) {
    final code = language.language.toLowerCase();
    final country = language.country.toUpperCase();
    return country.isEmpty ? code : '$code-$country';
  }

  /// Asks TMDB for [path] with [query], and returns the JSON object of its
  /// answer.
  Future<Map<String, Object?>> _get(
    String path,
    Map<String, String> query,
  ) async {
    final Response<List<int>> response;
    try {
      response = await _dio.getUri<List<int>>(
        Uri.https(_host, '$_version$path', {'api_key': _apiKey, ...query}),
      );
    } on DioException catch (error) {
      throw _failure(error, path);
    }
    final body = response.data ?? const <int>[];
    final Object? json;
    try {
      json = body.length < _longAnswer
          ? _decode(body)
          : await Isolate.run(_decodeJob(body));
    } on FormatException {
      throw MetadataFailure.unreadable(
        '$path: not valid JSON: ${_excerpt(body)}',
      );
    }
    if (json is! Map<String, Object?>) {
      throw MetadataFailure.unreadable('$path: not a JSON object.');
    }
    return json;
  }

  /// The failure meant by [error], logged without the key.
  MetadataFailure _failure(DioException error, String path) {
    final response = error.response;
    final status = response?.statusCode;
    final failure = switch (status) {
      _ when error.type != DioExceptionType.badResponse || response == null =>
        const MetadataFailure.unreachable(),
      401 => const MetadataFailure.unavailable(),
      404 => const MetadataFailure.notFound(),
      429 => MetadataFailure.tooManyRequests(
        retryAfter: _retryAfter(response.headers),
      ),
      final int code when code >= 500 => const MetadataFailure.unreachable(),
      _ => MetadataFailure.unreadable('$path: HTTP $status'),
    };
    _log.log(
      failure is MetadataUnavailable ? Level.WARNING : Level.INFO,
      _redactor.redact(
        '$path: ${status == null ? error.type.name : 'HTTP $status'}',
      ),
    );
    return failure;
  }

  /// The wait asked in the `Retry-After` header, when given in seconds.
  static Duration? _retryAfter(Headers headers) {
    final seconds = int.tryParse(
      headers['retry-after']?.firstOrNull?.trim() ?? '',
    );
    return seconds == null || seconds < 0 ? null : Duration(seconds: seconds);
  }

  /// The beginning of an answer, redacted, for the logs.
  ///
  /// Redacted before it is cut, so that no piece of a secret is left at the
  /// cut: a secret that starts in the excerpt ends well within the bytes
  /// read.
  String _excerpt(List<int> body) {
    const read = 1024;
    const kept = 120;
    final text = _redactor.redact(
      utf8
          .decode(
            body.length > read ? body.sublist(0, read) : body,
            allowMalformed: true,
          )
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim(),
    );
    return text.length > kept ? text.substring(0, kept) : text;
  }
}

/// From this length, in bytes, an answer is decoded on another isolate.
const int _longAnswer = 32 * 1024;

Object? _decode(List<int> body) =>
    const Utf8Decoder(allowMalformed: true)
        .fuse(const JsonDecoder())
        .convert(body);

/// What decodes [body] on another isolate. It is made here, out of the
/// class: a function made in a method would carry along what that method
/// holds, the open connections among them, which cannot go to another
/// isolate (CLAUDE.md, « Travail lourd »).
Object? Function() _decodeJob(List<int> body) =>
    () => _decode(body);

import 'package:dio/dio.dart';
import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_metadata/src/tmdb_json.dart';

final _log = Logger('WikidataPressRatingService');

/// The ratings of the press from Wikidata, which is in the public domain:
/// Rotten Tomatoes and Metacritic give theirs to no free app (DECISIONS.md,
/// point 5).
final class WikidataPressRatingService implements PressRatingService {
  /// Creates the service. [userAgent] names the app: Wikidata refuses the
  /// others. It owns [dio] and closes it in [close].
  new({
    required String userAgent,
    Dio? dio,
    Duration connectTimeout = const Duration(seconds: 10),
    Duration receiveTimeout = const Duration(seconds: 10),
  }) : _dio = dio ?? Dio() {
    _dio.options = _dio.options.copyWith(
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
      headers: {..._dio.options.headers, 'user-agent': userAgent},
    );
  }

  static const _host = 'www.wikidata.org';
  static const _path = '/w/api.php';

  // The properties and the items of Wikidata read here.
  static const _tmdbMovie = 'P4947';
  static const _tmdbSeries = 'P4983';
  static const _score = 'P444';
  static const _scoreBy = 'P447';
  static const _method = 'P459';
  static const _date = 'P585';
  static const _rottenTomatoes = 'Q105584';
  static const _tomatometer = 'Q108403393';
  static const _metacritic = 'Q150248';
  static const _metascore = 'Q106515043';

  static final _percent = RegExp(r'^(\d{1,3})\s?%$');
  static final _outOf100 = RegExp(r'^(\d{1,3})\s?/\s?100$');

  final Dio _dio;

  @override
  Future<PressRatings> ratings(CatalogKind kind, int id) async {
    final property = kind == CatalogKind.movie ? _tmdbMovie : _tmdbSeries;
    final found = await _get({
      'action': 'query',
      'list': 'search',
      'srsearch': 'haswbstatement:$property=$id',
      'srnamespace': '0',
      'srlimit': '1',
      'srinfo': '',
      'srprop': '',
    });
    final item = readObjects(readObject(found['query'])['search']).firstOrNull;
    final entity = readText(item?['title']);
    if (entity == null) return const PressRatings();
    final claims = await _get({
      'action': 'wbgetclaims',
      'entity': entity,
      'property': _score,
    });
    final scores = readObjects(readObject(claims['claims'])[_score]);
    return PressRatings(
      rottenTomatoes: _best(scores, _rottenTomatoes, _tomatometer, _percent),
      metacritic: _best(scores, _metacritic, _metascore, _outOf100),
    );
  }

  /// Closes the network connections. The service cannot be used afterwards.
  void close() => _dio.close(force: true);

  /// The score [by] gives, among [scores]: the one Wikidata prefers, else
  /// the latest. A site also has a rating of its viewers, or an average:
  /// only what [method] and [written] recognize is the score of the press.
  static int? _best(
    List<Map<String, Object?>> scores,
    String by,
    String method,
    RegExp written,
  ) {
    ({bool preferred, String date, int value})? best;
    for (final score in scores) {
      final rank = score['rank'];
      if (rank == 'deprecated') continue;
      final text = readText(_value(readObject(score['mainsnak'])));
      final value = int.tryParse(written.firstMatch(text ?? '')?[1] ?? '');
      if (value == null || value > 100) continue;
      final qualifiers = readObject(score['qualifiers']);
      if (!_items(qualifiers[_scoreBy]).contains(by)) continue;
      final methods = _items(qualifiers[_method]);
      if (methods.isNotEmpty && !methods.contains(method)) continue;
      final date = readObjects(qualifiers[_date])
          .map((snak) => readText(readObject(_value(snak))['time']))
          .nonNulls
          .firstOrNull;
      final read = (
        preferred: rank == 'preferred',
        // Written +2025-07-14T00:00:00Z: later sorts after.
        date: date ?? '',
        value: value,
      );
      if (best == null ||
          (read.preferred && !best.preferred) ||
          (read.preferred == best.preferred &&
              read.date.compareTo(best.date) > 0)) {
        best = read;
      }
    }
    return best?.value;
  }

  static Object? _value(Map<String, Object?> snak) =>
      readObject(snak['datavalue'])['value'];

  static List<String> _items(Object? snaks) => [
    for (final snak in readObjects(snaks))
      ?readText(readObject(_value(snak))['id']),
  ];

  Future<Map<String, Object?>> _get(Map<String, String> query) async {
    final Object? body;
    try {
      final response = await _dio.getUri<Object?>(
        Uri.https(_host, _path, {...query, 'format': 'json'}),
      );
      body = response.data;
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      _log.info(status == null ? error.type.name : 'HTTP $status');
      throw switch (status) {
        429 => const MetadataFailure.tooManyRequests(),
        final int code when code < 500 => MetadataFailure.unreadable(
          'HTTP $code',
        ),
        _ => const MetadataFailure.unreachable(),
      };
    }
    final json = readObject(body);
    // Wikidata answers its errors with the status 200.
    if (json.isEmpty || json.containsKey('error')) {
      _log.info('Not an answer');
      throw const MetadataFailure.unreadable('Not an answer of Wikidata');
    }
    return json;
  }
}

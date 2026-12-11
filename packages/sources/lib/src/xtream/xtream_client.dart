import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sources/src/http/requests.dart';
import 'package:screen_one_sources/src/json_object_splitter.dart';
import 'package:screen_one_sources/src/xtream/xtream_details.dart';
import 'package:screen_one_sources/src/xtream/xtream_parsers.dart';

final _log = Logger('XtreamClient');

/// Talks to a provider through the Xtream Codes API.
///
/// - Every request tries the main server first, then the backup servers, and
///   remembers the last one that answered (DECISIONS.md, point 3).
/// - Lists are read as they arrive, one entry at a time, never whole.
/// - Failures are [SourceFailure]s; none of them carries a URL, a credential
///   or a server name. The credentials and the server names are registered in
///   the [Redactor] given to the constructor, which hides them in every log.
final class XtreamClient {
  /// Creates a client for [source].
  ///
  /// [userAgent] is sent when the source does not require its own. The
  /// client owns [dio] and closes it in [close].
  new({
    required XtreamSource source,
    required Redactor redactor,
    required this._clock,
    String userAgent = defaultUserAgent,
    Dio? dio,
    Duration connectTimeout = const Duration(seconds: 10),
    Duration receiveTimeout = const Duration(seconds: 60),
  }) : _source = source,
       _redactor = redactor,
       _dio = dio ?? Dio() {
    if (source.servers.isEmpty) {
      throw ArgumentError('An Xtream Codes source needs at least one server.');
    }
    redactor
      ..addSecret(source.username)
      ..addSecret(source.password);
    for (final server in source.servers) {
      redactor.addSecret(server.host);
    }
    _dio.options = _dio.options.copyWith(
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
      headers: {'User-Agent': source.userAgent ?? userAgent},
    );
  }

  /// The User-Agent sent when the source does not require its own.
  static const defaultUserAgent = 'ScreenOne';

  final XtreamSource _source;
  final Redactor _redactor;
  final Clock _clock;
  final Dio _dio;

  /// Index of the last server that answered, tried first next time.
  var _serverIndex = 0;

  /// What the provider says about the subscription, whatever its state.
  ///
  /// Throws [InvalidCredentials] when the provider refuses the credentials,
  /// [ServerUnreachable] when no server answers, and [UnexpectedResponse]
  /// when the answer is not an account.
  Future<AccountInfo> account({CancelToken? cancelToken}) async {
    final response = await _get<Uint8List>(
      const {},
      ResponseType.bytes,
      cancelToken,
    );
    final body = response.data ?? Uint8List(0);
    final Object? json;
    try {
      json = const Utf8Decoder(allowMalformed: true)
          .fuse(const JsonDecoder())
          .convert(body);
    } on FormatException {
      throw SourceFailure.unexpectedResponse(
        'The account information is not valid JSON: '
        '${_excerpt(body)}',
      );
    }
    if (json is! Map<String, Object?>) {
      throw const SourceFailure.unexpectedResponse(
        'The account information is not a JSON object.',
      );
    }
    return parseAccount(json);
  }

  /// Checks that the subscription can be used, and returns its information.
  ///
  /// Throws [SubscriptionExpired] or [SubscriptionSuspended] when it cannot,
  /// on top of the failures of [account].
  Future<AccountInfo> ensureAccess({CancelToken? cancelToken}) async {
    final info = await account(cancelToken: cancelToken);
    if (info.status == AccountStatus.suspended) {
      throw const SourceFailure.subscriptionSuspended();
    }
    final expiresAt = info.expiresAt;
    if (info.status == AccountStatus.expired ||
        (expiresAt != null && !expiresAt.isAfter(_clock.now()))) {
      throw SourceFailure.subscriptionExpired(endedAt: expiresAt);
    }
    return info;
  }

  /// The categories of one part of the catalog.
  Stream<CatalogCategory> categories(
    CatalogKind kind, {
    CancelToken? cancelToken,
  }) => _list(
    switch (kind) {
      CatalogKind.live => 'get_live_categories',
      CatalogKind.movie => 'get_vod_categories',
      CatalogKind.series => 'get_series_categories',
    },
    (json) => parseCategory(json, kind),
    cancelToken,
  );

  /// Every live channel.
  Stream<LiveEntry> liveEntries({CancelToken? cancelToken}) =>
      _list('get_live_streams', parseLiveEntry, cancelToken);

  /// Every movie.
  Stream<MovieEntry> movies({CancelToken? cancelToken}) =>
      _list('get_vod_streams', parseMovieEntry, cancelToken);

  /// Every series, without its seasons and episodes.
  Stream<SeriesEntry> series({CancelToken? cancelToken}) =>
      _list('get_series', parseSeriesEntry, cancelToken);

  /// The detailed page of a movie: its TMDB identifier, its summary, its
  /// cast and what its file holds (DECISIONS.md, point 6). To ask when the
  /// page of a movie opens, not for the whole catalog.
  ///
  /// A movie the provider says nothing about gives a [MovieInfo] with only
  /// [streamId]. Throws [ServerUnreachable] when no server answers,
  /// [UnexpectedResponse] when the answer is not a page, and
  /// [SourceRequestCancelled] when [cancelToken] is cancelled.
  Future<MovieInfo> movieInfo(int streamId, {CancelToken? cancelToken}) =>
      _details(
        {'action': 'get_vod_info', 'vod_id': '$streamId'},
        'movie',
        _movieReader(streamId),
        cancelToken,
      );

  /// The detailed page of a series: its seasons and its episodes, sorted by
  /// season then by number.
  ///
  /// A series the provider says nothing about gives a [SeriesInfo] with
  /// only [seriesId]. Fails like [movieInfo].
  Future<SeriesInfo> seriesInfo(int seriesId, {CancelToken? cancelToken}) =>
      _details(
        {'action': 'get_series_info', 'series_id': '$seriesId'},
        'series',
        _seriesReader(seriesId),
        cancelToken,
      );

  /// Address of the video of a live channel, on the last server that
  /// answered. MPEG-TS by default, the format every server offers.
  Uri liveUrl(int streamId, {String extension = 'ts'}) =>
      _videoUrl('live', '$streamId.$extension');

  /// Address of the video of a movie, on the last server that answered.
  Uri movieUrl(MovieEntry movie) => _videoUrl(
    'movie',
    '${movie.streamId}.${movie.containerExtension ?? 'mp4'}',
  );

  /// Address of the video of an episode, on the last server that answered.
  Uri episodeUrl(ProviderEpisode episode) =>
      _videoUrl('series', '${episode.id}.${episode.extension ?? 'mp4'}');

  /// Addresses of the provider's TV guide (XMLTV), one per server, starting
  /// with the last one that answered. To read with an XmltvClient.
  List<Uri> get guideUrls {
    final servers = _source.servers;
    return [
      for (var i = 0; i < servers.length; i++)
        _fileUrl(servers[(_serverIndex + i) % servers.length], 'xmltv.php'),
    ];
  }

  /// Closes the network connections. The client cannot be used afterwards.
  void close() => _dio.close(force: true);

  Uri _videoUrl(String kind, String file) {
    final server = _source.servers[_serverIndex];
    return server.replace(
      pathSegments: [
        ...server.pathSegments,
        kind,
        _source.username,
        _source.password,
        file,
      ],
    );
  }

  Uri _apiUrl(Uri server, Map<String, String> query) =>
      _fileUrl(server, 'player_api.php', query);

  /// [file] on [server], with the credentials in the query.
  Uri _fileUrl(
    Uri server,
    String file, [
    Map<String, String> query = const {},
  ]) => server.replace(
    pathSegments: [...server.pathSegments, file],
    queryParameters: {
      'username': _source.username,
      'password': _source.password,
      ...query,
    },
  );

  /// Sends a request to the last server that answered, then to the others in
  /// order while they do not answer.
  Future<Response<T>> _get<T>(
    Map<String, String> query,
    ResponseType responseType,
    CancelToken? cancelToken,
  ) async {
    final (response, index) = await getFromFirstAnswering<T>(
      _dio,
      [for (final server in _source.servers) _apiUrl(server, query)],
      responseType: responseType,
      first: _serverIndex,
      cancelToken: cancelToken,
    );
    _serverIndex = index;
    return response;
  }

  /// Asks for the detailed page of a movie or a series, [what], and reads it
  /// with [read]. A long answer is read on another isolate.
  Future<T> _details<T extends Object>(
    Map<String, String> query,
    String what,
    T Function(Object? json) read,
    CancelToken? cancelToken,
  ) async {
    final response = await _get<Uint8List>(
      query,
      ResponseType.bytes,
      cancelToken,
    );
    final body = response.data ?? Uint8List(0);
    final T? details;
    try {
      details = body.length < _longAnswer
          ? _readDetails(body, read)
          : await Isolate.run(_detailsJob(body, read));
    } on FormatException {
      throw SourceFailure.unexpectedResponse(
        'The details of the $what are not valid JSON: ${_excerpt(body)}',
      );
    }
    if (details == null) {
      throw SourceFailure.unexpectedResponse(
        'The details of the $what are not a JSON object: ${_excerpt(body)}',
      );
    }
    return details;
  }

  Stream<T> _list<T>(
    String action,
    T? Function(Map<String, Object?> json) parse,
    CancelToken? cancelToken,
  ) async* {
    final response = await _get<ResponseBody>(
      {'action': action},
      ResponseType.stream,
      cancelToken,
    );
    yield* guardList(_parse(response.data!.stream, action, parse), action);
  }

  Stream<T> _parse<T>(
    Stream<Uint8List> body,
    String action,
    T? Function(Map<String, Object?> json) parse,
  ) async* {
    final splitter = JsonObjectSplitter();
    var rejected = 0;
    await for (final chunk in body) {
      for (final json in splitter.add(chunk)) {
        final item = parse(json);
        if (item == null) {
          rejected++;
        } else {
          yield item;
        }
      }
    }
    splitter.close();
    final skipped = rejected + splitter.skipped;
    if (skipped > 0) {
      _log.warning('$action: $skipped entries skipped (unreadable).');
    }
  }

  /// The beginning of a response, redacted, to help the provider diagnose.
  ///
  /// The whole response is redacted before it is cut: cut first, a secret
  /// across the cut would lose its end, no longer be recognized, and leave
  /// its beginning in the excerpt.
  String _excerpt(Uint8List body) {
    final text = _redactor
        .redact(utf8.decode(body, allowMalformed: true))
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return String.fromCharCodes(text.runes.take(_excerptLength));
  }
}

/// Length of the excerpt of a response in an error message, in characters.
const int _excerptLength = 120;

/// Size from which a detailed page is read on another isolate: the page of
/// a long series runs to megabytes, too much to decode between two frames.
const int _longAnswer = 64 * 1024;

final Converter<List<int>, Object?> _utf8Json = const Utf8Decoder(
  allowMalformed: true,
).fuse(const JsonDecoder());

// The functions below are top-level, not methods: what runs on another
// isolate must not carry the client, its connections and its secrets.

MovieInfo Function(Object? json) _movieReader(int streamId) =>
    (json) => readMovieInfo(json, streamId: streamId);

SeriesInfo Function(Object? json) _seriesReader(int seriesId) =>
    (json) => readSeriesInfo(json, seriesId: seriesId);

T? Function() _detailsJob<T extends Object>(
  Uint8List body,
  T Function(Object? json) read,
) =>
    () => _readDetails(body, read);

/// Decodes a detailed page and reads it with [read]. An empty answer, `null`
/// or `[]` is a page with nothing in it; returns null when the answer is
/// another value than an object. Throws a [FormatException] when it is not
/// JSON.
T? _readDetails<T extends Object>(
  Uint8List body,
  T Function(Object? json) read,
) {
  final json = body.every(_isBlank) ? null : _utf8Json.convert(body);
  return json == null || json is Map || (json is List && json.isEmpty)
      ? read(json)
      : null;
}

/// Whether [byte] is a space, a tab or a line break.
bool _isBlank(int byte) =>
    byte == 0x20 || byte == 0x09 || byte == 0x0a || byte == 0x0d;

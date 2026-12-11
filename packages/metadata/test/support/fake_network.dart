import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Answers a request in place of TMDB.
typedef Answer = Future<ResponseBody> Function(RequestOptions request);

/// Replaces the network in tests: every request goes to [answer], and is
/// kept in [requests].
final class FakeNetwork implements HttpClientAdapter {
  /// Creates a network where every request gets [answer].
  new(this.answer);

  /// Answers each request.
  Answer answer;

  /// Every request received, in order.
  final requests = <RequestOptions>[];

  /// Whether [close] was called.
  bool closed = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return answer(options);
  }

  @override
  void close({bool force = false}) => closed = true;
}

/// A JSON answer.
Future<ResponseBody> jsonAnswer(
  Object? value, {
  int status = 200,
  Map<String, List<String>> headers = const {},
}) => textAnswer(jsonEncode(value), status: status, headers: headers);

/// A text answer, sent in chunks of 7 bytes to cross every boundary.
Future<ResponseBody> textAnswer(
  String text, {
  int status = 200,
  Map<String, List<String>> headers = const {},
}) async {
  const chunkSize = 7;
  final bytes = utf8.encode(text);
  return ResponseBody(
    Stream.fromIterable([
      for (var i = 0; i < bytes.length; i += chunkSize)
        Uint8List.sublistView(bytes, i, min(i + chunkSize, bytes.length)),
    ]),
    status,
    headers: {
      Headers.contentTypeHeader: ['application/json;charset=utf-8'],
      ...headers,
    },
  );
}

/// A server that does not answer. Its message names the whole request, key
/// included, as a careless library could.
Future<ResponseBody> noAnswer(RequestOptions request) => Future.error(
  DioException.connectionError(
    requestOptions: request,
    reason: 'Connection refused: ${request.uri}',
  ),
);

/// A server too slow to answer.
Future<ResponseBody> tooSlow(RequestOptions request) => Future.error(
  DioException.receiveTimeout(
    timeout: const Duration(seconds: 20),
    requestOptions: request,
  ),
);

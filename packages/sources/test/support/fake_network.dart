import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Answers a request in place of a server.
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
Future<ResponseBody> jsonAnswer(Object? value, {int status = 200}) =>
    textAnswer(jsonEncode(value), status: status);

/// A text answer, sent in chunks of [chunkSize] bytes to cross every
/// boundary.
Future<ResponseBody> textAnswer(
  String text, {
  int status = 200,
  int chunkSize = 7,
}) async {
  final bytes = utf8.encode(text);
  return ResponseBody(
    Stream.fromIterable([
      for (var i = 0; i < bytes.length; i += chunkSize)
        Uint8List.sublistView(bytes, i, min(i + chunkSize, bytes.length)),
    ]),
    status,
  );
}

/// A server that does not answer.
Future<ResponseBody> noAnswer(RequestOptions request) => Future.error(
  DioException.connectionError(
    requestOptions: request,
    reason: 'Connection refused',
  ),
);

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';

final _log = Logger('sources');

/// Sends a GET request to each address of [urls] in turn, starting at
/// [first], until one answers. Returns the answer and the index of the
/// address that gave it.
///
/// An address that does not answer, or answers with a server error (5xx),
/// is skipped. Throws [ServerUnreachable] when none answers,
/// [UnexpectedResponse] when one refuses the request (4xx) and
/// [SourceRequestCancelled] when [cancelToken] is cancelled.
Future<(Response<T>, int)> getFromFirstAnswering<T>(
  Dio dio,
  List<Uri> urls, {
  required ResponseType responseType,
  int first = 0,
  CancelToken? cancelToken,
}) async {
  for (var attempt = 0; attempt < urls.length; attempt++) {
    final index = (first + attempt) % urls.length;
    try {
      final response = await dio.getUri<T>(
        urls[index],
        options: Options(responseType: responseType),
        cancelToken: cancelToken,
      );
      return (response, index);
    } on DioException catch (error) {
      if (error.type == DioExceptionType.cancel) {
        throw const SourceFailure.cancelled();
      }
      final status = error.response?.statusCode;
      if (error.type == DioExceptionType.badResponse &&
          status != null &&
          status < 500) {
        throw SourceFailure.unexpectedResponse('HTTP $status');
      }
      _log.info(
        'Address ${index + 1} of ${urls.length} did not answer: '
        '${error.type.name}',
      );
    }
  }
  throw const SourceFailure.serverUnreachable();
}

/// Passes on the items of [body], a list being received, and turns the
/// failures met on the way into [SourceFailure]s.
///
/// [what] names the list in the failure details, without any address.
Stream<T> guardList<T>(Stream<T> body, String what) async* {
  try {
    // `await for`, not `yield*`: errors of a `yield*` stream are passed on
    // as they are, without reaching the `catch` clauses below.
    await for (final item in body) {
      yield item;
    }
  } on FormatException catch (error) {
    throw SourceFailure.unexpectedResponse('$what: ${error.message}');
  } on DioException catch (error) {
    if (error.type == DioExceptionType.cancel) {
      throw const SourceFailure.cancelled();
    }
    throw const SourceFailure.serverUnreachable();
  } on IOException {
    // The connection dropped in the middle of the list.
    throw const SourceFailure.serverUnreachable();
  }
}

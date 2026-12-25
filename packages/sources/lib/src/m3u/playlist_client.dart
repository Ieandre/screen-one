import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sources/src/http/link_secrets.dart';
import 'package:screen_one_sources/src/http/requests.dart';
import 'package:screen_one_sources/src/m3u/m3u_reader.dart';

final _log = Logger('PlaylistClient');

/// Downloads and reads a playlist (M3U).
///
/// - It tries the main link first, then the backup links, and remembers the
///   last one that answered (DECISIONS.md, point 3).
/// - The playlist is read as it arrives, one entry at a time, never whole.
/// - Failures are [SourceFailure]s; none of them carries an address. The
///   parts of the links where credentials sit (server, user info, query
///   values, folders of the path) are registered in the [Redactor] given to
///   the constructor.
final class PlaylistClient {
  /// Creates a client for [source].
  ///
  /// [userAgent] is sent when the source does not require its own. The
  /// client owns [dio] and closes it in [close].
  new({
    required PlaylistSource source,
    required Redactor redactor,
    String userAgent = 'ScreenOne',
    Dio? dio,
    Duration connectTimeout = const Duration(seconds: 10),
    Duration receiveTimeout = const Duration(seconds: 60),
  }) : _source = source,
       _dio = dio ?? Dio() {
    if (source.playlists.isEmpty) {
      throw ArgumentError('A playlist source needs at least one link.');
    }
    for (final link in [...source.playlists, ...source.guides]) {
      addLinkSecrets(redactor, link);
    }
    _dio.options = _dio.options.copyWith(
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
      headers: {'User-Agent': source.userAgent ?? userAgent},
    );
  }

  final PlaylistSource _source;
  final Dio _dio;

  /// Index of the last link that answered, tried first next time.
  var _linkIndex = 0;

  /// Every entry of the playlist.
  ///
  /// Once the playlist is read, [onGuideUrls] receives the TV guide links it
  /// announces, if any. With [headOnly], it stops before the first entry.
  Stream<PlaylistEntry> entries({
    void Function(List<Uri> guideUrls)? onGuideUrls,
    CancelToken? cancelToken,
    bool headOnly = false,
  }) async* {
    final (response, index) = await getFromFirstAnswering<ResponseBody>(
      _dio,
      _source.playlists,
      responseType: ResponseType.stream,
      first: _linkIndex,
      cancelToken: cancelToken,
    );
    _linkIndex = index;
    yield* guardList(
      _read(response.data!.stream, onGuideUrls, headOnly: headOnly),
      'playlist',
    );
  }

  /// The TV guide links the playlist announces before its first entry,
  /// without reading the rest.
  Future<List<Uri>> guideUrls({CancelToken? cancelToken}) async {
    var announced = const <Uri>[];
    final head = entries(
      onGuideUrls: (urls) => announced = urls,
      cancelToken: cancelToken,
      headOnly: true,
    );
    await head.drain<void>();
    return announced;
  }

  /// Closes the network connections. The client cannot be used afterwards.
  void close() => _dio.close(force: true);

  Stream<PlaylistEntry> _read(
    Stream<Uint8List> body,
    void Function(List<Uri> guideUrls)? onGuideUrls, {
    required bool headOnly,
  }) async* {
    final reader = M3uReader();
    final lines = body
        .cast<List<int>>()
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter());
    await for (final line in lines) {
      final entry = reader.addLine(line);
      if (entry == null) continue;
      if (headOnly) break;
      yield entry;
    }
    reader.close();
    if (reader.skipped > 0) {
      _log.warning('playlist: ${reader.skipped} entries skipped (unreadable).');
    }
    if (reader.guideUrls.isNotEmpty) onGuideUrls?.call(reader.guideUrls);
  }
}

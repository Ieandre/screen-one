import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sources/src/http/link_secrets.dart';
import 'package:screen_one_sources/src/http/requests.dart';
import 'package:screen_one_sources/src/xmltv/xmltv_reader.dart';
import 'package:xml/xml_events.dart';

final _log = Logger('XmltvClient');

/// The part of the guide kept: from yesterday at midnight to the end of
/// D+3, in local time (DECISIONS.md, point 3).
({DateTime from, DateTime until}) guideWindow(DateTime now) {
  final local = now.toLocal();
  return (
    from: DateTime(local.year, local.month, local.day - 1),
    until: DateTime(local.year, local.month, local.day + 4),
  );
}

/// Downloads and reads TV guides in the XMLTV format.
///
/// - The guide is read as it arrives, never whole, and only the part
///   between yesterday and D+3 is kept ([guideWindow]).
/// - Compressed guides (`.xml.gz`) are recognized by their content.
/// - Failures are [SourceFailure]s; none of them carries an address. The
///   secret parts of each guide link are registered in the [Redactor] given
///   to the constructor.
final class XmltvClient {
  /// Creates a guide client.
  ///
  /// [userAgent] is sent with every request: the source's own when it
  /// requires one. The client owns [dio] and closes it in [close].
  new({
    required this._redactor,
    required this._clock,
    String userAgent = 'ScreenOne',
    Dio? dio,
    Duration connectTimeout = const Duration(seconds: 10),
    Duration receiveTimeout = const Duration(seconds: 60),
  }) : _dio = dio ?? Dio() {
    _dio.options = _dio.options.copyWith(
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
      headers: {'User-Agent': userAgent},
    );
  }

  final Redactor _redactor;
  final Clock _clock;
  final Dio _dio;

  /// The channels, then the programs, of one guide.
  ///
  /// [links] are addresses of the same guide, tried in order until one
  /// answers: one per server of an Xtream Codes provider, or a single link.
  /// Only the channels that [keepChannel] accepts, and their programs, are
  /// kept.
  Stream<GuideItem> read(
    List<Uri> links, {
    bool Function(String channelId)? keepChannel,
    CancelToken? cancelToken,
  }) async* {
    if (links.isEmpty) throw ArgumentError('A guide needs at least one link.');
    for (final link in links) {
      addLinkSecrets(_redactor, link);
    }
    final (response, _) = await getFromFirstAnswering<ResponseBody>(
      _dio,
      links,
      responseType: ResponseType.stream,
      cancelToken: cancelToken,
    );
    final window = guideWindow(_clock.now());
    final reader = XmltvReader(
      from: window.from,
      until: window.until,
      keepChannel: keepChannel,
    );
    yield* guardList(_read(response.data!.stream, reader), 'guide');
  }

  /// Closes the network connections. The client cannot be used afterwards.
  void close() => _dio.close(force: true);

  Stream<GuideItem> _read(Stream<Uint8List> body, XmltvReader reader) async* {
    await for (final events in _uncompressed(body).toXmlEvents()) {
      for (final item in reader.add(events)) {
        yield item;
      }
    }
    reader.close();
    if (reader.skipped > 0) {
      _log.warning('guide: ${reader.skipped} programs skipped (unreadable).');
    }
  }
}

/// [body], uncompressed when it is in the gzip format.
///
/// Servers send `.xml.gz` guides as plain files, without saying they are
/// compressed: the format is recognized by its first two bytes.
Stream<List<int>> _uncompressed(Stream<Uint8List> body) async* {
  final chunks = StreamIterator(body);
  try {
    final head = BytesBuilder();
    while (head.length < 2 && await chunks.moveNext()) {
      head.add(chunks.current);
    }
    final first = head.takeBytes();
    Stream<List<int>> whole() async* {
      yield first;
      while (await chunks.moveNext()) {
        yield chunks.current;
      }
    }

    final isGzip = first.length >= 2 && first[0] == 0x1f && first[1] == 0x8b;
    yield* isGzip ? whole().transform(gzip.decoder) : whole();
  } finally {
    await chunks.cancel();
  }
}

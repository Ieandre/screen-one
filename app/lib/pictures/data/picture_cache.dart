import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';

final _log = Logger('PictureCache');

/// A picture could not be had: the address does not answer, or what it
/// gives is not a picture. Names no address: it may be the provider's.
final class PictureUnavailable implements Exception {
  /// A picture that could not be had, for a [reason] without any address.
  const new(this.reason);

  /// Why, without any address.
  final String reason;

  @override
  String toString() => 'PictureUnavailable: $reason';
}

/// The pictures shown by the app, logos and posters, kept on the disk of
/// the device so that each is downloaded once (DECISIONS.md, point 9).
///
/// - Each picture is a file of [_folder], named after a hash of its
///   address. The database indexes them: address, size, last shown.
/// - Past [capacity], the pictures shown the longest ago are deleted.
/// - At most [parallel] pictures are downloaded at once: the network is
///   shared with the video.
final class PictureCache {
  /// A cache of pictures in [_folder], indexed by [_index].
  new({
    required this._folder,
    required this._index,
    required this._clock,
    Dio? dio,
    this.capacity = 200 * 1024 * 1024,
    this.largest = 8 * 1024 * 1024,
    this.parallel = 4,
    Duration timeout = const Duration(seconds: 15),
  }) : _dio = dio ?? Dio() {
    _dio.options
      ..connectTimeout = timeout
      ..receiveTimeout = timeout
      ..headers['User-Agent'] = 'ScreenOne'
      ..responseType = ResponseType.stream;
  }

  /// The most bytes the pictures may take on the disk: 200 MB, decided by
  /// the project's owner.
  final int capacity;

  /// The largest picture kept, in bytes: a larger one is not a logo nor a
  /// poster.
  final int largest;

  /// How many pictures may be downloaded at once.
  final int parallel;

  final Directory _folder;
  final PictureIndex _index;
  final Clock _clock;
  final Dio _dio;

  /// The pictures being had, by address: each is downloaded once.
  final _pending = <Uri, Future<Uint8List>>{};

  /// The downloads waiting for their turn.
  final _queue = Queue<Completer<void>>();
  var _downloading = 0;

  /// The bytes of the pictures kept, once read from the index.
  int? _size;

  /// A shown picture is noted as shown again once a day at most: showing
  /// it does not write to the database each time.
  static const _showingStep = Duration(days: 1);

  /// The bytes of the picture of [url]: from the disk if it was kept, else
  /// downloaded, then kept.
  ///
  /// Throws [PictureUnavailable] when it cannot be had.
  Future<Uint8List> bytes(Uri url) =>
      _pending[url] ??= _bytes(url)
          .onError<PictureUnavailable>((failure, stack) {
            // Common: logos of providers often point to nothing.
            _log.fine('A picture could not be had: ${failure.reason}');
            Error.throwWithStackTrace(failure, stack);
          })
          // A block: `remove` gives back this very future, which
          // `whenComplete` would then wait for.
          .whenComplete(() {
            unawaited(_pending.remove(url));
          });

  Future<Uint8List> _bytes(Uri url) async {
    if (!url.isScheme('http') && !url.isScheme('https')) {
      throw const PictureUnavailable('not a web address');
    }
    final key = pictureKey(url);
    final file = _file(key);
    final kept = await _index.find(key);
    if (kept != null && kept.url == url) {
      try {
        final bytes = await file.readAsBytes();
        final now = _clock.now();
        if (now.difference(kept.usedAt) >= _showingStep) {
          await _index.shown(key, now);
        }
        return bytes;
      } on FileSystemException catch (error) {
        // The system may empty the cache folder: download it again.
        _log.fine('A kept picture is gone: ${error.osError?.errorCode}');
      }
    }
    final bytes = await _download(url);
    await _keep(key, url, bytes, replaced: kept?.bytes ?? 0);
    return bytes;
  }

  Future<Uint8List> _download(Uri url) async {
    await _turn();
    try {
      final response = await _dio.getUri<ResponseBody>(url);
      final body = response.data;
      if (body == null) throw const PictureUnavailable('empty answer');
      final bytes = BytesBuilder(copy: false);
      await for (final chunk in body.stream) {
        bytes.add(chunk);
        if (bytes.length > largest) {
          throw const PictureUnavailable('too large');
        }
      }
      final picture = bytes.takeBytes();
      if (!isPicture(picture)) throw const PictureUnavailable('not a picture');
      return picture;
    } on DioException catch (error) {
      // Its message may name the server: only its type is told.
      final status = error.response?.statusCode;
      throw PictureUnavailable(
        'no answer: ${error.type.name}${status == null ? '' : ' $status'}',
      );
    } finally {
      _done();
    }
  }

  /// Keeps [bytes] under [key], in place of a picture of [replaced] bytes.
  Future<void> _keep(
    String key,
    Uri url,
    Uint8List bytes, {
    required int replaced,
  }) async {
    final file = _file(key);
    final part = File('${file.path}.part');
    await _folder.create(recursive: true);
    // Written aside, then renamed: a file cut short is never read.
    await part.writeAsBytes(bytes, flush: true);
    await part.rename(file.path);
    final size = (_size ??= await _index.size()) - replaced + bytes.length;
    await _index.keep(key, url, bytes.length, _clock.now());
    _size = size;
    if (size > capacity) {
      // A tenth below the cap, so that it is not reached again at once.
      final gone = await _index.shrinkTo(capacity - capacity ~/ 10);
      await _delete(gone);
      _size = await _index.size();
    }
  }

  /// Deletes every picture kept: « Vider le cache des images ».
  Future<void> clear() async {
    await _delete(await _index.clear());
    _size = 0;
  }

  /// Ends the downloads under way.
  void close() => _dio.close(force: true);

  Future<void> _delete(List<String> keys) async {
    for (final key in keys) {
      try {
        await _file(key).delete();
      } on PathNotFoundException {
        // The system may empty the cache folder.
        _log.fine('A picture to delete was already gone');
      }
    }
  }

  File _file(String key) =>
      File('${_folder.path}${Platform.pathSeparator}$key');

  Future<void> _turn() async {
    if (_downloading < parallel) {
      _downloading++;
      return;
    }
    final turn = Completer<void>();
    _queue.add(turn);
    await turn.future;
  }

  void _done() {
    if (_queue.isEmpty) {
      _downloading--;
    } else {
      _queue.removeFirst().complete();
    }
  }
}

/// The name of the file of the picture of [url]: a 64-bit FNV-1a hash of
/// its address, in hexadecimal. Two addresses may share it: the index
/// keeps the address, to tell them apart.
String pictureKey(Uri url) {
  var hash = 0xcbf29ce4 << 32 | 0x84222325;
  for (final byte in utf8.encode(url.toString())) {
    // Integers of the app are 64 bits: the product wraps around.
    hash = (hash ^ byte) * 0x100000001b3;
  }
  String half(int bits) => bits.toRadixString(16).padLeft(8, '0');
  return half(hash >>> 32) + half(hash & 0xffffffff);
}

/// Whether [bytes] begin as a picture Flutter decodes: PNG, JPEG, GIF, WebP
/// or BMP. An error page sent with a 200 is not kept.
bool isPicture(Uint8List bytes) {
  bool startsWith(List<int> start, [int at = 0]) {
    if (bytes.length < at + start.length) return false;
    for (var i = 0; i < start.length; i++) {
      if (bytes[at + i] != start[i]) return false;
    }
    return true;
  }

  return startsWith(const [0x89, 0x50, 0x4e, 0x47]) ||
      startsWith(const [0xff, 0xd8, 0xff]) ||
      startsWith(const [0x47, 0x49, 0x46, 0x38]) ||
      (startsWith(const [0x52, 0x49, 0x46, 0x46]) &&
          startsWith(const [0x57, 0x45, 0x42, 0x50], 8)) ||
      startsWith(const [0x42, 0x4d]);
}

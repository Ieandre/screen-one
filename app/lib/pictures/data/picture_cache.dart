import 'dart:async';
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
/// - The index is read once, then kept in memory: a picture shows without
///   waiting for the database, often busy with the catalog. What changes
///   is noted in it afterwards, one note after the other.
/// - Past [capacity], the pictures shown the longest ago are deleted.
/// - At most [parallel] pictures are downloaded at once, the last asked
///   first: when the remote moves fast, it is the one on the screen.
final class PictureCache {
  /// A cache of pictures in [_folder], indexed by [_index].
  new({
    required this._folder,
    required this._index,
    required this._clock,
    Dio? dio,
    this.capacity = 200 * 1024 * 1024,
    this.largest = 8 * 1024 * 1024,
    this.parallel = 6,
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

  /// The pictures being had, by address: each is downloaded once. One
  /// stays here until it is noted in the index.
  final _pending = <Uri, Future<Uint8List>>{};

  /// The index, read from the database at the first picture asked.
  Future<Map<String, KeptPicture>>? _kept;

  /// The notes of the index, one after the other.
  Future<void> _notes = Future.value();

  /// The downloads waiting for their turn, the last asked last.
  final _queue = <Completer<void>>[];
  var _downloading = 0;

  /// The bytes of the pictures kept, once counted.
  int? _size;

  /// A shown picture is noted as shown again once a day at most: showing
  /// it does not write to the database each time.
  static const _showingStep = Duration(days: 1);

  /// The bytes of the picture of [url]: from the disk if it was kept, else
  /// downloaded, then kept.
  ///
  /// Throws [PictureUnavailable] when it cannot be had.
  Future<Uint8List> bytes(Uri url) {
    if (_pending[url] case final pending?) return pending;
    final had = Completer<Uint8List>();
    _pending[url] = had.future;
    unawaited(_have(url, had));
    return had.future;
  }

  /// Completes once what was asked so far is noted in the index.
  Future<void> settled() async {
    Future<void> notes;
    do {
      notes = _notes;
      await notes;
    } while (!identical(notes, _notes));
  }

  /// Has the picture of [url] for [had], then notes it in the index.
  Future<void> _have(Uri url, Completer<Uint8List> had) async {
    try {
      await _bytes(url, had);
    } on PictureUnavailable catch (failure, stack) {
      // Common: logos of providers often point to nothing.
      _log.fine('A picture could not be had: ${failure.reason}');
      had.completeError(failure, stack);
    } on FileSystemException catch (error, stack) {
      // The disk is full, or the system took the folder.
      _log.warning('A picture could not be read: ${error.osError?.errorCode}');
      if (!had.isCompleted) had.completeError(error, stack);
    } finally {
      unawaited(_pending.remove(url));
    }
  }

  Future<void> _bytes(Uri url, Completer<Uint8List> had) async {
    if (!url.isScheme('http') && !url.isScheme('https')) {
      throw const PictureUnavailable('not a web address');
    }
    final key = pictureKey(url);
    final index = await (_kept ??= _index.all());
    final kept = index[key];
    if (kept != null && kept.url == url) {
      final bytes = await _read(key);
      if (bytes != null) {
        had.complete(bytes);
        final now = _clock.now();
        if (now.difference(kept.usedAt) >= _showingStep) {
          index[key] = (url: url, bytes: kept.bytes, usedAt: now);
          await _note(() => _index.shown(key, now));
        }
        return;
      }
    }
    final bytes = await _download(url);
    had.complete(bytes);
    await _note(() => _keep(index, key, url, bytes));
  }

  /// The bytes kept under [key], or null when the file is gone.
  Future<Uint8List?> _read(String key) async {
    try {
      return await _file(key).readAsBytes();
    } on PathNotFoundException {
      // The system may empty the cache folder: it is downloaded again.
      _log.fine('A kept picture is gone');
      return null;
    }
  }

  /// Notes [note] in the index once the notes before are done: a picture
  /// never waits for them.
  Future<void> _note(Future<void> Function() note) =>
      _notes = _notes.then((_) async {
        try {
          await note();
        } on Object catch (error, stack) {
          // The disk or the database: the picture is shown all the same,
          // and downloaded again the next time.
          _log.warning('A picture could not be kept: $error', error, stack);
        }
      });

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

  /// Keeps [bytes] of [url] under [key], in place of the picture kept there
  /// before, on the disk, in the database and in [index].
  Future<void> _keep(
    Map<String, KeptPicture> index,
    String key,
    Uri url,
    Uint8List bytes,
  ) async {
    final file = _file(key);
    final part = File('${file.path}.part');
    await _folder.create(recursive: true);
    // Written aside, then renamed: a file cut short is never read.
    await part.writeAsBytes(bytes, flush: true);
    await part.rename(file.path);
    final now = _clock.now();
    await _index.keep(key, url, bytes.length, now);
    final size = _sizeOf(index) - (index[key]?.bytes ?? 0) + bytes.length;
    index[key] = (url: url, bytes: bytes.length, usedAt: now);
    _size = size;
    if (size > capacity) {
      // A tenth below the cap, so that it is not reached again at once.
      final gone = await _index.shrinkTo(capacity - capacity ~/ 10);
      gone.forEach(index.remove);
      _size = null;
      await _delete(gone);
    }
  }

  int _sizeOf(Map<String, KeptPicture> index) =>
      _size ??= index.values.fold<int>(0, (size, kept) => size + kept.bytes);

  /// The bytes the pictures kept take on the disk.
  Future<int> size() async => _sizeOf(await (_kept ??= _index.all()));

  /// Deletes every picture kept: « Vider le cache des images ».
  Future<void> clear() async {
    await settled();
    await _delete(await _index.clear());
    (await _kept)?.clear();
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
      // The last asked first: the remote moved on from the others.
      _queue.removeLast().complete();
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

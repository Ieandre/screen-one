import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';

final _log = Logger('ImdbRatingFile');

/// The ratings of IMDb, from the file it publishes for personal and
/// non-commercial use (DECISIONS.md, point 5): each device downloads its
/// own copy, and never passes it on.
///
/// The file holds 1.7 million titles. Those with enough votes are kept in
/// [_file], 8 bytes each, sorted by number: about 5 MB, read on another
/// isolate.
final class ImdbRatingFile implements ImdbRatingService {
  /// The ratings kept in [_file]. It owns [dio] and closes it in [close].
  new(
    this._file, {
    Dio? dio,
    Duration connectTimeout = const Duration(seconds: 10),
    Duration receiveTimeout = const Duration(seconds: 30),
  }) : _dio = dio ?? Dio() {
    _dio.options = _dio.options.copyWith(
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
    );
  }

  final File _file;
  final Dio _dio;

  static final _url = Uri.https('datasets.imdbws.com', '/title.ratings.tsv.gz');

  /// A rating with fewer votes is never shown (DECISIONS.md, point 6).
  static const leastVotes = 50;

  @override
  Future<DateTime?> downloadedAt() async {
    final stat = _file.statSync();
    return stat.type == FileSystemEntityType.notFound ? null : stat.modified;
  }

  @override
  Future<void> download() async {
    final packed = File('${_file.path}.gz');
    try {
      try {
        await _dio.downloadUri(_url, packed.path);
      } on DioException catch (error) {
        final status = error.response?.statusCode;
        _log.info(status == null ? error.type.name : 'HTTP $status');
        throw switch (status) {
          404 => const MetadataFailure.notFound(),
          429 => const MetadataFailure.tooManyRequests(),
          final int code when code < 500 => MetadataFailure.unreadable(
            'HTTP $code',
          ),
          _ => const MetadataFailure.unreachable(),
        };
      }
      final kept = await Isolate.run(_repackJob(packed.path, _file.path));
      if (kept == 0) {
        throw const MetadataFailure.unreadable('No rating in the file of IMDb');
      }
      _log.info('$kept ratings of IMDb kept.');
    } finally {
      if (packed.existsSync()) await packed.delete();
    }
  }

  @override
  Future<Map<int, ImdbRating>> ratings(Set<int> ids) async {
    if (ids.isEmpty || !_file.existsSync()) return const {};
    return await Isolate.run(_readJob(_file.path, ids));
  }

  /// Closes the network connections. Nothing can be downloaded afterwards.
  void close() => _dio.close(force: true);
}

// Made out of the class: a function made in a method would carry the open
// connections along, which cannot go to another isolate (CLAUDE.md,
// « Travail lourd »).

int Function() _repackJob(String from, String to) =>
    () => _repack(from, to);

Map<int, ImdbRating> Function() _readJob(String path, Set<int> ids) =>
    () => _read(path, ids);

const _header = 'tconst\taverageRating\tnumVotes';

/// The rating takes the low 32 bits: the average, in tenths, over the votes.
const _votesBits = 25;
const int _mostVotes = (1 << _votesBits) - 1;

/// Writes to [to] the ratings of the file [from] of IMDb: how many were
/// kept. Nothing is written when there are none.
int _repack(String from, String to) {
  final lines = _RatingLines();
  final bytes = gzip.decoder.startChunkedConversion(
    const AsciiDecoder(allowInvalid: true).startChunkedConversion(
      const LineSplitter().startChunkedConversion(lines),
    ),
  );
  final file = File(from).openSync();
  try {
    while (true) {
      final chunk = file.readSync(1 << 16);
      if (chunk.isEmpty) break;
      bytes.add(chunk);
    }
    bytes.close();
  } on FormatException {
    return 0;
  } finally {
    file.closeSync();
  }
  if (!lines.recognized || lines.kept.isEmpty) return 0;
  // IMDb sorts the numbers as text: tt10000000 comes before tt2000000.
  final sorted = Int64List.fromList(lines.kept)..sort();
  // Renamed once whole: a device turned off meanwhile keeps the last file.
  File('$to.new')
    ..writeAsBytesSync(sorted.buffer.asUint8List(), flush: true)
    ..renameSync(to);
  return sorted.length;
}

/// Takes the ratings out of the lines of the file of IMDb.
final class _RatingLines implements Sink<String> {
  /// The header was the one expected.
  bool recognized = false;

  var _first = true;

  final kept = <int>[];

  @override
  void add(String line) {
    if (_first) {
      _first = false;
      recognized = line == _header;
      return;
    }
    if (!recognized) return;
    final cells = line.split('\t');
    if (cells.length != 3 || !cells[0].startsWith('tt')) return;
    final votes = int.tryParse(cells[2]);
    if (votes == null || votes < ImdbRatingFile.leastVotes) return;
    final id = int.tryParse(cells[0].substring(2));
    final average = double.tryParse(cells[1]);
    if (id == null || average == null || average < 0 || average > 10) return;
    kept.add(
      (id << 32) |
          ((average * 10).round() << _votesBits) |
          min(votes, _mostVotes),
    );
  }

  @override
  void close() {}
}

/// The ratings of the titles [ids] in the file [path].
Map<int, ImdbRating> _read(String path, Set<int> ids) {
  final bytes = File(path).readAsBytesSync();
  final kept = bytes.buffer.asInt64List(0, bytes.length ~/ 8);
  final found = <int, ImdbRating>{};
  for (final id in ids) {
    var low = 0;
    var high = kept.length;
    while (low < high) {
      final middle = (low + high) >> 1;
      if (kept[middle] >> 32 < id) {
        low = middle + 1;
      } else {
        high = middle;
      }
    }
    if (low == kept.length || kept[low] >> 32 != id) continue;
    final rating = kept[low] & 0xFFFFFFFF;
    found[id] = ImdbRating(
      average: (rating >> _votesBits) / 10,
      votes: rating & _mostVotes,
    );
  }
  return found;
}

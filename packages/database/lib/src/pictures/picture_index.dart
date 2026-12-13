import 'package:drift/drift.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';

/// A picture kept on the disk: the address it came from, its size in
/// bytes, and when it was last shown.
typedef KeptPicture = ({Uri url, int bytes, DateTime usedAt});

/// The index of the pictures kept on the disk, in a [ScreenOneDatabase]:
/// which file holds which address, its size, and when it was last shown.
///
/// It keeps no picture itself: the files are the cache's.
final class PictureIndex {
  /// The index held in [_database].
  const new(this._database);

  final ScreenOneDatabase _database;

  $PictureFilesTable get _files => _database.pictureFiles;

  /// The picture kept under [key], if any.
  Future<KeptPicture?> find(String key) async {
    final row = await (_database.select(
      _files,
    )..where((f) => f.key.equals(key))).getSingleOrNull();
    if (row == null) return null;
    return (
      url: Uri.parse(row.url),
      bytes: row.bytes,
      usedAt: fromSeconds(row.usedAt)!,
    );
  }

  /// Every picture kept, by its key: read once, so that showing a picture
  /// does not wait for the database.
  Future<Map<String, KeptPicture>> all() async => {
    for (final row in await _database.select(_files).get())
      row.key: (
        url: Uri.parse(row.url),
        bytes: row.bytes,
        usedAt: fromSeconds(row.usedAt)!,
      ),
  };

  /// Notes that the picture of [url], of [bytes], is kept under [key],
  /// shown [at]: in place of the one kept there before.
  Future<void> keep(String key, Uri url, int bytes, DateTime at) => _database
      .into(_files)
      .insertOnConflictUpdate(
        PictureFilesCompanion.insert(
          key: key,
          url: url.toString(),
          bytes: bytes,
          usedAt: toSeconds(at)!,
        ),
      );

  /// Notes that the picture kept under [key] was shown [at].
  Future<void> shown(String key, DateTime at) =>
      (_database.update(_files)..where((f) => f.key.equals(key))).write(
        PictureFilesCompanion(usedAt: Value(toSeconds(at)!)),
      );

  /// How many bytes the pictures kept take.
  Future<int> size() {
    final total = _files.bytes.sum();
    return (_database.selectOnly(
      _files,
    )..addColumns([total])).map((row) => row.read(total) ?? 0).getSingle();
  }

  /// Forgets the pictures shown the longest ago, until those left take
  /// [bytes] at most. Returns the keys of the files to delete.
  Future<List<String>> shrinkTo(int bytes) => _database.transaction(() async {
    var left = await size();
    final gone = <String>[];
    if (left <= bytes) return gone;
    final rows = await (_database.select(
      _files,
    )..orderBy([(f) => OrderingTerm.asc(f.usedAt)])).get();
    for (final row in rows) {
      if (left <= bytes) break;
      gone.add(row.key);
      left -= row.bytes;
    }
    await (_database.delete(_files)..where((f) => f.key.isIn(gone))).go();
    return gone;
  });

  /// Forgets every picture. Returns the keys of the files to delete.
  Future<List<String>> clear() => _database.transaction(() async {
    final keys = await (_database.selectOnly(
      _files,
    )..addColumns([_files.key])).map((row) => row.read(_files.key)!).get();
    await _database.delete(_files).go();
    return keys;
  });
}

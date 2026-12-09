import 'package:sqlite3/sqlite3.dart';

/// The oldest SQLite the app accepts: 3.45 brings the FTS5 trigram
/// tokenizer that ignores accents, needed by the search.
const minimumSqliteVersion = (3, 45, 0);

/// The SQLite engine lacks what the app needs.
///
/// It should never happen: the app bundles its own SQLite. But Dart can fall
/// back to the system's one without a word when the bundled one does not
/// load (DECISIONS.md, point 9), and the system's one is often too old.
final class UnsupportedEngineException implements Exception {
  /// Creates the exception, with what is missing.
  const new(this.message);

  /// What is missing.
  final String message;

  @override
  String toString() => 'UnsupportedEngineException: $message';
}

/// Checks that the SQLite engine behind [database] is recent enough and has
/// full-text search with trigrams. Throws an [UnsupportedEngineException]
/// otherwise.
void checkEngine(Database database) {
  final text = database.select('SELECT sqlite_version() AS v').single['v'];
  final version = (text as String).split('.').map(int.tryParse).toList();
  final (major, minor, patch) = minimumSqliteVersion;
  final number = _versionNumber(version);
  if (number == null || number < major * 1000000 + minor * 1000 + patch) {
    throw UnsupportedEngineException(
      'SQLite $text is too old: $major.$minor.$patch at least is needed.',
    );
  }
  try {
    database
      ..execute(
        'CREATE VIRTUAL TABLE temp.engine_check USING '
        "fts5(x, tokenize = 'trigram remove_diacritics 1')",
      )
      ..execute('DROP TABLE temp.engine_check');
  } on SqliteException catch (error) {
    throw UnsupportedEngineException(
      'SQLite $text lacks full-text search with trigrams: ${error.message}',
    );
  }
}

int? _versionNumber(List<int?> parts) {
  if (parts.length < 2 || parts.take(3).any((part) => part == null)) {
    return null;
  }
  final patch = parts.length > 2 ? parts[2]! : 0;
  return parts[0]! * 1000000 + parts[1]! * 1000 + patch;
}

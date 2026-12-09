import 'package:screen_one_database/src/engine.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

/// A SQLite engine that says it is [version], with or without trigrams.
final class _FakeEngine implements Database {
  new(this.version, {this.trigrams = true});

  final String version;
  final bool trigrams;

  @override
  ResultSet select(String sql, [List<Object?> parameters = const []]) =>
      ResultSet(['v'], [null], [
        [version],
      ]);

  @override
  void execute(String sql, [List<Object?> parameters = const []]) {
    if (!trigrams) {
      throw SqliteException(
        extendedResultCode: 1,
        message: 'no such tokenizer: trigram',
      );
    }
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('accepts the SQLite bundled with the app', () {
    final database = sqlite3.openInMemory();
    addTearDown(database.close);

    expect(() => checkEngine(database), returnsNormally);
  });

  test('accepts a recent enough SQLite with trigrams', () {
    for (final version in ['3.45.0', '3.51.1', '3.46', '4.0.0']) {
      expect(
        () => checkEngine(_FakeEngine(version)),
        returnsNormally,
        reason: version,
      );
    }
  });

  test('refuses an old SQLite, or a version it cannot read', () {
    for (final version in ['3.44.2', '3.22.0', 'unknown', '3']) {
      expect(
        () => checkEngine(_FakeEngine(version)),
        throwsA(isA<UnsupportedEngineException>()),
        reason: version,
      );
    }
  });

  test('refuses a SQLite without trigrams, and says why', () {
    expect(
      () => checkEngine(_FakeEngine('3.51.1', trigrams: false)),
      throwsA(
        isA<UnsupportedEngineException>().having(
          (e) => e.toString(),
          'text',
          contains('no such tokenizer: trigram'),
        ),
      ),
    );
  });

  test('the minimum version brings trigrams that ignore accents', () {
    expect(minimumSqliteVersion, (3, 45, 0));
  });
}

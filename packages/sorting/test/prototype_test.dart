import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import 'support/prototype_format.dart';

// The port is checked against the Python prototype (DECISIONS.md, point 8):
// on an invented list here and in the continuous integration, and on the
// real test list locally only. outils/rangement/LISEZMOI.md tells how.

/// The invented list, and what the prototype makes of it: written by
/// tool/prototype_dump.py; the continuous integration checks that it is up
/// to date.
const _fixtures = 'test/fixtures/sorting';

/// A local list and the prototype's dump of it, given by the environment.
final Map<String, String> _local = Platform.environment;
final String? _localList = _local['SORTING_LIST'];
final String? _localPrototype = _local['SORTING_PROTOTYPE'];

void main() {
  test('sorts the invented list as the Python prototype does', () {
    final differences = _compare(
      readProviderList(_fixtures),
      '$_fixtures/prototype.json',
    );

    expect(differences, isEmpty);
  });

  test(
    'sorts a local list as the Python prototype does',
    () {
      final differences = _compare(
        readProviderList(_localList!, references: _local['SORTING_REFERENCES']),
        _localPrototype!,
      );

      expect(differences.take(20), isEmpty, reason: '${differences.length}');
    },
    skip: _localList == null || _localPrototype == null
        ? 'Set SORTING_LIST and SORTING_PROTOTYPE to check a local list'
        : false,
  );
}

List<String> _compare(ProviderList list, String prototypePath) {
  final prototype = (jsonDecode(File(prototypePath).readAsStringSync()) as Map)
      .cast<String, Object?>();
  return prototypeDifferences(
    withoutForeignAccents(prototypeFormat(sortLikePrototype(list), list)),
    withoutForeignAccents(prototype),
  );
}

import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';
import 'package:screen_one_database/src/profiles/deleted_profiles.dart';

/// The columns of a table of personal data that the devices share. The names
/// are part of what an account keeps: never rename one.
typedef _Shape = ({
  String table,
  List<(String, _Type)> keys,
  List<(String, _Type)> values,
});

enum _Type {
  text,
  number,
  optionalText,
  optionalNumber;

  bool accepts(Object? value) => switch (this) {
    text => value is String,
    number => value is int,
    optionalText => value is String?,
    optionalNumber => value is int?,
  };
}

const List<(String, _Type)> _ofWork = [
  ('profile_id', _Type.text),
  ('source_id', _Type.text),
  ('kind', _Type.number),
  ('work', _Type.text),
];

_Shape _shapeOf(PersonalPart part) => switch (part) {
  PersonalPart.profiles => (
    table: 'profiles',
    keys: const [('id', _Type.text)],
    // Not when it was chosen: each device opens on its own last profile.
    values: const [
      ('name', _Type.text),
      ('color', _Type.number),
      ('kid', _Type.number),
      ('created_at', _Type.number),
    ],
  ),
  PersonalPart.progress => (
    table: 'watch_progresses',
    keys: const [
      ..._ofWork,
      ('season', _Type.number),
      ('episode', _Type.number),
    ],
    values: const [
      ('position', _Type.number),
      ('duration', _Type.number),
      ('finished', _Type.number),
    ],
  ),
  PersonalPart.myList => (
    table: 'my_list_entries',
    keys: _ofWork,
    values: const [('removed', _Type.number)],
  ),
  PersonalPart.choices => (
    table: 'title_choices',
    keys: _ofWork,
    values: const [
      ('version', _Type.optionalNumber),
      ('subtitle_delay', _Type.number),
      ('online_language', _Type.optionalText),
      ('online_subtitle', _Type.optionalNumber),
    ],
  ),
  PersonalPart.countries => (
    table: 'shown_countries',
    keys: const [('source_id', _Type.text), ('country', _Type.text)],
    values: const [('shown', _Type.number)],
  ),
  PersonalPart.myChannels => (
    table: 'my_channels',
    keys: const [('source_id', _Type.text), ('channel', _Type.text)],
    values: const [('number', _Type.optionalNumber)],
  ),
};

/// What only this device keeps, but that follows a profile or a source
/// joined to another.
const _Shape _recentChannels = (
  table: 'recent_channels',
  keys: [
    ('profile_id', _Type.text),
    ('source_id', _Type.text),
    ('channel', _Type.text),
  ],
  values: [('list', _Type.text)],
);
const _Shape _recentSearches = (
  table: 'recent_searches',
  keys: [('profile_id', _Type.text), ('search_key', _Type.text)],
  values: [('query', _Type.text)],
);

/// The value of a [PersonalRow] that tells a profile was deleted.
const _deleted = 'deleted';

/// The personal data kept in the local database, as an account shares it.
final class PersonalRowStore implements PersonalRowRepository {
  /// The personal data kept in [_database].
  const new(this._database);

  final ScreenOneDatabase _database;

  @override
  Stream<void> get changes => _database.tableUpdates(
    TableUpdateQuery.onAllTables([
      _database.profiles,
      _database.watchProgresses,
      _database.myListEntries,
      _database.titleChoices,
      _database.shownCountries,
      _database.myChannels,
    ]),
  );

  @override
  Future<List<PersonalRow>> rows(PersonalPart part) async {
    final (:table, :keys, :values) = _shapeOf(part);
    final columns = [for (final (name, _) in keys.followedBy(values)) name];
    final kept = await _database
        .customSelect('SELECT ${columns.join(', ')}, modified_at FROM $table')
        .get();
    return [
      for (final QueryRow(:data) in kept)
        PersonalRow(
          part: part,
          key: [for (final (name, _) in keys) data[name]! as Object],
          values: {for (final (name, _) in values) name: data[name]},
          modifiedAt: data['modified_at']! as int,
        ),
      if (part == PersonalPart.profiles)
        for (final MapEntry(key: id, value: at)
            in (await _database.deletedProfiles()).entries)
          PersonalRow(
            part: part,
            key: [id],
            values: const {_deleted: 1},
            modifiedAt: at,
          ),
    ];
  }

  @override
  Future<bool> merge(Iterable<PersonalRow> rows) =>
      _database.transaction(() async {
        final deleted = await _database.deletedProfiles();
        var changed = false;
        // The profiles first: what a deleted one kept does not come back.
        final sorted = rows.toList()
          ..sort((a, b) => a.part.index.compareTo(b.part.index));
        for (final row in sorted) {
          changed = await _merge(row, deleted) || changed;
        }
        if (changed) _tellChanged();
        return changed;
      });

  Future<bool> _merge(PersonalRow row, Map<String, int> deleted) async {
    final shape = _shapeOf(row.part);
    final ofProfile =
        row.part == PersonalPart.profiles ||
        shape.keys.first.$1 == 'profile_id';
    final profile = ofProfile ? row.key.firstOrNull : null;
    if (row.part == PersonalPart.profiles && row.values[_deleted] == 1) {
      if (profile is! String || deleted.containsKey(profile)) return false;
      deleted[profile] = row.modifiedAt;
      await _database.deleteProfile(profile, at: row.modifiedAt);
      return true;
    }
    if (deleted.containsKey(profile) || !_fits(row, shape)) return false;
    return await _upsert(shape, [
          ...row.key,
          for (final (name, _) in shape.values) row.values[name],
          row.modifiedAt,
        ]) >
        0;
  }

  static bool _fits(PersonalRow row, _Shape shape) =>
      row.key.length == shape.keys.length &&
      shape.keys.indexed.every((it) => it.$2.$2.accepts(row.key[it.$1])) &&
      shape.values.every((it) => it.$2.accepts(row.values[it.$1])) &&
      (row.part != PersonalPart.profiles ||
          KidLimit.values.asMap().containsKey(row.values['kid']));

  /// Writes one row, unless the one there is more recent or the same; how
  /// many were written.
  Future<int> _upsert(_Shape shape, List<Object?> values) {
    final columns = _columnsOf(shape);
    final marks = List.filled(columns.length, '?').join(', ');
    return _database.customUpdate(
      'INSERT INTO ${shape.table} (${columns.join(', ')}) VALUES ($marks) '
      '${_onConflict(shape, orEqual: true)}',
      variables: [for (final value in values) Variable(value)],
    );
  }

  static List<String> _columnsOf(_Shape shape) => [
    for (final (name, _) in shape.keys.followedBy(shape.values)) name,
    'modified_at',
  ];

  /// At the same second, what arrives wins ([orEqual]): every device then
  /// ends with what the account has.
  static String _onConflict(_Shape shape, {required bool orEqual}) {
    final table = shape.table;
    final names = [for (final (name, _) in shape.values) name, 'modified_at'];
    final differs = names
        .map((name) => 'excluded.$name IS NOT $table.$name')
        .join(' OR ');
    return 'ON CONFLICT (${shape.keys.map((key) => key.$1).join(', ')}) '
        'DO UPDATE SET '
        '${names.map((name) => '$name = excluded.$name').join(', ')} '
        'WHERE excluded.modified_at ${orEqual ? '>=' : '>'} '
        '$table.modified_at AND ($differs)';
  }

  @override
  Future<void> joinSources(SourceId from, SourceId to) async {
    if (from == to) return;
    await _database.transaction(() async {
      for (final shape in _shapesWith('source_id')) {
        await _move(shape, 'source_id', from.value, to.value);
      }
      _tellChanged();
    });
  }

  @override
  Future<void> joinProfiles(
    ProfileId from,
    ProfileId to, {
    required DateTime at,
  }) async {
    if (from == to) return;
    await _database.transaction(() async {
      for (final shape in _shapesWith('profile_id')) {
        await _move(shape, 'profile_id', from.value, to.value);
      }
      await _database.deleteProfile(from.value, at: toSeconds(at)!);
      _tellChanged();
    });
  }

  @override
  Future<void> erase() => _database.transaction(() async {
    for (final shape in _shapes) {
      await _database.customUpdate('DELETE FROM ${shape.table}');
    }
    await _database.forgetDeletedProfiles();
    _tellChanged();
  });

  static List<_Shape> get _shapes => [
    for (final part in PersonalPart.values) _shapeOf(part),
    _recentChannels,
    _recentSearches,
  ];

  static Iterable<_Shape> _shapesWith(String column) =>
      _shapes.where((shape) => shape.keys.any((key) => key.$1 == column));

  Future<void> _move(
    _Shape shape,
    String column,
    String from,
    String to,
  ) async {
    final columns = _columnsOf(shape);
    final read = [
      for (final name in columns)
        if (name == column) '?' else name,
    ];
    await _database.customUpdate(
      'INSERT INTO ${shape.table} (${columns.join(', ')}) '
      'SELECT ${read.join(', ')} FROM ${shape.table} WHERE $column = ? '
      '${_onConflict(shape, orEqual: false)}',
      variables: [Variable(to), Variable(from)],
    );
    await _database.customUpdate(
      'DELETE FROM ${shape.table} WHERE $column = ?',
      variables: [Variable(from)],
    );
  }

  void _tellChanged() => _database.markTablesUpdated(_database.allTables);
}

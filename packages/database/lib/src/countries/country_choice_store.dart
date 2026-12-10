import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';

/// The countries and regions shown for each source, kept in the local
/// database.
final class CountryChoiceStore implements CountryChoiceRepository {
  /// The choices kept in [_database].
  const new(this._database);

  final ScreenOneDatabase _database;

  $ShownCountriesTable get _countries => _database.shownCountries;

  @override
  Future<Set<String>?> shown(SourceId source) async {
    final rows = await (_database.select(
      _countries,
    )..where((c) => c.sourceId.equals(source.value))).get();
    if (rows.isEmpty) return null;
    return {
      for (final row in rows)
        if (row.shown) row.country,
    };
  }

  @override
  Future<void> choose(
    SourceId source,
    Set<String> countries, {
    required DateTime at,
  }) => _database.transaction(() async {
    final rows = await (_database.select(
      _countries,
    )..where((c) => c.sourceId.equals(source.value))).get();
    final kept = {for (final row in rows) row.country: row.shown};
    final changed = {
      // Shown now, left before or never chosen.
      for (final country in countries)
        if (kept[country] != true) country: true,
      // Left now.
      for (final MapEntry(key: country, value: shown) in kept.entries)
        if (shown && !countries.contains(country)) country: false,
    };
    if (changed.isEmpty) return;
    final modifiedAt = toSeconds(at)!;
    await _database.batch((batch) {
      batch.insertAllOnConflictUpdate(_countries, [
        for (final MapEntry(key: country, value: shown) in changed.entries)
          ShownCountriesCompanion.insert(
            sourceId: source.value,
            country: country,
            shown: shown,
            modifiedAt: modifiedAt,
          ),
      ]);
    });
  });
}

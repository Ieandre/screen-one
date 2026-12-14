import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:test/test.dart';

final DateTime _now = DateTime.utc(2026, 12, 13, 21);
const _camille = ProfileId('camille');
const _leo = ProfileId('leo');

void main() {
  late ScreenOneDatabase database;
  late RecentSearchesStore searches;

  setUp(() {
    database = ScreenOneDatabase.inMemory();
    searches = RecentSearchesStore(database, profile: _camille);
  });

  tearDown(() => database.close());

  test('keeps the searches of each profile apart', () async {
    final leo = RecentSearchesStore(database, profile: _leo);
    await searches.searched('dune', at: _now);
    for (var minute = 1; minute <= recentSearchesKept; minute++) {
      await leo.searched(
        'coco $minute',
        at: _now.add(Duration(minutes: minute)),
      );
    }

    expect(
      [for (final search in await searches.recent()) search.query],
      ['dune'],
    );
    expect(await leo.recent(), hasLength(recentSearchesKept));
    expect((await leo.recent()).last.query, 'coco 1');
  });

  test('keeps the searches, the last one first', () async {
    expect(await searches.recent(), isEmpty);

    await searches.searched('dune', at: _now);
    await searches.searched(' TF1 ', at: _now.add(const Duration(minutes: 1)));

    expect(await searches.recent(), [
      (query: 'TF1', searchedAt: _now.add(const Duration(minutes: 1))),
      (query: 'dune', searchedAt: _now),
    ]);
  });

  test('moves a search made again to the top, as typed then', () async {
    await searches.searched('Odyssée', at: _now);
    await searches.searched('dune', at: _now.add(const Duration(minutes: 1)));
    await searches.searched(
      'odyssee',
      at: _now.add(const Duration(minutes: 2)),
    );

    expect(
      [for (final search in await searches.recent()) search.query],
      ['odyssee', 'dune'],
    );
  });

  test('keeps the last ones only, and never an empty search', () async {
    for (var index = 0; index < recentSearchesKept + 3; index++) {
      await searches.searched(
        'search $index',
        at: _now.add(Duration(minutes: index)),
      );
    }
    await searches.searched(' - ', at: _now.add(const Duration(hours: 1)));

    final kept = await searches.recent();
    expect(kept, hasLength(recentSearchesKept));
    expect(kept.first.query, 'search ${recentSearchesKept + 2}');
    final rows = await database.select(database.recentSearches).get();
    expect(rows, hasLength(recentSearchesKept));
  });
}

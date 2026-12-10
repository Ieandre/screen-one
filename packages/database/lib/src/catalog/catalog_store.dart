import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/catalog/search_text.dart';
import 'package:screen_one_database/src/database.dart';

/// Matches ranked by a search, at most: ranking every title that holds a
/// common prefix (`the`, `fr`) costs too much on a modest box. The best
/// results are taken among the first ones, in the provider's order.
const _rankedMatches = 500;

/// The catalog stored in a [ScreenOneDatabase].
final class CatalogStore implements CatalogRepository {
  /// Creates the store of the catalog held in a database.
  const new(this._database);

  final ScreenOneDatabase _database;

  $CatalogItemsTable get _items => _database.catalogItems;

  @override
  Future<List<CategoryCount>> categories(
    SourceId source,
    CatalogKind kind,
  ) async {
    final key = await _database.sourceKey(source);
    if (key == null) return const [];
    final table = _database.categories;
    final rows =
        await (_database.select(table)
              ..where((c) => c.source.equals(key))
              ..where((c) => c.kind.equalsValue(kind))
              ..orderBy([(c) => OrderingTerm.asc(c.position)]))
            .get();
    return [
      for (final row in rows)
        (
          category: CatalogCategory(
            id: row.categoryId,
            name: row.name,
            kind: row.kind,
          ),
          count: row.itemCount,
        ),
    ];
  }

  @override
  Future<List<LiveEntry>> liveChannels(
    SourceId source, {
    String? categoryId,
    int offset = 0,
    int limit = 100,
  }) async {
    if (categoryId == null) {
      // In the provider's order, every channel: their row numbers, read
      // directly. Sorting the tens of thousands of channels of a big list
      // for each page would be slow.
      final key = await _database.sourceKey(source);
      final range = key == null ? null : await _range(key, CatalogKind.live);
      if (range == null) return const [];
      final rows = await _database
          .customSelect(
            'SELECT * FROM catalog_items WHERE id BETWEEN ? AND ? '
            'AND +source = ? AND +kind = ? ORDER BY id LIMIT ? OFFSET ?',
            variables: [
              Variable.withInt(range.$1),
              Variable.withInt(range.$2),
              Variable.withInt(key!),
              Variable.withInt(CatalogKind.live.index),
              Variable.withInt(limit),
              Variable.withInt(offset),
            ],
            readsFrom: {_items},
          )
          .get();
      return [for (final row in rows) liveOf(_items.map(row.data))];
    }
    final rows = await _page(
      source,
      CatalogKind.live,
      categoryId,
      [(i) => OrderingTerm.asc(i.id)],
      offset,
      limit,
    );
    return rows.map(liveOf).toList();
  }

  @override
  Future<List<MovieEntry>> movies(
    SourceId source, {
    String? categoryId,
    int offset = 0,
    int limit = 60,
  }) async {
    final rows = await _page(
      source,
      CatalogKind.movie,
      categoryId,
      _lastAddedFirst,
      offset,
      limit,
    );
    return rows.map(movieOf).toList();
  }

  @override
  Future<List<SeriesEntry>> series(
    SourceId source, {
    String? categoryId,
    int offset = 0,
    int limit = 60,
  }) async {
    final rows = await _page(
      source,
      CatalogKind.series,
      categoryId,
      _lastAddedFirst,
      offset,
      limit,
    );
    return rows.map(seriesOf).toList();
  }

  @override
  Future<CatalogEntry?> entry(SourceId source, CatalogKind kind, int id) async {
    final key = await _database.sourceKey(source);
    if (key == null) return null;
    final row =
        await (_database.select(_items)
              ..where((i) => i.source.equals(key))
              ..where((i) => i.kind.equalsValue(kind))
              ..where((i) => i.itemId.equals(id)))
            .getSingleOrNull();
    return row == null ? null : entryOf(row);
  }

  @override
  Future<Map<CatalogKind, DateTime>> importedAt(SourceId source) async {
    final key = await _database.sourceKey(source);
    if (key == null) return {};
    final rows = await (_database.select(
      _database.catalogImports,
    )..where((i) => i.source.equals(key))).get();
    return {for (final row in rows) row.kind: fromSeconds(row.importedAt)!};
  }

  @override
  Future<List<CatalogEntry>> search(
    SourceId source,
    String text, {
    required CatalogKind kind,
    int limit = 50,
  }) async {
    final query = searchQuery(text);
    final key = await _database.sourceKey(source);
    final range = key == null ? null : await _range(key, kind);
    if (query == null || range == null) return const [];
    // The index is read only within the row numbers of this part of the
    // catalog; the outer filter keeps the result right whatever happens.
    // CROSS JOIN makes SQLite start from the matches: left free, it may
    // read every entry of the part to join them.
    final rows = await _database
        .customSelect(
          'SELECT i.* FROM ('
          ' SELECT rowid AS id${query.ranked ? ', rank' : ''}'
          ' FROM catalog_search'
          ' WHERE catalog_search MATCH ? AND rowid BETWEEN ? AND ?'
          ' LIMIT ${query.ranked ? _rankedMatches : limit}'
          ') m CROSS JOIN catalog_items i ON i.id = m.id '
          'WHERE i.source = ? AND i.kind = ? '
          '${query.ranked ? 'ORDER BY m.rank ' : ''}LIMIT ?',
          variables: [
            Variable.withString(query.match),
            Variable.withInt(range.$1),
            Variable.withInt(range.$2),
            Variable.withInt(key!),
            Variable.withInt(kind.index),
            Variable.withInt(limit),
          ],
          readsFrom: {_items},
        )
        .get();
    return [for (final row in rows) entryOf(_items.map(row.data))];
  }

  /// The row numbers of the entries of [kind] of the source [key], or null
  /// when there is none. See CatalogImports.
  Future<(int, int)?> _range(int key, CatalogKind kind) async {
    final table = _database.catalogImports;
    final row =
        await (_database.select(table)
              ..where((c) => c.source.equals(key))
              ..where((c) => c.kind.equalsValue(kind)))
            .getSingleOrNull();
    final (first, last) = (row?.firstId, row?.lastId);
    return first == null || last == null ? null : (first, last);
  }

  static final List<OrderClauseGenerator<$CatalogItemsTable>> _lastAddedFirst =
      [(i) => OrderingTerm.desc(i.addedAt), (i) => OrderingTerm.desc(i.id)];

  Future<List<CatalogItemRow>> _page(
    SourceId source,
    CatalogKind kind,
    String? categoryId,
    List<OrderClauseGenerator<$CatalogItemsTable>> order,
    int offset,
    int limit,
  ) async {
    final key = await _database.sourceKey(source);
    if (key == null) return const [];
    final query = _database.select(_items)
      ..where((i) => i.source.equals(key))
      ..where((i) => i.kind.equalsValue(kind))
      ..orderBy(order)
      ..limit(limit, offset: offset);
    if (categoryId != null) query.where((i) => i.categoryId.equals(categoryId));
    return await query.get();
  }
}

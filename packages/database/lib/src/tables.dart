// The tables below are read by drift_dev to write database.g.dart, and are
// never run: drift throws if one of their getters is called. Tests cover the
// generated code that stands for them.
// coverage:ignore-file

import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';

// Kinds are stored by their index in CatalogKind: never reorder its values.
// A test pins them.

/// The sources whose catalog is stored, each with a small number used in
/// the other tables: a source identifier is 36 characters long, and the
/// catalog repeats it hundreds of thousands of times.
@DataClassName('SourceRow')
class Sources extends Table {
  /// The number standing for the source in the other tables.
  IntColumn get key => integer()();

  /// The identifier of the source.
  TextColumn get sourceId => text().unique()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// The categories of each source, as the provider gives them.
@DataClassName('CategoryRow')
class Categories extends Table {
  /// The source the category belongs to: its key in [Sources].
  IntColumn get source => integer()();

  /// The part of the catalog.
  IntColumn get kind => intEnum<CatalogKind>()();

  /// The provider's identifier of the category.
  TextColumn get categoryId => text()();

  /// The provider's name of the category.
  TextColumn get name => text()();

  /// Place in the provider's order.
  IntColumn get position => integer()();

  /// Number of titles, counted at import: counting on demand is too slow
  /// on a modest box (DECISIONS.md, point 8).
  IntColumn get itemCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {source, kind, categoryId};
}

/// Every live channel, movie and series of every source, in one table: one
/// search covers them all.
///
/// Columns that only make sense for one kind are null for the others.
@DataClassName('CatalogItemRow')
@TableIndex(
  name: 'catalog_items_key',
  columns: {#source, #kind, #itemId},
  unique: true,
)
@TableIndex(
  name: 'catalog_items_category',
  columns: {#source, #kind, #categoryId, #addedAt},
)
@TableIndex(name: 'catalog_items_added', columns: {#source, #kind, #addedAt})
class CatalogItems extends Table {
  /// Row number, in the provider's order. It changes at each import: other
  /// tables refer to an entry by its source, kind and [itemId].
  IntColumn get id => integer()();

  /// The source the entry belongs to: its key in [Sources].
  IntColumn get source => integer()();

  /// The part of the catalog.
  IntColumn get kind => intEnum<CatalogKind>()();

  /// The provider's identifier: stream id, or series id.
  IntColumn get itemId => integer()();

  /// The name, as the provider writes it.
  TextColumn get name => text()();

  /// The provider's category.
  TextColumn get categoryId => text().nullable()();

  /// Logo, poster or cover.
  TextColumn get image => text().nullable()();

  /// Seconds since 1970, UTC: when the provider added the channel or the
  /// movie, or last updated the series.
  IntColumn get addedAt => integer().nullable()();

  /// Out of 10.
  RealColumn get rating => real().nullable()();

  /// Live channels: the provider's number.
  IntColumn get number => integer().nullable()();

  /// Live channels: identifier in the TV guide.
  TextColumn get guideId => text().nullable()();

  /// Live channels: days of past programs kept by the provider.
  IntColumn get archiveDays => integer().withDefault(const Constant(0))();

  /// Movies: file extension of the video.
  TextColumn get extension => text().nullable()();

  /// Series: genres, as the provider writes them.
  TextColumn get genre => text().nullable()();

  /// Series: release date, in seconds since 1970, UTC.
  IntColumn get releasedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The last import of each part of the catalog of each source.
///
/// The entries of one part of a source always hold consecutive row
/// numbers, from [firstId] to [lastId]: an import inserts them together,
/// after every other row. Searches and pages read that range directly.
@DataClassName('CatalogImportRow')
class CatalogImports extends Table {
  /// The source imported: its key in [Sources].
  IntColumn get source => integer()();

  /// The part of the catalog imported.
  IntColumn get kind => intEnum<CatalogKind>()();

  /// Seconds since 1970, UTC.
  IntColumn get importedAt => integer()();

  /// Number of entries imported.
  IntColumn get itemCount => integer()();

  /// Row number of the first entry; null when there is none.
  IntColumn get firstId => integer().nullable()();

  /// Row number of the last entry; null when there is none.
  IntColumn get lastId => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {source, kind};
}

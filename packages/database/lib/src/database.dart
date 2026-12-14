import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/engine.dart';
import 'package:screen_one_database/src/tables.dart';
import 'package:screen_one_database/src/works/search_index.dart';
import 'package:sqlite3/sqlite3.dart';

part 'database.g.dart';

/// The search index of the catalog: names only, accents and case ignored,
/// with ready-made prefixes of 1 to 3 letters for search as you type.
///
/// It keeps no copy of the names: it reads them from `catalog_items`. A
/// first import adds them to it; a refresh rebuilds it (see CatalogImport).
/// Nothing else writes to `catalog_items`.
const _createSearchIndex = '''
CREATE VIRTUAL TABLE catalog_search USING fts5(
  name,
  content = 'catalog_items',
  content_rowid = 'id',
  tokenize = 'unicode61 remove_diacritics 2',
  prefix = '1 2 3'
)''';

/// The local database of Screen One: the catalog of the sources with its
/// search index, their TV guide, the works of their movies and series with
/// what the metadata source says of them, and what the user keeps.
///
/// Several connections can use the same file at once: the app's, and the
/// one of an import running on another isolate. Writes wait their turn for
/// up to 10 s.
@DriftDatabase(
  tables: [
    Sources,
    Categories,
    CatalogItems,
    CatalogImports,
    GuideChannels,
    GuidePrograms,
    GuideImports,
    SortedChannels,
    ChannelSortings,
    PictureFiles,
    ShownCountries,
    MyChannels,
    RecentChannels,
    GivenNotices,
    Works,
    WorkMatches,
    TitleSummaries,
    CachedTexts,
    WatchProgresses,
    MyListEntries,
    TitleChoices,
    RecentSearches,
  ],
)
final class ScreenOneDatabase extends _$ScreenOneDatabase {
  /// Opens the database stored in [file], on a background isolate: for the
  /// app, whose interface must never wait for SQLite.
  new open(File file)
    : this._(
        NativeDatabase.createInBackground(file, setup: _setUpConnection),
        file,
      );

  /// Opens the database stored in [file] in the current isolate: for heavy
  /// work that already runs away from the interface, such as an import.
  new openHere(File file)
    : this._(NativeDatabase(file, setup: _setUpConnection), file);

  /// An empty database in memory, for tests.
  new inMemory() : this._(NativeDatabase.memory(setup: _setUpConnection), null);

  new _(super.e, this.file);

  /// Where the database is stored; null when it is in memory.
  final File? file;

  /// 1: the catalog. 2: the TV guide. 3: the channels, sorted. 4: the
  /// pictures kept on the disk. 5: examples of the sorting. 6: the
  /// countries shown. 7: « Mes chaînes ». 8: « Récentes ». 9: the notices
  /// given. 10: the works, their metadata, progress, My list and choices.
  /// 11: the ranks of the works, to read a page in an order at once. 12:
  /// their versions kept in a few bytes each. 13: the search index of the
  /// works, and « Recherches récentes ».
  @override
  int get schemaVersion => 13;

  /// The key of [source] in the catalog tables, or null when it has none
  /// yet.
  Future<int?> sourceKey(SourceId source) async {
    final row = await (select(
      sources,
    )..where((s) => s.sourceId.equals(source.value))).getSingleOrNull();
    return row?.key;
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await customStatement(_createSearchIndex);
      await customStatement(createWorkSearch);
      await customStatement(createWorkSearchTerms);
    },
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(guideChannels);
        await migrator.createTable(guidePrograms);
        await migrator.createTable(guideImports);
      }
      if (from < 3) {
        await migrator.createTable(sortedChannels);
        await migrator.createIndex(sortedChannelsByCountry);
        await migrator.createTable(channelSortings);
      }
      if (from < 4) {
        await migrator.createTable(pictureFiles);
        await migrator.createIndex(pictureFilesByUse);
      }
      // Made with the column when made above.
      if (from >= 3 && from < 5) {
        await migrator.addColumn(channelSortings, channelSortings.examples);
      }
      if (from < 6) await migrator.createTable(shownCountries);
      if (from < 7) await migrator.createTable(myChannels);
      if (from < 8) await migrator.createTable(recentChannels);
      if (from < 9) await migrator.createTable(givenNotices);
      if (from < 10) {
        await migrator.createTable(works);
        await migrator.createIndex(worksKey);
        await migrator.createIndex(worksAdded);
        await migrator.createIndex(worksTitle);
        await migrator.createTable(workMatches);
        await migrator.createTable(titleSummaries);
        await migrator.createTable(cachedTexts);
        await migrator.createTable(watchProgresses);
        await migrator.createIndex(watchProgressesByTime);
        await migrator.createTable(myListEntries);
        await migrator.createTable(titleChoices);
      } else if (from < 11) {
        await migrator.addColumn(works, works.rankPopularity);
        await migrator.addColumn(works, works.rankRating);
        await migrator.addColumn(works, works.rankReleased);
      }
      if (from < 11) {
        await migrator.createIndex(worksPopular);
        await migrator.createIndex(worksRating);
        await migrator.createIndex(worksReleased);
        await migrator.createIndex(workMatchesOffered);
      }
      if (from < 12) {
        // The works are grouped again from the catalog kept, at the next
        // start (`TitleUpkeep`), with their ranks and their versions in
        // the new form; what is kept about them refers to their keys.
        await customStatement('DELETE FROM works');
      }
      // ---------- 13: the search (step 4).
      if (from < 13) {
        await migrator.createTable(recentSearches);
        await customStatement(createWorkSearch);
        await customStatement(createWorkSearchTerms);
        // The works kept, and their names as the metadata source writes
        // them: the search finds them at once.
        await customStatement(indexWorks('1'));
        await customStatement(optimizeWorkSearch);
      }
    },
  );

  /// Tells the queries watched on this connection that the catalog has
  /// changed: an import on another connection does not tell them.
  void catalogChanged() => notifyUpdates({
    TableUpdate.onTable(sources),
    TableUpdate.onTable(categories),
    TableUpdate.onTable(catalogItems),
    TableUpdate.onTable(catalogImports),
  });
}

/// Prepares each new connection: checks the SQLite engine, then sets it up.
///
/// - Write-ahead log: readers never wait for a writer.
/// - Synchronous writes only at checkpoints: safe with a write-ahead log,
///   and much faster.
/// - A write waits up to 10 s for another one to end.
/// - The log is cut back to 8 MB after each checkpoint, as an import can
///   make it grow to the size of the catalog.
/// - The functions the search index is written with.
void _setUpConnection(Database database) {
  checkEngine(database);
  registerSearchFunctions(database);
  database
    ..execute('PRAGMA journal_mode = WAL')
    ..execute('PRAGMA synchronous = NORMAL')
    ..execute('PRAGMA busy_timeout = 10000')
    ..execute('PRAGMA journal_size_limit = 8388608')
    ..execute('PRAGMA temp_store = MEMORY');
}

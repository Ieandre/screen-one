import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/engine.dart';
import 'package:screen_one_database/src/tables.dart';
import 'package:screen_one_database/src/works/search_index.dart';
import 'package:screen_one_database/src/works/work_pages.dart';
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
    PlaylistVideos,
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
    ImdbRatings,
    WatchProgresses,
    MyListEntries,
    TitleChoices,
    Profiles,
    AgeRatings,
    SettingValues,
    RecentSearches,
  ],
)
final class ScreenOneDatabase extends _$ScreenOneDatabase {
  /// Opens the database stored in [file], on a background isolate: for the
  /// app, whose interface must never wait for SQLite.
  ///
  /// What was kept before the profiles goes to a first profile, named
  /// [firstProfile], made by the update at the time [clock] tells.
  new open(
    File file, {
    String firstProfile = defaultFirstProfile,
    Clock clock = const SystemClock(),
  }) : this._(
         NativeDatabase.createInBackground(file, setup: _setUpConnection),
         file,
         firstProfile,
         clock,
       );

  /// Opens the database stored in [file] in the current isolate: for heavy
  /// work that already runs away from the interface, such as an import.
  new openHere(
    File file, {
    String firstProfile = defaultFirstProfile,
    Clock clock = const SystemClock(),
  }) : this._(
         NativeDatabase(file, setup: _setUpConnection),
         file,
         firstProfile,
         clock,
       );

  /// An empty database in memory, for tests.
  new inMemory()
    : this._(
        NativeDatabase.memory(setup: _setUpConnection),
        null,
        defaultFirstProfile,
        const SystemClock(),
      );

  new _(super.e, this.file, this._firstProfile, this._clock);

  /// Where the database is stored; null when it is in memory.
  final File? file;

  /// The name of the profile what was kept before the profiles goes to.
  final String _firstProfile;

  final Clock _clock;

  /// The name of the first profile, unless told: the one « Plus tard » makes
  /// (DECISIONS.md, point 6).
  static const defaultFirstProfile = 'Principal';

  /// 1: the catalog. 2: the TV guide. 3: the channels, sorted. 4: the
  /// pictures kept on the disk. 5: examples of the sorting. 6: the
  /// countries shown. 7: « Mes chaînes ». 8: « Récentes ». 9: the notices
  /// given. 10: the works, their metadata, progress, My list and choices.
  /// 11: the ranks of the works, to read a page in an order at once. 12:
  /// their versions kept in a few bytes each. 13: the profiles, and the
  /// age ratings of the titles. 14: the settings of the device. 15: the
  /// search index of the works, and « Recherches récentes ». 16: those of
  /// each profile. 17: the videos of the playlists. 18: the subtitles found
  /// online chosen for a work. 19: the ratings of IMDb. 20: one page for the
  /// works of a title.
  @override
  int get schemaVersion => 20;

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
      }
      if (from < 12) {
        // The works are grouped again from the catalog kept, at the next
        // start (`TitleUpkeep`), with their ranks and their versions in
        // the new form; what is kept about them refers to their keys.
        await customStatement('DELETE FROM works');
      }
      // 13: the profiles. What was kept before goes to a first profile.
      if (from < 13) await _addProfiles(migrator, from);
      // 14: the settings of the device (Paramètres).
      if (from < 14) await migrator.createTable(settingValues);
      // ---------- 15: the search (step 4).
      if (from < 15) {
        await migrator.createTable(recentSearches);
        await customStatement(createWorkSearch);
        await customStatement(createWorkSearchTerms);
        // The works kept, and their names as the metadata source writes
        // them: the search finds them at once.
        await customStatement(indexWorks('1'));
        await customStatement(optimizeWorkSearch);
      }
      // 16: « Recherches récentes » of each profile.
      if (from < 16) await _searchesOfProfiles(migrator, from);
      if (from < 17) {
        await migrator.createTable(playlistVideos);
        await migrator.createIndex(playlistVideosSeries);
      }
      // Made with the columns when made above.
      if (from >= 13 && from < 18) {
        await migrator.addColumn(titleChoices, titleChoices.onlineLanguage);
        await migrator.addColumn(titleChoices, titleChoices.onlineSubtitle);
      }
      if (from < 19) await migrator.createTable(imdbRatings);
      if (from < 20) {
        // Made with the columns when made above.
        if (from >= 10) {
          await migrator.addColumn(works, works.page);
          await migrator.addColumn(works, works.alone);
        }
        await migrator.createIndex(worksPage);
        await customStatement('DROP INDEX IF EXISTS work_matches_offered');
        await migrator.createIndex(workMatchesTitle);
        await WorkPages(this).gatherAll();
      }
    },
  );

  /// Gives the searches kept to the profile chosen last; without a profile,
  /// they go. The table made above for an older version has the profiles
  /// already.
  Future<void> _searchesOfProfiles(Migrator migrator, int from) async {
    if (from < 15) return;
    final last = await customSelect(
      'SELECT id FROM profiles '
      'ORDER BY chosen_at IS NULL, chosen_at DESC, created_at, id LIMIT 1',
    ).getSingleOrNull();
    final profile = last?.read<String>('id');
    if (profile == null) await customStatement('DELETE FROM recent_searches');
    await migrator.alterTable(
      TableMigration(
        recentSearches,
        columnTransformer: {recentSearches.profileId: Constant(profile ?? '')},
        newColumns: [recentSearches.profileId],
      ),
    );
  }

  /// Adds the profiles to a database of version [from]: progress, « Ma
  /// liste », choices and « Récentes » kept until then go to a first
  /// profile, made only if something was kept.
  Future<void> _addProfiles(Migrator migrator, int from) async {
    await migrator.createTable(profiles);
    await migrator.createTable(ageRatings);
    final first = newProfileId().value;
    Future<void> keepFor(
      TableInfo<Table, Object?> table,
      GeneratedColumn<String> profile, {
      List<GeneratedColumn<Object>> added = const [],
    }) => migrator.alterTable(
      TableMigration(
        table,
        columnTransformer: {profile: Constant(first)},
        newColumns: [profile, ...added],
      ),
    );
    // The tables made above for an older version have the profiles already.
    if (from >= 8) await keepFor(recentChannels, recentChannels.profileId);
    if (from >= 10) {
      await keepFor(watchProgresses, watchProgresses.profileId);
      await keepFor(myListEntries, myListEntries.profileId);
      await keepFor(
        titleChoices,
        titleChoices.profileId,
        added: [titleChoices.onlineLanguage, titleChoices.onlineSubtitle],
      );
      // Remade by the copy as it was: remade for the profiles.
      await customStatement('DROP INDEX IF EXISTS watch_progresses_by_time');
      await migrator.createIndex(watchProgressesByTime);
    }
    final kept = await customSelect(
      'SELECT EXISTS (SELECT 1 FROM watch_progresses) '
      'OR EXISTS (SELECT 1 FROM my_list_entries) '
      'OR EXISTS (SELECT 1 FROM title_choices) '
      'OR EXISTS (SELECT 1 FROM recent_channels) AS kept',
    ).getSingle();
    if (!kept.read<bool>('kept')) return;
    final now = toSeconds(_clock.now())!;
    await into(profiles).insert(
      ProfilesCompanion.insert(
        id: first,
        name: _firstProfile,
        color: 0,
        kid: KidLimit.none,
        createdAt: now,
        modifiedAt: now,
        chosenAt: Value(now),
      ),
    );
  }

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

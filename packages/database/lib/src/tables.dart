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

/// Where the videos of the playlists are, and the episodes of their series:
/// a playlist gives them with its list, where an API is asked for them.
///
/// Never a whole address, which holds the credentials: [place] is the number
/// of what is kept encrypted, in the `VideoPlaceVault` of `core`.
@DataClassName('PlaylistVideoRow')
@TableIndex(name: 'playlist_videos_series', columns: {#source, #seriesId})
class PlaylistVideos extends Table {
  /// The source the video belongs to: its key in [Sources].
  IntColumn get source => integer()();

  /// The part of the catalog.
  IntColumn get kind => intEnum<CatalogKind>()();

  /// The identifier of the channel, the movie or the episode.
  IntColumn get itemId => integer()();

  /// The number of its place, in the vault.
  IntColumn get place => integer()();

  /// The name of its file there; empty when the place says it all.
  TextColumn get file => text()();

  /// Episodes: the identifier of the series.
  IntColumn get seriesId => integer().nullable()();

  /// Episodes: the number of the season.
  IntColumn get season => integer().nullable()();

  /// Episodes: the number in the season.
  IntColumn get number => integer().nullable()();

  /// Episodes: the title.
  TextColumn get title => text().nullable()();

  /// Episodes: a picture.
  TextColumn get picture => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {source, kind, itemId};

  @override
  bool get withoutRowId => true;
}

/// The channels of each stored TV guide.
@DataClassName('GuideChannelRow')
class GuideChannels extends Table {
  /// The number of the guide: [GuideImports] tells the one in use for each
  /// source.
  IntColumn get guide => integer()();

  /// The guide identifier, lower-cased: identifiers are compared without
  /// case.
  TextColumn get channelKey => text()();

  /// The guide identifier, as the guide writes it.
  TextColumn get channelId => text()();

  /// The names of the channel, the main one first, one per line.
  TextColumn get names => text()();

  /// The logo the guide gives.
  TextColumn get logo => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {guide, channelKey};
}

/// The programs of each stored TV guide, from yesterday to D+3.
///
/// Times are in seconds since 1970, UTC.
@DataClassName('GuideProgramRow')
class GuidePrograms extends Table {
  /// The number of the guide: [GuideImports] tells the one in use for each
  /// source.
  IntColumn get guide => integer()();

  /// The guide identifier of the channel, lower-cased.
  TextColumn get channel => text()();

  /// When the program starts.
  IntColumn get startsAt => integer()();

  /// When the program ends. When the guide does not say, the start of the
  /// next program of the channel; null for the last one.
  IntColumn get endsAt => integer().nullable()();

  /// The title.
  TextColumn get title => text()();

  /// The episode title, or a short line about the program.
  TextColumn get subtitle => text().nullable()();

  /// The summary.
  TextColumn get description => text().nullable()();

  /// Genres, as the guide writes them, one per line.
  TextColumn get categories => text().nullable()();

  /// Season number.
  IntColumn get season => integer().nullable()();

  /// Episode number.
  IntColumn get episode => integer().nullable()();

  /// Year the program was made.
  IntColumn get year => integer().nullable()();

  /// Age rating, as the guide writes it.
  TextColumn get rating => text().nullable()();

  /// Whether it is a first broadcast.
  BoolColumn get isNew => boolean().withDefault(const Constant(false))();

  /// The image the guide gives.
  TextColumn get image => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {guide, channel, startsAt};
}

/// The TV guide in use for each source: the last one imported.
///
/// A new guide is written under a number of its own while the current one
/// stays in use; this table then points to it, and the previous one is
/// deleted. Rows of a guide that no source points to are left over by an
/// interrupted import.
@DataClassName('GuideImportRow')
class GuideImports extends Table {
  /// The source: its key in [Sources].
  IntColumn get source => integer()();

  /// The number of its guide, in [GuidePrograms] and [GuideChannels].
  IntColumn get guide => integer()();

  /// Seconds since 1970, UTC.
  IntColumn get importedAt => integer()();

  /// Number of programs imported.
  IntColumn get programCount => integer()();

  /// Start of the first program; null when there is none.
  IntColumn get firstStart => integer().nullable()();

  /// End of the last program; null when there is none.
  IntColumn get lastEnd => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {source};
}

/// The live channels of each source, once sorted: the provider's entries
/// of one channel gathered under a clean name, with a country and a genre.
///
/// Enumerations are stored by name: their values can be reordered.
@DataClassName('SortedChannelRow')
@TableIndex(name: 'sorted_channels_by_country', columns: {#source, #country})
class SortedChannels extends Table {
  /// The source the channel belongs to: its key in [Sources].
  IntColumn get source => integer()();

  /// Its rank in the provider's order.
  IntColumn get position => integer()();

  /// The clean name.
  TextColumn get name => text()();

  /// The country or region.
  TextColumn get country => text()();

  /// Its `ChannelGenre`, by name.
  TextColumn get genre => text()();

  /// A subgroup that is a brand, as it is written.
  TextColumn get brand => text().nullable()();

  /// A subgroup that the screens name: its `SubgroupName`, by name.
  TextColumn get subgroup => text().nullable()();

  /// The versions, the one to play first at the head, one per line: the
  /// provider's stream, its `ChannelQuality` by name, and `backup` for a
  /// backup, separated by spaces.
  TextColumn get versions => text()();

  /// The provider's categories where the channel appears, one per line.
  TextColumn get categoryIds => text()();

  /// The identifiers of the channel in the TV guide, one per line.
  TextColumn get guideIds => text()();

  /// Number in its country (the TNT in France). Its column keeps the name
  /// it had when only France was numbered.
  IntColumn get countryNumber => integer().named('tnt_number').nullable()();

  /// The provider's channel number.
  IntColumn get providerNumber => integer().nullable()();

  /// The logo.
  TextColumn get logo => text().nullable()();

  /// The title of the match or show that the channel announces.
  TextColumn get eventTitle => text().nullable()();

  /// Its competition.
  TextColumn get eventCompetition => text().nullable()();

  /// When it starts, in seconds since 1970, UTC.
  IntColumn get eventStart => integer().nullable()();

  /// When it is expected to end, in seconds since 1970, UTC.
  IntColumn get eventEnd => integer().nullable()();

  /// Whether it is the feed of a French channel for the French West Indies.
  BoolColumn get caribbeanFeed => boolean()();

  @override
  Set<Column<Object>> get primaryKey => {source, position};
}

/// What the last sorting of each source did.
@DataClassName('ChannelSortingRow')
class ChannelSortings extends Table {
  /// The source sorted: its key in [Sources].
  IntColumn get source => integer()();

  /// When, in seconds since 1970, UTC.
  IntColumn get sortedAt => integer()();

  /// The provider's entries.
  IntColumn get entries => integer()();

  /// The provider's categories that hold entries.
  IntColumn get categories => integer()();

  /// Decorations listed as channels, left out.
  IntColumn get separators => integer()();

  /// Entries that are not channels, left out.
  IntColumn get junk => integer()();

  /// Channels whose names differed by a typo, gathered.
  IntColumn get typos => integer()();

  /// Examples of what it did, in JSON: for each, its kind, the entries of
  /// the provider shown (category, name, left out) and the positions of
  /// the channels they became. Null when sorted before version 5.
  TextColumn get examples => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {source};
}

/// The pictures kept on the disk of the device (posters, logos): one file
/// each, named after its key. The oldest used go first when they take too
/// much room.
@DataClassName('PictureFileRow')
@TableIndex(name: 'picture_files_by_use', columns: {#usedAt})
class PictureFiles extends Table {
  /// The name of its file: a hash of its address.
  TextColumn get key => text()();

  /// Its address: two addresses may share a key.
  TextColumn get url => text()();

  /// Its size, in bytes.
  IntColumn get bytes => integer()();

  /// When it was last shown, in seconds since 1970, UTC.
  IntColumn get usedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// The countries and regions that the user shows, for each source.
///
/// Personal data: it is kept under the identifier of the source, which
/// outlives its catalog, and each country keeps when it was last shown or
/// left (DECISIONS.md, point 7).
@DataClassName('ShownCountryRow')
class ShownCountries extends Table {
  /// The identifier of the source.
  TextColumn get sourceId => text()();

  /// The code of the country or region, from the sorting.
  TextColumn get country => text()();

  /// Whether it is shown: a country left stays, to keep when.
  BoolColumn get shown => boolean()();

  /// When it was last shown or left, in seconds since 1970, UTC.
  IntColumn get modifiedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {sourceId, country};
}

/// « Mes chaînes », for each source: the number of each channel.
///
/// Personal data: it is kept under the identifier of the source, which
/// outlives its catalog, and each channel keeps when it was last numbered
/// or removed (DECISIONS.md, point 7).
@DataClassName('MyChannelRow')
class MyChannels extends Table {
  /// The identifier of the source.
  TextColumn get sourceId => text()();

  /// The key of the channel: its country and its clean name.
  TextColumn get channel => text()();

  /// Its number; null once removed, to keep when.
  IntColumn get number => integer().nullable()();

  /// When it was last numbered or removed, in seconds since 1970, UTC.
  IntColumn get modifiedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {sourceId, channel};
}

/// The channels watched lately, for each profile and source: « Récentes ».
///
/// Personal data: it is kept under the identifiers of the profile and of
/// the source, which outlives its catalog, and each channel keeps when it
/// was last watched (DECISIONS.md, point 7).
@DataClassName('RecentChannelRow')
class RecentChannels extends Table {
  /// The profile it belongs to.
  TextColumn get profileId => text()();

  /// The identifier of the source.
  TextColumn get sourceId => text()();

  /// The key of the channel: its country and its clean name.
  TextColumn get channel => text()();

  /// The list it was played from, as the screens name it.
  TextColumn get list => text()();

  /// When it was last watched, in seconds since 1970, UTC: when the row
  /// was last modified.
  IntColumn get modifiedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {profileId, sourceId, channel};
}

/// The notices given now and then, for each source: when each was last
/// given (`NoticeRepository`).
///
/// Kept under the identifier of the source, which outlives its catalog.
@DataClassName('GivenNoticeRow')
class GivenNotices extends Table {
  /// The identifier of the source.
  TextColumn get sourceId => text()();

  /// The name of the notice.
  TextColumn get notice => text()();

  /// When it was last given, in seconds since 1970, UTC.
  IntColumn get givenAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {sourceId, notice};
}

/// The works of the catalog: the movies and the series, one row for all the
/// versions of a title (`WorkRepository`). Rebuilt at each import of their
/// part of the catalog; what is kept about a work refers to its [key].
@DataClassName('WorkRow')
@TableIndex(name: 'works_key', columns: {#source, #kind, #key}, unique: true)
@TableIndex(name: 'works_added', columns: {#source, #kind, #addedAt})
@TableIndex(name: 'works_title', columns: {#source, #kind, #titleKey})
@TableIndex(
  name: 'works_popular',
  columns: {#source, #kind, #rankPopularity, #addedAt},
)
@TableIndex(name: 'works_rating', columns: {#source, #kind, #rankRating})
@TableIndex(name: 'works_released', columns: {#source, #kind, #rankReleased})
@TableIndex.sql(
  'CREATE INDEX works_page ON works (page) WHERE page IS NOT NULL',
)
class Works extends Table {
  /// Row number. It changes at each import.
  IntColumn get id => integer()();

  /// The source the work belongs to: its key in [Sources].
  IntColumn get source => integer()();

  /// [CatalogKind.movie] or [CatalogKind.series].
  IntColumn get kind => intEnum<CatalogKind>()();

  /// The stable key of the work.
  TextColumn get key => text()();

  /// The clean title.
  TextColumn get title => text()();

  /// The title reduced to its letters and digits, to compare and sort.
  TextColumn get titleKey => text()();

  /// The year, when the provider gives it.
  IntColumn get year => integer().nullable()();

  /// When it came out, in seconds since 1970, UTC: the provider's date of a
  /// series, else the first day of its year. Null when neither is known.
  IntColumn get releasedAt => integer().nullable()();

  /// The provider's poster.
  TextColumn get poster => text().nullable()();

  /// The provider's backdrop.
  TextColumn get backdrop => text().nullable()();

  /// When its last version was added, in seconds since 1970, UTC.
  IntColumn get addedAt => integer().nullable()();

  /// The languages of the lists that hold it, each between commas
  /// (`,fr,en,`): a language is found with `LIKE '%,fr,%'`.
  TextColumn get languages => text()();

  /// The genres the provider gives, by name, each between commas.
  TextColumn get genres => text()();

  /// The provider's summary.
  TextColumn get plot => text().nullable()();

  /// The versions, as a JSON list of `WorkVersion`.
  TextColumn get versions => text()();

  /// The popularity of its match in the metadata source, in thousandths;
  /// null when it has none. Copied from [TitleSummaries], so that a page
  /// in this order reads an index instead of sorting the whole catalog.
  IntColumn get rankPopularity => integer().nullable()();

  /// Its place in « Mieux notés »: the rating of its match, ahead when
  /// enough people voted, the number of votes breaking ties; null without
  /// a rating. Copied from [TitleSummaries].
  IntColumn get rankRating => integer().nullable()();

  /// When it came out, in seconds since 1970, UTC: the date of its match,
  /// else [releasedAt]. Copied from [TitleSummaries].
  IntColumn get rankReleased => integer().nullable()();

  /// The row number of the work whose page shows this one, of the same
  /// title under another name (`WorkPages`); null when it has its own page.
  IntColumn get page => integer().nullable()();

  /// Its own [languages], [versions] and [addedAt], as a JSON list, when
  /// its page shows other works too: those columns then hold what all of
  /// them have.
  TextColumn get alone => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The match of each work with the metadata source (`MetadataCache`).
///
/// Kept under the identifier of the source and the key of the work, which
/// outlive the imports: a work is matched once.
@DataClassName('WorkMatchRow')
// The works of a title: they share its page (`WorkPages`), and a match given
// by the provider may come before the summary that brings its ranks.
@TableIndex.sql(
  'CREATE INDEX work_matches_title ON work_matches (kind, metadata_id) '
  'WHERE metadata_id IS NOT NULL',
)
class WorkMatches extends Table {
  /// The identifier of the source.
  TextColumn get sourceId => text()();

  /// [CatalogKind.movie] or [CatalogKind.series].
  IntColumn get kind => intEnum<CatalogKind>()();

  /// The key of the work.
  TextColumn get work => text()();

  /// The identifier in the metadata source; null when nothing was found.
  IntColumn get metadataId => integer().nullable()();

  /// How it was matched.
  IntColumn get method => intEnum<MatchMethod>()();

  /// How sure the match is, from 0 to 1.
  RealColumn get confidence => real()();

  /// When it was matched, in seconds since 1970, UTC: when the row was last
  /// modified.
  IntColumn get matchedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {sourceId, kind, work};
}

/// What the metadata source says of each title, in each language
/// (`MetadataCache`): shared by every source.
@DataClassName('TitleSummaryRow')
class TitleSummaries extends Table {
  /// [CatalogKind.movie] or [CatalogKind.series].
  IntColumn get kind => intEnum<CatalogKind>()();

  /// The identifier in the metadata source.
  IntColumn get id => integer()();

  /// The language and country asked (`fr-FR`).
  TextColumn get language => text()();

  /// The title.
  TextColumn get title => text()();

  /// The original title.
  TextColumn get originalTitle => text().nullable()();

  /// The original language.
  TextColumn get originalLanguage => text().nullable()();

  /// When it came out, in seconds since 1970, UTC.
  IntColumn get releasedAt => integer().nullable()();

  /// The summary.
  TextColumn get overview => text().nullable()();

  /// The genres, by name, each between commas (`,action,drama,`).
  TextColumn get genres => text()();

  /// The average rating, out of 10.
  RealColumn get voteAverage => real().nullable()();

  /// How many votes make it.
  IntColumn get voteCount => integer()();

  /// How popular it is.
  RealColumn get popularity => real()();

  /// The poster.
  TextColumn get poster => text().nullable()();

  /// The backdrop.
  TextColumn get backdrop => text().nullable()();

  /// When it was saved, in seconds since 1970, UTC.
  IntColumn get savedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {kind, id, language};
}

/// Texts kept for good under a key: the detailed pages of the metadata
/// source and of the provider, as JSON (`MetadataCache`).
@DataClassName('CachedTextRow')
class CachedTexts extends Table {
  /// The key.
  TextColumn get key => text()();

  /// The text.
  TextColumn get body => text()();

  /// When it was saved, in seconds since 1970, UTC.
  IntColumn get savedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// How far each movie and episode was watched, for each profile
/// (`WatchRepository`).
@DataClassName('WatchProgressRow')
@TableIndex(
  name: 'watch_progresses_by_time',
  columns: {#profileId, #sourceId, #modifiedAt},
)
class WatchProgresses extends Table {
  /// The profile it belongs to.
  TextColumn get profileId => text()();

  /// The identifier of the source.
  TextColumn get sourceId => text()();

  /// [CatalogKind.movie] or [CatalogKind.series].
  IntColumn get kind => intEnum<CatalogKind>()();

  /// The key of the work.
  TextColumn get work => text()();

  /// The season of an episode; 0 for a movie.
  IntColumn get season => integer()();

  /// The number of an episode; 0 for a movie.
  IntColumn get episode => integer()();

  /// Where the playback stopped, in milliseconds.
  IntColumn get position => integer()();

  /// How long the video lasts, in milliseconds; 0 when not known.
  IntColumn get duration => integer()();

  /// Whether it was watched to the end, or marked as watched.
  BoolColumn get finished => boolean()();

  /// When it was last watched or marked, in seconds since 1970, UTC: when
  /// the row was last modified.
  IntColumn get modifiedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {
    profileId,
    sourceId,
    kind,
    work,
    season,
    episode,
  };
}

/// « Ma liste » of each profile and source (`MyListRepository`). A work
/// removed stays, marked [removed], with the time it was removed.
@DataClassName('MyListRow')
class MyListEntries extends Table {
  /// The profile it belongs to.
  TextColumn get profileId => text()();

  /// The identifier of the source.
  TextColumn get sourceId => text()();

  /// [CatalogKind.movie] or [CatalogKind.series].
  IntColumn get kind => intEnum<CatalogKind>()();

  /// The key of the work.
  TextColumn get work => text()();

  /// Whether the work was removed from the list.
  BoolColumn get removed => boolean()();

  /// When it was added, or removed, in seconds since 1970, UTC: when the
  /// row was last modified.
  IntColumn get modifiedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {profileId, sourceId, kind, work};
}

/// What each profile chose for each work (`TitleChoiceRepository`).
@DataClassName('TitleChoiceRow')
class TitleChoices extends Table {
  /// The profile it belongs to.
  TextColumn get profileId => text()();

  /// The identifier of the source.
  TextColumn get sourceId => text()();

  /// [CatalogKind.movie] or [CatalogKind.series].
  IntColumn get kind => intEnum<CatalogKind>()();

  /// The key of the work.
  TextColumn get work => text()();

  /// The provider's identifier of the version chosen.
  IntColumn get version => integer().nullable()();

  /// The delay of the subtitles, in milliseconds (negative: earlier).
  IntColumn get subtitleDelay => integer()();

  /// The language of the subtitles found online that are shown, if any.
  TextColumn get onlineLanguage => text().nullable()();

  /// The identifier of these subtitles at their service.
  IntColumn get onlineSubtitle => integer().nullable()();

  /// When a choice was last made, in seconds since 1970, UTC: when the row
  /// was last modified.
  IntColumn get modifiedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {profileId, sourceId, kind, work};
}

/// The profiles of the device (`ProfileRepository`): what is kept for a
/// person refers to its [id].
@DataClassName('ProfileRow')
class Profiles extends Table {
  /// Its stable identifier.
  TextColumn get id => text()();

  /// Its name.
  TextColumn get name => text()();

  /// The index of the color of its avatar.
  IntColumn get color => integer()();

  /// What it shows, for a child.
  IntColumn get kid => intEnum<KidLimit>()();

  /// When it was created, in seconds since 1970, UTC.
  IntColumn get createdAt => integer()();

  /// When its name, color or limit last changed, in seconds since 1970,
  /// UTC: when the row was last modified.
  IntColumn get modifiedAt => integer()();

  /// When it was last chosen, in seconds since 1970, UTC.
  IntColumn get chosenAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The age ratings of the titles of the metadata source, in each country
/// (`AgeRatingRepository`): shared by every source and profile.
@DataClassName('AgeRatingRow')
class AgeRatings extends Table {
  /// [CatalogKind.movie] or [CatalogKind.series].
  IntColumn get kind => intEnum<CatalogKind>()();

  /// The identifier in the metadata source.
  IntColumn get id => integer()();

  /// The country of the rating (ISO 3166-1, in capitals).
  TextColumn get country => text()();

  /// The age from which the title can be watched; null when the metadata
  /// source has no rating for it.
  IntColumn get age => integer().nullable()();

  /// When it was looked up, in seconds since 1970, UTC.
  IntColumn get checkedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {kind, id, country};
}

/// What IMDb knows of the titles of the metadata source
/// (`ImdbRatingRepository`): shared by every source and profile.
@DataClassName('ImdbRatingRow')
class ImdbRatings extends Table {
  /// [CatalogKind.movie] or [CatalogKind.series].
  IntColumn get kind => intEnum<CatalogKind>()();

  /// The identifier in the metadata source.
  IntColumn get id => integer()();

  /// The number on IMDb; null when IMDb does not have the title.
  IntColumn get imdb => integer().nullable()();

  /// The average rating, out of 10; null when it has none.
  RealColumn get average => real().nullable()();

  /// How many votes make it.
  IntColumn get votes => integer().nullable()();

  /// When the number was looked up, in seconds since 1970, UTC.
  IntColumn get checkedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {kind, id};

  // As many rows as titles matched: a second index would double their size.
  @override
  bool get withoutRowId => true;
}

/// The settings of the device (`SettingsRepository`), each under a stable
/// key, with when it was last changed (DECISIONS.md, point 7).
@DataClassName('SettingValueRow')
class SettingValues extends Table {
  /// The stable key of the setting, as `playback.quality`.
  TextColumn get key => text()();

  /// Its value; null once it went back to its default, to keep when.
  TextColumn get value => text().nullable()();

  /// When it was last changed, in seconds since 1970, UTC.
  IntColumn get modifiedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// « Recherches récentes » (`RecentSearchesRepository`): the searches made
/// lately, by each profile.
///
/// Personal data: each is kept under a stable identifier, the profile and
/// what was typed as the search compares it, with when it was last made.
@DataClassName('RecentSearchRow')
class RecentSearches extends Table {
  /// The profile that made it.
  TextColumn get profileId => text()();

  /// What was typed, as the search compares it (`searchKeyOf`): the same
  /// search typed again, accents or case aside, is the same row.
  TextColumn get searchKey => text()();

  /// What was typed, as it was typed the last time.
  TextColumn get query => text()();

  /// When it was last made, in seconds since 1970, UTC: when the row was
  /// last modified.
  IntColumn get modifiedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {profileId, searchKey};
}

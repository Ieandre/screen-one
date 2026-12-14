import 'package:screen_one_core/src/catalog/catalog_entries.dart';
import 'package:screen_one_core/src/metadata/title_metadata.dart';
import 'package:screen_one_core/src/profiles/age_rating.dart';
import 'package:screen_one_core/src/sources/xtream_source.dart';
import 'package:screen_one_core/src/titles/watching.dart';

/// Where a word of a title is looked for in the index of the search.
enum SearchColumn {
  /// Among the words of its names: its title, as the provider and the
  /// metadata source write it, and its original title.
  words,

  /// Among its names, each one with its words joined: `spiderman`.
  joined,
}

/// A word looked for: as it is, or as the beginning of a longer one.
typedef SearchTerm = ({String text, bool prefix});

/// One of its terms, looked for in its column.
typedef SearchClause = ({SearchColumn column, List<SearchTerm> terms});

/// What the index of the search is asked for.
sealed class TitleQuery {
  const new();
}

/// The titles that hold every one of [clauses].
final class TitleTerms extends TitleQuery {
  /// The titles that hold every one of [clauses].
  const new(this.clauses);

  /// What a title must hold, each of them.
  final List<SearchClause> clauses;
}

/// The titles whose name, as the provider writes it, begins with [key]:
/// one or two letters (`CleanTitle.key`), which the index of the words does
/// not look for on its own.
final class TitleStart extends TitleQuery {
  /// The titles whose name begins with [key].
  const new(this.key);

  /// The beginning of the name, in lower case and without accents.
  final String key;
}

/// A title the index found: its row number in the database, the names it
/// answers by (its title as the provider writes it, and as the metadata
/// source writes it, with its original title, once matched), and how much
/// it is watched and rated there.
typedef TitleCandidate = ({
  int id,
  String title,
  String? metadataTitle,
  String? originalTitle,
  int votes,
  double popularity,
});

/// The search of the movies and series of the catalog (DECISIONS.md, point
/// 6, « Recherche »): an index of the words of their names, kept on the
/// device with the catalog, which is never loaded whole in memory.
abstract interface class TitleSearchRepository {
  /// The titles of [kind] of [source] that [query] finds, the most popular
  /// first, [limit] at most; those in [languages] only, unless it is empty.
  /// Their names from the metadata source are those in [metadata], when
  /// known. For a child's profile, only the titles rated [ages] allows.
  Future<List<TitleCandidate>> find(
    SourceId source,
    CatalogKind kind,
    TitleQuery query, {
    required Set<String> languages,
    required MetadataLanguage metadata,
    AgeLimit? ages,
    int limit = 40,
  });

  /// The titles [ids] found by [find], by their row numbers, with their
  /// metadata in [metadata]; those no longer kept are left out.
  Future<Map<int, CatalogTitle>> titles(
    SourceId source,
    CatalogKind kind,
    List<int> ids, {
    required MetadataLanguage metadata,
  });

  /// The titles of [kind] of [source] matched with the titles [ids] of the
  /// metadata source, the most popular first: those of a person; those in
  /// [languages] only, unless it is empty; for a child's profile, only
  /// those rated [ages] allows.
  Future<List<CatalogTitle>> matched(
    SourceId source,
    CatalogKind kind,
    Set<int> ids, {
    required Set<String> languages,
    required MetadataLanguage metadata,
    AgeLimit? ages,
  });

  /// Every word of the names of the titles, once each, as `searchWords`
  /// writes them.
  Future<List<String>> vocabulary();
}

/// How many searches « Recherches récentes » keeps.
const recentSearchesKept = 8;

/// A search made lately: what was typed, and when it was last made.
typedef RecentSearch = ({String query, DateTime searchedAt});

/// The searches made lately: « Recherches récentes », before anything is
/// typed (`Recherche.dc.html`).
///
/// The list is personal data (DECISIONS.md, point 7): each search is kept
/// under a stable identifier, what was typed as the search compares it
/// (`searchKeyOf`), with when it was last made. It belongs to the device
/// until the profiles exist; it can then be given to one.
abstract interface class RecentSearchesRepository {
  /// The searches made lately, the last one first: the
  /// [recentSearchesKept] last ones.
  Future<List<RecentSearch>> recent();

  /// Notes that [query] was searched at [at]: the same search made again,
  /// accents and case aside, moves to the top. Only the
  /// [recentSearchesKept] last ones are kept.
  Future<void> searched(String query, {required DateTime at});
}

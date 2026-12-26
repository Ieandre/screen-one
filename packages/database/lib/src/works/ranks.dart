/// How many votes a title needs to be ranked among the best rated: fewer
/// votes say little.
const int rankedVotes = 50;

/// The same, for the votes of IMDb. Under it, the best rated movies of IMDb
/// are ones nobody knows, rated by their friends.
const int rankedImdbVotes = 5000;

/// The statement that copies to the works chosen by [where] the ranks of
/// their match (`Works.rankPopularity`…), or clears them when they have
/// none. [where] is the condition on the table `works`.
///
/// The works are then read a page at a time along an index, in each order,
/// instead of sorting the whole catalog for each page. The ranks are whole
/// numbers, which take half the room of decimals in the indexes.
///
/// The rating is the one shown: that of IMDb when it has [rankedVotes],
/// else that of the metadata source.
String rankWorks(String where) =>
    'UPDATE works SET (rank_popularity, rank_rating, rank_released) = ( '
    'SELECT CAST(ROUND(t.popularity * 1000) AS INTEGER), '
    // Enough votes first, then the rating, in thousandths, then the votes.
    'CASE WHEN i.votes >= $rankedVotes THEN '
    '(IFNULL(t.vote_count, 0) >= $rankedVotes '
    'OR i.votes >= $rankedImdbVotes) * 1000000000 '
    '+ CAST(ROUND(i.average * 1000) AS INTEGER) * 10000 '
    '+ MIN(i.votes, 9999) '
    'WHEN t.vote_average IS NULL THEN NULL '
    'ELSE (t.vote_count >= $rankedVotes) * 1000000000 '
    '+ CAST(ROUND(t.vote_average * 1000) AS INTEGER) * 10000 '
    '+ MIN(t.vote_count, 9999) END, '
    'COALESCE(t.released_at, works.released_at) '
    'FROM (SELECT 1) '
    'LEFT JOIN work_matches m '
    'ON m.source_id = (SELECT source_id FROM sources s '
    'WHERE s."key" = works.source) '
    'AND m.kind = works.kind AND m.work = works."key" '
    // Each language has its summary; they agree on these figures.
    'LEFT JOIN title_summaries t ON t.kind = m.kind AND t.id = m.metadata_id '
    'LEFT JOIN imdb_ratings i ON i.kind = m.kind AND i.id = m.metadata_id '
    'ORDER BY t.saved_at DESC LIMIT 1) '
    'WHERE $where';

/// How many votes a title needs to be ranked among the best rated: fewer
/// votes say little.
const int rankedVotes = 50;

/// The statement that copies to the works chosen by [where] the ranks of
/// their match (`Works.rankPopularity`…), or clears them when they have
/// none. [where] is the condition on the table `works`.
///
/// The works are then read a page at a time along an index, in each order,
/// instead of sorting the whole catalog for each page. The ranks are whole
/// numbers, which take half the room of decimals in the indexes.
String rankWorks(String where) =>
    'UPDATE works SET (rank_popularity, rank_rating, rank_released) = ( '
    'SELECT CAST(ROUND(t.popularity * 1000) AS INTEGER), '
    'CASE WHEN t.vote_average IS NULL THEN NULL '
    // Enough votes first, then the rating, in thousandths, then the votes.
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
    'ORDER BY t.saved_at DESC LIMIT 1) '
    'WHERE $where';

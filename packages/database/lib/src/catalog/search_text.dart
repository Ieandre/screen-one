final _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);

/// A full-text query built from what the user typed.
typedef SearchQuery = ({String match, bool ranked});

/// The FTS5 query for [text]: every word must appear, the last one may be
/// incomplete. Null when [text] holds no word.
///
/// Only letters and digits are kept, so the user cannot write FTS5 syntax.
/// A single word of one or two letters matches a large part of the catalog,
/// and ranking those matches tells nothing: they come unranked, which is
/// much faster on a modest box (DECISIONS.md, point 8).
SearchQuery? searchQuery(String text) {
  final words = [for (final match in _word.allMatches(text)) match[0]!];
  if (words.isEmpty) return null;
  final match = [
    for (final (index, word) in words.indexed)
      if (index == words.length - 1) '"$word"*' else '"$word"',
  ].join(' ');
  return (match: match, ranked: words.length > 1 || words.single.length > 2);
}

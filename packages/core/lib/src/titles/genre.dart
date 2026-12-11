/// The genre of a movie or a series.
///
/// The genres of TMDB, for movies and series alike. A genre of series that
/// joins two (« Action & Adventure », « Sci-Fi & Fantasy », « War &
/// Politics ») gives both, or the first one only for « War & Politics ».
enum Genre {
  /// Action.
  action,

  /// Adventure.
  adventure,

  /// Animation.
  animation,

  /// Comedy.
  comedy,

  /// Crime.
  crime,

  /// Documentary.
  documentary,

  /// Drama.
  drama,

  /// Family.
  family,

  /// Fantasy.
  fantasy,

  /// History.
  history,

  /// Horror.
  horror,

  /// Kids (series).
  kids,

  /// Music.
  music,

  /// Mystery.
  mystery,

  /// News (series).
  news,

  /// Reality (series).
  reality,

  /// Romance.
  romance,

  /// Science fiction.
  scienceFiction,

  /// Soap (series).
  soap,

  /// Talk show (series).
  talk,

  /// Thriller.
  thriller,

  /// TV movie.
  tvMovie,

  /// War, and politics for series.
  war,

  /// Western.
  western,
}

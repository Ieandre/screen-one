// Answers in the format of TMDB. Every title, name and value is invented for
// the tests.

/// A movie, as a list gives it.
Map<String, Object?> movieJson({
  int id = 501,
  String? title = 'Le Port de verre',
  int voteCount = 1280,
}) => {
  'adult': false,
  'backdrop_path': '/harbor-plain.jpg',
  'genre_ids': [12, 878, 99999],
  'id': id,
  'original_language': 'en',
  'original_title': 'The Glass Harbor',
  'overview': 'Une gardienne de phare découvre un port de verre.',
  'popularity': 87.5,
  'poster_path': '/harbor-fr.jpg',
  'release_date': '2026-03-18',
  'title': title,
  'video': false,
  'vote_average': 7.4,
  'vote_count': voteCount,
};

/// A series, as a list gives it.
Map<String, Object?> seriesJson({int id = 802}) => {
  'adult': false,
  'backdrop_path': '/wardens-plain.jpg',
  'first_air_date': '2024-10-02',
  'genre_ids': [10765, 18],
  'id': id,
  'name': 'Les Gardiens du nord',
  'origin_country': ['GB'],
  'original_language': 'en',
  'original_name': 'Wardens of the North',
  'overview': '',
  'popularity': 45,
  'poster_path': '/wardens-fr.jpg',
  'vote_average': 7.9,
  'vote_count': 640,
};

/// A list of titles.
Map<String, Object?> listJson(List<Object?> results) => {
  'page': 1,
  'results': results,
  'total_pages': 1,
  'total_results': results.length,
};

/// The details of a movie, with its credits, images, release dates and
/// recommendations.
Map<String, Object?> movieDetailsJson() => {
  ...movieJson(),
  'genre_ids': null,
  'genres': [
    {'id': 12, 'name': 'Aventure'},
    {'id': 878, 'name': 'Science-Fiction'},
  ],
  'runtime': 128,
  'tagline': 'Suivez la lumière.',
  'credits': {
    'cast': [
      {
        'name': 'Ada North',
        'character': 'Mira',
        'order': 1,
        'profile_path': '/ada.jpg',
      },
      {'name': 'Ben Ortiz', 'character': 'The Keeper', 'order': 0},
      {'name': 'Cleo Park', 'character': '', 'order': 2},
    ],
    'crew': [
      {'name': 'Dana Wells', 'job': 'Director'},
      {'name': 'Eli Stone', 'job': 'Screenplay'},
      {'name': 'Dana Wells', 'job': 'Director'},
      {'name': 'Finn Rowe', 'job': 'Director'},
    ],
  },
  'images': {
    'backdrops': [
      {'file_path': '/harbor-plain.jpg', 'iso_639_1': null},
    ],
    'logos': [
      {'file_path': '/logo-en.png', 'iso_639_1': 'en', 'vote_average': 5.3},
      {'file_path': '/logo-fr.png', 'iso_639_1': 'fr', 'vote_average': 0},
    ],
    'posters': [
      {'file_path': '/harbor-fr.jpg', 'iso_639_1': 'fr', 'vote_average': 4},
    ],
  },
  'release_dates': {
    'results': [
      {
        'iso_3166_1': 'US',
        'release_dates': [
          {'certification': 'PG-13', 'type': 3},
        ],
      },
      {
        'iso_3166_1': 'FR',
        'release_dates': [
          {'certification': '', 'type': 1},
          {'certification': 'TP', 'type': 4},
          {'certification': '12', 'type': 3},
        ],
      },
    ],
  },
  'recommendations': listJson([
    {...movieJson(id: 601, title: 'La Baie des brumes'), 'media_type': 'movie'},
    {...movieJson(id: 602), 'adult': true},
    {...seriesJson(), 'media_type': 'tv'},
  ]),
};

/// The details of a series, with the credits of all its seasons, images, age
/// ratings and recommendations.
Map<String, Object?> seriesDetailsJson() => {
  ...seriesJson(),
  'genre_ids': null,
  'genres': [
    {'id': 10759, 'name': 'Action & Adventure'},
    {'id': 18, 'name': 'Drame'},
  ],
  'episode_run_time': <Object?>[],
  'last_episode_to_air': {'episode_number': 8, 'runtime': 52},
  'tagline': '',
  'created_by': [
    {'name': 'Gail Moss'},
    {'name': 'Hugo Lind'},
  ],
  'content_ratings': {
    'results': [
      {'iso_3166_1': 'US', 'rating': 'TV-14'},
      {'iso_3166_1': 'FR', 'rating': '12'},
    ],
  },
  'seasons': [
    {
      'season_number': 0,
      'name': 'Épisodes spéciaux',
      'episode_count': 3,
      'air_date': '2024-09-20',
      'poster_path': null,
    },
    {
      'season_number': 1,
      'name': 'Saison 1',
      'episode_count': 8,
      'air_date': '2024-10-02',
      'poster_path': '/wardens-s1.jpg',
    },
  ],
  'aggregate_credits': {
    'cast': [
      {
        'name': 'Kai Brook',
        'order': 1,
        'profile_path': '/kai.jpg',
        'roles': [
          {'character': 'Young Roe', 'episode_count': 3},
          {'character': 'Old Roe', 'episode_count': 5},
        ],
        'total_episode_count': 8,
      },
      {
        'name': 'Ines Vale',
        'order': 0,
        'roles': [
          {'character': 'Captain Roe', 'episode_count': 16},
        ],
        'total_episode_count': 16,
      },
      {
        'name': 'Lou Marsh',
        'order': 2,
        'roles': <Object?>[],
        'total_episode_count': 2,
      },
    ],
    'crew': [
      {
        'name': 'Jon Ash',
        'jobs': [
          {'job': 'Director', 'episode_count': 2},
        ],
        'total_episode_count': 2,
      },
    ],
  },
  'images': {
    'backdrops': <Object?>[],
    'logos': [
      {'file_path': '/wardens-logo.svg', 'iso_639_1': 'fr', 'vote_average': 2},
    ],
    'posters': <Object?>[],
  },
  'recommendations': listJson([
    {...seriesJson(id: 803), 'name': 'Le Col des loups', 'media_type': 'tv'},
  ]),
};

/// The episodes of season 1 of a series.
Map<String, Object?> seasonJson() => {
  '_id': '5f0c1a2b3c4d5e6f7a8b9c0d',
  'air_date': '2024-10-02',
  'episodes': [
    {
      'air_date': '2024-10-02',
      'episode_number': 1,
      'name': 'Le Phare éteint',
      'overview': 'La lumière du nord s’éteint.',
      'runtime': 58,
      'season_number': 1,
      'still_path': '/wardens-101.jpg',
    },
    {
      'air_date': null,
      'episode_number': 2,
      'name': '',
      'overview': '',
      'runtime': null,
      'season_number': 1,
      'still_path': null,
    },
    {'name': 'Sans numéro'},
  ],
  'name': 'Saison 1',
  'season_number': 1,
};

/// A person, as a search of people gives it.
Map<String, Object?> personJson({
  int id = 9001,
  String? name = 'Maren Ostby',
  Object? gender = 1,
  bool adult = false,
}) => {
  'adult': adult,
  'gender': gender,
  'id': id,
  'known_for_department': 'Acting',
  'name': name,
  'popularity': 31.5,
  'profile_path': '/maren.jpg',
};

/// The movies and series of a person, as `combined_credits` gives them.
Map<String, Object?> creditsJson() => {
  'id': 9001,
  'cast': [
    {...movieJson(), 'media_type': 'movie', 'character': 'Ada'},
    {...seriesJson(), 'media_type': 'tv', 'character': 'Ingrid'},
    // Twice in the same series, as two characters.
    {...seriesJson(), 'media_type': 'tv', 'character': 'Ingrid (voice)'},
    // As herself: not a role.
    {...seriesJson(id: 803), 'media_type': 'tv', 'character': 'Self - Guest'},
    {...movieJson(id: 504), 'media_type': 'movie', 'character': 'Herself'},
    {...movieJson(id: 505), 'media_type': 'movie', 'adult': true},
    {'media_type': 'movie', 'character': 'No id'},
    {...movieJson(id: 506), 'media_type': 'person'},
    'not an object',
  ],
  'crew': [
    {...movieJson(id: 502), 'media_type': 'movie', 'job': 'Director'},
    {...seriesJson(), 'media_type': 'tv', 'job': 'Creator'},
    {...seriesJson(id: 804), 'media_type': 'tv', 'job': 'Director'},
    {...movieJson(id: 503), 'media_type': 'movie', 'job': 'Screenplay'},
  ],
};

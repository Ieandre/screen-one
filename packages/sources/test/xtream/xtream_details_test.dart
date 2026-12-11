import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sources/screen_one_sources.dart';
import 'package:test/test.dart';

// Every value below is invented for the tests.

/// The `video` and `audio` objects ffprobe writes, with a few of their many
/// keys.
Map<String, Object?> _probe({
  Object? width = 1920,
  Object? height = 800,
  Object? videoCodec = 'H264',
  Object? audioCodec = 'eac3',
  Object? channels = 6,
  Object? language = 'FRE',
}) => {
  'video': {
    'index': 0,
    'codec_name': videoCodec,
    'codec_type': 'video',
    'width': width,
    'height': height,
    'bit_rate': '1003887',
    'tags': {'language': 'und'},
  },
  'audio': {
    'index': 1,
    'codec_name': audioCodec,
    'codec_type': 'audio',
    'channels': channels,
    'tags': {'language': language, 'handler_name': 'SoundHandler'},
  },
};

Map<String, Object?> _movieAnswer() => {
  'info': {
    'kinopoisk_url': 'https://kinopoisk.example.net/film/1',
    'tmdb_id': '1001',
    'name': 'FR| Le Grand Voyage - 2024',
    'o_name': 'The Long Journey',
    'cover_big': 'https://img.example.net/journey-big.jpg',
    'movie_image': 'https://img.example.net/journey.jpg',
    'releasedate': '2024-07-17',
    'episode_run_time': '121',
    'youtube_trailer': 'abc123',
    'director': 'Jeanne Martin',
    'actors': 'Paul Durand, Léa Petit',
    'cast': 'Paul Durand, Léa Petit, Marc Leroy',
    'description': 'Another summary.',
    'plot': 'Deux amis traversent le pays.',
    'age': '12+',
    'mpaa_rating': 'PG-13',
    'rating_count_kinopoisk': 0,
    'country': 'France',
    'genre': 'Action, Aventure',
    'backdrop_path': ['https://img.example.net/journey-wide.jpg'],
    'duration_secs': 8160,
    'duration': '02:16:00',
    ..._probe(),
    'bitrate': 2850,
    'rating': '7.4',
  },
  'movie_data': {
    'stream_id': 501,
    'name': 'FR| Le Grand Voyage - 2024',
    'added': '1767225600',
    'category_id': '40',
    'container_extension': 'mkv',
    'custom_sid': '',
    'direct_source': 'http://alice:s3cret@cdn.example.net/501.mkv',
  },
};

Map<String, Object?> _episode({
  Object? id = '9001',
  Object? number = 1,
  Object? season = 1,
  Object? info,
}) => {
  'id': id,
  'episode_num': number,
  'title': 'Episode $number',
  'container_extension': 'mp4',
  'info':
      info ??
      {
        'tmdb_id': 7001,
        'releasedate': '2025-01-08',
        'plot': 'A summary.',
        'duration_secs': '2700',
        'duration': '00:45:00',
        'movie_image': 'https://img.example.net/episode.jpg',
        ..._probe(),
        'bitrate': 1092,
        'rating': 8.3,
        'season': '$season',
      },
  'custom_sid': '',
  'added': '1767225600',
  'season': season,
  'direct_source': 'http://alice:s3cret@cdn.example.net/9001.mp4',
};

Map<String, Object?> _seriesAnswer({Object? episodes, Object? seasons}) => {
  'seasons':
      seasons ??
      [
        {
          'air_date': '2025-01-08',
          'episode_count': 2,
          'id': 4001,
          'name': 'Saison 1',
          'overview': 'The first season.',
          'season_number': 1,
          'vote_average': 8.1,
          'cover': 'https://img.example.net/s1.jpg',
          'cover_big': 'https://img.example.net/s1-big.jpg',
        },
      ],
  'info': {
    'name': 'FR| Les Voisins',
    'cover': 'https://img.example.net/neighbours.jpg',
    'plot': 'Une rue, des voisins.',
    'cast': 'Anne Blanc, Hugo Noir',
    'director': 'Claire Vert',
    'genre': 'Comédie, Drame',
    'releaseDate': '2025-01-08',
    'last_modified': '1767225600',
    'rating': '8',
    'rating_5based': 4,
    'backdrop_path': ['https://img.example.net/neighbours-wide.jpg'],
    'youtube_trailer': '',
    'episode_run_time': '45',
    'category_id': '70',
  },
  'episodes':
      episodes ??
      {
        '1': [_episode(id: '9002', number: 2), _episode()],
      },
};

void main() {
  group('readMovieInfo', () {
    test('reads the page of a movie', () {
      expect(
        readMovieInfo(_movieAnswer(), streamId: 501),
        MovieInfo(
          streamId: 501,
          tmdbId: 1001,
          title: 'FR| Le Grand Voyage - 2024',
          originalTitle: 'The Long Journey',
          plot: 'Deux amis traversent le pays.',
          duration: const Duration(hours: 2, minutes: 16),
          releaseDate: DateTime.utc(2024, 7, 17),
          director: 'Jeanne Martin',
          cast: 'Paul Durand, Léa Petit, Marc Leroy',
          genres: const ['Action', 'Aventure'],
          certification: 'PG-13',
          poster: Uri.parse('https://img.example.net/journey-big.jpg'),
          backdrop: Uri.parse('https://img.example.net/journey-wide.jpg'),
          extension: 'mkv',
          media: const MediaDetails(
            width: 1920,
            height: 800,
            videoCodec: 'h264',
            audioCodec: 'eac3',
            audioChannels: 6,
            audioLanguage: 'fre',
            bitrate: 2850,
          ),
        ),
      );
    });

    test('keeps no address but the pictures', () {
      final json = readMovieInfo(_movieAnswer(), streamId: 501).toJson();

      expect(json.toString(), isNot(contains('s3cret')));
      expect(json.toString(), isNot(contains('kinopoisk')));
    });

    test('gives only the stream id when the provider has nothing', () {
      for (final answer in <Object?>[
        null,
        <Object?>[],
        <String, Object?>{},
        'nothing',
        {'info': <Object?>[], 'movie_data': <Object?>[]},
        {'info': null, 'movie_data': null},
      ]) {
        expect(
          readMovieInfo(answer, streamId: 7),
          const MovieInfo(streamId: 7),
          reason: '$answer',
        );
      }
    });

    test('leaves out empty, zero and unreadable values', () {
      final answer = {
        'info': {
          'tmdb_id': '0',
          'name': '',
          'o_name': 'null',
          'plot': '  ',
          'duration_secs': 0,
          'duration': '00:00:00',
          'episode_run_time': '0',
          'releasedate': '',
          'director': null,
          'cast': <Object?>[],
          'genre': '',
          'age': '0',
          'mpaa_rating': '',
          'cover_big': '',
          'movie_image': null,
          'backdrop_path': <Object?>[],
          'video': <Object?>[],
          'audio': <Object?>[],
          'bitrate': '0',
        },
        'movie_data': {'container_extension': ''},
      };

      expect(readMovieInfo(answer, streamId: 7), const MovieInfo(streamId: 7));
    });

    test('falls back on the other fields', () {
      final answer = {
        'info': {
          'tmdb_id': 'tt1234',
          'plot': '',
          'description': 'From the description.',
          'duration': '1:05:09',
          'release_date': '2019',
          'cast': '',
          'actors': 'From the actors.',
          'age': '16',
          'cover_big': 'not an address',
          'movie_image': 'http://img.example.net/small.jpg',
        },
        'movie_data': {'name': 'From the movie data'},
      };

      expect(
        readMovieInfo(answer, streamId: 7),
        MovieInfo(
          streamId: 7,
          title: 'From the movie data',
          plot: 'From the description.',
          duration: const Duration(hours: 1, minutes: 5, seconds: 9),
          releaseDate: DateTime.utc(2019),
          cast: 'From the actors.',
          certification: '16',
          poster: Uri.parse('http://img.example.net/small.jpg'),
        ),
      );
    });

    test('reads the length in minutes when nothing else gives it', () {
      for (final (info, expected) in [
        ({'episode_run_time': '121'}, const Duration(minutes: 121)),
        ({'episode_run_time': 90.5}, const Duration(minutes: 90, seconds: 30)),
        ({'duration_secs': '5400.4'}, const Duration(minutes: 90)),
        ({'duration': '90:00'}, null),
        ({'duration': '01:75:00'}, null),
      ]) {
        expect(
          readMovieInfo({'info': info}, streamId: 7).duration,
          expected,
          reason: '$info',
        );
      }
    });

    test('reads numbers written as texts and texts written as lists', () {
      final answer = {
        'info': {
          'tmdb_id': 1001,
          'name': 1917,
          'cast': ['Paul Durand', '', 'Léa Petit'],
          'director': ['Jeanne Martin'],
          'genre': ['Science-Fiction/Fantastique', 'Action'],
          'backdrop_path': 'https://img.example.net/wide.jpg',
          ..._probe(width: '1280', height: '532', channels: '2'),
          'bitrate': '1256',
        },
      };

      final movie = readMovieInfo(answer, streamId: 7);

      expect(movie.tmdbId, 1001);
      expect(movie.title, '1917');
      expect(movie.cast, 'Paul Durand, Léa Petit');
      expect(movie.director, 'Jeanne Martin');
      expect(movie.genres, ['Science-Fiction', 'Fantastique', 'Action']);
      expect(movie.backdrop, Uri.parse('https://img.example.net/wide.jpg'));
      expect(
        movie.media,
        const MediaDetails(
          width: 1280,
          height: 532,
          videoCodec: 'h264',
          audioCodec: 'eac3',
          audioChannels: 2,
          audioLanguage: 'fre',
          bitrate: 1256,
        ),
      );
    });

    test('decodes HTML entities in texts, not in pictures', () {
      final answer = {
        'info': {
          'name': 'Tom &amp; Jerry',
          'plot': 'L&#039;histoire d&rsquo;un &quot;chat&quot;&nbsp;',
          'genre': 'Action &amp; Adventure, Com&eacute;die',
          'cover_big': 'https://img.example.net/a.jpg?w=1&amp;h=2',
        },
      };

      final movie = readMovieInfo(answer, streamId: 7);

      expect(movie.title, 'Tom & Jerry');
      expect(movie.plot, "L'histoire d’un \"chat\"");
      expect(movie.genres, ['Action & Adventure', 'Comédie']);
      expect(movie.poster.toString(), contains('&amp;'));
    });

    test('lists each genre once, in the order given', () {
      final answer = {
        'info': {'genre': 'Drame, Action / drame,,  , Thriller'},
      };

      expect(readMovieInfo(answer, streamId: 7).genres, [
        'Drame',
        'Action',
        'Thriller',
      ]);
    });

    test('keeps only web pictures', () {
      for (final picture in [
        'rtmp://img.example.net/a.jpg',
        'ftp://img.example.net/a.jpg',
        '/images/a.jpg',
        'data:image/png;base64,AAAA',
      ]) {
        final answer = {
          'info': {
            'cover_big': picture,
            'backdrop_path': [picture],
          },
        };

        final movie = readMovieInfo(answer, streamId: 7);

        expect(movie.poster, isNull, reason: picture);
        expect(movie.backdrop, isNull, reason: picture);
      }
    });

    test('takes the first web picture of the wide ones', () {
      final answer = {
        'info': {
          'backdrop_path': [
            '',
            'ftp://img.example.net/a.jpg',
            'https://img.example.net/b.jpg',
            'https://img.example.net/c.jpg',
          ],
        },
      };

      expect(
        readMovieInfo(answer, streamId: 7).backdrop,
        Uri.parse('https://img.example.net/b.jpg'),
      );
    });

    test('keeps only plain file extensions', () {
      for (final (extension, expected) in [
        ('mkv', 'mkv'),
        (' MP4 ', 'MP4'),
        ('.avi', 'avi'),
        ('m3u8', 'm3u8'),
        ('mkv?token=1', null),
        ('../live', null),
        ('', null),
      ]) {
        final answer = {
          'movie_data': {'container_extension': extension},
        };

        expect(
          readMovieInfo(answer, streamId: 7).extension,
          expected,
          reason: extension,
        );
      }
    });

    test('reads the language of the sound only when the file says it', () {
      for (final (language, expected) in [
        ('fre', 'fre'),
        ('EN', 'en'),
        ('und', null),
        ('UND', null),
        ('french', null),
        ('', null),
        (null, null),
      ]) {
        final answer = {'info': _probe(language: language)};

        expect(
          readMovieInfo(answer, streamId: 7).media.audioLanguage,
          expected,
          reason: language,
        );
      }
    });

    test('leaves out the details of the file the provider has not read', () {
      final answer = {
        'info': {
          ..._probe(
            width: 0,
            height: '',
            videoCodec: null,
            audioCodec: '',
            channels: '0',
          ),
          'audio': {'tags': <Object?>[]},
        },
      };

      expect(readMovieInfo(answer, streamId: 7).media, const MediaDetails());
    });
  });

  group('readSeriesInfo', () {
    test('reads the page of a series', () {
      final episode = ProviderEpisode(
        id: 9001,
        season: 1,
        number: 1,
        title: 'Episode 1',
        extension: 'mp4',
        duration: const Duration(minutes: 45),
        plot: 'A summary.',
        picture: Uri.parse('https://img.example.net/episode.jpg'),
        tmdbId: 7001,
        releaseDate: DateTime.utc(2025, 1, 8),
        addedAt: DateTime.utc(2026),
        media: const MediaDetails(
          width: 1920,
          height: 800,
          videoCodec: 'h264',
          audioCodec: 'eac3',
          audioChannels: 6,
          audioLanguage: 'fre',
          bitrate: 1092,
        ),
      );

      expect(
        readSeriesInfo(_seriesAnswer(), seriesId: 301),
        SeriesInfo(
          seriesId: 301,
          title: 'FR| Les Voisins',
          plot: 'Une rue, des voisins.',
          cast: 'Anne Blanc, Hugo Noir',
          director: 'Claire Vert',
          genres: const ['Comédie', 'Drame'],
          releaseDate: DateTime.utc(2025, 1, 8),
          poster: Uri.parse('https://img.example.net/neighbours.jpg'),
          backdrop: Uri.parse('https://img.example.net/neighbours-wide.jpg'),
          episodeRuntime: const Duration(minutes: 45),
          seasons: [
            ProviderSeason(
              number: 1,
              name: 'Saison 1',
              overview: 'The first season.',
              poster: Uri.parse('https://img.example.net/s1-big.jpg'),
              airDate: DateTime.utc(2025, 1, 8),
            ),
          ],
          episodes: [
            episode,
            episode.copyWith(id: 9002, number: 2, title: 'Episode 2'),
          ],
        ),
      );
    });

    test('keeps no address but the pictures', () {
      final json = readSeriesInfo(_seriesAnswer(), seriesId: 301).toJson();

      expect(json.toString(), isNot(contains('s3cret')));
      expect(json.toString(), isNot(contains('cdn.example.net')));
    });

    test('gives only the series id when the provider has nothing', () {
      for (final answer in <Object?>[
        null,
        <Object?>[],
        <String, Object?>{},
        {'seasons': <Object?>[], 'info': <Object?>[], 'episodes': <Object?>[]},
        {'seasons': null, 'info': null, 'episodes': 'none'},
      ]) {
        expect(
          readSeriesInfo(answer, seriesId: 8),
          const SeriesInfo(seriesId: 8),
          reason: '$answer',
        );
      }
    });

    test('sorts the episodes by season, then by number', () {
      final answer = _seriesAnswer(
        episodes: {
          '2': [
            _episode(id: 23, number: 3, season: 2),
            _episode(id: 21, season: 2),
          ],
          '1': [_episode(id: 12, number: 2), _episode(id: 11)],
          '0': [_episode(id: 1, season: 0)],
        },
      );

      expect(
        [
          for (final e in readSeriesInfo(answer, seriesId: 8).episodes)
            (e.season, e.number, e.id),
        ],
        [(0, 1, 1), (1, 1, 11), (1, 2, 12), (2, 1, 21), (2, 3, 23)],
      );
    });

    test('reads episodes written as a list of lists', () {
      final answer = _seriesAnswer(
        episodes: [
          [_episode(id: 11)],
          [_episode(id: 21, season: 2)],
        ],
      );

      expect(
        [
          for (final e in readSeriesInfo(answer, seriesId: 8).episodes)
            (e.season, e.id),
        ],
        [(1, 11), (2, 21)],
      );
    });

    test('reads episodes without seasons described', () {
      final answer = _seriesAnswer(
        seasons: <Object?>[],
        episodes: {
          '1': [_episode(id: 11)],
        },
      );

      final series = readSeriesInfo(answer, seriesId: 8);

      expect(series.seasons, isEmpty);
      expect(series.episodes.single.id, 11);
    });

    test('skips episodes without a usable id, and repeats', () {
      final answer = _seriesAnswer(
        episodes: {
          '1': [
            _episode(id: null),
            _episode(id: ''),
            _episode(id: '0'),
            _episode(id: 'abc'),
            'not an episode',
            _episode(id: 11),
            _episode(id: 11, number: 5),
          ],
        },
      );

      final episodes = readSeriesInfo(answer, seriesId: 8).episodes;

      expect(episodes, hasLength(1));
      expect(episodes.single.number, 1);
    });

    test('finds the season and the number of an episode elsewhere', () {
      Map<String, Object?> bare(int id, {Object? infoSeason}) => {
        'id': id,
        'info': {'season': infoSeason},
      };
      final answer = _seriesAnswer(
        episodes: {
          // The season from the episode's info, the number from its place.
          '1': [bare(11, infoSeason: '3')],
          // The season from the key of its group.
          '2': [bare(21), bare(22)],
          // No usable key: season 1.
          'specials': [bare(31)],
        },
      );

      expect(
        [
          for (final e in readSeriesInfo(answer, seriesId: 8).episodes)
            (e.season, e.number, e.id),
        ],
        [(1, 1, 31), (2, 1, 21), (2, 2, 22), (3, 1, 11)],
      );
    });

    test('reads groups written as objects', () {
      final answer = _seriesAnswer(
        episodes: {
          '1': {'0': _episode(id: 11), '2': _episode(id: 13, number: 3)},
        },
      );

      expect(
        [for (final e in readSeriesInfo(answer, seriesId: 8).episodes) e.id],
        [11, 13],
      );
    });

    test('reads an episode whose info is empty', () {
      final answer = _seriesAnswer(
        episodes: {
          '1': [
            {
              'id': '11',
              'episode_num': '01',
              'title': 'Pilote &amp; fin',
              'container_extension': 'mkv',
              'info': <Object?>[],
              'added': '',
              'season': '1',
            },
          ],
        },
      );

      expect(
        readSeriesInfo(answer, seriesId: 8).episodes.single,
        const ProviderEpisode(
          id: 11,
          season: 1,
          number: 1,
          title: 'Pilote & fin',
          extension: 'mkv',
        ),
      );
    });

    test('reads the other fields of an episode', () {
      final answer = _seriesAnswer(
        episodes: {
          '1': [
            _episode(
              id: 11,
              info: {
                'overview': 'From the overview.',
                'duration': '00:42:30',
                'air_date': '2025-02-01',
                'cover_big': 'https://img.example.net/big.jpg',
              },
            ),
          ],
        },
      );

      final episode = readSeriesInfo(answer, seriesId: 8).episodes.single;

      expect(episode.plot, 'From the overview.');
      expect(episode.duration, const Duration(minutes: 42, seconds: 30));
      expect(episode.releaseDate, DateTime.utc(2025, 2));
      expect(episode.picture, Uri.parse('https://img.example.net/big.jpg'));
    });

    test('reads the seasons, sorted, once each', () {
      final answer = _seriesAnswer(
        seasons: {
          'a': {'season_number': '2', 'name': 'Saison 2', 'cover': ''},
          'b': {
            'season_number': 0,
            'name': 'Spéciaux',
            'cover': 'https://img.example.net/s0.jpg',
          },
          'c': {'season_number': 2, 'name': 'Repeat'},
          'd': {'name': 'No number'},
          'e': {'season_number': -1},
          'f': 'not a season',
        },
      );

      expect(readSeriesInfo(answer, seriesId: 8).seasons, [
        ProviderSeason(
          number: 0,
          name: 'Spéciaux',
          poster: Uri.parse('https://img.example.net/s0.jpg'),
        ),
        const ProviderSeason(number: 2, name: 'Saison 2'),
      ]);
    });

    test('falls back on the other fields of the series', () {
      final answer = {
        'info': {
          'plot': '',
          'description': 'From the description.',
          'actors': 'From the actors.',
          'release_date': '2019-03',
          'cover': '',
          'cover_big': 'https://img.example.net/big.jpg',
          'episode_run_time': 0,
        },
      };

      expect(
        readSeriesInfo(answer, seriesId: 8),
        SeriesInfo(
          seriesId: 8,
          plot: 'From the description.',
          cast: 'From the actors.',
          releaseDate: DateTime.utc(2019, 3),
          poster: Uri.parse('https://img.example.net/big.jpg'),
        ),
      );
    });
  });
}

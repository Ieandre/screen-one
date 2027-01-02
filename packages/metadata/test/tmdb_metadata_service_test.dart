import 'dart:isolate';

import 'package:dio/dio.dart';
import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_metadata/screen_one_metadata.dart';
import 'package:test/test.dart';

import 'support/fake_network.dart';
import 'support/fixtures.dart';

// Invented for the tests.
const _key = 'k3y0123456789abcdef';
const _french = MetadataLanguage(language: 'fr', country: 'FR');

Uri _image(String size, String path) =>
    Uri.parse('https://image.tmdb.org/t/p/$size$path');

void main() {
  late FakeNetwork network;
  late Redactor redactor;

  TmdbMetadataService service({String apiKey = _key, Dio? dio}) =>
      TmdbMetadataService(
        apiKey: apiKey,
        redactor: redactor,
        dio: dio ?? (Dio()..httpClientAdapter = network),
      );

  /// The failure [call] throws.
  Future<Object?> failureOf(Future<Object?> call) =>
      call.then<Object?>((_) => null, onError: (Object error) => error);

  setUp(() {
    network = FakeNetwork((request) => jsonAnswer(listJson([])));
    redactor = Redactor();
  });

  group('requests', () {
    test('search movies with the key, the language and the year', () async {
      await service().search(
        CatalogKind.movie,
        " L'Odyssée ",
        language: _french,
        year: 2026,
      );

      final url = network.requests.single.uri;
      expect(url.scheme, 'https');
      expect(url.host, 'api.themoviedb.org');
      expect(url.path, '/3/search/movie');
      expect(url.queryParameters, {
        'api_key': _key,
        'query': "L'Odyssée",
        'include_adult': 'false',
        'language': 'fr-FR',
        'year': '2026',
      });
    });

    test('search series by the year of their first episode', () async {
      await service().search(
        CatalogKind.series,
        'Wardens',
        language: _french,
        year: 2024,
      );
      await service().search(CatalogKind.series, 'Wardens', language: _french);

      expect(network.requests[0].uri.path, '/3/search/tv');
      expect(
        network.requests[0].uri.queryParameters['first_air_date_year'],
        '2024',
      );
      expect(network.requests[0].uri.queryParameters, isNot(contains('year')));
      expect(
        network.requests[1].uri.queryParameters.keys,
        unorderedEquals(['api_key', 'query', 'include_adult', 'language']),
      );
    });

    test('do not search an empty title', () async {
      final results = await service().search(
        CatalogKind.movie,
        '  ',
        language: _french,
      );

      expect(results, isEmpty);
      expect(network.requests, isEmpty);
    });

    test('ask the details of a movie with all they need', () async {
      network.answer = (request) => jsonAnswer(movieDetailsJson());

      await service().details(CatalogKind.movie, 501, language: _french);

      final url = network.requests.single.uri;
      expect(url.path, '/3/movie/501');
      expect(url.queryParameters, {
        'api_key': _key,
        'language': 'fr-FR',
        'append_to_response': 'credits,images,release_dates,recommendations',
        'include_image_language': 'fr,en,null',
      });
    });

    test(
      'ask the details of a series with the cast of all its seasons',
      () async {
        network.answer = (request) => jsonAnswer(seriesDetailsJson());

        await service().details(CatalogKind.series, 802, language: _french);

        final url = network.requests.single.uri;
        expect(url.path, '/3/tv/802');
        expect(
          url.queryParameters['append_to_response'],
          'aggregate_credits,images,content_ratings,recommendations',
        );
      },
    );

    test('ask English once, and a language without a country', () async {
      network.answer = (request) => jsonAnswer(movieDetailsJson());

      await service().details(
        CatalogKind.movie,
        501,
        language: const MetadataLanguage(language: 'EN', country: 'us'),
      );
      await service().details(
        CatalogKind.movie,
        501,
        language: const MetadataLanguage(language: 'fr', country: ''),
      );

      expect(
        network.requests[0].uri.queryParameters,
        containsPair('language', 'en-US'),
      );
      expect(
        network.requests[0].uri.queryParameters['include_image_language'],
        'en,null',
      );
      expect(network.requests[1].uri.queryParameters['language'], 'fr');
    });

    test('ask the episodes of a season', () async {
      network.answer = (request) => jsonAnswer(seasonJson());

      await service().season(802, 1, language: _french);

      final url = network.requests.single.uri;
      expect(url.path, '/3/tv/802/season/1');
      expect(url.queryParameters, {'api_key': _key, 'language': 'fr-FR'});
    });

    test('ask the trending titles of the week, page by page', () async {
      await service().trending(CatalogKind.movie, language: _french);
      await service().trending(CatalogKind.series, language: _french, page: 3);

      expect(network.requests[0].uri.path, '/3/trending/movie/week');
      expect(network.requests[0].uri.queryParameters, {
        'api_key': _key,
        'language': 'fr-FR',
        'page': '1',
      });
      expect(network.requests[1].uri.path, '/3/trending/tv/week');
      expect(network.requests[1].uri.queryParameters['page'], '3');
    });

    test('give nothing past the last page of the trending titles', () async {
      final titles = await service().trending(
        CatalogKind.movie,
        language: _french,
        page: 501,
      );

      expect(titles, isEmpty);
      expect(network.requests, isEmpty);
    });

    test('refuse a page before the first', () {
      expect(
        () => service().trending(CatalogKind.movie, language: _french, page: 0),
        throwsRangeError,
      );
    });

    test('refuse live channels, which TMDB does not have', () {
      final tmdb = service();

      expect(
        () => tmdb.search(CatalogKind.live, 'News', language: _french),
        throwsArgumentError,
      );
      expect(
        () => tmdb.details(CatalogKind.live, 1, language: _french),
        throwsArgumentError,
      );
      expect(
        () => tmdb.trending(CatalogKind.live, language: _french),
        throwsArgumentError,
      );
      expect(network.requests, isEmpty);
    });

    test('give up on a slow server', () {
      final dio = Dio()..httpClientAdapter = network;
      service(dio: dio);

      expect(dio.options.connectTimeout, const Duration(seconds: 10));
      expect(dio.options.receiveTimeout, const Duration(seconds: 20));
    });
  });

  group('without a key', () {
    test('the service is not available', () {
      expect(service(apiKey: '').isAvailable, isFalse);
      expect(service(apiKey: '  ').isAvailable, isFalse);
      expect(service().isAvailable, isTrue);
    });

    test('every call fails without going to the network', () async {
      final tmdb = service(apiKey: '');

      for (final call in <Future<Object?> Function()>[
        () => tmdb.search(CatalogKind.movie, 'Harbor', language: _french),
        () => tmdb.search(CatalogKind.movie, '', language: _french),
        () => tmdb.details(CatalogKind.movie, 501, language: _french),
        () => tmdb.season(802, 1, language: _french),
        () => tmdb.trending(CatalogKind.series, language: _french),
        () => tmdb.searchPeople('Maren', language: _french),
        () => tmdb.credits(9001, language: _french),
        () => tmdb.certification(CatalogKind.movie, 501, country: 'FR'),
      ]) {
        await expectLater(call(), throwsA(isA<MetadataUnavailable>()));
      }
      expect(network.requests, isEmpty);
    });
  });

  group('the number on IMDb', () {
    Future<int?> ask(CatalogKind kind, Object? id) {
      network.answer = (request) => jsonAnswer({'id': 501, 'imdb_id': id});
      return service().imdbId(kind, 501);
    }

    test('is read for a movie and a series', () async {
      expect(await ask(CatalogKind.movie, 'tt0110912'), 110912);
      expect(network.requests.last.uri.path, '/3/movie/501/external_ids');
      expect(await ask(CatalogKind.series, 'tt33764258'), 33764258);
      expect(network.requests.last.uri.path, '/3/tv/501/external_ids');
    });

    test('is null when TMDB has none', () async {
      for (final id in [null, '', 'nm0000151', 'tt', 42]) {
        expect(await ask(CatalogKind.movie, id), isNull, reason: '$id');
      }
    });
  });

  group('lists', () {
    test('read the movies found', () async {
      network.answer = (request) => jsonAnswer(listJson([movieJson()]));

      final results = await service().search(
        CatalogKind.movie,
        'Harbor',
        language: _french,
      );

      expect(results, [
        TitleSummary(
          id: 501,
          kind: CatalogKind.movie,
          title: 'Le Port de verre',
          originalTitle: 'The Glass Harbor',
          originalLanguage: 'en',
          releaseDate: DateTime.utc(2026, 3, 18),
          overview: 'Une gardienne de phare découvre un port de verre.',
          genres: const {Genre.adventure, Genre.scienceFiction},
          voteAverage: 7.4,
          voteCount: 1280,
          popularity: 87.5,
          poster: _image('w342', '/harbor-fr.jpg'),
          backdrop: _image('w1280', '/harbor-plain.jpg'),
        ),
      ]);
    });

    test('read the series found', () async {
      network.answer = (request) => jsonAnswer(listJson([seriesJson()]));

      final results = await service().search(
        CatalogKind.series,
        'Wardens',
        language: _french,
      );

      expect(results, [
        TitleSummary(
          id: 802,
          kind: CatalogKind.series,
          title: 'Les Gardiens du nord',
          originalTitle: 'Wardens of the North',
          originalLanguage: 'en',
          releaseDate: DateTime.utc(2024, 10, 2),
          genres: const {Genre.scienceFiction, Genre.fantasy, Genre.drama},
          voteAverage: 7.9,
          voteCount: 640,
          popularity: 45,
          poster: _image('w342', '/wardens-fr.jpg'),
          backdrop: _image('w1280', '/wardens-plain.jpg'),
        ),
      ]);
    });

    test('read the trending titles', () async {
      network.answer = (request) => jsonAnswer(
        listJson([
          {...movieJson(), 'media_type': 'movie'},
          {
            ...movieJson(id: 502, title: 'Le Second Port'),
            'media_type': 'movie',
          },
        ]),
      );

      final titles = await service().trending(
        CatalogKind.movie,
        language: _french,
      );

      expect(titles.map((t) => (t.id, t.title)), [
        (501, 'Le Port de verre'),
        (502, 'Le Second Port'),
      ]);
    });

    test('read a title with only its id and its title', () async {
      network.answer = (request) => jsonAnswer(
        listJson([
          {'id': 9, 'title': 'Brume'},
        ]),
      );

      final results = await service().search(
        CatalogKind.movie,
        'Brume',
        language: _french,
      );

      expect(results, [
        const TitleSummary(id: 9, kind: CatalogKind.movie, title: 'Brume'),
      ]);
    });

    test('keep no rating without votes', () async {
      network.answer = (request) =>
          jsonAnswer(listJson([movieJson(voteCount: 0)]));

      final results = await service().search(
        CatalogKind.movie,
        'Harbor',
        language: _french,
      );

      expect(results.single.voteAverage, isNull);
      expect(results.single.voteCount, 0);
    });

    test('use the original title when there is no translated one', () async {
      network.answer = (request) =>
          jsonAnswer(listJson([movieJson(title: ' ')]));

      final results = await service().search(
        CatalogKind.movie,
        'Harbor',
        language: _french,
      );

      expect(results.single.title, 'The Glass Harbor');
    });

    test('leave out, and log, the entries without an id or a title', () async {
      final records = <LogRecord>[];
      final subscription = Logger.root.onRecord.listen(records.add);
      addTearDown(subscription.cancel);
      network.answer = (request) => jsonAnswer(
        listJson([
          movieJson(),
          {'title': 'Sans identifiant'},
          {'id': 7, 'original_title': ''},
          'not an object',
        ]),
      );

      final results = await service().search(
        CatalogKind.movie,
        'Harbor',
        language: _french,
      );

      expect(results.map((t) => t.id), [501]);
      expect(
        records.singleWhere((r) => r.level == Level.WARNING).message,
        'search: 3 entries skipped (unreadable).',
      );
    });

    test('leave out titles for adults and titles of another kind', () async {
      network.answer = (request) => jsonAnswer(
        listJson([
          {...movieJson(id: 1), 'adult': true},
          {...movieJson(id: 2), 'media_type': 'tv'},
          {...movieJson(id: 3), 'media_type': 'movie'},
        ]),
      );

      final titles = await service().trending(
        CatalogKind.movie,
        language: _french,
      );

      expect(titles.map((t) => t.id), [3]);
    });
  });

  group('details', () {
    test('long, are decoded on another isolate, whatever the service '
        'holds', () async {
      // What cannot go to another isolate, as an open connection.
      final port = ReceivePort();
      addTearDown(port.close);
      network.answer = (request) {
        port.hashCode;
        return jsonAnswer({...movieDetailsJson(), 'filler': 'é' * 40000});
      };

      final details = await service().details(
        CatalogKind.movie,
        501,
        language: _french,
      );

      expect(details.summary.title, 'Le Port de verre');
    });

    test('long and broken, fail as the short ones do', () async {
      network.answer = (request) => textAnswer('{"id": ${'1' * 40000}');

      await expectLater(
        service().details(CatalogKind.movie, 501, language: _french),
        throwsA(isA<MetadataUnreadable>()),
      );
    });

    test('of a movie', () async {
      network.answer = (request) => jsonAnswer(movieDetailsJson());

      final details = await service().details(
        CatalogKind.movie,
        501,
        language: _french,
      );

      expect(
        details,
        TitleDetails(
          summary: TitleSummary(
            id: 501,
            kind: CatalogKind.movie,
            title: 'Le Port de verre',
            originalTitle: 'The Glass Harbor',
            originalLanguage: 'en',
            releaseDate: DateTime.utc(2026, 3, 18),
            overview: 'Une gardienne de phare découvre un port de verre.',
            genres: const {Genre.adventure, Genre.scienceFiction},
            voteAverage: 7.4,
            voteCount: 1280,
            popularity: 87.5,
            poster: _image('w342', '/harbor-fr.jpg'),
            backdrop: _image('w1280', '/harbor-plain.jpg'),
          ),
          tagline: 'Suivez la lumière.',
          runtime: const Duration(minutes: 128),
          certification: '12',
          logo: _image('w500', '/logo-fr.png'),
          cast: [
            const CastMember(name: 'Ben Ortiz', character: 'The Keeper'),
            CastMember(
              name: 'Ada North',
              character: 'Mira',
              photo: _image('w185', '/ada.jpg'),
            ),
            const CastMember(name: 'Cleo Park'),
          ],
          directors: const ['Dana Wells', 'Finn Rowe'],
          recommendations: [
            TitleSummary(
              id: 601,
              kind: CatalogKind.movie,
              title: 'La Baie des brumes',
              originalTitle: 'The Glass Harbor',
              originalLanguage: 'en',
              releaseDate: DateTime.utc(2026, 3, 18),
              overview: 'Une gardienne de phare découvre un port de verre.',
              genres: const {Genre.adventure, Genre.scienceFiction},
              voteAverage: 7.4,
              voteCount: 1280,
              popularity: 87.5,
              poster: _image('w342', '/harbor-fr.jpg'),
              backdrop: _image('w1280', '/harbor-plain.jpg'),
            ),
          ],
        ),
      );
    });

    test('of a series', () async {
      network.answer = (request) => jsonAnswer(seriesDetailsJson());

      final details = await service().details(
        CatalogKind.series,
        802,
        language: _french,
      );

      expect(
        details,
        TitleDetails(
          summary: TitleSummary(
            id: 802,
            kind: CatalogKind.series,
            title: 'Les Gardiens du nord',
            originalTitle: 'Wardens of the North',
            originalLanguage: 'en',
            releaseDate: DateTime.utc(2024, 10, 2),
            genres: const {Genre.action, Genre.adventure, Genre.drama},
            voteAverage: 7.9,
            voteCount: 640,
            popularity: 45,
            poster: _image('w342', '/wardens-fr.jpg'),
            backdrop: _image('w1280', '/wardens-plain.jpg'),
          ),
          runtime: const Duration(minutes: 52),
          certification: '12',
          logo: _image('w500', '/wardens-logo.png'),
          cast: [
            const CastMember(name: 'Ines Vale', character: 'Captain Roe'),
            CastMember(
              name: 'Kai Brook',
              character: 'Young Roe',
              photo: _image('w185', '/kai.jpg'),
            ),
            const CastMember(name: 'Lou Marsh'),
          ],
          directors: const ['Gail Moss', 'Hugo Lind'],
          recommendations: [
            TitleSummary(
              id: 803,
              kind: CatalogKind.series,
              title: 'Le Col des loups',
              originalTitle: 'Wardens of the North',
              originalLanguage: 'en',
              releaseDate: DateTime.utc(2024, 10, 2),
              genres: const {Genre.scienceFiction, Genre.fantasy, Genre.drama},
              voteAverage: 7.9,
              voteCount: 640,
              popularity: 45,
              poster: _image('w342', '/wardens-fr.jpg'),
              backdrop: _image('w1280', '/wardens-plain.jpg'),
            ),
          ],
          seasons: [
            SeasonSummary(
              number: 0,
              name: 'Épisodes spéciaux',
              episodeCount: 3,
              airDate: DateTime.utc(2024, 9, 20),
            ),
            SeasonSummary(
              number: 1,
              name: 'Saison 1',
              episodeCount: 8,
              airDate: DateTime.utc(2024, 10, 2),
              poster: _image('w342', '/wardens-s1.jpg'),
            ),
          ],
        ),
      );
    });

    test('with only an id and a title', () async {
      network.answer = (request) => jsonAnswer({'id': 9, 'name': 'Brume'});

      final details = await service().details(
        CatalogKind.series,
        9,
        language: _french,
      );

      expect(
        details,
        const TitleDetails(
          summary: TitleSummary(
            id: 9,
            kind: CatalogKind.series,
            title: 'Brume',
          ),
        ),
      );
    });

    test('take the usual length of an episode when TMDB gives it', () async {
      network.answer = (request) => jsonAnswer({
        ...seriesDetailsJson(),
        'episode_run_time': [0, 45, 50],
      });

      final details = await service().details(
        CatalogKind.series,
        802,
        language: _french,
      );

      expect(details.runtime, const Duration(minutes: 45));
    });

    test(
      'take the first age rating of a movie not released in theaters',
      () async {
        final json = movieDetailsJson()
          ..['release_dates'] = {
            'results': [
              {
                'iso_3166_1': 'fr',
                'release_dates': [
                  {'certification': ' ', 'type': 4},
                  {'certification': '16', 'type': 4},
                  {'certification': '12', 'type': 6},
                ],
              },
            ],
          };
        network.answer = (request) => jsonAnswer(json);

        final details = await service().details(
          CatalogKind.movie,
          501,
          language: _french,
        );

        expect(details.certification, '16');
      },
    );

    test('have no age rating from another country', () async {
      network.answer = (request) => jsonAnswer(seriesDetailsJson());

      final details = await service().details(
        CatalogKind.series,
        802,
        language: const MetadataLanguage(language: 'de', country: 'DE'),
      );

      expect(details.certification, isNull);
    });

    test(
      'keep the first 15 of the cast, in the order of the credits',
      () async {
        final json = movieDetailsJson()
          ..['credits'] = {
            'cast': [
              {'name': 'Unordered'},
              {'character': 'Nameless', 'order': 0},
              for (var order = 20; order > 0; order--)
                {'name': 'Actor $order', 'order': order},
              {'name': 'Also 5', 'order': 5},
            ],
          };
        network.answer = (request) => jsonAnswer(json);

        final details = await service().details(
          CatalogKind.movie,
          501,
          language: _french,
        );

        expect(details.cast.map((c) => c.name), [
          for (var order = 1; order <= 5; order++) 'Actor $order',
          'Also 5',
          for (var order = 6; order <= 14; order++) 'Actor $order',
        ]);
      },
    );

    test(
      'order the cast of a series, those in most episodes when unordered',
      () async {
        final json = seriesDetailsJson()
          ..['aggregate_credits'] = {
            'cast': [
              {'name': 'Two episodes', 'total_episode_count': 2},
              {'name': 'Ten episodes', 'total_episode_count': 10},
              {'name': 'Third', 'order': 3},
              {
                'name': 'First, one episode',
                'order': 1,
                'total_episode_count': 1,
              },
              {
                'name': 'First, five episodes',
                'order': 1,
                'total_episode_count': 5,
              },
              {'name': 'Ten episodes too', 'total_episode_count': 10},
              {'name': 'Unknown'},
            ],
          };
        network.answer = (request) => jsonAnswer(json);

        final details = await service().details(
          CatalogKind.series,
          802,
          language: _french,
        );

        expect(details.cast.map((c) => c.name), [
          'First, five episodes',
          'First, one episode',
          'Third',
          'Ten episodes',
          'Ten episodes too',
          'Two episodes',
          'Unknown',
        ]);
      },
    );

    test('keep the first 15 of the cast of a series', () async {
      final json = seriesDetailsJson()
        ..['aggregate_credits'] = {
          'cast': [
            for (var order = 0; order < 20; order++)
              {
                'name': 'Actor $order',
                'order': order,
                'roles': [
                  {'character': 'Role $order'},
                ],
              },
          ],
        };
      network.answer = (request) => jsonAnswer(json);

      final details = await service().details(
        CatalogKind.series,
        802,
        language: _french,
      );

      expect(details.cast, hasLength(15));
      expect(details.cast.last.character, 'Role 14');
    });

    test('fail without an id or a title', () async {
      network.answer = (request) => jsonAnswer({'id': 501, 'title': ''});

      await expectLater(
        service().details(CatalogKind.movie, 501, language: _french),
        throwsA(
          isA<MetadataUnreadable>().having(
            (f) => f.detail,
            'detail',
            'The details of a movie have no id or no title.',
          ),
        ),
      );
    });
  });

  group('people', () {
    test('are searched by their name, adults left out', () async {
      network.answer = (request) => jsonAnswer(
        listJson([
          personJson(),
          personJson(id: 9002, name: 'Tor Lund', gender: 2),
          personJson(id: 9003, name: 'Sam Vik', gender: 3),
          personJson(id: 9004, name: 'Kai Berg', gender: null),
          personJson(id: 9005, adult: true),
          personJson(id: 9006, name: null),
          'not an object',
        ]),
      );

      final people = await service().searchPeople(' Maren ', language: _french);

      final url = network.requests.single.uri;
      expect(url.path, '/3/search/person');
      expect(url.queryParameters, {
        'api_key': _key,
        'query': 'Maren',
        'include_adult': 'false',
        'language': 'fr-FR',
      });
      expect(people, [
        (
          id: 9001,
          name: 'Maren Ostby',
          photo: _image('w185', '/maren.jpg'),
          gender: PersonGender.female,
          popularity: 31.5,
        ),
        (
          id: 9002,
          name: 'Tor Lund',
          photo: _image('w185', '/maren.jpg'),
          gender: PersonGender.male,
          popularity: 31.5,
        ),
        (
          id: 9003,
          name: 'Sam Vik',
          photo: _image('w185', '/maren.jpg'),
          gender: PersonGender.unknown,
          popularity: 31.5,
        ),
        (
          id: 9004,
          name: 'Kai Berg',
          photo: _image('w185', '/maren.jpg'),
          gender: PersonGender.unknown,
          popularity: 31.5,
        ),
      ]);
    });

    test('are not searched without a name', () async {
      expect(await service().searchPeople('  ', language: _french), isEmpty);
      expect(network.requests, isEmpty);
    });

    test('without results are unreadable', () async {
      network.answer = (request) => jsonAnswer({'page': 1});

      expect(
        await failureOf(service().searchPeople('Maren', language: _french)),
        isA<MetadataUnreadable>(),
      );
    });

    test('have the titles they played in, directed or created', () async {
      network.answer = (request) => jsonAnswer(creditsJson());

      final credits = await service().credits(9001, language: _french);

      final url = network.requests.single.uri;
      expect(url.path, '/3/person/9001/combined_credits');
      expect(url.queryParameters, {'api_key': _key, 'language': 'fr-FR'});
      expect(
        credits,
        unorderedEquals(<PersonCredit>[
          (kind: CatalogKind.movie, id: 502, role: PersonRole.directing),
          (kind: CatalogKind.series, id: 802, role: PersonRole.creating),
          (kind: CatalogKind.series, id: 804, role: PersonRole.directing),
          (kind: CatalogKind.movie, id: 501, role: PersonRole.acting),
          (kind: CatalogKind.series, id: 802, role: PersonRole.acting),
        ]),
      );
    });

    test('have no titles when TMDB gives none', () async {
      network.answer = (request) => jsonAnswer({'id': 9001});

      expect(await service().credits(9001, language: _french), isEmpty);
    });
  });

  group('age ratings', () {
    test('of a movie: the one of its release in theaters', () async {
      network.answer = (request) => jsonAnswer({
        'id': 501,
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
              {'certification': '16', 'type': 4},
              {'certification': '12', 'type': 3},
            ],
          },
        ],
      });

      final rating = await service().certification(
        CatalogKind.movie,
        501,
        country: 'FR',
      );

      expect(rating, '12');
      final url = network.requests.single.uri;
      expect(url.path, '/3/movie/501/release_dates');
      expect(url.queryParameters, {'api_key': _key});
    });

    test('of a series', () async {
      network.answer = (request) => jsonAnswer({
        'id': 802,
        'results': [
          {'iso_3166_1': 'FR', 'rating': '10'},
        ],
      });

      final rating = await service().certification(
        CatalogKind.series,
        802,
        country: 'fr',
      );

      expect(rating, '10');
      expect(network.requests.single.uri.path, '/3/tv/802/content_ratings');
    });

    test('none from another country', () async {
      network.answer = (request) => jsonAnswer({
        'id': 802,
        'results': [
          {'iso_3166_1': 'US', 'rating': 'TV-14'},
        ],
      });

      expect(
        await service().certification(CatalogKind.series, 802, country: 'FR'),
        isNull,
      );
    });

    test('refuse live channels, which TMDB does not have', () {
      expect(
        () => service().certification(CatalogKind.live, 1, country: 'FR'),
        throwsArgumentError,
      );
    });
  });

  group('season', () {
    test('reads its episodes', () async {
      final records = <LogRecord>[];
      final subscription = Logger.root.onRecord.listen(records.add);
      addTearDown(subscription.cancel);
      network.answer = (request) => jsonAnswer(seasonJson());

      final season = await service().season(802, 1, language: _french);

      expect(
        season,
        SeasonDetails(
          number: 1,
          episodes: [
            EpisodeDetails(
              season: 1,
              number: 1,
              title: 'Le Phare éteint',
              overview: 'La lumière du nord s’éteint.',
              runtime: const Duration(minutes: 58),
              airDate: DateTime.utc(2024, 10, 2),
              still: _image('w300', '/wardens-101.jpg'),
            ),
            const EpisodeDetails(season: 1, number: 2),
          ],
        ),
      );
      expect(
        records.singleWhere((r) => r.level == Level.WARNING).message,
        'episodes: 1 entries skipped (unreadable).',
      );
    });

    test('takes the number asked when the answer has none', () async {
      network.answer = (request) => jsonAnswer({
        'episodes': [
          {'episode_number': 1},
        ],
      });

      final season = await service().season(802, 4, language: _french);

      expect(
        season,
        const SeasonDetails(
          number: 4,
          episodes: [EpisodeDetails(season: 4, number: 1)],
        ),
      );
    });

    test('fails without a list of episodes', () async {
      network.answer = (request) => jsonAnswer({'season_number': 1});

      await expectLater(
        service().season(802, 1, language: _french),
        throwsA(isA<MetadataUnreadable>()),
      );
    });
  });

  group('failures', () {
    test('a refused key makes the source unavailable', () async {
      network.answer = (request) => jsonAnswer({
        'success': false,
        'status_code': 7,
        'status_message': 'Invalid API key.',
      }, status: 401);

      await expectLater(
        service().trending(CatalogKind.movie, language: _french),
        throwsA(isA<MetadataUnavailable>()),
      );
    });

    test('an unknown title is not found', () async {
      network.answer = (request) =>
          jsonAnswer({'success': false, 'status_code': 6}, status: 404);

      await expectLater(
        service().details(CatalogKind.movie, 1, language: _french),
        throwsA(isA<MetadataNotFound>()),
      );
    });

    test('too many requests tell how long to wait, when TMDB says', () async {
      for (final (header, expected) in [
        (['30'], const Duration(seconds: 30)),
        (<String>[], null),
        (['Wed, 21 Oct 2026 07:28:00 GMT'], null),
        (['-1'], null),
      ]) {
        network.answer = (request) => jsonAnswer(
          {'status_code': 25},
          status: 429,
          headers: {if (header.isNotEmpty) 'retry-after': header},
        );

        await expectLater(
          service().trending(CatalogKind.movie, language: _french),
          throwsA(
            isA<MetadataTooManyRequests>().having(
              (f) => f.retryAfter,
              'retryAfter',
              expected,
            ),
          ),
        );
      }
    });

    test('a server error, no answer or a slow answer is unreachable', () async {
      for (final answer in <Answer>[
        (request) => textAnswer('Bad gateway', status: 502),
        (request) => jsonAnswer({}, status: 500),
        noAnswer,
        tooSlow,
      ]) {
        network.answer = answer;

        await expectLater(
          service().search(CatalogKind.movie, 'Harbor', language: _french),
          throwsA(isA<MetadataUnreachable>()),
        );
      }
    });

    test('another refusal is unreadable', () async {
      network.answer = (request) => jsonAnswer({}, status: 422);

      await expectLater(
        service().trending(CatalogKind.series, language: _french),
        throwsA(
          isA<MetadataUnreadable>().having(
            (f) => f.detail,
            'detail',
            '/trending/tv/week: HTTP 422',
          ),
        ),
      );
    });

    test('an answer that is not JSON is unreadable', () async {
      network.answer = (request) => textAnswer('<html>Maintenance</html>');

      await expectLater(
        service().search(CatalogKind.movie, 'Harbor', language: _french),
        throwsA(
          isA<MetadataUnreadable>().having(
            (f) => f.detail,
            'detail',
            '/search/movie: not valid JSON: <html>Maintenance</html>',
          ),
        ),
      );
    });

    test(
      'an answer that is not an object, or has no results, is unreadable',
      () async {
        for (final body in [
          [1, 2],
          {'page': 1},
        ]) {
          network.answer = (request) => jsonAnswer(body);

          await expectLater(
            service().search(CatalogKind.movie, 'Harbor', language: _french),
            throwsA(isA<MetadataUnreadable>()),
          );
        }
      },
    );
  });

  group('the key', () {
    test('is registered for redaction', () {
      service();

      expect(redactor.redact('key $_key'), 'key ***');
    });

    test('leaves no piece of itself where an excerpt is cut', () async {
      for (var start = 100; start <= 125; start++) {
        network.answer = (request) => textAnswer('${'x' * start}$_key end');

        final failure = await failureOf(
          service().search(CatalogKind.movie, 'Harbor', language: _french),
        );

        expect(
          (failure! as MetadataUnreadable).detail,
          isNot(contains(_key.substring(0, 4))),
          reason: 'key at $start',
        );
      }
    });

    test('never appears in a failure or a log', () async {
      final records = <LogRecord>[];
      final subscription = Logger.root.onRecord.listen(records.add);
      addTearDown(subscription.cancel);
      final tmdb = service();
      final failures = <Object?>[];

      for (final answer in <Answer>[
        // An answer that repeats the request, key included.
        (request) => textAnswer('Error on ${request.uri} (key $_key)' * 3),
        (request) => textAnswer('${request.uri}', status: 401),
        (request) => textAnswer('${request.uri}', status: 400),
        noAnswer,
      ]) {
        network.answer = answer;
        failures.add(
          await failureOf(
            tmdb.search(CatalogKind.movie, 'Harbor', language: _french),
          ),
        );
      }

      expect(failures, everyElement(isA<MetadataFailure>()));
      expect(records, hasLength(greaterThanOrEqualTo(3)));
      for (final text in [
        ...failures.map((f) => '$f'),
        ...records.map((r) => '${r.message} ${r.error ?? ''}'),
        '$tmdb',
      ]) {
        expect(text, isNot(contains(_key)));
      }
    });
  });

  test('creates its own network access when none is given', () {
    TmdbMetadataService(apiKey: _key, redactor: redactor).close();
  });

  test('closes its network connections', () {
    service().close();

    expect(network.closed, isTrue);
  });
}

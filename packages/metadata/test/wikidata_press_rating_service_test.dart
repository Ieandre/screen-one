import 'package:dio/dio.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_metadata/screen_one_metadata.dart';
import 'package:test/test.dart';

import 'support/fake_network.dart';

const _rottenTomatoes = 'Q105584';
const _tomatometer = 'Q108403393';
const _metacritic = 'Q150248';
const _metascore = 'Q106515043';

Map<String, Object?> _snak(Object? value) => {
  'datavalue': {'value': value},
};

/// A score, as Wikidata writes it. The scores are invented.
Map<String, Object?> _score(
  String text, {
  String? by,
  String? method,
  String? date,
  String rank = 'normal',
}) => {
  'rank': rank,
  'mainsnak': _snak(text),
  'qualifiers': {
    if (by != null)
      'P447': [
        _snak({'id': by}),
      ],
    if (method != null)
      'P459': [
        _snak({'id': method}),
      ],
    if (date != null)
      'P585': [
        _snak({'time': '+${date}T00:00:00Z'}),
      ],
  },
};

void main() {
  late FakeNetwork network;
  late WikidataPressRatingService service;

  /// Wikidata has the title, with [scores].
  void knows(List<Object?> scores) => network.answer = (request) => jsonAnswer(
    request.uri.queryParameters['action'] == 'query'
        ? {
            'query': {
              'search': [
                {'title': 'Q42'},
              ],
            },
          }
        : {
            'claims': {'P444': scores},
          },
  );

  setUp(() {
    network = FakeNetwork((request) => jsonAnswer(const <String, Object?>{}));
    service = WikidataPressRatingService(
      userAgent: 'Test/1.0',
      dio: Dio()..httpClientAdapter = network,
    );
  });

  Future<PressRatings> ask([CatalogKind kind = CatalogKind.movie]) =>
      service.ratings(kind, 501);

  test('finds the title by its number, then asks its scores', () async {
    knows([
      _score('94%', by: _rottenTomatoes, method: _tomatometer),
      _score('88/100', by: _metacritic, method: _metascore),
    ]);

    expect(await ask(), const PressRatings(rottenTomatoes: 94, metacritic: 88));
    final [search, claims] = network.requests;
    expect(search.uri.host, 'www.wikidata.org');
    expect(search.headers['user-agent'], 'Test/1.0');
    expect(search.uri.queryParameters['srsearch'], 'haswbstatement:P4947=501');
    expect(claims.uri.queryParameters['entity'], 'Q42');
    expect(claims.uri.queryParameters['property'], 'P444');
  });

  test('a series has its own number', () async {
    knows([]);
    expect(await ask(CatalogKind.series), const PressRatings());
    expect(
      network.requests.first.uri.queryParameters['srsearch'],
      'haswbstatement:P4983=501',
    );
  });

  test('has none for a title Wikidata does not know', () async {
    network.answer = (request) => jsonAnswer({
      'query': {'search': <Object?>[]},
    });

    expect(await ask(), const PressRatings());
    expect(network.requests, hasLength(1));
  });

  test('takes the score of the critics, never another one', () async {
    knows([
      // The average of the critics, the viewers, another site.
      _score('4.5/10', by: _rottenTomatoes),
      _score('81%', by: _rottenTomatoes, method: 'Q1'),
      _score('7.2/10', by: _metacritic),
      _score('99%', by: 'Q2'),
      _score('98%'),
      _score('120%', by: _rottenTomatoes),
      'nothing',
      _score('30 %', by: _rottenTomatoes),
    ]);

    expect(await ask(), const PressRatings(rottenTomatoes: 30));
  });

  test('takes the latest score, unless one is preferred', () async {
    final old = _score('70%', by: _rottenTomatoes, date: '2020-01-01');
    final latest = _score('72%', by: _rottenTomatoes, date: '2025-07-14');
    final wrong = _score(
      '10%',
      by: _rottenTomatoes,
      date: '2026-01-01',
      rank: 'deprecated',
    );
    knows([_score('60%', by: _rottenTomatoes), old, latest, old, wrong]);
    expect((await ask()).rottenTomatoes, 72);

    knows([
      latest,
      _score('71%', by: _rottenTomatoes, date: '2024-01-01', rank: 'preferred'),
      latest,
    ]);
    expect((await ask()).rottenTomatoes, 71);
  });

  test('tells why it cannot answer', () async {
    Future<void> fails(Answer answer, Matcher failure) async {
      network.answer = answer;
      await expectLater(ask(), throwsA(failure));
    }

    await fails(noAnswer, isA<MetadataUnreachable>());
    await fails(
      (request) => textAnswer('', status: 503),
      isA<MetadataUnreachable>(),
    );
    await fails(
      (request) => textAnswer('', status: 429),
      isA<MetadataTooManyRequests>(),
    );
    await fails(
      (request) => textAnswer('', status: 403),
      isA<MetadataUnreadable>(),
    );
    await fails(
      (request) => jsonAnswer({
        'error': {'code': 'ratelimited'},
      }),
      isA<MetadataUnreadable>(),
    );
    await fails(
      (request) => textAnswer(
        'You are making too many requests',
        headers: {
          Headers.contentTypeHeader: ['text/plain'],
        },
      ),
      isA<MetadataUnreadable>(),
    );
  });

  test('closes the network', () {
    service.close();
    expect(network.closed, isTrue);
  });
}

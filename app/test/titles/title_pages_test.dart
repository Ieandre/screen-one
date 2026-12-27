import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/subscriptions/data/subscription_client.dart';
import 'package:screen_one/titles/data/title_pages.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sources/screen_one_sources.dart';

import '../support/titles.dart';

void main() {
  group('the trends', () {
    late TitleWorld world;
    late TitlePages pages;

    setUp(() {
      world = TitleWorld(works: [voyage, route]);
      pages = TitlePages(
        metadata: world.metadata,
        cache: world.cache,
        clock: world.clock,
      );
    });

    tearDown(() => world.client.close());

    Future<List<String>> trends() async => [
      for (final title in await pages.trending(CatalogKind.movie, french))
        title.title,
    ];

    test('are asked the first time, then used again', () async {
      world.metadata.trends[CatalogKind.movie] = [voyageDetails.summary];
      expect(await trends(), ['Le Grand Voyage']);

      world.metadata.trends[CatalogKind.movie] = [routeDetails.summary];
      world.clock.advance(TitlePages.trendsAge ~/ 2);
      expect(await trends(), ['Le Grand Voyage']);
    });

    test('kept too long are given at once, and renewed for the next '
        'time', () async {
      world.metadata.trends[CatalogKind.movie] = [voyageDetails.summary];
      await trends();

      world.metadata.trends[CatalogKind.movie] = [routeDetails.summary];
      world.clock.advance(TitlePages.trendsAge * 2);
      expect(await trends(), ['Le Grand Voyage']);
      await pages.renewed();
      expect(await trends(), ['La Route']);
    });

    test('kept too long stay when the metadata source does not '
        'answer', () async {
      world.metadata.trends[CatalogKind.movie] = [voyageDetails.summary];
      await trends();

      final silent = TitlePages(
        metadata: _Silent(),
        cache: world.cache,
        clock: world.clock,
      );
      world.clock.advance(TitlePages.trendsAge * 2);
      expect(
        [
          for (final title in await silent.trending(CatalogKind.movie, french))
            title.title,
        ],
        ['Le Grand Voyage'],
      );
      await silent.renewed();
      expect(await trends(), ['Le Grand Voyage']);
    });
  });

  group('the page of a series', () {
    test(
      'long, is read on another isolate, whatever its client holds',
      () async {
        final world = TitleWorld(works: [neighbours]);
        addTearDown(world.client.close);
        // A client holding what cannot go to another isolate, as an open
        // connection does.
        final port = ReceivePort();
        addTearDown(port.close);
        final client = XtreamSubscriptionClient.over(
          titleSource,
          XtreamClient(
            source: titleSource,
            redactor: Redactor(),
            clock: world.clock,
            dio: Dio()..httpClientAdapter = _Holding(port),
          ),
        );
        addTearDown(client.close);
        final long = neighboursInfo.copyWith(
          episodes: [
            for (var season = 1; season <= 20; season++)
              for (var number = 1; number <= 24; number++)
                neighboursEpisode(season, number),
          ],
        );
        world.cache.keepSeries(long, titleNow);
        final pages = TitlePages(
          metadata: world.metadata,
          cache: world.cache,
          clock: world.clock,
        );

        final read = await pages.series(client, titleSource.id, long.seriesId);

        expect(read.episodes, hasLength(20 * 24));
        expect(
          await pages.keptEpisodes(titleSource.id, long.seriesId),
          hasLength(20 * 24),
        );
      },
    );
  });

  group('the episodes of a series kept', () {
    late TitleWorld world;
    late TitlePages pages;
    final source = titleSource.id;
    final id = neighboursInfo.seriesId;

    TitlePages pagesOf(MetadataCache cache) =>
        TitlePages(metadata: world.metadata, cache: cache, clock: world.clock);

    /// The client of a provider whose page of the series lists [episodes].
    SubscriptionClient answering(List<(int, int)> episodes) {
      final client = XtreamSubscriptionClient.over(
        titleSource,
        XtreamClient(
          source: titleSource,
          redactor: Redactor(),
          clock: world.clock,
          dio: Dio()..httpClientAdapter = _Answering(episodes),
        ),
      );
      addTearDown(client.close);
      return client;
    }

    setUp(() {
      world = TitleWorld(works: [neighbours]);
      pages = pagesOf(world.cache);
    });

    tearDown(() => world.client.close());

    test(
      'are read without the network, whatever the age of the page',
      () async {
        world.clock.advance(TitlePages.seriesAge * 10);

        expect(await pages.keptEpisodes(source, id), const [
          (1, 1),
          (1, 2),
          (1, 3),
          (2, 1),
          (2, 2),
        ]);
        expect(await pages.keptEpisodes(source, 404), isNull);
      },
    );

    test('are remembered until the page is renewed', () async {
      expect(await pages.keptEpisodes(source, id), hasLength(5));
      world.cache.keepSeries(
        neighboursInfo.copyWith(episodes: [neighboursEpisode(1, 1)]),
        titleNow,
      );
      expect(await pages.keptEpisodes(source, id), hasLength(5));

      world.clock.advance(TitlePages.seriesAge * 2);
      await pages.series(answering(const [(1, 1), (1, 2)]), source, id);

      expect(await pages.keptEpisodes(source, id), const [(1, 1), (1, 2)]);
    });

    test('read from a page renewed meanwhile are not remembered', () async {
      final gate = Completer<void>();
      pages = pagesOf(_Gated(world.cache, gate.future));
      final reading = pages.keptEpisodes(source, id);

      world.clock.advance(TitlePages.seriesAge * 2);
      await pages.series(answering(const [(1, 1)]), source, id);
      gate.complete();

      expect(await reading, hasLength(5));
      expect(await pages.keptEpisodes(source, id), const [(1, 1)]);
    });

    test('are remembered for the last series read only', () async {
      const count = TitlePages.rememberedSeries + 1;
      for (var series = 1; series <= count; series++) {
        world.cache.keepSeries(
          neighboursInfo.copyWith(seriesId: series),
          titleNow,
        );
        await pages.keptEpisodes(source, series);
      }
      for (final series in [1, count]) {
        world.cache.keepSeries(
          neighboursInfo.copyWith(
            seriesId: series,
            episodes: [neighboursEpisode(1, 1)],
          ),
          titleNow,
        );
      }

      // The first one was forgotten; the last one is remembered.
      expect(await pages.keptEpisodes(source, 1), const [(1, 1)]);
      expect(await pages.keptEpisodes(source, count), hasLength(5));
    });
  });
}

/// A provider whose page of a series lists [episodes], by season and
/// number.
final class _Answering implements HttpClientAdapter {
  new(this.episodes);

  final List<(int, int)> episodes;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode({
      'info': {'name': 'FR| Les Voisins'},
      'episodes': {
        for (final season in {for (final (season, _) in episodes) season})
          '$season': [
            for (final (place, number) in episodes)
              if (place == season)
                {'id': season * 100 + number, 'episode_num': number},
          ],
      },
    }),
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

/// The cache [kept], whose first text read is given only once [gate]
/// opens: as it was when it was read.
final class _Gated implements MetadataCache {
  new(this.kept, this.gate);

  final MetadataCache kept;
  final Future<void> gate;
  var _gated = true;

  @override
  Future<CachedText?> read(String key) async {
    final text = await kept.read(key);
    if (_gated) {
      _gated = false;
      await gate;
    }
    return text;
  }

  @override
  Future<void> write(String key, String text, {required DateTime at}) =>
      kept.write(key, text, at: at);

  @override
  Future<WorkMatch?> match(SourceId source, CatalogKind kind, WorkKey work) =>
      kept.match(source, kind, work);

  @override
  Future<void> saveMatch(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    WorkMatch match,
  ) => kept.saveMatch(source, kind, work, match);

  @override
  Future<void> saveSummaries(
    List<TitleSummary> titles,
    MetadataLanguage language, {
    required DateTime at,
  }) => kept.saveSummaries(titles, language, at: at);

  @override
  Future<TitleSummary?> summary(
    CatalogKind kind,
    int id,
    MetadataLanguage language,
  ) => kept.summary(kind, id, language);
}

/// A server that holds [port], and never answers.
final class _Holding implements HttpClientAdapter {
  new(this.port);

  final ReceivePort port;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => Future.error(
    DioException.connectionError(requestOptions: options, reason: 'refused'),
  );

  @override
  void close({bool force = false}) {}
}

/// A metadata source that never answers.
final class _Silent implements MetadataService {
  @override
  Future<int?> imdbId(CatalogKind kind, int id) =>
      Future.error(const MetadataFailure.unreachable());

  @override
  bool get isAvailable => true;

  @override
  Future<List<PersonSummary>> searchPeople(
    String name, {
    required MetadataLanguage language,
  }) => Future.error(const MetadataFailure.unreachable());

  @override
  Future<List<PersonCredit>> credits(
    int personId, {
    required MetadataLanguage language,
  }) => Future.error(const MetadataFailure.unreachable());

  @override
  Future<List<TitleSummary>> search(
    CatalogKind kind,
    String title, {
    required MetadataLanguage language,
    int? year,
  }) => Future.error(const MetadataFailure.unreachable());

  @override
  Future<TitleDetails> details(
    CatalogKind kind,
    int id, {
    required MetadataLanguage language,
  }) => Future.error(const MetadataFailure.unreachable());

  @override
  Future<SeasonDetails> season(
    int seriesId,
    int season, {
    required MetadataLanguage language,
  }) => Future.error(const MetadataFailure.unreachable());

  @override
  Future<String?> certification(
    CatalogKind kind,
    int id, {
    required String country,
  }) => Future.error(const MetadataFailure.unreachable());

  @override
  Future<List<TitleSummary>> trending(
    CatalogKind kind, {
    required MetadataLanguage language,
    int page = 1,
  }) => Future.error(const MetadataFailure.unreachable());
}

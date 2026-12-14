import 'dart:isolate';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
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
        final client = XtreamClient(
          source: titleSource,
          redactor: Redactor(),
          clock: world.clock,
          dio: Dio()..httpClientAdapter = _Holding(port),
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
      },
    );
  });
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

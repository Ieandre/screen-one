import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/titles/data/title_pages.dart';
import 'package:screen_one_core/screen_one_core.dart';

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
}

/// A metadata source that never answers.
final class _Silent implements MetadataService {
  @override
  bool get isAvailable => true;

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
  Future<List<TitleSummary>> trending(
    CatalogKind kind, {
    required MetadataLanguage language,
    int page = 1,
  }) => Future.error(const MetadataFailure.unreachable());
}

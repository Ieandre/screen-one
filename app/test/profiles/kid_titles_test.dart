import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/home/state/home_rows.dart';
import 'package:screen_one/titles/state/catalog_rows.dart';
import 'package:screen_one/titles/state/title_page_state.dart';
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/profiles.dart';
import '../support/titles.dart';

void main() {
  late TitleWorld world;

  setUp(() {
    world = TitleWorld();
    addTearDown(world.client.close);
    // The movies are matched too: their ratings can be known.
    for (final (work, id) in [(voyage, 1001), (route, 2002)]) {
      world.cache.matches[(CatalogKind.movie, work.key)] = WorkMatch(
        method: MatchMethod.provider,
        confidence: 1,
        matchedAt: titleNow,
        metadataId: id,
      );
    }
    world.works.ratings
      ..[(CatalogKind.movie, 1001, 'FR')] = 6
      ..[(CatalogKind.movie, 2002, 'FR')] = 16
      ..[(CatalogKind.series, 3003, 'FR')] = 10;
  });

  ProviderContainer containerFor(Profile profile) {
    final container = ProviderContainer.test(
      overrides: [
        ...world.overrides,
        ...profiled(profiles: MemoryProfiles([profile])),
      ],
    );
    return container;
  }

  List<String> titlesOf(Iterable<CatalogTitle> titles) => [
    for (final title in titles) title.work.title,
  ];

  List<String> rowOf(List<RowTitle> row) => [
    for (final title in row) title.title.work.title,
  ];

  test('a child’s profile sees in the grids only the titles rated for its '
      'age', () async {
    final child = containerFor(leo);
    final adult = containerFor(camille);
    Future<List<CatalogTitle>> grid(ProviderContainer of, CatalogKind kind) =>
        of.read(gridPageProvider(kind, null, WorkOrder.added, 0).future);

    expect(titlesOf(await grid(child, CatalogKind.movie)), ['Le Grand Voyage']);
    expect(titlesOf(await grid(child, CatalogKind.series)), ['Les Voisins']);
    expect(
      titlesOf(await grid(adult, CatalogKind.movie)),
      unorderedEquals(['La Route', 'Le Grand Voyage']),
    );
    // Up to 12, still not the movie rated 16.
    final older = containerFor(leo.copyWith(kid: KidLimit.upTo12));
    expect(titlesOf(await grid(older, CatalogKind.movie)), ['Le Grand Voyage']);
  });

  test('a child’s profile does not see a title whose rating is not '
      'known', () async {
    world.works.ratings.remove((CatalogKind.series, 3003, 'FR'));

    final child = containerFor(leo);

    expect(
      await child.read(
        gridPageProvider(CatalogKind.series, null, WorkOrder.added, 0).future,
      ),
      isEmpty,
    );
  });

  test('the rows of the home of a child’s profile hold only the titles '
      'rated for its age', () async {
    world.metadata.trends[CatalogKind.movie] = [
      routeDetails.summary,
      voyageDetails.summary,
    ];
    for (final work in [voyage, route]) {
      await world.myList.add(
        titleSource.id,
        CatalogKind.movie,
        work.key,
        at: titleNow,
      );
      await world.watched.save(
        titleSource.id,
        WatchProgress(
          key: WatchKey(kind: CatalogKind.movie, work: work.key),
          position: const Duration(minutes: 30),
          duration: const Duration(hours: 2),
          finished: false,
          modifiedAt: titleNow,
        ),
      );
    }

    final child = containerFor(leo);

    for (final row in [
      HomeRow.tonight,
      HomeRow.resume,
      HomeRow.newMovies,
      HomeRow.myList,
    ]) {
      expect(rowOf(await child.read(homeRowProvider(row).future)), [
        'Le Grand Voyage',
      ], reason: '$row');
    }
    expect(
      rowOf(
        await containerFor(camille)
            .read(homeRowProvider(HomeRow.myList).future),
      ),
      hasLength(2),
    );
  });

  test('a child’s profile opens only the pages of the titles rated for its '
      'age, with their similar titles rated so', () async {
    final child = containerFor(leo);
    final adult = containerFor(camille);

    expect(
      await child.read(titleWorkProvider(CatalogKind.movie, route.key).future),
      isNull,
    );
    expect(
      await child.read(titleWorkProvider(CatalogKind.movie, voyage.key).future),
      isNotNull,
    );
    expect(await child.read(titleSimilarProvider(voyage.key).future), isEmpty);
    expect(
      titlesOf(await adult.read(titleSimilarProvider(voyage.key).future)),
      ['La Route'],
    );
  });
}

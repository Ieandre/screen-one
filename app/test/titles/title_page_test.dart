import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/navigation/router.dart';
import 'package:screen_one/titles/state/title_page_state.dart';
import 'package:screen_one/titles/ui/title_page.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/titles.dart';

void main() {
  group('the page of a movie', () {
    Future<GoRouter> showVoyage(WidgetTester tester, TitleWorld world) =>
        showTitle(tester, world, kind: CatalogKind.movie, work: voyage.key);

    testWidgets('shows what the metadata source says, once matched', (
      tester,
    ) async {
      final world = TitleWorld();
      await showVoyage(tester, world);

      expect(find.text('Partir, enfin.'), findsOneWidget);
      expect(find.text('8,0'), findsOneWidget);
      expect(find.text('2024 · Aventure, Drame · 2 h 16'), findsOneWidget);
      expect(find.text('12+'), findsOneWidget);
      expect(find.text('4K'), findsOneWidget);
      expect(find.text('HDR'), findsOneWidget);
      expect(find.text('FR'), findsOneWidget);
      expect(
        find.text('Deux amis, une voiture, et tout le pays à traverser.'),
        findsOneWidget,
      );
      // The provider gave the identifier: the match is kept for good.
      final match = world.cache.matches[(CatalogKind.movie, voyage.key)];
      expect(match?.method, MatchMethod.provider);
      expect(match?.metadataId, 1001);
      expect(match?.confidence, 1);
    });

    testWidgets('shows what the provider says, without a match', (
      tester,
    ) async {
      final world = TitleWorld();
      world.cache.texts.clear();
      world.cache.keepMovie(voyageInfo.copyWith(tmdbId: null), titleNow);
      await showVoyage(tester, world);

      // In the header and in the small logo, written for want of a logo.
      expect(find.text('Le Grand Voyage'), findsNWidgets(2));
      expect(find.text('Deux amis traversent le pays.'), findsOneWidget);
      expect(find.text('2024 · Action, Aventure · 2 h 16'), findsOneWidget);
      expect(find.text('Partir, enfin.'), findsNothing);
      expect(find.text('8,0'), findsNothing);
      // Searched at once, in vain.
      final match = world.cache.matches[(CatalogKind.movie, voyage.key)];
      expect(match?.method, MatchMethod.search);
      expect(match?.metadataId, isNull);
    });

    testWidgets('stays sober when the provider does not answer', (
      tester,
    ) async {
      final world = TitleWorld(providerPages: false);
      await showVoyage(tester, world);

      expect(find.text('Le Grand Voyage'), findsNWidgets(2));
      expect(find.text('Lecture'), findsOneWidget);
      expect(find.text('8,0'), findsNothing);
    });

    testWidgets('hides a rating with too few votes', (tester) async {
      final world = TitleWorld();
      world.metadata.known[(CatalogKind.movie, 1001)] = voyageDetails.copyWith(
        summary: voyageDetails.summary.copyWith(voteCount: 49),
      );
      await showVoyage(tester, world);

      expect(find.text('Partir, enfin.'), findsOneWidget);
      expect(find.text('8,0'), findsNothing);
    });

    /// The ratings of the page, each after its site.
    List<String> ratings(WidgetTester tester) => [
      for (final line in tester.widgetList<RatingsLine>(
        find.byType(RatingsLine),
      ))
        for (final rating in line.ratings)
          '${rating.brand.name} ${rating.score}'.replaceAll(RegExp(r'\s'), ' '),
    ];

    testWidgets('shows every rating known', (tester) async {
      final world = TitleWorld();
      world.metadata.imdbIds[(CatalogKind.movie, 1001)] = 77;
      world.imdb.known[77] = const ImdbRating(average: 8.3, votes: 642854);
      world.press.known[(CatalogKind.movie, 1001)] = const PressRatings(
        rottenTomatoes: 94,
        metacritic: 88,
      );
      await showVoyage(tester, world);
      await tester.pump(pressRatingsDelay);
      await tester.pumpAndSettle();

      expect(ratings(tester), [
        'imdb 8,3',
        'freshTomato 94 %',
        'metacritic 88',
        'tmdb 8,0',
      ]);
      // Kept, for the cards and for the next time.
      expect(
        world.imdbRatings.kept[(CatalogKind.movie, 1001)]?.rating?.average,
        8.3,
      );
    });

    testWidgets('asks nothing of the press for a page left at once', (
      tester,
    ) async {
      final world = TitleWorld();
      final container = ProviderContainer.test(overrides: world.overrides);
      final asking = container.listen(
        titlePressRatingsProvider(CatalogKind.movie, voyage.key),
        (_, _) {},
      );
      await tester.pump(pressRatingsDelay ~/ 2);
      asking.close();
      await tester.pump(pressRatingsDelay);

      expect(world.press.asked, isEmpty);
    });

    testWidgets('does not trust a doubtful match', (tester) async {
      final world = TitleWorld();
      world.cache.texts.clear();
      world.cache.keepMovie(voyageInfo.copyWith(tmdbId: null), titleNow);
      world.cache.matches[(CatalogKind.movie, voyage.key)] = WorkMatch(
        method: MatchMethod.search,
        confidence: 0.5,
        matchedAt: titleNow,
        metadataId: 1001,
      );
      await showVoyage(tester, world);

      expect(find.text('Partir, enfin.'), findsNothing);
      expect(find.text('Deux amis traversent le pays.'), findsOneWidget);
    });

    testWidgets('keeps the match chosen by hand', (tester) async {
      final world = TitleWorld();
      world.cache.matches[(CatalogKind.movie, voyage.key)] = WorkMatch(
        method: MatchMethod.manual,
        confidence: 1,
        matchedAt: titleNow,
      );
      await showVoyage(tester, world);

      expect(find.text('Partir, enfin.'), findsNothing);
      expect(
        world.cache.matches[(CatalogKind.movie, voyage.key)]?.metadataId,
        isNull,
      );
    });

    testWidgets('chooses a version, the recommended one first', (tester) async {
      final world = TitleWorld();
      await showVoyage(tester, world);

      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('Version · 4K HDR · FR'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.enter);

      expect(find.text('Versions'), findsOneWidget);
      expect(find.text('Recommandée'), findsOneWidget);
      expect(find.text('VOSTFR'), findsOneWidget);
      expect(find.text('FR · CAM'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.enter);

      expect(world.choices.versions[(CatalogKind.movie, voyage.key)], 502);
      expect(find.text('Versions'), findsNothing);
      expect(find.text('Version · VOSTFR'), findsOneWidget);
      await tester.pump(ScreenOneMotion.notification);
      await tester.pumpAndSettle();
    });

    testWidgets('adds the movie to My list, and takes it out', (tester) async {
      final world = TitleWorld();
      await showVoyage(tester, world);

      await press(tester, LogicalKeyboardKey.arrowRight, times: 2);
      expect(find.text('Ajouter à Ma liste'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.enter);
      expect(world.myList.works, {(CatalogKind.movie, voyage.key)});
      expect(find.text('Dans Ma liste'), findsOneWidget);

      await press(tester, LogicalKeyboardKey.enter);
      expect(world.myList.works, isEmpty);
      await tester.pump(ScreenOneMotion.notification);
      await tester.pumpAndSettle();
    });

    testWidgets('corrects the page with a title of the metadata source', (
      tester,
    ) async {
      final world = TitleWorld();
      world.metadata.found = [routeDetails.summary];
      await showVoyage(tester, world);

      await press(tester, LogicalKeyboardKey.arrowRight, times: 3);
      await press(tester, LogicalKeyboardKey.enter);
      expect(find.text('Options'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(find.text('Corriger la fiche'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.enter);

      final panel = find.byType(TitlePanel);
      expect(
        find.descendant(of: panel, matching: find.text('La Route')),
        findsOne,
      );
      expect(find.text('Garder les informations du fournisseur'), findsOne);
      await press(tester, LogicalKeyboardKey.enter);

      final match = world.cache.matches[(CatalogKind.movie, voyage.key)];
      expect(match?.method, MatchMethod.manual);
      expect(match?.metadataId, 2002);
      expect(find.text('Une route sans fin.'), findsOneWidget);
      await tester.pump(ScreenOneMotion.notification);
      await tester.pumpAndSettle();
    });

    testWidgets('matches at once a work whose turn has not come', (
      tester,
    ) async {
      final world = TitleWorld(providerPages: false);
      world.metadata.found = [voyageDetails.summary];
      await showVoyage(tester, world);

      expect(find.text('Partir, enfin.'), findsOneWidget);
      final match = world.cache.matches[(CatalogKind.movie, voyage.key)];
      expect(match?.metadataId, 1001);
    });

    testWidgets('opens the page of the version corrected, when it held '
        'another title', (tester) async {
      final world = TitleWorld();
      world.works.held[voyage.versions.first.id] = route.key;
      world.metadata.found = [routeDetails.summary];
      await showVoyage(tester, world);

      await press(tester, LogicalKeyboardKey.arrowRight, times: 3);
      await press(tester, LogicalKeyboardKey.enter);
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.enter);
      await press(tester, LogicalKeyboardKey.enter);

      final match = world.cache.matches[(CatalogKind.movie, route.key)];
      expect(match?.method, MatchMethod.manual);
      expect(match?.metadataId, 2002);
      expect(
        world.cache.matches[(CatalogKind.movie, voyage.key)]?.method,
        isNot(MatchMethod.manual),
      );
      expect(tester.widget<TitlePage>(find.byType(TitlePage)).work, route.key);
    });

    testWidgets('keeps the provider page when asked', (tester) async {
      final world = TitleWorld();
      world.metadata.found = [routeDetails.summary];
      await showVoyage(tester, world);

      await press(tester, LogicalKeyboardKey.arrowRight, times: 3);
      await press(tester, LogicalKeyboardKey.enter);
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.enter);
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.enter);

      final match = world.cache.matches[(CatalogKind.movie, voyage.key)];
      expect(match?.method, MatchMethod.manual);
      expect(match?.metadataId, isNull);
      expect(find.text('Deux amis traversent le pays.'), findsOneWidget);
      await tester.pump(ScreenOneMotion.notification);
      await tester.pumpAndSettle();
    });

    testWidgets('marks the movie as watched', (tester) async {
      final world = TitleWorld();
      await showVoyage(tester, world);

      await press(tester, LogicalKeyboardKey.arrowRight, times: 3);
      await press(tester, LogicalKeyboardKey.enter);
      await press(tester, LogicalKeyboardKey.enter);

      final kept = world.watched.kept.values.single;
      expect(kept.key, WatchKey(kind: CatalogKind.movie, work: voyage.key));
      expect(kept.finished, isTrue);
      await tester.pump(ScreenOneMotion.notification);
      await tester.pumpAndSettle();
    });

    testWidgets('shows the technical details without any address', (
      tester,
    ) async {
      final world = TitleWorld();
      await showVoyage(tester, world);

      await press(tester, LogicalKeyboardKey.arrowRight, times: 3);
      await press(tester, LogicalKeyboardKey.enter);
      await press(tester, LogicalKeyboardKey.arrowDown, times: 2);
      await press(tester, LogicalKeyboardKey.enter);

      const video = 'HEVC · 3840×2160';
      expect(find.text(video), findsOneWidget);
      expect(find.text('E-AC-3 5.1'), findsOneWidget);
      expect(find.text('15,4 Mb/s'), findsOneWidget);
      expect(find.text('MKV'), findsOneWidget);
      expect(find.textContaining('example.net'), findsNothing);
      await press(tester, LogicalKeyboardKey.escape);
      expect(find.text(video), findsNothing);
    });

    testWidgets('plays the movie from where it was left', (tester) async {
      final world = TitleWorld()
        ..watch(
          WatchKey(kind: CatalogKind.movie, work: voyage.key),
          position: const Duration(minutes: 95),
          duration: const Duration(minutes: 136),
        );
      await showVoyage(tester, world);

      expect(find.text('Reprendre'), findsOneWidget);
      expect(find.text('Il reste 41 min'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.enter);

      expect(find.byKey(playerKey), findsOneWidget);
      final plan = plannedIn(tester)!;
      expect(plan.kind, CatalogKind.movie);
      expect(plan.work, voyage.key);
      expect(plan.fromStart, isFalse);
      expect(plan.items.single.title, 'Le Grand Voyage');
      expect(plan.items.single.request.address.path, endsWith('/501.mkv'));

      await press(tester, LogicalKeyboardKey.escape);
      expect(find.byKey(playerKey), findsNothing);
      expect(find.text('Reprendre'), findsOneWidget);
    });

    testWidgets('shows the cast, then the similar titles of the catalog', (
      tester,
    ) async {
      final world = TitleWorld();
      final router = await showVoyage(tester, world);

      expect(find.text('Distribution'), findsOneWidget);
      expect(find.text('Paul Durand'), findsOneWidget);
      expect(find.text('Titres similaires'), findsOneWidget);
      expect(find.text('Pas dans le catalogue'), findsNothing);
      await press(tester, LogicalKeyboardKey.arrowDown, times: 2);
      await press(tester, LogicalKeyboardKey.enter);

      expect(
        router.state.uri.toString(),
        titleLocation(CatalogKind.movie, route.key),
      );
      expect(find.text('La Route'), findsNWidgets(2));
      await press(tester, LogicalKeyboardKey.escape);
      expect(find.text('Partir, enfin.'), findsOneWidget);
    });

    testWidgets('stands skeletons in for its summary and its cast, until '
        'the provider gives them', (tester) async {
      final world = TitleWorld();
      // Nothing kept of the metadata source: the summary is on its way.
      world.cache.texts.clear();
      final page = Completer<MovieInfo?>();
      final details = Completer<TitleDetails?>();
      await showTitle(
        tester,
        world,
        kind: CatalogKind.movie,
        work: voyage.key,
        overrides: [
          titleDetailsProvider(
            CatalogKind.movie,
            voyage.key,
          ).overrideWith((ref) => details.future),
          for (final version in voyage.versions)
            titleMovieInfoProvider(version.id)
                .overrideWith((ref) => page.future),
        ],
      );
      final header = find.descendant(
        of: find.byType(TitleHeader),
        matching: find.byType(Skeleton),
      );
      expect(header, findsOneWidget);
      expect(find.byType(CastRowSkeleton), findsOneWidget);
      expect(find.text('Distribution'), findsOneWidget);

      page.complete(voyageInfo);
      details.complete(null);
      await tester.pumpAndSettle();

      expect(header, findsNothing);
      expect(find.byType(CastRowSkeleton), findsNothing);
      expect(find.text('Deux amis traversent le pays.'), findsOneWidget);
      expect(find.text('Paul Durand'), findsOneWidget);
    });

    testWidgets('stands a skeleton in for the similar titles, and leaves no '
        'row when there are none', (tester) async {
      final similar = Completer<List<CatalogTitle>>();
      await showTitle(
        tester,
        TitleWorld(),
        kind: CatalogKind.movie,
        work: voyage.key,
        overrides: [
          titleSimilarProvider(voyage.key)
              .overrideWith((ref) => similar.future),
        ],
      );
      expect(find.text('Titres similaires'), findsOneWidget);
      expect(find.byType(SimilarRowSkeleton), findsOneWidget);

      similar.complete(const []);
      await tester.pumpAndSettle();

      expect(find.byType(SimilarRowSkeleton), findsNothing);
      expect(find.text('Titres similaires'), findsNothing);
    });

    testWidgets('shows no skeleton when all is there', (tester) async {
      await showVoyage(tester, TitleWorld());

      expect(find.byType(Skeleton), findsNothing);
    });

    testWidgets('shows its information under the rows', (tester) async {
      final world = TitleWorld();
      await showVoyage(tester, world);

      expect(find.text('Déconseillé aux moins de 12 ans'), findsOneWidget);
      expect(find.text('Jeanne Martin'), findsOneWidget);
    });

    testWidgets('goes back where it was opened, step by step', (tester) async {
      final world = TitleWorld();
      await showVoyage(tester, world);

      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.escape);
      expect(find.byKey(startKey), findsNothing);
      await press(tester, LogicalKeyboardKey.escape);
      expect(find.byKey(startKey), findsOneWidget);
      expect(find.text('Partir, enfin.'), findsNothing);
    });
  });

  group('the page of a series', () {
    Future<GoRouter> showNeighbours(WidgetTester tester, TitleWorld world) =>
        showTitle(
          tester,
          world,
          kind: CatalogKind.series,
          work: neighbours.key,
        );

    WatchKey episode(int season, int number) => WatchKey(
      kind: CatalogKind.series,
      work: neighbours.key,
      season: season,
      episode: number,
    );

    testWidgets('stands skeletons in for its seasons and episodes, until '
        'the provider gives them', (tester) async {
      final page = Completer<SeriesInfo?>();
      await showTitle(
        tester,
        TitleWorld(),
        kind: CatalogKind.series,
        work: neighbours.key,
        overrides: [
          titleSeriesInfoProvider(70).overrideWith((ref) => page.future),
        ],
      );
      expect(find.byType(SeasonTabsSkeleton), findsOneWidget);
      expect(find.byType(EpisodeRowSkeleton), findsOneWidget);
      expect(find.byType(EpisodeCard), findsNothing);

      page.complete(neighboursInfo);
      await tester.pumpAndSettle();

      expect(find.byType(SeasonTabsSkeleton), findsNothing);
      expect(find.byType(EpisodeRowSkeleton), findsNothing);
      expect(find.text('Saison 1'), findsOneWidget);
      expect(find.byType(EpisodeCard), findsWidgets);
    });

    testWidgets('leaves no seasons when the provider gives none', (
      tester,
    ) async {
      await showNeighbours(tester, TitleWorld(providerPages: false));

      expect(find.byType(SeasonTabsSkeleton), findsNothing);
      expect(find.byType(EpisodeRowSkeleton), findsNothing);
      expect(find.byType(SeasonTabs), findsNothing);
    });

    testWidgets('uses the match of the catalog', (tester) async {
      final world = TitleWorld();
      await showNeighbours(tester, world);

      expect(find.text('Une rue où tout le monde se connaît.'), findsOne);
      expect(find.text('2025 · Comédie, Drame · 2 saisons'), findsOneWidget);
      expect(find.text('7,2'), findsOneWidget);
      final match = world.cache.matches[(CatalogKind.series, neighbours.key)];
      expect(match?.method, MatchMethod.search);
    });

    testWidgets('keeps the identifier of the provider, once checked', (
      tester,
    ) async {
      final world = TitleWorld();
      world.cache.matches.clear();
      // A provider that gives the identifier of the series in its episodes.
      world.metadata.known[(CatalogKind.series, 7101)] = neighboursDetails
          .copyWith(summary: neighboursDetails.summary.copyWith(id: 7101));
      await showNeighbours(tester, world);

      expect(find.text('Une rue où tout le monde se connaît.'), findsOne);
      final match = world.cache.matches[(CatalogKind.series, neighbours.key)];
      expect(match?.method, MatchMethod.provider);
      expect(match?.metadataId, 7101);
    });

    testWidgets('does not keep an identifier that names another title', (
      tester,
    ) async {
      final world = TitleWorld();
      world.cache.matches.clear();
      world.metadata.known[(CatalogKind.series, 7101)] = routeDetails;
      await showNeighbours(tester, world);

      expect(find.text('Une rue, des voisins.'), findsOneWidget);
      final match = world.cache.matches[(CatalogKind.series, neighbours.key)];
      expect(match?.metadataId, isNull);
    });

    testWidgets('plays the first episode at first', (tester) async {
      final world = TitleWorld();
      await showNeighbours(tester, world);

      expect(find.text('Lecture'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.enter);

      final plan = plannedIn(tester)!;
      expect(plan.start, 0);
      expect(plan.metadataId, 3003);
      expect(plan.items, hasLength(5));
      expect(plan.items.first.season, 1);
      expect(plan.items.first.episode, 1);
      expect(plan.items.first.request.address.path, endsWith('/9101.mp4'));
    });

    testWidgets('resumes the episode in progress', (tester) async {
      final world = TitleWorld()
        ..watch(
          episode(1, 1),
          position: const Duration(minutes: 45),
          finished: true,
          minutesAgo: 60,
        )
        ..watch(episode(1, 2), position: const Duration(minutes: 4));
      await showNeighbours(tester, world);

      expect(find.text('Reprendre'), findsOneWidget);
      expect(find.text('S1 · É2 · Il reste 41 min'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.enter);

      final plan = plannedIn(tester)!;
      expect(plan.start, 1);
      expect(plan.fromStart, isFalse);
      expect(plan.items[1].episodeTitle, 'La Fête');
    });

    testWidgets('plays the episode after the last one finished', (
      tester,
    ) async {
      final world = TitleWorld()
        ..watch(
          episode(1, 3),
          position: const Duration(minutes: 45),
          finished: true,
        );
      await showNeighbours(tester, world);

      expect(find.text('S2 · É1'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.enter);

      expect(plannedIn(tester)!.start, 3);
    });

    testWidgets('plays the episode again from the start', (tester) async {
      final world = TitleWorld()
        ..watch(episode(1, 2), position: const Duration(minutes: 4));
      await showNeighbours(tester, world);

      await press(tester, LogicalKeyboardKey.arrowRight, times: 3);
      await press(tester, LogicalKeyboardKey.enter);
      expect(find.text('Revoir l’épisode depuis le début'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.enter);

      final plan = plannedIn(tester)!;
      expect(plan.start, 1);
      expect(plan.fromStart, isTrue);
    });

    testWidgets('marks a season as watched', (tester) async {
      final world = TitleWorld();
      await showNeighbours(tester, world);

      await press(tester, LogicalKeyboardKey.arrowRight, times: 3);
      await press(tester, LogicalKeyboardKey.enter);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(find.text('Marquer la saison 1 comme vue'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.enter);

      expect(
        world.watched.kept.keys,
        unorderedEquals([episode(1, 1), episode(1, 2), episode(1, 3)]),
      );
      // Marked at the same time: the page goes on with the next season.
      expect(find.text('S2 · É1'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(find.text('Vu'), findsNWidgets(3));
      await tester.pump(ScreenOneMotion.notification);
      await tester.pumpAndSettle();
    });

    testWidgets('goes through its seasons and episodes', (tester) async {
      final world = TitleWorld()
        ..watch(
          episode(1, 1),
          position: const Duration(minutes: 45),
          finished: true,
        );
      await showNeighbours(tester, world);

      expect(find.text('Saison 1'), findsOneWidget);
      expect(find.text('L’Arrivée'), findsOneWidget);
      expect(find.text('Une fête de quartier tourne mal.'), findsOneWidget);
      expect(find.text('Vu'), findsOneWidget);

      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.arrowRight);
      // The provider's titles, without the metadata source's season.
      expect(find.text('Épisode 1'), findsOneWidget);
      expect(find.text('L’Arrivée'), findsNothing);

      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.enter);

      final plan = plannedIn(tester)!;
      expect(plan.start, 4);
      expect(plan.items[plan.start].season, 2);
      expect(plan.items[plan.start].episode, 2);
    });

    testWidgets('starts the episodes on the one that resumes', (tester) async {
      final world = TitleWorld()
        ..watch(episode(1, 2), position: const Duration(minutes: 4));
      await showNeighbours(tester, world);

      await press(tester, LogicalKeyboardKey.arrowDown, times: 2);
      await press(tester, LogicalKeyboardKey.enter);

      expect(plannedIn(tester)!.start, 1);
    });

    testWidgets('goes back from its episodes to its buttons, then out', (
      tester,
    ) async {
      final world = TitleWorld();
      await showNeighbours(tester, world);

      await press(tester, LogicalKeyboardKey.arrowDown, times: 2);
      await press(tester, LogicalKeyboardKey.escape);
      expect(find.byKey(startKey), findsNothing);
      await press(tester, LogicalKeyboardKey.enter);
      expect(plannedIn(tester)!.start, 0);
      await press(tester, LogicalKeyboardKey.escape);
      await press(tester, LogicalKeyboardKey.escape);
      expect(find.byKey(startKey), findsOneWidget);
    });
  });

  test('the app opens the pages of the titles', () {
    final router = createRouter();
    addTearDown(router.dispose);

    expect(
      router.configuration.routes.whereType<GoRoute>().map(
        (route) => route.path,
      ),
      contains(titlePath),
    );
  });
}

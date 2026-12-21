import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/titles/state/catalog_rows.dart';
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one/titles/ui/catalog_page.dart';
import 'package:screen_one/titles/ui/genre_grid_page.dart';
import 'package:screen_one/titles/ui/my_list_page.dart';
import 'package:screen_one/titles/ui/title_showcase.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/profiles.dart';
import '../support/titles.dart';

// Every title below is invented.

void main() {
  /// A catalog of [actions] action movies, « Action 0 » the most popular
  /// and the oldest, matched with the metadata source, and a comedy.
  TitleWorld aWorld({int actions = 3, List<Work> more = const []}) {
    final works = <Work>[
      for (var number = 0; number < actions; number++)
        movieWork(
          'Action $number',
          year: 1900 + number,
          id: 100 + number,
          added: number % 28 + 1,
        ),
      movieWork('Rire', year: 2020, id: 99, added: 28),
      ...more,
    ];
    final world = TitleWorld(works: works);
    void match(Work work, int id, Set<Genre> genres, {double popularity = 0}) {
      world.cache.matches[(work.kind, work.key)] = WorkMatch(
        method: MatchMethod.search,
        confidence: 0.9,
        matchedAt: titleNow,
        metadataId: id,
      );
      world.cache.summaries[(work.kind, id, 'fr')] = titleSummary(
        id,
        work.title,
        kind: work.kind,
        year: work.year,
        popularity: popularity,
        vote: 7,
        votes: 100,
      ).copyWith(genres: genres);
    }

    for (var number = 0; number < actions; number++) {
      match(works[number], 5000 + number, {
        Genre.action,
      }, popularity: 1000.0 - number);
    }
    match(works[actions], 4000, {Genre.comedy});
    return world;
  }

  /// Shows [at] in [world], under a router laid out as the app's: the
  /// pages Films, Séries and « Ma liste », the grids of the genres under
  /// Films, and the pages of the titles.
  Future<GoRouter> showPages(
    WidgetTester tester,
    TitleWorld world, {
    String at = '/films',
    List<Override> overrides = const [],
  }) async {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(world.client.close);
    Widget page(Widget child) => Shortcuts(shortcuts: goBackKeys, child: child);
    final router = GoRouter(
      initialLocation: at,
      routes: [
        GoRoute(
          path: '/films',
          builder: (context, state) =>
              page(const CatalogPage(kind: CatalogKind.movie, path: '/films')),
          routes: [
            GoRoute(
              path: '$genreSegment/:$genreName',
              builder: (context, state) => page(
                GenreGridPage(
                  kind: CatalogKind.movie,
                  genre: Genre.values.byName(state.pathParameters[genreName]!),
                ),
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/series',
          builder: (context, state) => page(
            const CatalogPage(kind: CatalogKind.series, path: '/series'),
          ),
        ),
        GoRoute(
          path: '/my-list',
          builder: (context, state) => page(const MyListPage()),
        ),
        GoRoute(
          path: titlePath,
          builder: (context, state) => GoesBack(
            child: Focus(
              autofocus: true,
              child: SizedBox.expand(key: ValueKey(state.uri.toString())),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [...world.overrides, ...profiled(), ...overrides],
        child: WidgetsApp.router(
          routerConfig: router,
          locale: const Locale('fr'),
          color: ScreenOneColors.background,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          textStyle: ScreenOneText.body,
          builder: (context, screens) => Effects(
            level: EffectsLevel.light,
            child: DesignCanvas(child: screens ?? const SizedBox.shrink()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  Future<void> pressTimes(
    WidgetTester tester,
    LogicalKeyboardKey key,
    int times,
  ) async {
    for (var time = 0; time < times; time++) {
      await press(tester, key);
    }
  }

  ShowcaseRows rows(WidgetTester tester) =>
      tester.widget<ShowcaseRows>(find.byType(ShowcaseRows));

  List<String> rowTitles(WidgetTester tester) => [
    for (final row in rows(tester).rows) row.title,
  ];

  /// The names on the cards of the row [row], from the left, « Tout voir »
  /// left out: the row selected, or the one under it.
  List<String> cardsOf(WidgetTester tester, String row) {
    final shown = find
        .ancestor(of: find.text(row), matching: find.byType(Column))
        .first;
    final cards = find.descendant(
      of: shown,
      matching: find.byType(ShowcaseCard),
    );
    final lefts = {
      for (final element in cards.evaluate())
        (element.widget as ShowcaseCard).title: tester
            .getTopLeft(find.byWidget(element.widget))
            .dx,
    };
    return lefts.keys.toList()..sort((a, b) => lefts[a]!.compareTo(lefts[b]!));
  }

  PosterGrid grid(WidgetTester tester) =>
      tester.widget<PosterGrid>(find.byType(PosterGrid));

  /// The title of the poster selected, if one is.
  String? selectedPoster(WidgetTester tester) => tester
      .widgetList<Poster>(find.byType(Poster))
      .where((poster) => poster.selected ?? false)
      .map((poster) => poster.title)
      .firstOrNull;

  /// The titles of the posters, in the order of the grid.
  List<String> posters(WidgetTester tester) {
    final shown = tester.widgetList<Poster>(find.byType(Poster)).toList();
    final places = {
      for (final poster in shown)
        poster.title: tester.getTopLeft(find.byWidget(poster)),
    };
    return places.keys.toList()..sort((a, b) {
      final (one, other) = (places[a]!, places[b]!);
      return one.dy != other.dy
          ? one.dy.compareTo(other.dy)
          : one.dx.compareTo(other.dx);
    });
  }

  /// The tab selected, if one is, and the one in use.
  (String?, String) tabs(WidgetTester tester) {
    final shown = tester.widgetList<ChoiceTab>(find.byType(ChoiceTab));
    return (
      shown.where((tab) => tab.selected ?? false).firstOrNull?.label,
      shown.firstWhere((tab) => tab.current).label,
    );
  }

  group('the page Films', () {
    testWidgets('shows the trends, the newest, then a row for each genre; '
        'a title in one row only', (tester) async {
      final world = aWorld(
        more: [
          movieWork('Neuf', year: 2026, id: 7, added: 27),
          // Its year is not known: it may be new.
          movieWork('Sans date', id: 8, added: 26),
        ],
      );
      world.metadata.trends[CatalogKind.movie] = [
        titleSummary(5002, 'Action 2'),
        titleSummary(9999, 'Pas dans le catalogue'),
      ];
      await showPages(tester, world);
      expect(rowTitles(tester), [
        'Tendances de la semaine',
        'Nouveautés',
        'Action',
        'Comédie',
      ]);
      // The movies out long ago are not new, however lately added.
      expect(cardsOf(tester, 'Nouveautés'), ['Neuf', 'Sans date']);
      // The trend is not again in its genre, which ends with « Tout voir ».
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(cardsOf(tester, 'Action'), ['Action 0', 'Action 1']);
      expect([for (final row in rows(tester).rows) row.count], [1, 2, 3, 2]);
    });

    testWidgets('« Tout voir » opens the grid of the genre, and Back goes '
        'back to the row', (tester) async {
      await showPages(tester, aWorld());
      expect(rowTitles(tester), ['Action', 'Comédie']);
      await pressTimes(tester, LogicalKeyboardKey.arrowRight, 3);
      await press(tester, LogicalKeyboardKey.select);
      expect(find.byType(GenreGridPage), findsOneWidget);
      expect(grid(tester).title, 'Action');
      expect(selectedPoster(tester), 'Action 0');

      await press(tester, LogicalKeyboardKey.escape);
      expect(find.byType(GenreGridPage), findsNothing);
      expect(rows(tester).selected, 0);
      expect(rows(tester).rows[0].column, 3);
    });

    group('shows a theme between the genres', () {
      /// The catalog of [aWorld] and [count] movies first made in French.
      TitleWorld withFrench(int count) {
        final french = [
          for (var number = 0; number < count; number++)
            movieWork('Français $number', year: 2010, id: 300 + number),
        ];
        final world = aWorld(more: french);
        for (final (number, work) in french.indexed) {
          world.cache.matches[(work.kind, work.key)] = WorkMatch(
            method: MatchMethod.search,
            confidence: 0.9,
            matchedAt: titleNow,
            metadataId: 6000 + number,
          );
          world.cache.summaries[(
            work.kind,
            6000 + number,
            'fr',
          )] = titleSummary(
            6000 + number,
            work.title,
            year: 2010,
          ).copyWith(originalLanguage: 'fr', genres: {Genre.drama});
        }
        return world;
      }

      testWidgets('with ten titles at least', (tester) async {
        await showPages(tester, withFrench(themeLeast));
        expect(rowTitles(tester), ['Action', 'Comédie', 'Cinéma français']);
        expect(rows(tester).rows.last.count, themeLeast);
      });

      testWidgets('not with fewer', (tester) async {
        await showPages(tester, withFrench(themeLeast - 1));
        expect(rowTitles(tester), ['Action', 'Comédie']);
      });
    });
  });

  testWidgets('stands a skeleton in for the rows while the first is long to '
      'read', (tester) async {
    final trends = Completer<List<RowTitle>>();
    await showPages(
      tester,
      aWorld(),
      overrides: [
        trendingTitlesProvider(CatalogKind.movie)
            .overrideWith((ref) => trends.future),
      ],
    );
    expect(find.byType(ShowcaseRowsSkeleton), findsOneWidget);
    expect(find.byType(ShowcaseHeroSkeleton), findsOneWidget);
    expect(find.byType(ShowcaseRows), findsNothing);

    // The rows read show after a moment, without the one still read.
    await tester.pump(rowsPatience);
    await tester.pumpAndSettle();
    expect(find.byType(ShowcaseRowsSkeleton), findsNothing);
    expect(rowTitles(tester).first, 'Action');
    trends.complete(const []);
  });

  testWidgets('the page Séries puts science fiction and fantasy together', (
    tester,
  ) async {
    final world = aWorld(more: [neighbours]);
    world.cache.summaries[(CatalogKind.series, 3003, 'fr')] = neighboursDetails
        .summary
        .copyWith(genres: {Genre.scienceFiction, Genre.fantasy});
    await showPages(
      tester,
      world,
      at: '/series',
      // Else the series shows among the newest only.
      overrides: [
        newestTitlesProvider(CatalogKind.series)
            .overrideWith((ref) async => []),
      ],
    );
    expect(rowTitles(tester), ['Science-fiction et fantastique']);
  });

  group('the grid of a genre', () {
    testWidgets('moves eight to a line, and up from the first line to the '
        'tabs', (tester) async {
      await showPages(tester, aWorld(actions: 20), at: '/films/genre/action');
      expect(tabs(tester), (null, 'Populaires'));
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(selectedPoster(tester), 'Action 9');
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(selectedPoster(tester), 'Action 17');
      // No line under the last one.
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(selectedPoster(tester), 'Action 17');

      // The last line is not full: down goes to its last poster.
      await press(tester, LogicalKeyboardKey.arrowUp);
      await pressTimes(tester, LogicalKeyboardKey.arrowRight, 6);
      // No poster right of the last of a line.
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(selectedPoster(tester), 'Action 15');
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(selectedPoster(tester), 'Action 19');

      await pressTimes(tester, LogicalKeyboardKey.arrowUp, 2);
      expect(selectedPoster(tester), 'Action 3');
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(selectedPoster(tester), isNull);
      expect(tabs(tester), ('Populaires', 'Populaires'));
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(selectedPoster(tester), 'Action 3');
    });

    testWidgets('sorts with its tabs, and each genre keeps its order', (
      tester,
    ) async {
      final router = await showPages(tester, aWorld(actions: 10));
      router.go('/films/genre/action');
      await tester.pumpAndSettle();
      expect(posters(tester).take(3), ['Action 0', 'Action 1', 'Action 2']);

      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(tabs(tester), ('Récents', 'Populaires'));
      await press(tester, LogicalKeyboardKey.select);
      // The most recent first; the tabs keep the selection.
      expect(tabs(tester), ('Récents', 'Récents'));
      expect(posters(tester).take(3), ['Action 9', 'Action 8', 'Action 7']);
      await pressTimes(tester, LogicalKeyboardKey.arrowRight, 2);
      await press(tester, LogicalKeyboardKey.select);
      expect(posters(tester).take(3), ['Action 0', 'Action 1', 'Action 2']);
      await pressTimes(tester, LogicalKeyboardKey.arrowLeft, 2);
      await press(tester, LogicalKeyboardKey.select);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(selectedPoster(tester), 'Action 9');

      await press(tester, LogicalKeyboardKey.escape);
      router.go('/films/genre/action');
      await tester.pumpAndSettle();
      expect(tabs(tester).$2, 'Récents');
    });

    testWidgets('is read a few lines ahead of the selection', (tester) async {
      await showPages(tester, aWorld(actions: 120), at: '/films/genre/action');
      expect(grid(tester).count, 48);
      await pressTimes(tester, LogicalKeyboardKey.arrowDown, 3);
      expect(grid(tester).count, 96);
      await pressTimes(tester, LogicalKeyboardKey.arrowDown, 11);
      expect(grid(tester).count, 120);
      expect(selectedPoster(tester), 'Action 112');
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(selectedPoster(tester), 'Action 112');
    });

    testWidgets('OK opens the page of the title', (tester) async {
      final router = await showPages(
        tester,
        aWorld(),
        at: '/films/genre/action',
      );
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.select);
      expect(
        router.state.uri.toString(),
        titleLocation(CatalogKind.movie, const WorkKey('action 1|1901')),
      );
    });
  });

  testWidgets('a grid stands a skeleton in for its first posters', (
    tester,
  ) async {
    final first = Completer<List<CatalogTitle>>();
    await showPages(
      tester,
      aWorld(),
      at: genreLocation('/films', Genre.action),
      overrides: [
        gridPageProvider(
          CatalogKind.movie,
          Genre.action,
          WorkOrder.popular,
          0,
        ).overrideWith((ref) => first.future),
      ],
    );
    final skeleton = find.descendant(
      of: find.byType(PosterGrid),
      matching: find.byType(Skeleton),
    );
    expect(skeleton, findsOneWidget);
    expect(find.byType(Poster), findsNothing);

    first.complete([const CatalogTitle(work: voyage)]);
    await tester.pumpAndSettle();
    expect(skeleton, findsNothing);
    expect(find.byType(Poster), findsOneWidget);
  });

  group('« Ma liste »', () {
    testWidgets('stands a skeleton in for its titles, then says it is empty', (
      tester,
    ) async {
      final read = Completer<List<RowTitle>>();
      await showPages(
        tester,
        aWorld(),
        at: '/my-list',
        overrides: [
          myListTitlesProvider(null).overrideWith((ref) => read.future),
        ],
      );
      final skeleton = find.descendant(
        of: find.byType(PosterGrid),
        matching: find.byType(Skeleton),
      );
      expect(skeleton, findsOneWidget);
      expect(find.text('Ma liste est vide'), findsNothing);

      read.complete(const []);
      await tester.pumpAndSettle();
      expect(skeleton, findsNothing);
      expect(find.text('Ma liste est vide'), findsOneWidget);
    });

    testWidgets('says how to fill it, when empty', (tester) async {
      await showPages(tester, aWorld(), at: '/my-list');
      expect(find.text('Ma liste est vide'), findsOneWidget);
      expect(find.byType(ChoiceTab), findsNothing);
    });

    testWidgets('shows the last added first, and its tabs choose the kind', (
      tester,
    ) async {
      final world = aWorld(more: [neighbours]);
      world.cache.summaries[(CatalogKind.series, 3003, 'fr')] =
          neighboursDetails.summary;
      world.myList.works
        ..add((CatalogKind.movie, const WorkKey('action 1|1901')))
        ..add((CatalogKind.series, neighbours.key));
      await showPages(tester, world, at: '/my-list');
      expect(posters(tester), ['Les Voisins', 'Action 1']);
      expect(selectedPoster(tester), 'Les Voisins');
      expect(
        tester
            .widgetList<Poster>(find.byType(Poster))
            .firstWhere((poster) => poster.title == 'Les Voisins')
            .detail,
        '2025 · Série',
      );

      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(tabs(tester), ('Tout', 'Tout'));
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.select);
      expect(posters(tester), ['Action 1']);
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.select);
      expect(posters(tester), ['Les Voisins']);
    });

    testWidgets('is read again when selected again', (tester) async {
      final world = aWorld();
      world.myList.works.add((
        CatalogKind.movie,
        const WorkKey('action 1|1901'),
      ));
      final router = await showPages(tester, world, at: '/my-list');
      await press(tester, LogicalKeyboardKey.select);
      // Added from the page of a title.
      world.myList.works.add((CatalogKind.movie, const WorkKey('rire|2020')));
      router.pop();
      await tester.pumpAndSettle();
      expect(posters(tester), ['Rire', 'Action 1']);
    });
  });
}

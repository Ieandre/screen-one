import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/home/state/home_rows.dart';
import 'package:screen_one/home/ui/home_page.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/live_programs.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/pictures/data/network_picture.dart';
import 'package:screen_one/titles/state/catalog_rows.dart';
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one/titles/ui/title_showcase.dart';
import 'package:screen_one/titles/ui/title_text.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/profiles.dart';
import '../support/sorting.dart';
import '../support/titles.dart';

// Every title below is invented.

/// The time of the programmes, on the device.
final DateTime liveNow = DateTime(2026, 12, 11, 20, 30);

/// A programme of TF1, on air from 20:00 to 20:45.
final GuideProgram news = GuideProgram(
  channelId: 'tf1.fr',
  start: DateTime(2026, 12, 11, 20),
  end: DateTime(2026, 12, 11, 20, 45),
  title: 'Le Journal',
  description: 'Les nouvelles du jour.',
  image: Uri.parse('https://guide.example/journal.jpg'),
);

void main() {
  // Out two years before: still among the newest.
  final route2 = route.copyWith(year: 2024, addedAt: DateTime.utc(2026, 12, 5));
  final voyage2 = voyage.copyWith(addedAt: DateTime.utc(2026, 12, 2));
  final neighbours2 = neighbours.copyWith(addedAt: DateTime.utc(2026, 12));

  /// The catalog of the tests: two movies, the last added « La Route », and
  /// a series matched with the metadata source.
  TitleWorld aWorld() {
    final world = TitleWorld(works: [voyage2, route2, neighbours2]);
    world.cache.summaries[(CatalogKind.series, 3003, 'fr')] =
        neighboursDetails.summary;
    return world;
  }

  /// Shows the home of [world], with the channels [channels] showing
  /// [programs] by key, under a router that opens the pages of the titles
  /// and the channels.
  Future<GoRouter> showHome(
    WidgetTester tester,
    TitleWorld world, {
    HomeChannels channels = (list: const MineList(), channels: const []),
    Map<String, LivePrograms> programs = const {},
    List<Override> overrides = const [],
  }) async {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(world.client.close);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) =>
              const Shortcuts(shortcuts: goBackKeys, child: HomePage()),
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
        GoRoute(path: watchPath, builder: (context, state) => const SizedBox()),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...world.overrides,
          ...profiled(),
          homeChannelsProvider.overrideWith((ref) async => channels),
          liveProgramsProvider.overrideWith(
            (ref, channel) async =>
                programs[channel.key] ??
                (now: null, next: const <TimedProgram>[]),
          ),
          minuteProvider.overrideWith((ref) => Stream.value(liveNow)),
          ...overrides,
        ],
        child: WidgetsApp.router(
          routerConfig: router,
          locale: const Locale('fr'),
          color: ScreenOneColors.background,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          textStyle: ScreenOneText.body,
          builder: (context, screens) => Effects(
            level: EffectsLevel.light,
            child: DesignCanvas(
              child: PointerWatch(child: screens ?? const SizedBox.shrink()),
            ),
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

  ShowcaseRows rows(WidgetTester tester) =>
      tester.widget<ShowcaseRows>(find.byType(ShowcaseRows));

  List<String> rowTitles(WidgetTester tester) => [
    for (final row in rows(tester).rows) row.title,
  ];

  /// The names on the cards of the row [row], from the left.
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

  ShowcaseHero hero(WidgetTester tester) =>
      tester.widget<ShowcaseHero>(find.byType(ShowcaseHero));

  group('the rows', () {
    testWidgets('come in order, without the empty ones, a title in one row '
        'only', (tester) async {
      await showHome(tester, aWorld());
      // The series is new: not again among the best rated.
      expect(rowTitles(tester), ['Nouveautés films', 'Nouveautés séries']);
      expect(cardsOf(tester, 'Nouveautés films'), [
        'La Route',
        'Le Grand Voyage',
      ]);
      expect(cardsOf(tester, 'Nouveautés séries'), ['Les Voisins']);
    });

    testWidgets('end with the series rated with enough votes', (tester) async {
      await showHome(
        tester,
        aWorld(),
        overrides: [
          homeRowProvider(HomeRow.newSeries).overrideWith((ref) async => []),
        ],
      );
      expect(rowTitles(tester).last, 'Séries à dévorer');
      expect(cardsOf(tester, 'Séries à dévorer'), ['Les Voisins']);
    });

    testWidgets('start with the trends the catalog holds, a movie then a '
        'series', (tester) async {
      final world = aWorld();
      world.metadata.trends
        ..[CatalogKind.movie] = [
          titleSummary(4004, 'Pas dans le catalogue', year: 2026),
          voyageDetails.summary,
          routeDetails.summary,
        ]
        ..[CatalogKind.series] = [neighboursDetails.summary];
      await showHome(tester, world);
      expect(rowTitles(tester).first, 'À la une ce soir');
      expect(cardsOf(tester, 'À la une ce soir'), [
        'Le Grand Voyage',
        'Les Voisins',
        'La Route',
      ]);
    });

    testWidgets('do not come above the one selected: a row being read holds '
        'those under it', (tester) async {
      final tonight = Completer<List<RowTitle>>();
      await showHome(
        tester,
        aWorld(),
        overrides: [
          homeRowProvider(HomeRow.tonight)
              .overrideWith((ref) => tonight.future),
        ],
      );
      // Nothing to show yet: the skeleton of the rows stands in for them.
      expect(find.byType(ShowcaseRows), findsNothing);
      expect(find.byType(ShowcaseRowsSkeleton), findsOneWidget);
      expect(find.byType(ShowcaseHeroSkeleton), findsOneWidget);

      tonight.complete([RowTitle(CatalogTitle(work: voyage2))]);
      await tester.pumpAndSettle();
      expect(find.byType(ShowcaseRowsSkeleton), findsNothing);
      expect(rowTitles(tester), [
        'À la une ce soir',
        'Nouveautés films',
        'Nouveautés séries',
      ]);
    });

    testWidgets('read show after a moment, when a row above is long to '
        'read', (tester) async {
      final tonight = Completer<List<RowTitle>>();
      await showHome(
        tester,
        aWorld(),
        overrides: [
          homeRowProvider(HomeRow.tonight)
              .overrideWith((ref) => tonight.future),
        ],
      );
      await tester.pump(rowsPatience);
      await tester.pumpAndSettle();
      expect(rowTitles(tester).first, 'Nouveautés films');

      tonight.complete(const []);
      await tester.pumpAndSettle();
      expect(rowTitles(tester).first, 'Nouveautés films');
    });

    testWidgets('resume what was started, and the banner says where', (
      tester,
    ) async {
      final world = aWorld()
        ..watch(
          WatchKey(
            kind: CatalogKind.series,
            work: neighbours2.key,
            season: 1,
            episode: 2,
          ),
          position: const Duration(minutes: 20),
        )
        // Finished: nothing to resume.
        ..watch(
          WatchKey(kind: CatalogKind.movie, work: voyage2.key),
          position: const Duration(hours: 2),
          duration: const Duration(hours: 2),
          finished: true,
        );
      await showHome(tester, world);
      expect(rowTitles(tester).first, 'Reprendre la lecture');
      expect(cardsOf(tester, 'Reprendre la lecture'), ['Les Voisins']);
      expect(hero(tester).progressLabel, 'S1 · É2 · Il reste 25 min');
      expect(hero(tester).progress, closeTo(20 / 45, 0.001));
    });

    testWidgets('go on with the next episode of a series finished up to '
        'there, in its place', (tester) async {
      WatchKey episode(int season, int number) => WatchKey(
        kind: CatalogKind.series,
        work: neighbours2.key,
        season: season,
        episode: number,
      );
      final world = aWorld()
        ..watch(
          episode(1, 3),
          position: const Duration(minutes: 45),
          finished: true,
          minutesAgo: 10,
        )
        ..watch(
          WatchKey(kind: CatalogKind.movie, work: route2.key),
          position: const Duration(minutes: 30),
          minutesAgo: 20,
        );
      await showHome(tester, world);

      expect(cardsOf(tester, 'Reprendre la lecture'), [
        'Les Voisins',
        'La Route',
      ]);
      expect(hero(tester).progressLabel, 'S2 · É1');
      expect(hero(tester).progress, 0);
      final card = tester.widget<ShowcaseCard>(
        find.widgetWithText(ShowcaseCard, 'Les Voisins').first,
      );
      expect(card.progress, 0);
    });

    testWidgets('go on after a season marked as watched', (tester) async {
      final world = aWorld();
      for (var number = 1; number <= 3; number++) {
        world.watch(
          WatchKey(
            kind: CatalogKind.series,
            work: neighbours2.key,
            season: 1,
            episode: number,
          ),
          position: const Duration(minutes: 45),
          finished: true,
        );
      }
      await showHome(tester, world);

      expect(hero(tester).progressLabel, 'S2 · É1');
    });

    testWidgets('leave out a series once its last episode is finished', (
      tester,
    ) async {
      final world = aWorld()
        ..watch(
          WatchKey(
            kind: CatalogKind.series,
            work: neighbours2.key,
            season: 2,
            episode: 2,
          ),
          position: const Duration(minutes: 45),
          finished: true,
        );
      await showHome(tester, world);

      expect(rowTitles(tester), isNot(contains('Reprendre la lecture')));
    });

    testWidgets('leave out a series finished up to there whose page was not '
        'kept', (tester) async {
      final world =
          TitleWorld(
            works: [voyage2, route2, neighbours2],
            providerPages: false,
          )..watch(
            WatchKey(
              kind: CatalogKind.series,
              work: neighbours2.key,
              season: 1,
              episode: 1,
            ),
            position: const Duration(minutes: 45),
            finished: true,
          );
      await showHome(tester, world);

      expect(rowTitles(tester), isNot(contains('Reprendre la lecture')));
    });

    testWidgets('show My list, the last added first', (tester) async {
      final world = aWorld();
      world.myList.works
        ..add((CatalogKind.movie, voyage2.key))
        ..add((CatalogKind.series, neighbours2.key));
      await showHome(tester, world);
      expect(cardsOf(tester, 'Ma liste'), ['Les Voisins', 'Le Grand Voyage']);
    });
  });

  group('with the remote', () {
    testWidgets('the banner waits for the selection to stop', (tester) async {
      await showHome(tester, aWorld());
      expect(hero(tester).title, 'La Route');

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(rows(tester).rows.first.column, 1);
      expect(hero(tester).title, 'La Route');

      await tester.pump(ScreenOneMotion.backdropWait);
      await tester.pumpAndSettle();
      expect(hero(tester).title, 'Le Grand Voyage');
    });

    testWidgets('moves through the rows, and Back goes to the first', (
      tester,
    ) async {
      await showHome(tester, aWorld());
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(rows(tester).selected, 1);
      // No row under the last one.
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(rows(tester).selected, 1);

      await press(tester, LogicalKeyboardKey.escape);
      expect(rows(tester).selected, 0);
    });

    testWidgets('OK opens the page of the title selected', (tester) async {
      final router = await showHome(tester, aWorld());
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.select);
      expect(
        router.state.uri.toString(),
        titleLocation(CatalogKind.movie, voyage2.key),
      );
    });

    testWidgets('My list shows what was added, on coming back', (tester) async {
      final world = aWorld();
      world.myList.works.add((CatalogKind.movie, voyage2.key));
      final router = await showHome(tester, world);
      await press(tester, LogicalKeyboardKey.select);
      world.myList.works.add((CatalogKind.series, neighbours2.key));
      router.pop();
      await tester.pumpAndSettle();
      expect(cardsOf(tester, 'Ma liste'), ['Les Voisins', 'Le Grand Voyage']);
    });

    testWidgets('what was watched shows on coming back', (tester) async {
      final world = aWorld();
      final router = await showHome(tester, world);
      await press(tester, LogicalKeyboardKey.select);
      world.watch(
        WatchKey(kind: CatalogKind.movie, work: route2.key),
        position: const Duration(minutes: 30),
      );
      router.pop();
      await tester.pumpAndSettle();
      expect(rowTitles(tester).first, 'Reprendre la lecture');
    });
  });

  group('« En direct »', () {
    final france2 = frenchChannel('France 2', tnt: 2);
    final HomeChannels watched = (
      list: const RecentList(),
      channels: [(channel: tf1, number: 1), (channel: france2, number: null)],
    );
    final programs = {
      tf1.key: (now: timedOf([news]).first, next: const <TimedProgram>[]),
    };

    testWidgets('shows the channels watched lately, with what they show '
        'now', (tester) async {
      final world = aWorld()
        ..watch(
          WatchKey(kind: CatalogKind.movie, work: route2.key),
          position: const Duration(minutes: 30),
        );
      await showHome(tester, world, channels: watched, programs: programs);

      expect(rowTitles(tester).take(2).toList(), [
        'Reprendre la lecture',
        'En direct',
      ]);
      expect(cardsOf(tester, 'En direct'), ['TF1', 'France 2']);
      final card = tester.widget<ShowcaseCard>(
        find.widgetWithText(ShowcaseCard, 'TF1').first,
      );
      expect(card.progress, closeTo(30 / 45, 0.001));
      expect(
        card.image,
        isA<NetworkPicture>().having(
          (picture) => picture.url,
          'url',
          Uri.parse('https://guide.example/journal.jpg'),
        ),
      );

      await press(tester, LogicalKeyboardKey.arrowDown);
      await tester.pump(ScreenOneMotion.backdropWait);
      await tester.pumpAndSettle();
      expect(hero(tester).title, 'Le Journal');
      expect(hero(tester).info, 'TF1 · 20:00 – 20:45');
      expect(hero(tester).overview, 'Les nouvelles du jour.');
      expect(hero(tester).progressLabel, 'Il reste 15 min');

      await press(tester, LogicalKeyboardKey.arrowRight);
      await tester.pump(ScreenOneMotion.backdropWait);
      await tester.pumpAndSettle();
      expect(hero(tester).title, 'Programme non communiqué');
      expect(hero(tester).progress, isNull);
    });

    testWidgets('OK watches the channel, zapping through its list', (
      tester,
    ) async {
      final router = await showHome(
        tester,
        aWorld(),
        channels: watched,
        programs: programs,
      );
      expect(rowTitles(tester).first, 'En direct');
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.select);
      expect(
        router.state.uri.toString(),
        watchLocation(list: RecentList.key, channel: france2.key),
      );
    });

    test('are those watched lately, else those of « Mes chaînes »', () async {
      final mine = [
        for (var number = 1; number <= catalogRowLength + 2; number++)
          (channel: frenchChannel('Chaîne $number'), number: number),
      ];
      var recent = <LiveChannel>[(channel: tf1, number: 1)];
      ProviderContainer container() => ProviderContainer.test(
        overrides: [
          liveChannelsProvider.overrideWith(
            (ref, list) async => list is RecentList ? recent : mine,
          ),
        ],
      );

      final lately = await container().read(homeChannelsProvider.future);
      expect(lately.list, const RecentList());
      expect(lately.channels, recent);

      recent = [];
      final numbered = await container().read(homeChannelsProvider.future);
      expect(numbered.list, const MineList());
      expect(numbered.channels, mine.take(catalogRowLength).toList());
    });
  });

  group('« Parce que vous avez regardé… »', () {
    /// Series like « Les Voisins »: [count] of them in the catalog.
    TitleWorld likeNeighbours(int count) {
      final like = [
        for (var index = 1; index <= 6; index++)
          movieWork(
            'Saga $index',
            year: 2020,
            id: 800 + index,
            kind: CatalogKind.series,
          ),
      ];
      final world = TitleWorld(
        works: [voyage2, route2, neighbours2, ...like.take(count)],
      );
      world.cache.summaries[(CatalogKind.series, 3003, 'fr')] =
          neighboursDetails.summary;
      world.metadata.known[(CatalogKind.series, 3003)] = neighboursDetails
          .copyWith(
            recommendations: [
              for (final (index, work) in like.indexed)
                titleSummary(
                  5000 + index,
                  work.title,
                  kind: CatalogKind.series,
                  year: 2020,
                ),
            ],
          );
      return world..watch(
        WatchKey(
          kind: CatalogKind.series,
          work: neighbours2.key,
          season: 1,
          episode: 1,
        ),
        position: const Duration(minutes: 10),
      );
    }

    testWidgets('shows the titles of the catalog like the one watched last', (
      tester,
    ) async {
      await showHome(tester, likeNeighbours(5));
      expect(
        rowTitles(tester),
        contains('Parce que vous avez regardé Les Voisins'),
      );
      expect(cardsOf(tester, 'Parce que vous avez regardé Les Voisins'), [
        for (var index = 1; index <= 5; index++) 'Saga $index',
      ]);
    });

    testWidgets('needs five of them', (tester) async {
      await showHome(tester, likeNeighbours(4));
      expect(
        rowTitles(tester),
        isNot(contains('Parce que vous avez regardé Les Voisins')),
      );
    });
  });

  group('the theme of the day', () {
    final day = dayOf(titleNow);
    List<RowTitle> titles(int count) => [
      for (var index = 1; index <= count; index++)
        RowTitle(
          CatalogTitle(work: movieWork('Thème $index', id: 900 + index)),
        ),
    ];

    testWidgets('ends the home, with ten titles at least', (tester) async {
      final (kind, theme) = homeThemes[day % homeThemes.length];
      await showHome(
        tester,
        aWorld(),
        overrides: [
          themeTitlesProvider.overrideWith(
            (ref, theme) async => titles(themeLeast),
          ),
        ],
      );
      final text = await AppLocalizations.delegate.load(const Locale('fr'));
      expect(rowTitles(tester).last, text.themeRowOf(kind, theme, day));
      expect(rows(tester).rows.last.count, themeLeast);
    });

    testWidgets('is the next one when that of the day has too few titles', (
      tester,
    ) async {
      final next = homeThemes[(day + 1) % homeThemes.length];
      await showHome(
        tester,
        aWorld(),
        overrides: [
          themeTitlesProvider.overrideWith(
            (ref, theme) async =>
                theme == next ? titles(themeLeast) : titles(9),
          ),
        ],
      );
      final text = await AppLocalizations.delegate.load(const Locale('fr'));
      expect(rowTitles(tester).last, text.themeRowOf(next.$1, next.$2, day));
    });

    testWidgets('is left out when no theme has enough titles', (tester) async {
      await showHome(
        tester,
        aWorld(),
        overrides: [
          themeTitlesProvider.overrideWith((ref, theme) async => titles(9)),
        ],
      );
      expect(rowTitles(tester), ['Nouveautés films', 'Nouveautés séries']);
    });
  });

  group('the logos of the cards', () {
    /// The titles « Film 1 » to « Film [count] », matched with the metadata
    /// source, which knows their logos.
    List<RowTitle> films(TitleWorld world, int count, {int from = 1}) {
      RowTitle film(int index) {
        final summary = titleSummary(5000 + index, 'Film $index', year: 2024);
        world.metadata.known[(CatalogKind.movie, summary.id)] = TitleDetails(
          summary: summary,
          logo: Uri.parse('https://tmdb.example/$index.png'),
        );
        return RowTitle(
          CatalogTitle(
            work: movieWork('Film $index', id: 900 + index),
            metadata: summary,
          ),
        );
      }

      return [for (var at = 0; at < count; at++) film(from + at)];
    }

    /// The names of the cards built that show a logo.
    Set<String> withLogo(WidgetTester tester) => {
      for (final card in tester.widgetList<ShowcaseCard>(
        find.byType(ShowcaseCard),
      ))
        if (card.logo != null) card.title,
    };

    testWidgets('all come once the remote rests, on the row selected and the '
        'one under it', (tester) async {
      final world = aWorld();
      await showHome(
        tester,
        world,
        overrides: [
          homeRowProvider(HomeRow.tonight)
              .overrideWith((ref) async => films(world, 10)),
          homeRowProvider(HomeRow.newMovies)
              .overrideWith((ref) async => films(world, 10, from: 11)),
          homeRowProvider(HomeRow.newSeries)
              .overrideWith((ref) async => films(world, 10, from: 21)),
        ],
      );
      // The cards in view, and one ahead; those of the third row wait.
      expect(withLogo(tester), {
        for (var index = 1; index <= 5; index++) ...[
          'Film $index',
          'Film ${index + 10}',
        ],
      });
      expect(world.metadata.detailsAsked, hasLength(10));

      // Nothing is asked while the remote moves.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump(ScreenOneMotion.backdropWait ~/ 2);
      expect(world.metadata.detailsAsked, hasLength(10));
      await tester.pump(ScreenOneMotion.backdropWait);
      await tester.pumpAndSettle();
      expect(withLogo(tester), containsAll(['Film 21', 'Film 25']));
      expect(world.metadata.detailsAsked.toSet(), hasLength(15));
      expect(world.metadata.detailsAsked, hasLength(15));
    });

    testWidgets('come on a card as soon as the banner has it', (tester) async {
      final world = aWorld();
      final shown = films(world, 1);
      final answer = Completer<void>();
      world.metadata.detailsAfter = answer.future;
      await showHome(
        tester,
        world,
        overrides: [
          homeRowProvider(HomeRow.tonight).overrideWith((ref) async => shown),
        ],
      );
      ShowcaseCard card() =>
          tester.widget<ShowcaseCard>(find.byType(ShowcaseCard).first);
      expect(card().title, 'Film 1');
      expect(card().logo, isNull);

      answer.complete();
      await tester.pumpAndSettle();
      expect(hero(tester).logo, isNotNull);
      expect(card().logo, hero(tester).logo);
      // Its name stays while the picture loads.
      expect(card().nameUntilLogo, isTrue);
      expect(
        find.descendant(
          of: find.byType(ShowcaseCard).first,
          matching: find.text('Film 1'),
        ),
        findsOneWidget,
      );
    });
  });

  group('the banner', () {
    testWidgets('asks ahead the details of the titles around the one shown', (
      tester,
    ) async {
      // La Route is not matched: the banner asks nothing for it.
      final world = aWorld();
      world.cache
        ..matches[(CatalogKind.movie, voyage2.key)] = WorkMatch(
          method: MatchMethod.search,
          confidence: 0.9,
          matchedAt: titleNow,
          metadataId: 1001,
        )
        ..summaries[(CatalogKind.movie, 1001, 'fr')] = voyageDetails.summary;
      final asked = <int>[];
      await showHome(
        tester,
        world,
        overrides: [
          showcaseDetailsProvider.overrideWith((ref, title) async {
            asked.add(title.$2);
            return null;
          }),
        ],
      );
      // La Route shown: Le Grand Voyage beside it, Les Voisins under it.
      expect(hero(tester).title, 'La Route');
      expect(asked, unorderedEquals([1001, 3003]));

      await press(tester, LogicalKeyboardKey.arrowRight);
      await tester.pump(ScreenOneMotion.backdropWait);
      await tester.pumpAndSettle();
      // Le Grand Voyage, already had, shows; nothing more to ask.
      expect(hero(tester).title, 'Le Grand Voyage');
      expect(asked, unorderedEquals([1001, 3003]));
    });

    test('asks ahead only the details of titles matched', () {
      final matched = RowTitle(
        CatalogTitle(work: neighbours, metadata: neighboursDetails.summary),
      );
      expect(
        lookedAhead([
          null,
          matched,
          const RowTitle(CatalogTitle(work: voyage)),
        ]),
        {(CatalogKind.series, 3003)},
      );
    });
  });

  test('takes the items of lists in turn', () {
    expect(
      alternate([
        [1, 3, 5, 6],
        [2, 4],
      ]),
      [1, 2, 3, 4, 5, 6],
    );
    expect(alternate(<List<int>>[[], []]), isEmpty);
  });
}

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
import 'package:screen_one/titles/state/my_list.dart';
import 'package:screen_one/titles/ui/my_list_page.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/profiles.dart';
import '../support/titles.dart';

// Every title below is invented.

void main() {
  /// The movies « Film 0 », « Film 1 »…
  List<Work> movies(int count) => [
    for (var number = 0; number < count; number++)
      movieWork('Film $number', year: 2000 + number, id: 100 + number),
  ];

  /// A world whose list holds [listed], added one after the other: the last
  /// one comes first.
  TitleWorld worldWith(List<Work> listed, {bool providerPages = true}) {
    final world = TitleWorld(
      works: [voyage, route, neighbours, ...movies(12)],
      providerPages: providerPages,
    );
    world.cache.summaries[(CatalogKind.series, 3003, 'fr')] =
        neighboursDetails.summary;
    for (final work in listed) {
      world.myList.works.add((work.kind, work.key));
    }
    return world;
  }

  WatchKey movieKey(Work work) =>
      WatchKey(kind: CatalogKind.movie, work: work.key);

  WatchKey episode(int season, int number) => WatchKey(
    kind: CatalogKind.series,
    work: neighbours.key,
    season: season,
    episode: number,
  );

  /// Shows « Ma liste » in [world]; [onMenu] is told when the menu is asked
  /// for with Back.
  Future<GoRouter> showList(
    WidgetTester tester,
    TitleWorld world, {
    List<Override> overrides = const [],
    VoidCallback? onMenu,
  }) async {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(world.client.close);
    Widget blank(Key key) => GoesBack(
      child: Focus(autofocus: true, child: SizedBox.expand(key: key)),
    );
    final router = GoRouter(
      initialLocation: '/my-list',
      routes: [
        GoRoute(
          path: '/my-list',
          builder: (context, state) => Shortcuts(
            shortcuts: goBackKeys,
            child: Actions(
              actions: {
                GoBackIntent: CallbackAction<GoBackIntent>(
                  onInvoke: (_) {
                    onMenu?.call();
                    return null;
                  },
                ),
              },
              child: const MyListPage(),
            ),
          ),
        ),
        GoRoute(
          path: '/films',
          builder: (context, state) => blank(const ValueKey('films')),
        ),
        GoRoute(
          path: titlePath,
          builder: (context, state) => blank(ValueKey(state.uri.toString())),
        ),
        GoRoute(
          path: playerPath,
          builder: (context, state) => blank(playerKey),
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

  MyListFile file(WidgetTester tester) =>
      tester.widget<MyListFile>(find.byType(MyListFile));

  MyListWall wall(WidgetTester tester) =>
      tester.widget<MyListWall>(find.byType(MyListWall));

  List<MyListPoster> posters(WidgetTester tester) =>
      find.byType(MyListFile).evaluate().isEmpty
      ? wall(tester).posters
      : file(tester).posters;

  List<String> names(WidgetTester tester) => [
    for (final poster in posters(tester)) poster.title,
  ];

  /// The poster open or selected.
  String selected(WidgetTester tester) =>
      posters(tester)[find.byType(MyListFile).evaluate().isEmpty
              ? wall(tester).selected
              : file(tester).selected]
          .title;

  /// The poster has the selection, not the buttons or the tabs.
  bool ringed(WidgetTester tester) => find.byType(MyListFile).evaluate().isEmpty
      ? wall(tester).ringed
      : file(tester).ringed;

  PrimaryButton playButton(WidgetTester tester) =>
      tester.widget<PrimaryButton>(find.byType(PrimaryButton));

  RoundButton listButton(WidgetTester tester) =>
      tester.widget<RoundButton>(find.byType(RoundButton));

  /// The tab selected, if one is, and the one in use.
  (String?, String) tabs(WidgetTester tester) {
    final shown = tester.widgetList<ChoiceTab>(find.byType(ChoiceTab));
    return (
      shown.where((tab) => tab.selected ?? false).firstOrNull?.label,
      shown.firstWhere((tab) => tab.current).label,
    );
  }

  /// What the player was asked to play first.
  WatchKey? playedFirst(WidgetTester tester) => switch (plannedIn(tester)) {
    final plan? => plan.items[plan.start].key,
    null => null,
  };

  const left = LogicalKeyboardKey.arrowLeft;
  const right = LogicalKeyboardKey.arrowRight;
  const up = LogicalKeyboardKey.arrowUp;
  const down = LogicalKeyboardKey.arrowDown;
  const ok = LogicalKeyboardKey.select;
  const back = LogicalKeyboardKey.escape;

  group('empty', () {
    testWidgets('a skeleton stands in until it is read, then it says how to '
        'fill it', (tester) async {
      final read = Completer<List<MyListTitle>>();
      await showList(
        tester,
        worldWith(const []),
        overrides: [myListProvider.overrideWith(() => _ReadLater(read.future))],
      );
      expect(find.byType(MyListSkeleton), findsOneWidget);
      expect(find.text('Ma liste'), findsOneWidget);

      read.complete(const []);
      await tester.pumpAndSettle();
      expect(find.byType(MyListSkeleton), findsNothing);
      expect(find.text('Ma liste est vide'), findsOneWidget);
      expect(
        find.text('Ajoutez un film ou une série avec + sur sa fiche.'),
        findsOneWidget,
      );
      expect(find.byType(ChoiceTab), findsNothing);
    });

    testWidgets('its button opens the movies', (tester) async {
      await showList(tester, worldWith(const []));
      expect(playButton(tester).label, 'Voir les films');
      expect(playButton(tester).selected, isTrue);

      await press(tester, ok);
      expect(find.byKey(const ValueKey('films')), findsOneWidget);
    });
  });

  group('up to six titles', () {
    testWidgets('hang in a single file: those started, those to watch, then '
        'those seen, the last added first', (tester) async {
      final [one, two, three, ...] = movies(3);
      final world = worldWith([one, two, voyage, three, route])
        ..watch(movieKey(voyage), position: const Duration(minutes: 20))
        ..watch(
          movieKey(three),
          position: const Duration(minutes: 45),
          finished: true,
        );
      await showList(tester, world);

      expect(names(tester), [
        voyage.title,
        route.title,
        'Film 1',
        'Film 0',
        'Film 2',
      ]);
      expect(find.text('À continuer'), findsOneWidget);
      expect(find.text('À voir'), findsOneWidget);
      expect(find.text('Déjà vus'), findsOneWidget);
      expect(posters(tester).last.watched, isTrue);
      expect(posters(tester).first.progress, greaterThan(0));
      expect(posters(tester)[2].detail, '2001 · Film');
    });

    testWidgets('leave out the names of the parts when there is only one', (
      tester,
    ) async {
      await showList(tester, worldWith(movies(3)));
      expect(names(tester), ['Film 2', 'Film 1', 'Film 0']);
      expect(find.text('À voir'), findsNothing);
    });

    testWidgets('the one selected says what it is about', (tester) async {
      await showList(tester, worldWith([neighbours]));
      final sheet = tester.widget<MyListSheet>(find.byType(MyListSheet));
      expect(sheet.title, 'Les Voisins');
      expect(sheet.info, '2025 · 2 saisons');
      expect(sheet.genres, 'Comédie, Drame');
      expect(sheet.overview, 'Une rue où tout le monde se connaît.');
      expect(sheet.rating, '7,2');
      expect(posters(tester).single.detail, '2025 · Série');
    });

    testWidgets('left and right move, and stop at the ends', (tester) async {
      await showList(tester, worldWith(movies(3)));
      await press(tester, left);
      expect(selected(tester), 'Film 2');
      await press(tester, right, times: 5);
      expect(selected(tester), 'Film 0');
      expect(ringed(tester), isTrue);
    });

    testWidgets('OK opens the page of the title; it is still selected after', (
      tester,
    ) async {
      final router = await showList(tester, worldWith(movies(3)));
      await press(tester, right);
      await press(tester, ok);
      expect(
        find.byKey(
          ValueKey(titleLocation(CatalogKind.movie, movies(2)[1].key)),
        ),
        findsOneWidget,
      );
      router.pop();
      await tester.pumpAndSettle();
      expect(selected(tester), 'Film 1');
    });

    testWidgets('a title added meanwhile shows on the way back', (
      tester,
    ) async {
      final world = worldWith(movies(2));
      final router = await showList(tester, world);
      await press(tester, ok);
      world.myList.works.add((voyage.kind, voyage.key));
      router.pop();
      await tester.pumpAndSettle();
      expect(names(tester), [voyage.title, 'Film 1', 'Film 0']);
      // The one that was selected still is.
      expect(selected(tester), 'Film 1');
    });

    testWidgets('down goes to the buttons, up and Back to the poster', (
      tester,
    ) async {
      await showList(tester, worldWith(movies(3)));
      await press(tester, down);
      expect(ringed(tester), isFalse);
      expect(playButton(tester).selected, isTrue);
      await press(tester, right, times: 2);
      expect(listButton(tester).selected, isTrue);
      await press(tester, left);
      expect(playButton(tester).selected, isTrue);
      await press(tester, up);
      expect(ringed(tester), isTrue);

      await press(tester, down);
      await press(tester, back);
      expect(ringed(tester), isTrue);
    });

    testWidgets('Back goes to the first poster, then to the menu', (
      tester,
    ) async {
      var menu = 0;
      await showList(tester, worldWith(movies(3)), onMenu: () => menu++);
      await press(tester, right, times: 2);
      await press(tester, back);
      expect(selected(tester), 'Film 2');
      expect(menu, 0);
      await press(tester, back);
      expect(menu, 1);
    });

    testWidgets('a tap selects a poster, another opens it', (tester) async {
      await showList(tester, worldWith(movies(3)));
      Finder poster(String name) => find.byWidgetPredicate(
        (widget) => widget is Selectable && widget.label == name,
      );
      await tester.tap(poster('Film 1'));
      await tester.pumpAndSettle();
      expect(selected(tester), 'Film 1');
      await tester.tap(poster('Film 1'));
      await tester.pumpAndSettle();
      expect(find.byType(MyListPage), findsNothing);
    });
  });

  group('playing', () {
    testWidgets('a movie not started plays from its start', (tester) async {
      await showList(tester, worldWith([voyage]));
      await press(tester, down);
      expect(playButton(tester).label, 'Lecture');
      await press(tester, ok);
      expect(find.byKey(playerKey), findsOneWidget);
      expect(playedFirst(tester), movieKey(voyage));
    });

    testWidgets('a movie started resumes, and says what is left', (
      tester,
    ) async {
      final world = worldWith([voyage])
        ..watch(
          movieKey(voyage),
          position: const Duration(minutes: 64),
          duration: const Duration(minutes: 136),
        );
      await showList(tester, world);
      expect(playButton(tester).label, 'Reprendre');
      expect(playButton(tester).detail, isNull);
      expect(find.text('Il reste 1 h 12'), findsOneWidget);
    });

    testWidgets('a movie seen plays again from its start', (tester) async {
      final world = worldWith([voyage])
        ..watch(
          movieKey(voyage),
          position: const Duration(minutes: 130),
          duration: const Duration(minutes: 136),
          finished: true,
        );
      await showList(tester, world);
      expect(playButton(tester).label, 'Revoir');
      await press(tester, down);
      await press(tester, ok);
      expect(plannedIn(tester)?.fromStart, isTrue);
    });

    testWidgets('a series goes on with the episode after the last one seen', (
      tester,
    ) async {
      final world = worldWith([neighbours])
        ..watch(
          episode(1, 1),
          position: const Duration(minutes: 44),
          finished: true,
        );
      await showList(tester, world);
      expect(playButton(tester).label, 'Lecture');
      expect(playButton(tester).detail, 'S1 · É2');
      await press(tester, down);
      await press(tester, ok);
      expect(playedFirst(tester), episode(1, 2));
    });

    testWidgets('a series whose last episode was seen is seen', (tester) async {
      final world = worldWith([neighbours, voyage])
        ..watch(
          episode(2, 2),
          position: const Duration(minutes: 44),
          finished: true,
        );
      await showList(tester, world);
      expect(names(tester), [voyage.title, 'Les Voisins']);
      expect(posters(tester).last.watched, isTrue);
    });

    testWidgets('opens the page of a series whose episodes are not known', (
      tester,
    ) async {
      await showList(tester, worldWith([neighbours], providerPages: false));
      await press(tester, down);
      await press(tester, ok);
      expect(find.byKey(playerKey), findsNothing);
      expect(
        find.byKey(ValueKey(titleLocation(CatalogKind.series, neighbours.key))),
        findsOneWidget,
      );
    });

    testWidgets('back from the player, a title just started comes first', (
      tester,
    ) async {
      final world = worldWith([voyage, ...movies(2)]);
      final router = await showList(tester, world);
      await press(tester, right, times: 2);
      await press(tester, down);
      await press(tester, ok);
      world.watch(movieKey(voyage), position: const Duration(minutes: 20));
      router.pop();
      await tester.pumpAndSettle();
      expect(names(tester).first, voyage.title);
      expect(selected(tester), voyage.title);
      expect(playButton(tester).label, 'Reprendre');
    });
  });

  group('taking a title off', () {
    testWidgets('it stays, dark, until the selection leaves it', (
      tester,
    ) async {
      final world = worldWith(movies(3));
      await showList(tester, world);
      await press(tester, right);
      await press(tester, down);
      await press(tester, right);
      expect(find.text('Retirer'), findsOneWidget);
      await press(tester, ok);
      expect(posters(tester)[1].removed, isTrue);
      expect(listButton(tester).label, 'Remettre');
      expect(listButton(tester).spoken, 'Remettre dans Ma liste');
      expect(world.myList.works, hasLength(2));

      await press(tester, up);
      expect(names(tester), hasLength(3));
      await press(tester, right);
      expect(names(tester), ['Film 2', 'Film 0']);
      expect(selected(tester), 'Film 0');
    });

    testWidgets('put back, it takes its place again', (tester) async {
      final world = worldWith(movies(3));
      final router = await showList(tester, world);
      await press(tester, right);
      await press(tester, down);
      await press(tester, right);
      await press(tester, ok);
      await press(tester, ok);
      expect(posters(tester)[1].removed, isFalse);
      expect(listButton(tester).label, 'Retirer');

      // Read again: it is where it was.
      await press(tester, up);
      await press(tester, ok);
      router.pop();
      await tester.pumpAndSettle();
      expect(names(tester), ['Film 2', 'Film 1', 'Film 0']);
    });

    testWidgets('the last one of a tab gives way to the whole list', (
      tester,
    ) async {
      final world = worldWith([neighbours, voyage]);
      final router = await showList(tester, world);
      await press(tester, up);
      await press(tester, right, times: 2);
      await press(tester, ok);
      expect(names(tester), ['Les Voisins']);
      await press(tester, down, times: 2);
      await press(tester, right);
      await press(tester, ok);
      await press(tester, up);
      await press(tester, ok);
      router.pop();
      await tester.pumpAndSettle();
      expect(tabs(tester), (null, 'Tout'));
      expect(names(tester), [voyage.title]);
    });

    testWidgets('the last one of all leaves the list empty, once back', (
      tester,
    ) async {
      final router = await showList(tester, worldWith([voyage]));
      await press(tester, down);
      await press(tester, right);
      await press(tester, ok);
      await press(tester, up);
      await press(tester, ok);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('Ma liste est vide'), findsOneWidget);
    });
  });

  group('the tabs', () {
    testWidgets('choose the kind', (tester) async {
      await showList(tester, worldWith([neighbours, voyage]));
      await press(tester, up);
      expect(tabs(tester), ('Tout', 'Tout'));
      await press(tester, right);
      expect(tabs(tester), ('Films', 'Tout'));
      await press(tester, ok);
      expect(tabs(tester), ('Films', 'Films'));
      expect(names(tester), [voyage.title]);
      await press(tester, right, times: 2);
      await press(tester, ok);
      expect(names(tester), ['Les Voisins']);
      await press(tester, down);
      expect(ringed(tester), isTrue);
    });

    testWidgets('say when there is nothing of a kind, and stay', (
      tester,
    ) async {
      await showList(tester, worldWith([voyage]));
      await press(tester, up);
      await press(tester, right, times: 2);
      await tester.sendKeyEvent(ok);
      await tester.pump(ScreenOneMotion.fade);
      final toast = tester.widget<NotificationToast>(
        find.byType(NotificationToast),
      );
      expect(toast.visible, isTrue);
      expect(find.text('Aucune série dans la liste'), findsOneWidget);
      expect(tabs(tester), ('Séries', 'Tout'));
      expect(names(tester), [voyage.title]);
      await tester.pump(ScreenOneMotion.notification);
      await tester.pumpAndSettle();
    });
  });

  group('more than six titles', () {
    testWidgets('make a wall, larger while they all show at once', (
      tester,
    ) async {
      await showList(tester, worldWith(movies(8)));
      expect(wall(tester).columns, 5);
      expect(find.byType(MyListSheet), findsOneWidget);
    });

    testWidgets('make a wall of six to a line past ten', (tester) async {
      await showList(tester, worldWith(movies(11)));
      expect(wall(tester).columns, 6);
    });

    testWidgets('the arrows move over the wall, and to the last poster of a '
        'line not full', (tester) async {
      await showList(tester, worldWith(movies(8)));
      await press(tester, right, times: 6);
      expect(wall(tester).selected, 4);
      await press(tester, down);
      expect(wall(tester).selected, 7);
      await press(tester, down);
      await press(tester, right);
      expect(wall(tester).selected, 7);
      await press(tester, up);
      expect(wall(tester).selected, 2);
      await press(tester, up);
      expect(tabs(tester), ('Tout', 'Tout'));
    });

    testWidgets('left of the first column are the buttons, right goes back', (
      tester,
    ) async {
      await showList(tester, worldWith(movies(8)));
      await press(tester, left);
      expect(playButton(tester).selected, isTrue);
      await press(tester, right);
      expect(listButton(tester).selected, isTrue);
      await press(tester, right);
      expect(ringed(tester), isTrue);
      await press(tester, left);
      await press(tester, up);
      expect(tabs(tester), ('Tout', 'Tout'));
    });

    testWidgets('its sheet waits for the remote to stop', (tester) async {
      await showList(tester, worldWith(movies(8)));
      await tester.sendKeyEvent(right);
      await tester.pump();
      expect(wall(tester).selected, 1);
      expect(wall(tester).sheetId, (CatalogKind.movie, movies(8)[7].key));
      await tester.pump(ScreenOneMotion.myListWait);
      expect(wall(tester).sheetId, (CatalogKind.movie, movies(8)[6].key));
      await tester.pumpAndSettle();
    });

    testWidgets('a title seen already says so', (tester) async {
      final all = movies(8);
      final world = worldWith(all)
        ..watch(
          movieKey(all[7]),
          position: const Duration(minutes: 45),
          finished: true,
        );
      await showList(tester, world);
      expect(names(tester).last, 'Film 7');
      await press(tester, down);
      await press(tester, right, times: 4);
      expect(
        tester.widget<MyListSheet>(find.byType(MyListSheet)).info,
        '2007 · Déjà vu',
      );
    });

    testWidgets('it stays a wall as titles are taken off, until the next '
        'visit', (tester) async {
      final router = await showList(tester, worldWith(movies(7)));
      await press(tester, left);
      await press(tester, right);
      await press(tester, ok);
      await press(tester, right);
      await press(tester, right);
      expect(names(tester), hasLength(6));
      expect(find.byType(MyListWall), findsOneWidget);
      await press(tester, ok);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(MyListFile), findsOneWidget);
    });
  });
}

/// « Ma liste », read once told.
class _ReadLater extends MyList {
  new(this._titles);

  final Future<List<MyListTitle>> _titles;

  @override
  Future<List<MyListTitle>> build() => _titles;
}

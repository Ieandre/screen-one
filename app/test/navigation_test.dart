import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/menu_shell.dart';
import 'package:screen_one/navigation/opening_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/titles/state/my_list.dart';
import 'package:screen_one/titles/ui/catalog_page.dart';
import 'package:screen_one/titles/ui/genre_grid_page.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'support/kept.dart';
import 'support/mouse.dart';

void main() {
  /// How many times the app asked to be closed.
  var exits = 0;

  Future<void> start(
    WidgetTester tester, {
    MenuPage opening = MenuPage.home,
    List<Override> overrides = const [],
  }) async {
    exits = 0;
    final messenger = tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'SystemNavigator.pop') exits++;
        return null;
      });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      opening: opening,
      overrides: overrides,
    );
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  /// The remote's Back key, as the system gives it.
  Future<void> systemBack(WidgetTester tester) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.navigation.name,
      SystemChannels.navigation.codec.encodeMethodCall(
        const MethodCall('popRoute'),
      ),
      (_) {},
    );
    await tester.pumpAndSettle();
  }

  MenuPage current(WidgetTester tester) =>
      MenuPage.values[tester.widget<TopMenu>(find.byType(TopMenu)).current];

  bool menuShown(WidgetTester tester) =>
      tester.widget<MenuLayout>(find.byType(MenuLayout)).menuShown;

  /// The page of the menu selected, if the selection is in the menu.
  MenuPage? selectedItem() =>
      MenuPage.values.asNameMap()[primaryFocus?.debugLabel];

  /// The selection is in the page shown.
  bool pageSelected(WidgetTester tester) {
    final shown = tester.element(
      find
          .descendant(
            of: find.byType(MenuPages),
            matching: find.byType(TickerMode),
          )
          .first,
    );
    var inPage = false;
    primaryFocus?.context?.visitAncestorElements((ancestor) {
      inPage = ancestor == shown;
      return !inPage;
    });
    return inPage;
  }

  test('opens on Home', () {
    expect(ProviderContainer.test().read(openingPageProvider), MenuPage.home);
  });

  testWidgets('Back ends on the page the app opens on, then leaves', (
    tester,
  ) async {
    await start(tester, opening: MenuPage.films);
    expect(current(tester), MenuPage.films);

    await press(tester, LogicalKeyboardKey.arrowUp);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.select);
    expect(current(tester), MenuPage.series);

    await systemBack(tester);
    await systemBack(tester);
    expect(current(tester), MenuPage.films);
    expect(selectedItem(), MenuPage.films);
    expect(exits, 0);

    await systemBack(tester);
    expect(exits, 1);
  });

  testWidgets('opens on its page, selected, the menu hidden', (tester) async {
    await start(tester);

    expect(current(tester), MenuPage.home);
    expect(pageSelected(tester), isTrue);
    expect(menuShown(tester), isFalse);
    expect(tester.widget<MenuLayout>(find.byType(MenuLayout)).hintShown, true);
    expect(find.text('Menu'), findsOneWidget);
  });

  testWidgets('goes up from the page to the menu, on the current page', (
    tester,
  ) async {
    await start(tester);

    await press(tester, LogicalKeyboardKey.arrowUp);

    expect(menuShown(tester), isTrue);
    expect(selectedItem(), MenuPage.home);
    expect(tester.widget<MenuLayout>(find.byType(MenuLayout)).hintShown, false);
  });

  testWidgets('moves along the menu, stopping at its start, and on to '
      'the avatar at its end', (tester) async {
    await start(tester);
    await press(tester, LogicalKeyboardKey.arrowUp);

    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(selectedItem(), MenuPage.search);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(selectedItem(), MenuPage.search);

    for (final _ in MenuPage.values.skip(1)) {
      await press(tester, LogicalKeyboardKey.arrowRight);
    }
    expect(selectedItem(), MenuPage.settings);

    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(selectedItem(), MenuPage.settings);
    expect(current(tester), MenuPage.home);

    // The avatar of the profile watching, and no further.
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(selectedItem(), isNull);
    expect(Focus.of(tester.element(find.text('C'))).hasFocus, isTrue);
    expect(menuShown(tester), isTrue);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(selectedItem(), MenuPage.settings);
  });

  testWidgets('opens the page selected with OK, and selects it', (
    tester,
  ) async {
    await start(tester);
    await press(tester, LogicalKeyboardKey.arrowUp);
    await press(tester, LogicalKeyboardKey.arrowRight);

    await press(tester, LogicalKeyboardKey.select);

    expect(current(tester), MenuPage.films);
    expect(pageSelected(tester), isTrue);
    expect(menuShown(tester), isFalse);
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(selectedItem(), MenuPage.films);
  });

  testWidgets('a page that opens another gives it the selection, even one '
      'already seen', (tester) async {
    await start(
      tester,
      opening: MenuPage.films,
      overrides: [myListProvider.overrideWithBuild((ref, _) => const [])],
    );
    await press(tester, LogicalKeyboardKey.arrowUp);
    final steps = MenuPage.myList.index - MenuPage.films.index;
    for (var step = 0; step < steps; step++) {
      await press(tester, LogicalKeyboardKey.arrowRight);
    }
    await press(tester, LogicalKeyboardKey.select);
    expect(find.byType(MyListEmpty), findsOneWidget);

    await press(tester, LogicalKeyboardKey.select);
    expect(current(tester), MenuPage.films);
    expect(menuShown(tester), isFalse);
    expect(pageSelected(tester), isTrue);
  });

  testWidgets('goes back down to the page, as it was', (tester) async {
    await start(tester);
    await press(tester, LogicalKeyboardKey.arrowUp);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.arrowRight);

    await press(tester, LogicalKeyboardKey.arrowDown);

    expect(current(tester), MenuPage.home);
    expect(pageSelected(tester), isTrue);
    expect(menuShown(tester), isFalse);
    // Going up again selects the current page, not the item left.
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(selectedItem(), MenuPage.home);
  });

  testWidgets('opening the current page again goes back to it', (tester) async {
    await start(tester);
    await press(tester, LogicalKeyboardKey.arrowUp);

    await press(tester, LogicalKeyboardKey.select);

    expect(current(tester), MenuPage.home);
    expect(pageSelected(tester), isTrue);
  });

  for (final (name, back) in <(String, Future<void> Function(WidgetTester))>[
    ('the remote', systemBack),
    ('Escape', (tester) => press(tester, LogicalKeyboardKey.escape)),
    ('Backspace', (tester) => press(tester, LogicalKeyboardKey.backspace)),
  ]) {
    testWidgets('$name goes back to the menu, then Home, then out', (
      tester,
    ) async {
      await start(tester);
      await press(tester, LogicalKeyboardKey.arrowUp);
      for (final _ in [MenuPage.films, MenuPage.series, MenuPage.live]) {
        await press(tester, LogicalKeyboardKey.arrowRight);
      }
      await press(tester, LogicalKeyboardKey.select);
      expect(current(tester), MenuPage.live);

      await back(tester);
      expect(menuShown(tester), isTrue);
      expect(selectedItem(), MenuPage.live);
      expect(current(tester), MenuPage.live);

      await back(tester);
      expect(current(tester), MenuPage.home);
      expect(selectedItem(), MenuPage.home);
      expect(exits, 0);

      await back(tester);
      expect(exits, 1);
    });
  }

  testWidgets('opens the grid of a genre under Films; Back goes back to '
      'Films', (tester) async {
    await start(tester, opening: MenuPage.films);
    final router = GoRouter.of(tester.element(find.byType(CatalogPage)))
      ..go(genreLocation(MenuPage.films.path, Genre.action));
    await tester.pumpAndSettle();
    expect(find.byType(GenreGridPage), findsOneWidget);
    expect(current(tester), MenuPage.films);
    expect(pageSelected(tester), isTrue);

    await systemBack(tester);
    expect(find.byType(GenreGridPage), findsNothing);
    expect(find.byType(CatalogPage), findsOneWidget);
    expect(pageSelected(tester), isTrue);

    // An unknown genre: the page itself.
    router.go('${MenuPage.films.path}/$genreSegment/nothing');
    await tester.pumpAndSettle();
    expect(find.byType(GenreGridPage), findsNothing);
    expect(find.byType(CatalogPage), findsOneWidget);
  });

  testWidgets('keeps the pages out of sight out of reach of the remote', (
    tester,
  ) async {
    await start(tester);
    await press(tester, LogicalKeyboardKey.arrowUp);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.select);
    await press(tester, LogicalKeyboardKey.escape);
    await press(tester, LogicalKeyboardKey.escape);
    expect(current(tester), MenuPage.home);

    expect(find.byType(CatalogPage), findsNothing);
    final inFilms = tester.element(
      find.descendant(
        of: find.byType(CatalogPage, skipOffstage: false),
        matching: find.byType(ShowcaseLayout, skipOffstage: false),
        skipOffstage: false,
      ),
    );
    expect(Focus.of(inFilms).canRequestFocus, isFalse);
  });

  testWidgets('the mouse opens the menu, and a click changes the page', (
    tester,
  ) async {
    await start(tester);
    final mouse = await Mouse.plug(tester);

    await mouse.over(find.text('Menu'));
    await tester.pumpAndSettle();
    expect(menuShown(tester), isTrue);
    await mouse.click(find.text('Movies'));
    await tester.pumpAndSettle();
    expect(current(tester), MenuPage.films);

    // Its Back button does as the remote's.
    await mouse.clickAt(const Offset(400, 400), buttons: kBackMouseButton);
    await tester.pumpAndSettle();
    await mouse.clickAt(const Offset(400, 400), buttons: kBackMouseButton);
    await tester.pumpAndSettle();
    expect(current(tester), MenuPage.home);
  });

  testWidgets('Escape never closes the app of a computer', (tester) async {
    await start(tester);
    for (var i = 0; i < 4; i++) {
      await press(tester, LogicalKeyboardKey.escape);
    }
    expect(exits, 0);
  }, variant: computers);

  testWidgets('F11 takes the full screen', (tester) async {
    final window = FakeWindow(tester);
    await start(tester);
    await press(tester, LogicalKeyboardKey.f11);
    expect(window.fullScreen, isTrue);
    await press(tester, LogicalKeyboardKey.f11);
    expect(window.fullScreen, isFalse);
  }, variant: computers);
}

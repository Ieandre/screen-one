import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/home/ui/home_page.dart';
import 'package:screen_one/live/ui/guide_page.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/search/state/search_session.dart';
import 'package:screen_one/search/state/voice_search.dart';
import 'package:screen_one/search/ui/search_page.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/kept.dart';
import '../support/search.dart';

void main() {
  Future<void> start(WidgetTester tester) async {
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      overrides: [
        searchBackendProvider.overrideWith((ref) async => ScriptedSearch()),
        voiceInputProvider.overrideWithValue(null),
      ],
    );
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  MenuPage current(WidgetTester tester) =>
      MenuPage.values[tester.widget<TopMenu>(find.byType(TopMenu)).current];

  /// The selection is in [page].
  bool selectedIn(WidgetTester tester, Type page) {
    final shown = tester.element(find.byType(page));
    var inPage = false;
    primaryFocus?.context?.visitAncestorElements((ancestor) {
      inPage = ancestor == shown;
      return !inPage;
    });
    return inPage;
  }

  testWidgets('the magnifier opens the search, selected', (tester) async {
    await start(tester);
    await press(tester, LogicalKeyboardKey.arrowUp);
    await press(tester, LogicalKeyboardKey.arrowLeft);

    // The caret of the field blinks: the page never settles.
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(current(tester), MenuPage.search);
    expect(selectedIn(tester, SearchPage), isTrue);

    // Up from the first row of the keyboard: the menu.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump(const Duration(seconds: 1));
    expect(primaryFocus?.debugLabel, MenuPage.search.name);
  });

  testWidgets('a page that opens another one of the menu leaves it selected', (
    tester,
  ) async {
    await start(tester);
    expect(selectedIn(tester, HomePage), isTrue);

    // As the search opens the guide.
    GoRouter.of(tester.element(find.byType(HomePage))).go(MenuPage.live.path);
    await tester.pumpAndSettle();

    expect(current(tester), MenuPage.live);
    expect(selectedIn(tester, GuidePage), isTrue);
  });
}

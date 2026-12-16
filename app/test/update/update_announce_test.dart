import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/update/state/app_update.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/kept.dart';
import '../support/update.dart';

void main() {
  // The language of the tests: English.
  final text = lookupAppLocalizations(const Locale('en'));

  /// What the pages say at the bottom, when in sight.
  List<String> said(WidgetTester tester) => [
    for (final toast in tester.widgetList<NotificationToast>(
      find.byType(NotificationToast),
    ))
      if (toast.visible) toast.message,
  ];

  Future<void> open(
    WidgetTester tester,
    FakeReleaseFeed feed, {
    MenuPage opening = MenuPage.home,
  }) async {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      opening: opening,
      update: updateOverrides(feed: feed),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a newer version found after the opening is said once', (
    tester,
  ) async {
    final feed = FakeReleaseFeed(release: newerRelease);
    await open(tester, feed);
    expect(said(tester), isEmpty);

    await tester.pump(firstUpdateCheck);
    await tester.pumpAndSettle();
    expect(said(tester), [text.updateAnnounced('99.0.0')]);

    await tester.pump(ScreenOneMotion.notification);
    await tester.pumpAndSettle();
    expect(said(tester), isEmpty);

    // Found again the next day: said already.
    await tester.pump(updateCheckEvery);
    await tester.pumpAndSettle();
    expect(feed.asked, 2);
    expect(said(tester), isEmpty);
  });

  testWidgets('nothing is said while this version is the latest', (
    tester,
  ) async {
    final feed = FakeReleaseFeed();
    await open(tester, feed);

    await tester.pump(firstUpdateCheck);
    await tester.pumpAndSettle();

    expect(feed.asked, 1);
    expect(said(tester), isEmpty);
  });

  testWidgets('the settings do not say it: « About » does, and it is said '
      'once they are left', (tester) async {
    final feed = FakeReleaseFeed(release: newerRelease);
    await open(tester, feed, opening: MenuPage.settings);

    await tester.pump(firstUpdateCheck);
    await tester.pumpAndSettle();
    expect(said(tester), isEmpty);

    // Up to the menu, then left, to « Ma liste ».
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    // Not until all settles: « Ma liste », still read, shows its skeleton,
    // which breathes longer than what is said stays.
    await tester.pump();
    await tester.pump(ScreenOneMotion.menuSlide);

    expect(said(tester), [text.updateAnnounced('99.0.0')]);
  });
}

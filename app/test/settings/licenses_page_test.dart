import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/settings/ui/licenses_page.dart';
import 'package:screen_one/settings/ui/settings_page.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/kept.dart';

void main() {
  // The language of the tests: English.
  final text = lookupAppLocalizations(const Locale('en'));

  setUp(LicenseRegistry.reset);
  tearDown(LicenseRegistry.reset);

  Future<void> showLicenses(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      opening: MenuPage.settings,
    );
    await tester.pumpAndSettle();
    unawaited(
      GoRouter.of(tester.element(find.byType(SettingsPage))).push(licensesPath),
    );
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  LicensesLayout layout(WidgetTester tester) =>
      tester.widget<LicensesLayout>(find.byType(LicensesLayout));

  String? selected(WidgetTester tester) => tester
      .widgetList<SettingsSectionTab>(find.byType(SettingsSectionTab))
      .where((it) => it.selected ?? false)
      .firstOrNull
      ?.label;

  testWidgets('goes through the software, and reads their license', (
    tester,
  ) async {
    final long = List.filled(400, 'Permission is hereby granted.').join(' ');
    LicenseRegistry.addLicense(
      () => Stream.fromIterable([
        LicenseEntryWithLineBreaks(const ['riverpod'], long),
        const LicenseEntryWithLineBreaks(['dio'], 'MIT License'),
      ]),
    );
    await showLicenses(tester);

    expect(layout(tester).title, text.settingsSoftware);
    expect(selected(tester), 'dio');
    expect(layout(tester).license, 'MIT License');

    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(selected(tester), 'riverpod');
    expect(layout(tester).license, long);
    // The last one stays.
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(selected(tester), 'riverpod');

    // → reads the license: ↓ moves it.
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(selected(tester), isNull);
    final license = layout(tester).controller;
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(license.offset, greaterThan(0));
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(license.offset, 0);

    // Back leaves the license, then the page.
    await press(tester, LogicalKeyboardKey.escape);
    expect(selected(tester), 'riverpod');
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(selected(tester), 'dio');
    await press(tester, LogicalKeyboardKey.enter);
    expect(selected(tester), isNull);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(selected(tester), 'dio');
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byType(LicensesPage), findsNothing);
    expect(find.byType(SettingsPage), findsOneWidget);
  });

  testWidgets('says when there is none to show', (tester) async {
    await showLicenses(tester);
    expect(layout(tester).license, text.settingsSoftwareEmpty);
    // The keys do nothing but go back.
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byType(LicensesPage), findsNothing);
  });
}

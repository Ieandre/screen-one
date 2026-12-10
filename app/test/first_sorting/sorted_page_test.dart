import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_launch/ui/import_page.dart';
import 'package:screen_one/first_sorting/ui/countries_page.dart';
import 'package:screen_one/first_sorting/ui/last_step_page.dart';
import 'package:screen_one/first_sorting/ui/sorted_page.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/empty_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/kept.dart';
import '../support/sorting.dart';

void main() {
  // The language of the tests: English.
  final text = lookupAppLocalizations(const Locale('en'));

  /// Opens the app on [path], with the channels of [channels].
  Future<void> openOn(
    WidgetTester tester,
    String path, {
    SortedSource? channels,
  }) async {
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      overrides: [
        ...sorted(channels ?? aSorting()),
        clockProvider.overrideWithValue(
          ManualClock(DateTime(2026, 12, 10, 20, 30)),
        ),
      ],
    );
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(EmptyPage))).go(path);
    await tester.pumpAndSettle();
  }

  List<(String, String, bool)> ledger(WidgetTester tester) => [
    for (final line in tester.widgetList<LedgerLine>(find.byType(LedgerLine)))
      (line.value, line.text, line.shown),
  ];

  NotificationToast toast(WidgetTester tester) =>
      tester.widget<NotificationToast>(find.byType(NotificationToast));

  group('« Dernière étape »', () {
    testWidgets('goes on to the first sorting', (tester) async {
      await openOn(tester, lastStepPath);

      expect(find.text(text.lastStepTitle), findsOneWidget);
      expect(find.text(text.lastStepLead), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(find.byType(SortedPage), findsOneWidget);
    });

    testWidgets('goes back to the import on Back', (tester) async {
      await openOn(tester, lastStepPath);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.byType(ImportPage), findsOneWidget);
      expect(find.byType(LastStepPage), findsNothing);
    });
  });

  testWidgets('says in figures what the sorting did', (tester) async {
    await openOn(tester, sortedPath);

    expect(find.text(text.sortedTitle), findsOneWidget);
    expect(tester.widget<FigureRow>(find.byType(FigureRow)).figures, [
      (value: '6', label: text.sortedChannels(6, '12')),
      (value: '3', label: text.sortedGenres(3, '3')),
      (value: '2', label: text.sortedCountries(2)),
    ]);
    expect(ledger(tester), [
      ('2', text.ledgerSeparators(2), true),
      ('3', text.ledgerVersions(3), true),
      ('2', text.ledgerEvents(2, text.ledgerMatches(394, '394')), true),
      ('83%', text.ledgerGenres, true),
      ('1', text.ledgerAdult(1), true),
    ]);
  });

  testWidgets('shows the lines of the ledger one by one', (tester) async {
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      overrides: sorted(aSorting()),
    );
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(EmptyPage))).go(sortedPath);
    await tester.pump();
    await tester.pump();

    expect(ledger(tester).where((line) => line.$3), isEmpty);
    await tester.pump(ScreenOneMotion.ledgerStep);
    expect(ledger(tester).where((line) => line.$3), hasLength(1));
    await tester.pump(ScreenOneMotion.ledgerStep * 2);
    expect(ledger(tester).where((line) => line.$3), hasLength(3));
    await tester.pumpAndSettle();
  });

  testWidgets('shows the example of the tab pressed', (tester) async {
    await openOn(tester, sortedPath);

    // A tab for each example found, the first one shown.
    final tabs = tester.widgetList<ExampleTab>(find.byType(ExampleTab));
    expect(
      [for (final tab in tabs) (tab.label, tab.shown)],
      [(text.exampleVersions, true), (text.exampleMatches, false)],
    );
    expect(find.text(text.exampleVersionsTitle(3)), findsOneWidget);
    expect(
      tester.widget<CleanChannelLine>(find.byType(CleanChannelLine)),
      isA<CleanChannelLine>()
          .having((line) => line.name, 'name', 'TF1')
          .having((line) => line.path, 'path', text.genreGeneral)
          .having((line) => line.number, 'number', text.channelNumber(1))
          .having(
            (line) => line.versions,
            'versions',
            'FHD  ·  HD  ·  ${text.qualityBackup}',
          )
          .having((line) => line.event, 'event', isNull),
    );
    expect(
      tester
          .widgetList<RawEntryLine>(find.byType(RawEntryLine))
          .map((line) => line.dropped),
      [false, false, true],
    );

    await tester.tap(find.text(text.exampleMatches));
    await tester.pumpAndSettle();

    expect(find.text(text.exampleMatchesTitle), findsOneWidget);
    expect(
      tester.widget<CleanChannelLine>(find.byType(CleanChannelLine)),
      isA<CleanChannelLine>()
          .having(
            (line) => line.path,
            'path',
            text.genrePath(text.genreEvents, text.subgroupFootball),
          )
          .having(
            (line) => line.event,
            'event',
            text.exampleEvent('Ligue 1', 'Lens – Lille', '21:00'),
          )
          .having((line) => line.versions, 'versions', isNull),
    );
  });

  testWidgets('says where the sorting settings are', (tester) async {
    await openOn(tester, sortedPath);

    await tester.tap(find.text(text.sortingSettings));
    await tester.pump();

    expect(toast(tester).message, text.sortingSettingsLater);
    expect(toast(tester).visible, isTrue);
    await tester.pump(ScreenOneMotion.notification);
    expect(toast(tester).visible, isFalse);
    await tester.pumpAndSettle();
  });

  testWidgets('stays on Back, and says where the setup resumes', (
    tester,
  ) async {
    await openOn(tester, sortedPath);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(find.byType(SortedPage), findsOneWidget);
    expect(toast(tester).message, text.sortingResumeLater);
    expect(toast(tester).visible, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('goes on with « Continuer », selected first', (tester) async {
    await openOn(tester, sortedPath);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.byType(SortedPage), findsNothing);
    expect(find.byType(CountriesPage), findsOneWidget);
  });

  testWidgets('goes Home without channels sorted', (tester) async {
    await openOn(tester, sortedPath, channels: SortedSource());

    expect(find.byType(SortedPage), findsNothing);
    expect(find.byType(EmptyPage), findsOneWidget);
  });
}

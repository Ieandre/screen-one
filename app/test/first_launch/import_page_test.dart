import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/first_launch/ui/import_page.dart';
import 'package:screen_one/first_launch/ui/welcome_page.dart';
import 'package:screen_one/first_sorting/ui/last_step_page.dart';
import 'package:screen_one/home/ui/home_page.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/profiles/ui/profiles_page.dart';
import 'package:screen_one/subscriptions/data/catalog_importer.dart';
import 'package:screen_one/subscriptions/state/catalog_import.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/importing.dart';
import '../support/kept.dart';
import '../support/profiles.dart';

void main() {
  // The language of the tests: English.
  final text = lookupAppLocalizations(const Locale('en'));
  late FakeImporter importer;
  late MemoryProfiles profiles;

  setUp(() {
    importer = FakeImporter();
    profiles = MemoryProfiles();
  });

  /// Opens the app on the import of [aSubscription], just begun, with no
  /// profile yet.
  Future<void> openImport(WidgetTester tester) async {
    await openApp(
      tester,
      MemoryVault(),
      importer: importer,
      profiles: profiles,
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(WelcomePage));
    final container = ProviderScope.containerOf(context);
    // Ends with the test.
    container
        .read(catalogImportProvider.notifier)
        .start(aSubscription as XtreamSubscription)
        .ignore();
    GoRouter.of(context).go(importPath);
    await settle(tester);
  }

  String title(WidgetTester tester) =>
      tester.widget<ImportLayout>(find.byType(ImportLayout)).title;

  List<(String, String, ImportLineState)> lines(WidgetTester tester) => [
    for (final line in tester.widgetList<ImportLine>(find.byType(ImportLine)))
      (line.title, line.status, line.state),
  ];

  const next = ImportLineState.next;
  const running = ImportLineState.running;
  const ready = ImportLineState.ready;
  const failed = ImportLineState.failed;

  testWidgets('says where each part stands, without a counter', (tester) async {
    await openImport(tester);

    expect(title(tester), text.importTitle);
    expect(lines(tester), [
      (text.importChannels, text.importNext, next),
      (text.importMovies, text.importNext, next),
      (text.importSeries, text.importNext, next),
      (text.importGuide, text.importNext, next),
    ]);

    importer
      ..tell(const PartBegun(ImportPart.channels))
      ..tell(const PartReady(ImportPart.channels, 23823))
      ..tell(const PartBegun(ImportPart.movies));
    await settle(tester);

    expect(lines(tester), [
      // How many channels, once they are there.
      (text.importChannels, '23,823', ready),
      (text.importMovies, text.importRunning, running),
      (text.importSeries, text.importNext, next),
      (text.importGuide, text.importNext, next),
    ]);
  });

  testWidgets('says the catalog is here, once it is', (tester) async {
    await openImport(tester);

    importer
      ..tell(const PartReady(ImportPart.channels, 2))
      ..tell(const PartReady(ImportPart.movies, 1))
      ..tell(const PartReady(ImportPart.series, 1))
      ..tell(
        const PartFailed(ImportPart.guide, SourceFailure.serverUnreachable()),
      );
    await importer.end();
    await settle(tester);

    expect(title(tester), text.importDoneTitle);
    expect(lines(tester).last, (
      text.importGuide,
      text.importNotReceived,
      failed,
    ));
  });

  testWidgets('says when the channels did not arrive', (tester) async {
    await openImport(tester);

    importer.tell(
      const PartFailed(ImportPart.channels, SourceFailure.serverUnreachable()),
    );
    await importer.stop(const ImportStopped('disk full', ''));
    await settle(tester);

    expect(title(tester), text.importNotReceivedTitle);
  });

  testWidgets('stays on Back: the import goes on', (tester) async {
    await openImport(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);

    expect(find.byType(ImportPage), findsOneWidget);
    expect(
      tester.widget<NotificationToast>(find.byType(NotificationToast)).visible,
      isTrue,
    );
    await tester.pump(ScreenOneMotion.notification);
    await settle(tester);
    expect(
      tester.widget<NotificationToast>(find.byType(NotificationToast)).visible,
      isFalse,
    );
  });

  testWidgets('goes on to the profiles with the import running', (
    tester,
  ) async {
    await openImport(tester);
    importer.tell(const PartBegun(ImportPart.channels));
    await settle(tester);

    await tester.tap(find.text(text.importCreateProfiles));
    await settle(tester);

    // The first profile, made in the editor.
    expect(find.byType(ProfilesPage), findsOneWidget);
    expect(find.text(text.profileFirstTitle), findsOneWidget);
    expect(importer.runs, hasLength(1));
  });

  testWidgets('goes on with the import running, later, with a first '
      'profile', (tester) async {
    await openImport(tester);
    importer.tell(const PartBegun(ImportPart.channels));
    await settle(tester);

    await tester.tap(find.text(text.importLater));
    await settle(tester);

    // « Dernière étape », before the first sorting.
    expect(find.byType(LastStepPage), findsOneWidget);
    expect(importer.runs, hasLength(1));
    expect(profiles.kept.single.name, text.profileMain);
  });

  testWidgets('imports at launch what was never imported', (tester) async {
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      importer: importer,
      catalog: ImportedCatalog({}),
    );
    await tester.pumpAndSettle();

    // Home, while the catalog arrives in the background.
    expect(find.byType(HomePage), findsOneWidget);
    expect(importer.runs.single.$1, aSubscription);
    expect(importer.runs.single.$2, ImportPart.values.toSet());
  });

  testWidgets('has « Créer les profils » selected first', (tester) async {
    await openImport(tester);

    expect(
      Focus.of(tester.element(find.text(text.importCreateProfiles))).hasFocus,
      isTrue,
    );
  });
}

/// Lets the screens move; the line being imported sweeps, so nothing
/// settles while it runs.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(ScreenOneMotion.menuSlide);
  await tester.pump(ScreenOneMotion.menuSlide);
}

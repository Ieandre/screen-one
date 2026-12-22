import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_sorting/ui/countries_page.dart';
import 'package:screen_one/first_sorting/ui/last_step_page.dart';
import 'package:screen_one/first_sorting/ui/sorted_page.dart';
import 'package:screen_one/home/ui/home_page.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/subscriptions/data/catalog_importer.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/importing.dart';
import '../support/kept.dart';
import '../support/sorting.dart';

void main() {
  // The language of the tests: English.
  final text = lookupAppLocalizations(const Locale('en'));
  late FakeImporter importer;
  setUp(() => importer = FakeImporter());

  SortedSource aList() => SortedSource(
    figures: sortedFigures,
    genreCounts: const {ChannelGenre.general: 24},
    countryCounts: const {'FR': 24, 'BE': 5},
    sortedChannels: tntWithout19(),
  );

  Future<ProviderContainer> openImporting(
    WidgetTester tester,
    String path, {
    SortedSource? channels,
    List<Subscription>? kept,
  }) async {
    final list = channels ?? SortedSource();
    await openApp(
      tester,
      MemoryVault(kept ?? [aSubscription]),
      importer: importer,
      catalog: ImportedCatalog({}),
      overrides: [
        ...sorted(list).skip(1),
        // Read again after each import, as the app does.
        channelRepositoryProvider.overrideWith((ref) {
          ref.watch(catalogRevisionProvider);
          return list;
        }),
        myChannelsRepositoryProvider.overrideWith((ref) => MemoryMyChannels()),
      ],
    );
    await settle(tester);
    final context = tester.element(find.byType(HomePage));
    final container = ProviderScope.containerOf(context);
    GoRouter.of(context).go(path);
    await settle(tester);
    return container;
  }

  testWidgets('the first sorting waits for the channels', (tester) async {
    final channels = LateChannels();
    await openImporting(tester, lastStepPath, channels: channels);
    importer.tell(const PartBegun(ImportPart.channels));
    await settle(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(find.byType(LastStepPage), findsOneWidget);
    expect(find.byType(SortedPage), findsNothing);
    expect(find.text(text.lastStepWaiting), findsOneWidget);
    expect(
      tester.widget<NotificationToast>(find.byType(NotificationToast)).visible,
      isTrue,
    );
    expect(tester.widget<NotReady>(find.byType(NotReady)).ready, isFalse);

    // There: the same button goes on, the movies still arriving.
    channels.arrived = sortedFigures;
    importer
      ..tell(const PartReady(ImportPart.channels, 24))
      ..tell(const PartBegun(ImportPart.movies));
    await settle(tester);
    expect(find.text(text.lastStepLead), findsOneWidget);
    expect(find.text(text.importFollowMovies), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(find.byType(SortedPage), findsOneWidget);
    await tester.pump(ScreenOneMotion.notification);
  });

  testWidgets('without channels, the first sorting is left out', (
    tester,
  ) async {
    await openImporting(tester, lastStepPath);
    importer.tell(const PartReady(ImportPart.channels, 0));
    await settle(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);

    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('what the sorting did is not shown before it is done', (
    tester,
  ) async {
    await openImporting(tester, sortedPath);

    expect(find.byType(LastStepPage), findsOneWidget);
    expect(find.byType(SortedPage), findsNothing);
  });

  testWidgets('the countries are not chosen before the channels are there', (
    tester,
  ) async {
    await openImporting(tester, countriesPath);

    expect(find.byType(CountriesPage), findsNothing);
  });

  testWidgets('the end of the import keeps the countries being ticked', (
    tester,
  ) async {
    final container = await openImporting(
      tester,
      countriesPath,
      channels: aList(),
    );
    bool belgium() => tester
        .widgetList<CountryCard>(find.byType(CountryCard))
        .singleWhere((card) => card.name == 'Belgium')
        .checked;
    tester
        .widgetList<CountryCard>(find.byType(CountryCard))
        .singleWhere((card) => card.name == 'Belgium')
        .onPressed();
    await settle(tester);
    expect(belgium(), isTrue);

    container.read(catalogRevisionProvider.notifier).changed();
    await settle(tester);
    expect(belgium(), isTrue);
  });

  testWidgets('the end of the import keeps « Mes chaînes » being set', (
    tester,
  ) async {
    final container = await openImporting(
      tester,
      myChannelsPath,
      channels: aList(),
    );
    ChannelTile tf1() => tester
        .widgetList<ChannelTile>(find.byType(ChannelTile))
        .firstWhere((tile) => tile.name == 'TF1');
    tf1().onPressed();
    await settle(tester);
    expect(tf1().state, ChannelTileState.removed);

    container.read(catalogRevisionProvider.notifier).changed();
    await settle(tester);
    expect(tf1().state, ChannelTileState.removed);
  });

  testWidgets('offers to try again when the channels did not arrive', (
    tester,
  ) async {
    await openImporting(tester, lastStepPath);
    importer.tell(
      const PartFailed(ImportPart.channels, SourceFailure.serverUnreachable()),
    );
    await importer.stop(const ImportStopped('x', ''));
    await settle(tester);

    expect(find.text(text.lastStepFailedTitle), findsOneWidget);
    expect(find.text(text.importLater), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);

    expect(importer.runs, hasLength(2));
    expect(importer.runs.last.$2, ImportPart.values.toSet());
    expect(find.text(text.lastStepWaiting), findsOneWidget);
  });

  testWidgets('the home says that the catalog arrives, or did not', (
    tester,
  ) async {
    await openImporting(tester, MenuPage.films.path);
    expect(find.text(text.catalogComingTitle), findsOneWidget);

    importer.tell(
      const PartFailed(ImportPart.movies, SourceFailure.serverUnreachable()),
    );
    await settle(tester);
    expect(find.text(text.catalogComingTitle), findsNothing);
    expect(find.text(text.catalogFailedTitle), findsOneWidget);
  });

  testWidgets('the guide says that the channels arrive, or did not', (
    tester,
  ) async {
    final channels = LateChannels();
    await openImporting(tester, MenuPage.live.path, channels: channels);
    expect(find.text(text.guideEmptyComing), findsOneWidget);

    importer.tell(
      const PartFailed(ImportPart.channels, SourceFailure.serverUnreachable()),
    );
    await settle(tester);
    expect(find.text(text.guideEmptyComing), findsNothing);
    expect(find.text(text.guideEmptyFailed), findsOneWidget);
  });

  testWidgets('the guide opened before its programmes says they arrive', (
    tester,
  ) async {
    await openImporting(tester, importPath, channels: aList());
    importer.tell(const PartReady(ImportPart.channels, 24));
    await settle(tester);
    GoRouter.of(tester.element(find.byType(ImportLayout)))
        .go(MenuPage.live.path);
    await settle(tester);

    expect(find.text(text.guideComing), findsOneWidget);
    await tester.pump(ScreenOneMotion.notification);
  });

  testWidgets('the profiles are made while the import is followed', (
    tester,
  ) async {
    await openImporting(tester, profilesPath);
    // Nothing told yet: the channels come first.
    expect(find.text(text.importFollowList), findsOneWidget);

    importer
      ..tell(const PartReady(ImportPart.channels, 24))
      ..tell(const PartReady(ImportPart.movies, 1))
      ..tell(const PartBegun(ImportPart.series));
    await settle(tester);
    expect(find.text(text.importFollowSeries), findsOneWidget);

    importer
      ..tell(const PartReady(ImportPart.series, 1))
      ..tell(const PartReady(ImportPart.guide, 1));
    await importer.end();
    await settle(tester);
    expect(find.text(text.importFollowDone), findsOneWidget);
  });

  testWidgets('a subscription added later goes straight to the sorting', (
    tester,
  ) async {
    await openImporting(tester, importPath, kept: [aSubscription, _second]);

    expect(find.text(text.importCreateProfiles), findsNothing);
    expect(find.text(text.importLater), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(find.byType(LastStepPage), findsOneWidget);
  });

  testWidgets('the import asks again for what did not come', (tester) async {
    await openImporting(tester, importPath);
    importer
      ..tell(const PartReady(ImportPart.channels, 24))
      ..tell(
        const PartFailed(ImportPart.movies, SourceFailure.serverUnreachable()),
      )
      ..tell(const PartReady(ImportPart.series, 1));
    await settle(tester);
    // The guide still arrives: nothing to ask again yet.
    expect(find.text(text.importTitle), findsOneWidget);
    expect(find.text(text.checkRetry), findsNothing);

    importer.tell(const PartReady(ImportPart.guide, 1));
    await importer.end();
    await settle(tester);
    expect(find.text(text.importPartialTitle), findsOneWidget);

    // The import is over: Back no longer says that it goes on.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.text(text.importContinues), findsNothing);
    expect(find.text(text.importStay), findsOneWidget);
    await tester.pump(ScreenOneMotion.notification);

    await tester.tap(find.text(text.checkRetry));
    await settle(tester);
    expect(importer.runs.last.$2, {ImportPart.movies});
    expect(find.text(text.importTitle), findsOneWidget);
  });
}

/// Another subscription.
final Subscription _second = Subscription.xtream(
  (aSubscription as XtreamSubscription).source.copyWith(
    id: const SourceId('second'),
  ),
  modifiedAt: DateTime.utc(2026, 12, 10),
);

/// What a sorting found.
const SortingFigures sortedFigures = (
  entries: 30,
  categories: 1,
  separators: 0,
  junk: 0,
  typos: 0,
);

/// Channels not sorted yet, until they [arrived].
final class LateChannels extends SortedSource {
  /// Channels to come.
  new() : super(genreCounts: const {ChannelGenre.general: 24});

  /// What the sorting found, once it is done.
  SortingFigures? arrived;

  @override
  SortingFigures? get figures => arrived;
}

/// Lets the screens move, without waiting for the import to stand still.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

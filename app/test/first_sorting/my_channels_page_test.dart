import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_sorting/ui/countries_page.dart';
import 'package:screen_one/first_sorting/ui/my_channels_page.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/empty_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/kept.dart';
import '../support/sorting.dart';

/// « Mes chaînes », kept in memory.
final class MemoryMyChannels implements MyChannelsRepository {
  /// The numbers of each source, by its identifier.
  final Map<SourceId, Map<String, int>> kept = {};

  /// When each list was kept.
  final List<DateTime> times = [];

  @override
  Future<Map<String, int>?> numbers(SourceId source) async => kept[source];

  @override
  Future<void> keep(
    SourceId source,
    Map<String, int> numbers, {
    required DateTime at,
  }) async {
    kept[source] = {...numbers};
    times.add(at);
  }
}

void main() {
  // The language of the tests: English.
  final text = lookupAppLocalizations(const Locale('en'));
  final now = DateTime.utc(2026, 12, 10, 20, 30);
  late MemoryMyChannels mine;

  setUp(() => mine = MemoryMyChannels());

  /// A list with the TNT but Novo19, Canal+ and beIN SPORTS 1.
  SortedSource aList() => SortedSource(
    figures: (entries: 1, categories: 1, separators: 0, junk: 0, typos: 0),
    countryCounts: const {'FR': 26},
    sortedChannels: [
      ...tntWithout19(),
      frenchChannel('beIN SPORTS 1'),
      frenchChannel('Canal+'),
    ],
  );

  Future<void> openOn(WidgetTester tester, String path) async {
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      overrides: <Override>[
        ...sorted(aList()),
        myChannelsRepositoryProvider.overrideWith((ref) => mine),
        clockProvider.overrideWithValue(ManualClock(now)),
      ],
    );
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(EmptyPage))).go(path);
    await tester.pumpAndSettle();
  }

  MyChannelsLayout layout(WidgetTester tester) =>
      tester.widget<MyChannelsLayout>(find.byType(MyChannelsLayout));

  ChannelTile tile(WidgetTester tester, String name) =>
      tester.widget<ChannelTile>(
        find.byWidgetPredicate((w) => w is ChannelTile && w.name == name),
      );

  NotificationToast toast(WidgetTester tester) =>
      tester.widget<NotificationToast>(find.byType(NotificationToast));

  Future<void> press(WidgetTester tester, String name) async {
    await tester.tap(
      find.byWidgetPredicate((w) => w is ChannelTile && w.name == name),
    );
    await tester.pump();
  }

  testWidgets('comes after the countries', (tester) async {
    await openOn(tester, countriesPath);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.byType(CountriesPage), findsNothing);
    expect(find.byType(MyChannelsPage), findsOneWidget);
  });

  testWidgets('numbers the TNT, and suggests channels to add', (tester) async {
    await openOn(tester, myChannelsPath);

    expect(find.text(text.myChannelsTitle), findsOneWidget);
    expect(layout(tester).tntLabel, text.myChannelsTnt(24, 25));
    expect(layout(tester).tnt, hasLength(25));
    expect(tile(tester, 'TF1').number, '1');
    expect(tile(tester, 'TF1').state, ChannelTileState.numbered);
    expect(tile(tester, 'Novo19').state, ChannelTileState.missing);
    expect(tile(tester, 'Novo19').missingLabel, text.myChannelsMissing);
    // In the order of the suggestions, not of the list.
    expect(
      [for (final w in layout(tester).suggestions) (w as ChannelTile).name],
      ['Canal+', 'beIN SPORTS 1'],
    );
    expect(tile(tester, 'Canal+').number, '+');
    expect(tile(tester, 'Canal+').state, ChannelTileState.suggested);
    expect(layout(tester).summary, text.myChannelsCount(24, '24'));
  });

  testWidgets('takes a channel out, and says so', (tester) async {
    await openOn(tester, myChannelsPath);

    await press(tester, 'TF1');

    expect(tile(tester, 'TF1').state, ChannelTileState.removed);
    expect(toast(tester).message, text.myChannelsRemoved('TF1'));
    expect(layout(tester).summary, text.myChannelsCount(23, '23'));

    await press(tester, 'TF1');
    expect(tile(tester, 'TF1').state, ChannelTileState.numbered);
    expect(toast(tester).message, text.myChannelsRestored(1, 'TF1'));
    await tester.pumpAndSettle();
  });

  testWidgets('adds a channel from 26', (tester) async {
    await openOn(tester, myChannelsPath);

    await press(tester, 'beIN SPORTS 1');

    expect(tile(tester, 'beIN SPORTS 1').number, '26');
    expect(tile(tester, 'beIN SPORTS 1').state, ChannelTileState.numbered);
    expect(toast(tester).message, text.myChannelsAdded(26, 'beIN SPORTS 1'));
    expect(
      layout(tester).summary,
      text.myChannelsCountAdded(1, text.myChannelsCount(25, '25')),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('says a channel of the TNT is missing', (tester) async {
    await openOn(tester, myChannelsPath);

    await press(tester, 'Novo19');

    expect(toast(tester).message, text.myChannelsAbsent('Novo19', 19));
    expect(tile(tester, 'Novo19').state, ChannelTileState.missing);
    await tester.pumpAndSettle();
  });

  testWidgets('keeps « Mes chaînes » with « Terminer », selected first', (
    tester,
  ) async {
    await openOn(tester, myChannelsPath);
    await press(tester, 'Canal+');
    await press(tester, 'M6');

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    final kept = mine.kept[aSubscription.id]!;
    expect(kept, hasLength(24));
    expect(kept['FR/Canal+'], 26);
    expect(kept.containsKey('FR/M6'), isFalse);
    expect(kept['FR/TF1'], 1);
    expect(mine.times, [now]);
    expect(find.byType(EmptyPage), findsOneWidget);
  });

  testWidgets('goes back to the countries, « Mes chaînes » kept', (
    tester,
  ) async {
    await openOn(tester, myChannelsPath);
    await press(tester, 'Canal+');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.byType(CountriesPage), findsOneWidget);
    expect(mine.kept[aSubscription.id]!['FR/Canal+'], 26);
  });

  testWidgets('shows « Mes chaînes » as kept before', (tester) async {
    mine.kept[aSubscription.id] = {'FR/TF1': 1, 'FR/Canal+': 26};
    await openOn(tester, myChannelsPath);

    expect(tile(tester, 'TF1').state, ChannelTileState.numbered);
    expect(tile(tester, 'France 2').state, ChannelTileState.removed);
    expect(tile(tester, 'Canal+').number, '26');
  });
}

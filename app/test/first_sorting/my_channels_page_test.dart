import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_sorting/ui/countries_page.dart';
import 'package:screen_one/first_sorting/ui/good_show_page.dart';
import 'package:screen_one/first_sorting/ui/my_channels_page.dart';
import 'package:screen_one/home/ui/home_page.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/settings/state/device_region.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';

import '../support/kept.dart';
import '../support/settings.dart';
import '../support/sorting.dart';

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

  /// A channel of [country] named [name], general, with one version.
  SortedChannel channelOf(String country, String name, {int? number}) =>
      SortedChannel(
        name: name,
        country: country,
        genre: ChannelGenre.general,
        countryNumber: number,
        versions: const [
          ChannelVersion(streamId: 1, quality: ChannelQuality.hd),
        ],
      );

  /// Opens [path], on a device set to [region], with the channels of
  /// [list]: [aList] unless told.
  Future<void> openOn(
    WidgetTester tester,
    String path, {
    DeviceRegion region = frenchDevice,
    SortedSource? list,
  }) async {
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      region: region,
      // The account comes after, once: account_pages_test.dart.
      settings: MemorySettings({SettingKeys.accountOffered: 'true'}),
      overrides: <Override>[
        ...sorted(list ?? aList()),
        myChannelsRepositoryProvider.overrideWith((ref) => mine),
        clockProvider.overrideWithValue(ManualClock(now)),
      ],
    );
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomePage))).go(path);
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
    expect(layout(tester).numberedLabel, text.myChannelsTnt(24, 25));
    expect(layout(tester).numbered, hasLength(25));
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

  testWidgets('numbers the main channels of the country of the device', (
    tester,
  ) async {
    await openOn(
      tester,
      myChannelsPath,
      region: (language: 'en', country: 'GB'),
      list: SortedSource(
        figures: (entries: 1, categories: 1, separators: 0, junk: 0, typos: 0),
        countryCounts: const {'FR': 24, 'GB': 3},
        sortedChannels: [
          ...tntWithout19(),
          channelOf('GB', 'BBC One', number: 1),
          channelOf('GB', 'BBC Two', number: 2),
          channelOf('GB', 'Sky Atlantic'),
        ],
      ),
    );

    final british = countryNumbering('GB');
    expect(
      layout(tester).lead,
      text.myChannelsLeadCountry(british.last.number! + 1),
    );
    expect(
      layout(tester).numberedLabel,
      text.myChannelsNumbered(text.countryName('GB'), 2, british.length),
    );
    expect(tile(tester, 'BBC One').number, '1');
    expect(tile(tester, 'BBC One').state, ChannelTileState.numbered);
    expect(find.text('TF1'), findsNothing);
    expect(layout(tester).suggestionsLabel, text.myChannelsSuggestions);
    expect(
      [for (final w in layout(tester).suggestions) (w as ChannelTile).name],
      ['Sky Atlantic'],
    );
  });

  testWidgets('suggests general channels, without a numbering', (tester) async {
    await openOn(
      tester,
      myChannelsPath,
      region: (language: 'es', country: 'MX'),
      list: SortedSource(
        figures: (entries: 1, categories: 1, separators: 0, junk: 0, typos: 0),
        countryCounts: const {'MX': 2},
        sortedChannels: [
          channelOf('MX', 'Las Estrellas'),
          channelOf('MX', 'Canal 5'),
        ],
      ),
    );

    expect(layout(tester).lead, text.myChannelsLeadFree);
    expect(layout(tester).numbered, isEmpty);
    expect(layout(tester).suggestionsLabel, text.myChannelsGeneral);
    expect(layout(tester).summary, text.myChannelsCount(0, '0'));

    await press(tester, 'Las Estrellas');

    expect(tile(tester, 'Las Estrellas').number, '1');
    expect(toast(tester).message, text.myChannelsAdded(1, 'Las Estrellas'));
    await tester.pumpAndSettle();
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
    expect(find.byType(GoodShowPage), findsOneWidget);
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

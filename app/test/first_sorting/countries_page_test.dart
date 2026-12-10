import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_sorting/ui/countries_page.dart';
import 'package:screen_one/first_sorting/ui/my_channels_page.dart';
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
  final now = DateTime.utc(2026, 12, 10, 20, 30);
  late MemoryCountryChoices choices;

  setUp(() => choices = MemoryCountryChoices());

  /// A list with France, International, Belgium and 20 other countries.
  SortedSource aList() => SortedSource(
    figures: (entries: 1, categories: 1, separators: 0, junk: 0, typos: 0),
    countryCounts: {
      'FR': 919,
      'INT': 845,
      'BE': 244,
      'US': 6110,
      'SE': 1177,
      for (var index = 0; index < 18; index++) 'Z$index': 100 - index,
    },
  );

  Future<void> openCountries(
    WidgetTester tester, {
    List<Subscription>? kept,
  }) async {
    await openApp(
      tester,
      MemoryVault(kept ?? [aSubscription]),
      overrides: [
        ...sorted(aList(), countries: choices),
        clockProvider.overrideWithValue(ManualClock(now)),
      ],
    );
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(EmptyPage))).go(countriesPath);
    await tester.pumpAndSettle();
  }

  CountriesLayout layout(WidgetTester tester) =>
      tester.widget<CountriesLayout>(find.byType(CountriesLayout));

  List<(String, bool)> cards(WidgetTester tester) => [
    for (final card in tester.widgetList<CountryCard>(find.byType(CountryCard)))
      (card.name, card.checked),
  ];

  NotificationToast toast(WidgetTester tester) =>
      tester.widget<NotificationToast>(find.byType(NotificationToast));

  testWidgets('suggests countries, France and International ticked', (
    tester,
  ) async {
    await openCountries(tester);

    expect(find.text(text.countriesTitle), findsOneWidget);
    expect(cards(tester), [
      ('France', true),
      ('International', true),
      ('Belgium', false),
    ]);
    expect(
      tester.widget<CountryCard>(find.byType(CountryCard).first).channels,
      text.countryChannels(919, '919'),
    );
    expect(
      layout(tester).summary,
      text.countriesShown(
        'France, International',
        text.countryChannels(1764, '1,764'),
      ),
    );
  });

  testWidgets('lists the others, the biggest first, then the rest', (
    tester,
  ) async {
    await openCountries(tester);

    final chips = tester.widgetList<CountryChip>(find.byType(CountryChip));
    expect(chips, hasLength(18));
    expect(chips.first.name, 'United States');
    expect(chips.first.channels, '6,110');
    expect(chips.last.more, isTrue);
    expect(chips.last.name, text.countriesUnlisted(3, '3'));

    await tester.tap(find.text(text.countriesUnlisted(3, '3')));
    await tester.pump();
    expect(toast(tester).message, text.countriesUnlistedLater(3, '3'));
    await tester.pumpAndSettle();
  });

  testWidgets('ticks a country, and leaves it', (tester) async {
    await openCountries(tester);

    await tester.tap(find.text('Sweden'));
    await tester.tap(find.text('France'));
    await tester.pump();

    expect(cards(tester).first, ('France', false));
    expect(
      tester.widget<CountryChip>(find.byType(CountryChip).at(1)).checked,
      isTrue,
    );
    expect(
      layout(tester).summary,
      text.countriesShown(
        'International, Sweden',
        text.countryChannels(2022, '2,022'),
      ),
    );
  });

  testWidgets('keeps one country at least', (tester) async {
    await openCountries(tester);

    await tester.tap(find.text('France'));
    await tester.tap(find.text('International'));
    await tester.pump();

    expect(cards(tester)[1], ('International', true));
    expect(toast(tester).message, text.countriesAtLeastOne);
    expect(toast(tester).visible, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('keeps the choice, and goes on with « Continuer »', (
    tester,
  ) async {
    await openCountries(tester);
    await tester.tap(find.text('Belgium'));
    await tester.pump();

    // « Continuer » is selected first.
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(choices.kept[aSubscription.id], {'FR', 'INT', 'BE'});
    expect(choices.times, [now]);
    expect(find.byType(CountriesPage), findsNothing);
    expect(find.byType(MyChannelsPage), findsOneWidget);
  });

  testWidgets('ticks what was chosen before', (tester) async {
    choices.kept[aSubscription.id] = {'SE'};
    await openCountries(tester);

    expect(cards(tester), [
      ('France', false),
      ('International', false),
      ('Belgium', false),
    ]);
    expect(
      layout(tester).summary,
      text.countriesShown('Sweden', text.countryChannels(1177, '1,177')),
    );
  });

  testWidgets('goes back to what the sorting did, the choice kept', (
    tester,
  ) async {
    await openCountries(tester);
    await tester.tap(find.text('Belgium'));
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.byType(SortedPage), findsOneWidget);
    expect(choices.kept[aSubscription.id], {'FR', 'INT', 'BE'});
  });

  testWidgets('goes Home without an Xtream subscription', (tester) async {
    await openCountries(
      tester,
      kept: [
        Subscription.playlist(
          PlaylistSource(
            id: const SourceId('playlist'),
            playlists: [Uri.parse('http://tv.example.net/list.m3u')],
          ),
          modifiedAt: DateTime.utc(2026, 12, 9),
        ),
      ],
    );

    expect(find.byType(CountriesPage), findsNothing);
    expect(find.byType(EmptyPage), findsOneWidget);
  });
}

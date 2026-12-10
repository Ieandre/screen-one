import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  group('a suggested country', () {
    Widget card({required bool checked, VoidCallback? onPressed}) =>
        CountryCard(
          'France',
          code: 'FR',
          channels: '919 chaînes',
          checked: checked,
          autofocus: onPressed != null,
          onPressed: onPressed ?? () {},
        );

    testWidgets('shows its code, its name and its channels', (tester) async {
      await show(tester, card(checked: false));

      expect(find.text('FR'), findsOneWidget);
      expect(find.text('France'), findsOneWidget);
      expect(find.text('919 chaînes'), findsOneWidget);
      expect(tester.getSize(find.byType(CountryCard)), CountryCard.size);
    });

    testWidgets('is ticked when shown', (tester) async {
      await show(tester, card(checked: false));
      expect(find.byType(ScreenOneIcon), findsNothing);
      expect(textColor(tester, 'France')!.a, lessThan(0.7));

      await show(tester, card(checked: true));
      expect(find.byType(ScreenOneIcon), findsOneWidget);
      expect(textColor(tester, 'France'), ScreenOneColors.text);
    });

    testWidgets('is white when selected, and pressed with OK', (tester) async {
      var pressed = 0;
      await show(tester, card(checked: true, onPressed: () => pressed++));
      await tester.pumpAndSettle();

      expect(textColor(tester, 'France'), ScreenOneColors.onSelection);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(pressed, 1);
    });
  });

  group('another country', () {
    testWidgets('shows its name and its channels, ticked when shown', (
      tester,
    ) async {
      Widget chip({required bool checked}) => CountryChip(
        'Royaume-Uni',
        channels: '890',
        checked: checked,
        onPressed: () {},
      );

      await show(tester, chip(checked: false));
      expect(find.text('890'), findsOneWidget);
      expect(find.byType(ScreenOneIcon), findsNothing);
      expect(tester.getSize(find.byType(CountryChip)), CountryChip.size);

      await show(tester, chip(checked: true));
      expect(find.byType(ScreenOneIcon), findsOneWidget);
      expect(textColor(tester, 'Royaume-Uni'), ScreenOneColors.text);
    });

    testWidgets('can stand for the countries not listed', (tester) async {
      var pressed = 0;
      await show(
        tester,
        CountryChip.more(
          '90 autres pays et régions',
          onPressed: () => pressed++,
        ),
      );
      await tester.tap(find.byType(CountryChip));

      expect(pressed, 1);
      expect(find.byType(ScreenOneIcon), findsNothing);
      expect(
        tester.widget<CountryChip>(find.byType(CountryChip)).channels,
        isNull,
      );
    });
  });

  testWidgets('lays out the countries by rows of six', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1920, 1080));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      WidgetsApp(
        color: ScreenOneColors.background,
        builder: (context, _) => CountriesLayout(
          title: 'Quels pays regardez-vous ?',
          lead: 'Les autres restent accessibles.',
          suggestedLabel: 'Suggérés',
          suggested: const [
            SizedBox(key: Key('FR'), width: 316),
            SizedBox(key: Key('INT'), width: 316),
          ],
          othersLabel: 'Autres pays et régions',
          others: [
            for (var index = 0; index < 8; index++)
              SizedBox(key: Key('other $index')),
          ],
          actions: const SizedBox(key: Key('actions'), width: 200, height: 76),
          summary: 'Affichés : France',
          notification: const SizedBox(key: Key('notification')),
        ),
      ),
    );

    Offset at(String key) => tester.getTopLeft(find.byKey(Key(key)));
    expect(
      tester.getTopLeft(find.text('Quels pays regardez-vous ?')),
      const Offset(120, 176),
    );
    expect(tester.getTopLeft(find.text('Suggérés')), const Offset(120, 356));
    expect(at('FR'), const Offset(120, 396));
    expect(at('INT'), const Offset(120 + 316 + 25, 396));
    expect(
      tester.getTopLeft(find.text('Autres pays et régions')),
      const Offset(120, 590),
    );
    expect(at('other 0'), const Offset(120, 630));
    expect(at('other 5'), const Offset(120 + 5 * 283, 630));
    expect(at('other 6'), const Offset(120, 630 + 76));
    expect(at('actions'), const Offset(120, 940));
    expect(tester.getTopLeft(find.text('Affichés : France')).dx, 360);
    expect(at('notification').dy, 56);
  });

  testWidgets('says nothing of other countries without any', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1920, 1080));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      WidgetsApp(
        color: ScreenOneColors.background,
        builder: (context, _) => const CountriesLayout(
          title: 'Quels pays regardez-vous ?',
          lead: 'Les autres restent accessibles.',
          suggestedLabel: 'Suggérés',
          suggested: [],
          othersLabel: 'Autres pays et régions',
          others: [],
          actions: SizedBox(),
        ),
      ),
    );

    expect(find.text('Autres pays et régions'), findsNothing);
  });
}

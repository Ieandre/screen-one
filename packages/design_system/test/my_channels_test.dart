import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  group('a place of « Mes chaînes »', () {
    Widget tile(
      ChannelTileState state, {
      String number = '1',
      ImageProvider? logo,
      VoidCallback? onPressed,
    }) => ChannelTile(
      'TF1',
      number: number,
      state: state,
      logo: logo,
      missingLabel: 'absente',
      onPressed: onPressed ?? () {},
    );

    double opacity(WidgetTester tester) => tester
        .widget<AnimatedOpacity>(find.byType(AnimatedOpacity).first)
        .opacity;

    TextDecoration? numberDecoration(WidgetTester tester, String number) =>
        tester
            .renderObject<RenderParagraph>(find.text(number))
            .text
            .style
            ?.decoration;

    testWidgets('shows the number in champagne, and the name', (tester) async {
      await show(tester, tile(ChannelTileState.numbered));

      expect(tester.getSize(find.byType(ChannelTile)), ChannelTile.size);
      expect(textColor(tester, '1'), ScreenOneColors.champagne);
      expect(find.text('TF1'), findsOneWidget);
      expect(opacity(tester), 1);
      expect(numberDecoration(tester, '1'), isNull);
    });

    testWidgets('shows the logo, or the name when it fails', (tester) async {
      await show(
        tester,
        tile(
          ChannelTileState.numbered,
          logo: const TestPicture(width: 314, height: 114),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RawImage), findsOneWidget);
      expect(find.text('TF1'), findsNothing);

      await show(
        tester,
        tile(ChannelTileState.numbered, logo: const TestPicture(fails: true)),
      );
      await tester.pump();
      expect(tester.takeException(), isA<StateError>());
      expect(find.text('TF1'), findsOneWidget);
    });

    test('gives every logo the same area, within its place', () {
      Size rounded(Size size) =>
          Size(size.width.roundToDouble(), size.height.roundToDouble());

      // TF1, wide: as on the board.
      expect(rounded(ChannelTile.logoSize(314 / 114)), const Size(102, 37));
      // Very wide: as wide as the place allows.
      expect(rounded(ChannelTile.logoSize(380 / 50)), const Size(140, 18));
      // Square: as high as the place allows.
      expect(ChannelTile.logoSize(1), const Size(52, 52));
    });

    testWidgets('dims a channel taken out, its number struck out', (
      tester,
    ) async {
      await show(tester, tile(ChannelTileState.removed));
      await tester.pumpAndSettle();

      expect(opacity(tester), 0.3);
      expect(numberDecoration(tester, '1'), TextDecoration.lineThrough);
      expect(find.text('absente'), findsNothing);
    });

    testWidgets('says a channel of the TNT is missing', (tester) async {
      await show(tester, tile(ChannelTileState.missing, number: '19'));
      await tester.pumpAndSettle();

      expect(opacity(tester), 0.5);
      expect(find.text('absente'), findsOneWidget);
      expect(numberDecoration(tester, '19'), TextDecoration.lineThrough);
      // Its place is drawn in dashes.
      expect(
        find.descendant(
          of: find.byType(ChannelTile),
          matching: find.byType(CustomPaint),
        ),
        findsWidgets,
      );
    });

    testWidgets('offers to add a channel suggested', (tester) async {
      await show(tester, tile(ChannelTileState.suggested, number: '+'));

      expect(textColor(tester, '+')!.a, lessThan(0.6));
    });

    testWidgets('lights up when selected, and is pressed with OK', (
      tester,
    ) async {
      var pressed = 0;
      final node = FocusNode();
      addTearDown(node.dispose);
      await show(
        tester,
        ChannelTile(
          'TF1',
          number: '1',
          state: ChannelTileState.removed,
          focusNode: node,
          onPressed: () => pressed++,
        ),
      );
      node.requestFocus();
      await tester.pumpAndSettle();

      expect(opacity(tester), 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(pressed, 1);
    });
  });

  testWidgets('lays out the TNT by rows of nine, the suggestions under it', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1920, 1080));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      WidgetsApp(
        color: ScreenOneColors.background,
        builder: (context, _) => MyChannelsLayout(
          title: 'Mes chaînes',
          lead: 'La TNT garde ses numéros.',
          numberedLabel: 'TNT · 24 sur 25',
          numbered: [
            for (var index = 0; index < 25; index++)
              SizedBox(key: Key('tnt $index')),
          ],
          suggestionsLabel: 'Les plus regardées',
          suggestions: const [
            SizedBox(key: Key('suggested 0')),
            SizedBox(key: Key('suggested 1')),
          ],
          actions: const SizedBox(key: Key('actions'), width: 200, height: 76),
          summary: 'Mes chaînes : 24 chaînes',
          notification: const SizedBox(key: Key('notification')),
        ),
      ),
    );

    Offset at(String key) => tester.getTopLeft(find.byKey(Key(key)));
    expect(tester.getTopLeft(find.text('Mes chaînes')), const Offset(120, 168));
    expect(tester.getTopLeft(find.text('La TNT garde ses numéros.')).dy, 268);
    expect(tester.getTopLeft(find.text('TNT · 24 sur 25')).dy, 346);
    expect(at('tnt 0'), const Offset(120, 384));
    expect(at('tnt 8'), const Offset(120 + 8 * 189, 384));
    expect(at('tnt 9'), const Offset(120, 384 + 106));
    expect(at('tnt 24'), const Offset(120 + 6 * 189, 384 + 2 * 106));
    expect(tester.getTopLeft(find.text('Les plus regardées')).dy, 720);
    expect(at('suggested 1'), const Offset(120 + 189, 758));
    expect(at('actions'), const Offset(120, 940));
    expect(tester.getTopLeft(find.text('Mes chaînes : 24 chaînes')).dx, 360);
    expect(at('notification').dy, 56);
  });

  testWidgets('puts the suggestions in place of numbered channels, if none', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1920, 1080));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      WidgetsApp(
        color: ScreenOneColors.background,
        builder: (context, _) => const MyChannelsLayout(
          title: 'Mes chaînes',
          lead: 'Ajoutez les chaînes que vous regardez.',
          numberedLabel: 'Unseen',
          numbered: [],
          suggestionsLabel: 'Les chaînes généralistes',
          suggestions: [SizedBox(key: Key('suggested 0'))],
          actions: SizedBox(width: 200, height: 76),
        ),
      ),
    );

    expect(find.text('Unseen'), findsNothing);
    expect(tester.getTopLeft(find.text('Les chaînes généralistes')).dy, 346);
    expect(
      tester.getTopLeft(find.byKey(const Key('suggested 0'))),
      const Offset(120, 384),
    );
  });
}

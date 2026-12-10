import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  testWidgets('sets the figures side by side, the first wider', (tester) async {
    await show(
      tester,
      const FigureRow([
        (value: '23 823', label: 'chaînes'),
        (value: '13', label: 'genres'),
        (value: '112', label: 'pays et régions'),
      ]),
    );

    // A rule of 1 pixel, then 28 pixels, before the second figure.
    expect(
      tester.getTopLeft(find.text('13')).dx,
      tester.getTopLeft(find.text('23 823')).dx + 300 + 1 + 28,
    );
    expect(
      tester.getTopLeft(find.text('genres')).dy,
      greaterThan(tester.getBottomLeft(find.text('13')).dy),
    );
  });

  group('a line of the ledger', () {
    testWidgets('says a number and what it counts', (tester) async {
      await show(
        tester,
        const SizedBox(
          width: 800,
          child: Ledger([LedgerLine('806', 'séparateurs retirés')]),
        ),
      );

      expect(tester.getSize(find.byType(LedgerLine)).height, 56);
      // Numbers are set flush right, in their column.
      expect(
        tester.getTopRight(find.text('806')).dx,
        tester.getTopLeft(find.byType(LedgerLine)).dx + 92,
      );
    });

    testWidgets('fades in once shown', (tester) async {
      Future<void> showLine({required bool shown}) => show(
        tester,
        SizedBox(width: 800, child: LedgerLine('806', 'a', shown: shown)),
      );
      double opacity() =>
          tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;

      await showLine(shown: false);
      expect(opacity(), 0);
      await showLine(shown: true);
      await tester.pumpAndSettle();
      expect(opacity(), 1);
    });
  });

  group('a tab of the examples', () {
    testWidgets('shows its example when pressed', (tester) async {
      var pressed = 0;
      final node = FocusNode();
      addTearDown(node.dispose);
      await show(
        tester,
        ExampleTab(
          'Versions',
          shown: false,
          focusNode: node,
          onPressed: () => pressed++,
        ),
      );
      node.requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.tap(find.text('Versions'));

      expect(pressed, 2);
      expect(textColor(tester, 'Versions'), ScreenOneColors.onSelection);
    });

    testWidgets('is underlined, and bright, when its example is shown', (
      tester,
    ) async {
      double underline() => tester
          .widget<Opacity>(
            find.descendant(
              of: find.byType(ExampleTab),
              matching: find.byType(Opacity),
            ),
          )
          .opacity;

      await show(tester, ExampleTab('Matchs', shown: true, onPressed: () {}));
      expect(underline(), 1);
      expect(textColor(tester, 'Matchs'), ScreenOneColors.text);

      await show(tester, ExampleTab('Matchs', shown: false, onPressed: () {}));
      expect(underline(), 0);
      expect(textColor(tester, 'Matchs')!.a, lessThan(0.6));
    });
  });

  testWidgets('strikes out an entry left out, and says so', (tester) async {
    await show(
      tester,
      const SizedBox(
        width: 800,
        child: Column(
          children: [
            RawEntryLine('EU | FRANCE GENERALE', 'FR| TF1 HD'),
            RawEntryLine(
              'EU | FRANCE GENERALE',
              '✦●✦| GENERAL |✦●✦',
              dropped: true,
              droppedLabel: 'retiré',
            ),
          ],
        ),
      ),
    );

    TextDecoration? decoration(String text) => tester
        .renderObject<RenderParagraph>(find.text(text))
        .text
        .style
        ?.decoration;
    expect(decoration('FR| TF1 HD'), isNull);
    expect(decoration('✦●✦| GENERAL |✦●✦'), TextDecoration.lineThrough);
    expect(find.text('retiré'), findsOneWidget);
    expect(tester.getSize(find.byType(RawEntryLine).first).height, 33);
  });

  group('a channel, once sorted', () {
    testWidgets('shows its logo, its place, and its number', (tester) async {
      await show(
        tester,
        const SizedBox(
          width: 800,
          child: CleanChannelLine(
            'TF1',
            path: 'Généralistes',
            logo: TestPicture(width: 314, height: 114),
            number: 'n° 1',
            versions: '4K  ·  FHD  ·  HD',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(RawImage), findsOneWidget);
      expect(find.text('n° 1'), findsOneWidget);
      expect(find.text('4K  ·  FHD  ·  HD'), findsOneWidget);
      expect(textColor(tester, 'n° 1'), ScreenOneColors.champagne);
      expect(tester.getSize(find.byType(CleanChannelLine)).height, 96);
    });

    testWidgets('shows its name in its card, without a logo', (tester) async {
      await show(
        tester,
        const SizedBox(
          width: 800,
          child: CleanChannelLine(
            'UEFA 01',
            path: 'Événements › UEFA',
            logo: TestPicture(fails: true),
            event: 'UEFA · Lens – Lille · 21:00',
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isA<StateError>());

      // In its card, and as its name.
      expect(find.text('UEFA 01'), findsNWidgets(2));
      expect(find.text('UEFA · Lens – Lille · 21:00'), findsOneWidget);

      await show(
        tester,
        const SizedBox(
          width: 800,
          child: CleanChannelLine('Canal+', path: 'Cinéma'),
        ),
      );
      expect(find.text('Canal+'), findsNWidgets(2));
    });
  });

  testWidgets('lays out the example shown under its tabs', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1920, 1080));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await show(
      tester,
      BeforeAfter(
        heading: 'Avant, après',
        tabs: [
          ExampleTab('Versions', shown: true, onPressed: () {}),
          ExampleTab('Secours', shown: false, onPressed: () {}),
        ],
        title: 'Une chaîne, six entrées',
        beforeLabel: 'Dans la liste du fournisseur',
        before: const [RawEntryLine('EU | FRANCE GENERALE', 'FR| TF1 HD')],
        afterLabel: 'Dans Screen One',
        after: const [CleanChannelLine('TF1', path: 'Généralistes')],
      ),
    );

    final panel = tester.getTopLeft(find.byType(BeforeAfter));
    Offset at(Finder finder) => tester.getTopLeft(finder) - panel;
    expect(at(find.text('Avant, après')), const Offset(16, 0));
    expect(at(find.byType(ExampleTab).first), const Offset(0, 52));
    expect(at(find.text('Une chaîne, six entrées')), const Offset(16, 132));
    expect(at(find.byType(RawEntryLine)), const Offset(16, 230));
    expect(at(find.byType(CleanChannelLine)), const Offset(16, 524));
    expect(tester.getSize(find.byType(BeforeAfter)).width, BeforeAfter.width);
  });

  testWidgets('lays out what the sorting did on the board', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1920, 1080));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      WidgetsApp(
        color: ScreenOneColors.background,
        builder: (context, _) => const SortedLayout(
          title: 'Votre liste est rangée',
          lead: 'Rien n’est supprimé.',
          figures: SizedBox(key: Key('figures')),
          ledger: SizedBox(key: Key('ledger')),
          beforeAfter: SizedBox(key: Key('panel')),
          actions: SizedBox(key: Key('actions')),
          notification: SizedBox(key: Key('notification')),
        ),
      ),
    );

    expect(
      tester.getTopLeft(find.text('Votre liste est rangée')),
      const Offset(120, 176),
    );
    expect(tester.getTopLeft(find.text('Rien n’est supprimé.')).dy, 278);
    expect(tester.getTopLeft(find.byKey(const Key('figures'))).dy, 400);
    expect(tester.getTopLeft(find.byKey(const Key('ledger'))).dy, 590);
    expect(
      tester.getTopLeft(find.byKey(const Key('panel'))),
      const Offset(984, 184),
    );
    expect(
      tester.getTopLeft(find.byKey(const Key('actions'))),
      const Offset(120, 940),
    );
    expect(tester.getTopLeft(find.byKey(const Key('notification'))).dy, 56);
  });

  testWidgets('lays out the last step low on the board', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1920, 1080));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      WidgetsApp(
        color: ScreenOneColors.background,
        builder: (context, _) => const LastStepLayout(
          title: 'Dernière étape',
          lead: 'Vos pays et vos chaînes.',
          actions: SizedBox(key: Key('actions')),
        ),
      ),
    );

    expect(
      tester.getTopLeft(find.text('Dernière étape')),
      const Offset(120, 560),
    );
    expect(tester.getTopLeft(find.text('Vos pays et vos chaînes.')).dy, 674);
    expect(tester.getTopLeft(find.byKey(const Key('actions'))).dy, 820);
  });
}

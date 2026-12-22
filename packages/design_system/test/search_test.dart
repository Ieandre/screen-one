import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

/// The search, on the whole screen of the board.
Future<void> _showScreen(WidgetTester tester, Widget child) async {
  tester.view
    ..physicalSize = const Size(1920, 1080)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // The caret blinks with full effects: it would never settle.
  await show(
    tester,
    SizedBox(width: 1920, height: 1080, child: child),
    level: EffectsLevel.light,
  );
}

/// A view as wide as the board.
void _wide(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1920, 1080)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  group('the keyboard', () {
    test('moves as the mock-up does', () {
      const left = TraversalDirection.left;
      const right = TraversalDirection.right;
      const up = TraversalDirection.up;
      const down = TraversalDirection.down;
      // Along a row, and out on the right of its last column.
      expect(SearchKeyboard.next(0, left), 0);
      expect(SearchKeyboard.next(0, right), 1);
      expect(SearchKeyboard.next(5, right), isNull);
      expect(SearchKeyboard.next(7, left), 6);
      // Up and down the rows, out at the top.
      expect(SearchKeyboard.next(2, up), isNull);
      expect(SearchKeyboard.next(8, up), 2);
      expect(SearchKeyboard.next(2, down), 8);
      // From the last row to Espace and Effacer, and back.
      expect(SearchKeyboard.next(31, down), SearchKeyboard.space);
      expect(SearchKeyboard.next(34, down), SearchKeyboard.erase);
      expect(SearchKeyboard.next(SearchKeyboard.space, up), 30);
      expect(SearchKeyboard.next(SearchKeyboard.erase, up), 33);
      expect(
        SearchKeyboard.next(SearchKeyboard.space, right),
        SearchKeyboard.erase,
      );
      expect(SearchKeyboard.next(SearchKeyboard.erase, right), isNull);
      expect(
        SearchKeyboard.next(SearchKeyboard.erase, left),
        SearchKeyboard.space,
      );
      expect(
        SearchKeyboard.next(SearchKeyboard.space, left),
        SearchKeyboard.space,
      );
      expect(
        SearchKeyboard.next(SearchKeyboard.space, down),
        SearchKeyboard.space,
      );
    });

    testWidgets('lays its keys out, and lights the one selected', (
      tester,
    ) async {
      final pressed = <int>[];
      await show(
        tester,
        SearchKeyboard(
          selected: 1,
          onPressed: pressed.add,
          spaceLabel: 'Espace',
          eraseLabel: 'Effacer',
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(SearchKeyboard)), SearchKeyboard.size);
      expect(find.text('A'), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
      expect(textColor(tester, 'B'), ScreenOneColors.onSelection);
      expect(textColor(tester, 'A'), ScreenOneColors.text);
      final origin = tester.getTopLeft(find.byType(SearchKeyboard));
      expect(
        tester.getTopLeft(find.byType(OnScreenKey).at(7)) - origin,
        const Offset(97, 86),
      );

      await tester.tap(find.text('A'));
      await tester.tap(find.text('Effacer'));
      await tester.tap(find.text('Espace'));
      expect(pressed, [0, SearchKeyboard.erase, SearchKeyboard.space]);
    });
  });

  testWidgets('the field shows what is typed, or what to type', (tester) async {
    await show(
      tester,
      const SizedBox(
        width: 1680,
        child: SearchQueryBar(query: '', placeholder: 'Film ou chaîne'),
      ),
    );
    expect(find.text('Film ou chaîne'), findsOneWidget);
    expect(tester.getSize(find.byType(SearchQueryBar)).height, 96);

    await show(
      tester,
      const SizedBox(
        width: 1680,
        child: SearchQueryBar(query: 'dune', placeholder: 'Film ou chaîne'),
      ),
      level: EffectsLevel.light,
    );
    expect(find.text('dune'), findsOneWidget);
    expect(find.text('Film ou chaîne'), findsNothing);
    // With light effects, the caret does not blink: nothing is left to do.
    await tester.pumpAndSettle();
  });

  testWidgets('a pill turns white when selected, and says what it is', (
    tester,
  ) async {
    var pressed = 0;
    await show(
      tester,
      SearchPill(
        'dune',
        recent: true,
        selected: false,
        onPressed: () => pressed++,
      ),
    );
    expect(textColor(tester, 'dune'), ScreenOneColors.text);
    expect(find.bySemanticsLabel('dune'), findsOneWidget);
    await tester.tap(find.text('dune'));
    expect(pressed, 1);

    await show(
      tester,
      const SearchPill('Brésil', selected: true, onPressed: null),
    );
    await tester.pumpAndSettle();
    expect(textColor(tester, 'Brésil'), ScreenOneColors.onSelection);
  });

  group('a person', () {
    test('has the initials of their first and last names', () {
      expect(SearchPersonCard.initialsOf('Denis Villeneuve'), 'DV');
      expect(SearchPersonCard.initialsOf('  zendaya '), 'Z');
      expect(SearchPersonCard.initialsOf('Jean-Luc de la Rue'), 'JR');
      expect(SearchPersonCard.initialsOf(' '), '');
    });

    testWidgets('shows their photo, or their initials', (tester) async {
      var pressed = 0;
      await show(
        tester,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SearchPersonCard(
              name: 'Maren Ostby',
              role: 'Actrice',
              photo: null,
              selected: true,
              onPressed: () => pressed++,
            ),
            const SearchPersonCard(
              name: 'Tor Lund',
              role: 'Réalisateur',
              photo: TestPicture(width: 120, height: 180),
              selected: false,
              onPressed: null,
            ),
            const SearchPersonCard(
              name: 'Sam Vik',
              role: 'Interprétation',
              photo: TestPicture(fails: true),
              selected: false,
              onPressed: null,
            ),
          ],
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isA<StateError>());
      await tester.pumpAndSettle();

      expect(find.text('MO'), findsOneWidget);
      expect(find.text('TL'), findsNothing);
      // A photo that cannot be loaded leaves the initials.
      expect(find.text('SV'), findsOneWidget);
      expect(find.text('Actrice'), findsOneWidget);
      expect(textColor(tester, 'Maren Ostby'), ScreenOneColors.text);
      expect(tester.getSize(find.byType(SearchPersonCard).first).width, 150);
      await tester.tap(find.text('Maren Ostby'));
      expect(pressed, 1);
    });

    testWidgets('shows in place of the keyboard', (tester) async {
      await _showScreen(
        tester,
        SearchLayout(
          background: const AmbientBackground(image: null, clearRight: true),
          logo: const SizedBox(),
          field: const SearchQueryBar(query: 'ost', placeholder: ''),
          keyboard: SearchKeyboard(
            selected: null,
            onPressed: (_) {},
            spaceLabel: 'Espace',
            eraseLabel: 'Effacer',
          ),
          person: const SearchPersonHeader(
            name: 'Maren Ostby',
            role: 'Actrice',
            photo: null,
          ),
          results: const SearchRows(rows: [], selected: 0, active: true),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Maren Ostby'), findsOneWidget);
      expect(find.text('MO'), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(SearchPersonHeader)),
        const Offset(120, 290),
      );
      // The keyboard is gone: it cannot be pressed.
      expect(find.byType(SearchKeyboard).hitTestable(), findsNothing);
    });
  });

  testWidgets('a channel shows its logo, or its name, and its number', (
    tester,
  ) async {
    _wide(tester);
    await show(
      tester,
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SearchChannelCard(
            name: 'Canal Mer',
            line: 'Canal Mer',
            detail: 'Le journal',
            number: 4,
            progress: 0.5,
            selected: true,
            onPressed: () {},
          ),
          const SearchChannelCard(
            name: 'Une chaîne au nom bien trop long',
            line: 'Le match',
            detail: '21:00',
            logo: TestPicture(width: 200, height: 100),
            selected: false,
            onPressed: null,
          ),
          const SearchChannelCard(
            name: 'Ciné Nord',
            line: 'La Nuit',
            detail: 'Ciné Nord · En direct',
            image: TestPicture(width: 300, height: 169),
            selected: false,
            onPressed: null,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('4'), findsOneWidget);
    expect(find.text('Canal Mer'), findsNWidgets(2));
    expect(find.text('Une chaîne au nom bien trop long'), findsNothing);
    expect(find.text('Ciné Nord'), findsNothing);
    expect(find.bySemanticsLabel('Le match, 21:00'), findsOneWidget);
  });

  group('the rows', () {
    Widget poster(BuildContext context, int index, bool selected) => Poster(
      title: 'Titre $index',
      image: const TestPicture(),
      selected: selected,
      onPressed: () {},
    );

    Widget pill(BuildContext context, int index, bool selected) =>
        SearchPill('Recherche $index', selected: selected, onPressed: () {});

    List<SearchRow> rows({int column = 0, int pills = 0}) => [
      SearchRow(
        title: 'Recherches récentes',
        kind: SearchRowKind.text,
        count: 10,
        column: pills,
        item: pill,
      ),
      SearchRow(
        title: 'Films',
        kind: SearchRowKind.poster,
        count: 12,
        column: column,
        item: poster,
      ),
      for (final title in ['Séries', 'Plus', 'Encore'])
        SearchRow(
          title: title,
          kind: SearchRowKind.poster,
          count: 3,
          item: poster,
        ),
    ];

    testWidgets('show from the top while the keyboard is in use', (
      tester,
    ) async {
      await _showScreen(
        tester,
        Stack(
          children: [
            Positioned(
              left: SearchMetrics.resultsLeft,
              right: 0,
              top: SearchMetrics.contentTop,
              bottom: 0,
              child: SearchRows(rows: rows(), selected: 1, active: false),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Recherches récentes'), findsOneWidget);
      expect(tester.getTopLeft(find.text('Recherches récentes')).dy, 290);
      expect(tester.getTopLeft(find.text('Films')).dy, 290 + 150);
      // Rows far below are not built.
      expect(find.text('Encore'), findsNothing);
    });

    testWidgets('bring the row selected to the top, and slide its cards', (
      tester,
    ) async {
      Future<void> showAt(int row, {int column = 0, int pills = 0}) =>
          _showScreen(
            tester,
            Stack(
              children: [
                Positioned(
                  left: SearchMetrics.resultsLeft,
                  right: 0,
                  top: SearchMetrics.contentTop,
                  bottom: 0,
                  child: SearchRows(
                    rows: rows(column: column, pills: pills),
                    selected: row,
                    active: true,
                  ),
                ),
              ],
            ),
          );

      await showAt(1, column: 5);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Films')).dy, 290);
      // The first cards slid out on the left: the fourth in view is the
      // sixth.
      expect(find.text('Titre 5'), findsOneWidget);
      expect(
        tester.getTopLeft(find.bySemanticsLabel('Titre 5')).dx,
        moreOrLessEquals(780 + 3 * 213, epsilon: 20),
      );
      // Cards far on the right are not built.
      expect(find.bySemanticsLabel('Titre 11'), findsNothing);

      await showAt(0, pills: 9);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Recherches récentes')).dy, 290);
      // The last pill came into view.
      final last = tester.getRect(find.text('Recherche 9'));
      expect(last.right, lessThanOrEqualTo(1920));
    });
  });

  testWidgets('the microphone takes the place of the magnifier', (
    tester,
  ) async {
    var pressed = 0;
    Widget bar({required bool voice}) => SearchQueryBar(
      query: '',
      placeholder: 'Film ou série',
      voice: voice
          ? SearchVoiceButton(
              label: 'Rechercher par la voix',
              selected: true,
              onPressed: () => pressed++,
            )
          : null,
    );
    Finder icon(IconShape shape) => find.byWidgetPredicate(
      (widget) => widget is ScreenOneIcon && widget.shape == shape,
    );

    await show(tester, bar(voice: false));
    expect(icon(ScreenOneIcons.search), findsOneWidget);
    expect(find.byType(SearchVoiceButton), findsNothing);

    await show(tester, bar(voice: true));
    expect(icon(ScreenOneIcons.search), findsNothing);
    expect(icon(ScreenOneIcons.microphone), findsOneWidget);
    // Its name is for screen readers only.
    expect(find.text('Rechercher par la voix'), findsNothing);
    expect(find.bySemanticsLabel('Rechercher par la voix'), findsOneWidget);
    expect(find.bySemanticsLabel('Film ou série'), findsOneWidget);
    await tester.tap(find.byType(SearchVoiceButton));
    expect(pressed, 1);
  });

  testWidgets('a halo grows with the voice while the device listens; still '
      'with light effects', (tester) async {
    final level = ValueNotifier<double>(0);
    addTearDown(level.dispose);
    Finder halo(Type grown) => find.descendant(
      of: find.byType(SearchVoiceButton),
      matching: find.byType(grown),
    );
    Widget button({required bool listening}) => SearchVoiceButton(
      label: 'Rechercher par la voix',
      selected: true,
      onPressed: () {},
      level: listening ? level : null,
    );
    double scale() =>
        tester.widget<AnimatedScale>(halo(AnimatedScale).first).scale;

    await show(tester, button(listening: false));
    final still = halo(DecoratedBox).evaluate().length;

    await show(tester, button(listening: true));
    expect(halo(DecoratedBox).evaluate().length, still + 1);
    final silence = scale();
    level.value = 1;
    await tester.pump();
    expect(scale(), greaterThan(silence));
    await tester.pumpAndSettle();

    await show(tester, button(listening: true), level: EffectsLevel.light);
    await tester.pumpAndSettle();
    expect(halo(DecoratedBox).evaluate().length, still + 1);
    level.value = 0;
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the screen says when nothing answers', (tester) async {
    await _showScreen(
      tester,
      SearchLayout(
        background: const AmbientBackground(image: null, clearRight: true),
        logo: const SizedBox(),
        field: const SearchQueryBar(query: 'zzz', placeholder: ''),
        keyboard: SearchKeyboard(
          selected: 0,
          onPressed: (_) {},
          spaceLabel: 'Espace',
          eraseLabel: 'Effacer',
        ),
        results: const SearchRows(rows: [], selected: 0, active: false),
        empty: Text(
          'Aucun résultat pour « zzz ».',
          style: ScreenOneSearchText.noResult,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Aucun résultat pour « zzz ».')),
      const Offset(780, 290),
    );
    expect(
      tester.getTopLeft(find.byType(SearchQueryBar)),
      const Offset(120, 128),
    );
    expect(
      tester.getTopLeft(find.byType(SearchKeyboard)),
      const Offset(120, 290),
    );
  });
}

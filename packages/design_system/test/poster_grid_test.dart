import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  /// Shown on a screen of the size of the TV, as the app does.
  Future<void> onScreen(WidgetTester tester, Widget child) async {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WidgetsApp(
        color: ScreenOneColors.background,
        builder: (context, _) => child,
      ),
    );
  }

  /// A grid of the posters named [names], the one at [selected] selected.
  PosterGrid grid(
    List<String> names, {
    int? selected,
    VoidCallback? onTabPressed,
    ImageProvider? ambient,
  }) => PosterGrid(
    title: 'Action',
    tabs: [
      ChoiceTab(
        label: 'Populaires',
        current: true,
        selected: false,
        onPressed: onTabPressed,
      ),
    ],
    count: names.length,
    selected: selected,
    keyOf: (index) => names[index],
    poster: (context, index, selected) => Poster(
      title: names[index],
      image: const TestPicture(),
      selected: selected,
      inGrid: true,
      onPressed: () {},
    ),
    ambient: ambient,
  );

  List<String> numbered(int count) => [
    for (var index = 0; index < count; index++) 'Film $index',
  ];

  Offset placeOf(WidgetTester tester, String name) => tester.getTopLeft(
    find.ancestor(of: find.text(name), matching: find.byType(Poster)),
  );

  testWidgets('lays its posters eight to a line, under its title', (
    tester,
  ) async {
    await onScreen(tester, grid(numbered(10), selected: 0));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Action')),
      const Offset(ScreenOneSpace.screenMargin, PosterGridMetrics.titleTop),
    );
    expect(
      tester.getTopRight(find.byType(ChoiceTab)).dx,
      1920 - ScreenOneSpace.screenMargin,
    );
    expect(
      placeOf(tester, 'Film 1'),
      const Offset(
        ScreenOneSpace.screenMargin + PosterGridMetrics.columnStep,
        PosterGridMetrics.top,
      ),
    );
    expect(
      placeOf(tester, 'Film 9'),
      const Offset(
        ScreenOneSpace.screenMargin + PosterGridMetrics.columnStep,
        PosterGridMetrics.top + PosterGridMetrics.rowStep,
      ),
    );
    // The poster selected shows its title, in front of the others.
    final posters = tester.widgetList<Poster>(find.byType(Poster)).toList();
    expect(posters.last.title, 'Film 0');
    expect(posters.last.selected, isTrue);
  });

  testWidgets('scrolls to keep the line selected in view, with the one '
      'above, and builds only the lines around', (tester) async {
    final names = numbered(800);
    await onScreen(tester, grid(names, selected: 0));
    await tester.pumpAndSettle();
    // Three lines in view, two more below.
    expect(find.byType(Poster), findsNWidgets(5 * 8));

    await onScreen(tester, grid(names, selected: 8 * 40 + 3));
    await tester.pumpAndSettle();
    expect(
      placeOf(tester, 'Film ${8 * 40 + 3}').dy,
      PosterGridMetrics.top + PosterGridMetrics.rowStep,
    );
    expect(find.text('Film 0', skipOffstage: false), findsNothing);
    expect(find.byType(Poster), findsNWidgets(7 * 8));

    // Back to the top while the tabs are selected.
    await onScreen(tester, grid(names));
    await tester.pumpAndSettle();
    expect(placeOf(tester, 'Film 0').dy, PosterGridMetrics.top);
  });

  testWidgets('slides its posters to their new places when the order '
      'changes', (tester) async {
    await onScreen(tester, grid(['A', 'B', 'C']));
    await tester.pumpAndSettle();
    final first = placeOf(tester, 'A');

    await onScreen(tester, grid(['C', 'B', 'A']));
    await tester.pump(ScreenOneMotion.gridMove ~/ 2);
    final halfway = placeOf(tester, 'A');
    expect(halfway.dx, greaterThan(first.dx));
    await tester.pumpAndSettle();
    expect(
      placeOf(tester, 'A').dx,
      first.dx + 2 * PosterGridMetrics.columnStep,
    );
  });

  testWidgets('says why it is empty', (tester) async {
    await onScreen(
      tester,
      const PosterGrid(
        title: 'Ma liste',
        tabs: [],
        count: 0,
        selected: null,
        poster: _noPoster,
        keyOf: _noKey,
        empty: EmptyGrid(
          title: 'Ma liste est vide',
          text: 'Ajoutez un film ou une série avec + sur sa fiche.',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ma liste est vide'), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(EmptyGrid)).dy,
      PosterGridMetrics.emptyTop,
    );
  });

  testWidgets('a tap reaches a poster scrolled into view', (tester) async {
    final names = numbered(80);
    String? pressed;
    await onScreen(
      tester,
      PosterGrid(
        title: 'Action',
        tabs: const [],
        count: names.length,
        selected: 8 * 4,
        keyOf: (index) => names[index],
        poster: (context, index, selected) => Poster(
          title: names[index],
          image: const TestPicture(),
          selected: selected,
          onPressed: () => pressed = names[index],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.ancestor(of: find.text('Film 36'), matching: find.byType(Poster)),
    );
    expect(pressed, 'Film 36');
  });

  group('the color behind the grid', () {
    test('keeps the hue of the picture, dark', () {
      // As the mockup's: a blue gray stays a blue gray, a bright orange
      // turns to a deep brown.
      const mockup = Color(0xFF344951);
      final lighter = HSLColor.fromColor(mockup).withLightness(0.6).toColor();
      final blue = AmbientBackground.colorOf(lighter);
      for (final (value, expected) in [
        (blue.r, mockup.r),
        (blue.g, mockup.g),
        (blue.b, mockup.b),
      ]) {
        expect(value, closeTo(expected, 1.5 / 255));
      }
      final brown = HSLColor.fromColor(
        AmbientBackground.colorOf(const Color(0xFFFF6A00)),
      );
      expect(brown.lightness, closeTo(0.26, 0.01));
      expect(brown.saturation, closeTo(0.55, 0.01));
    });

    testWidgets('follows the poster selected once the remote stops', (
      tester,
    ) async {
      Color shown() => tester
          .widget<ColoredBox>(
            find
                .descendant(
                  of: find.byType(AmbientBackground),
                  matching: find.byType(ColoredBox),
                )
                .first,
          )
          .color;

      await onScreen(tester, const AmbientBackground(image: null));
      expect(shown(), ScreenOneColors.ambientRest);

      await onScreen(tester, const AmbientBackground(image: TestPicture()));
      await tester.pump(ScreenOneMotion.backdropWait ~/ 2);
      expect(shown(), ScreenOneColors.ambientRest);
      await tester.runAsync(() async {
        await tester.pump(ScreenOneMotion.backdropWait);
        // The tiny copy is decoded, then read.
        for (var tries = 0; tries < 20; tries++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await tester.pump();
        }
      });
      await tester.pumpAndSettle();
      expect(shown(), isNot(ScreenOneColors.ambientRest));
      expect(HSLColor.fromColor(shown()).lightness, closeTo(0.26, 0.01));
    });

    testWidgets('stays at rest without a picture', (tester) async {
      await onScreen(
        tester,
        const AmbientBackground(image: TestPicture(fails: true)),
      );
      await tester.runAsync(() async {
        await tester.pump(ScreenOneMotion.backdropWait);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ColoredBox>(
              find
                  .descendant(
                    of: find.byType(AmbientBackground),
                    matching: find.byType(ColoredBox),
                  )
                  .first,
            )
            .color,
        ScreenOneColors.ambientRest,
      );
    });
  });

  testWidgets('a tab and a poster can be selected by the screen', (
    tester,
  ) async {
    await show(
      tester,
      const Row(
        children: [
          ChoiceTab(
            label: 'Récents',
            current: false,
            selected: true,
            onPressed: _nothing,
          ),
          Poster(
            title: 'Dune',
            image: null,
            selected: true,
            inGrid: true,
            onPressed: _nothing,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(focused?.context, isNull);
    // Selected: the tab is white, the poster says its title.
    expect(textColor(tester, 'Récents'), ScreenOneColors.onSelection);
    expect(
      tester
          .widget<AnimatedOpacity>(
            find.ancestor(
              of: find.text('Dune'),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity,
      1,
    );
  });
}

Widget _noPoster(BuildContext context, int index, bool selected) =>
    const SizedBox.shrink();

Object _noKey(int index) => index;

void _nothing() {}

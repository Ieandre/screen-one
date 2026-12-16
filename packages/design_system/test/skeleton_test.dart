import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';
import 'package:screen_one_design_system/src/breathing.dart';

void main() {
  /// Shown on a screen of the size of the TV, as the app does, at the top
  /// left.
  Future<void> onScreen(
    WidgetTester tester,
    Widget child, {
    EffectsLevel level = EffectsLevel.full,
    bool lessMotion = false,
  }) {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      WidgetsApp(
        color: ScreenOneColors.background,
        builder: (context, _) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: lessMotion),
          child: Effects(
            level: level,
            child: Stack(children: [Positioned(left: 0, top: 0, child: child)]),
          ),
        ),
      ),
    );
  }

  /// How much the skeleton shows: 0 while it waits, 1 once it shows.
  double shownOf(WidgetTester tester) => tester
      .widget<AnimatedOpacity>(
        find.descendant(
          of: find.byType(Skeleton),
          matching: find.byType(AnimatedOpacity),
        ),
      )
      .opacity;

  const box = SkeletonBox(width: 120, height: 40);

  group('a skeleton', () {
    testWidgets('shows only once its wait is over, then breathes', (
      tester,
    ) async {
      await onScreen(tester, const Skeleton(child: box));

      expect(shownOf(tester), 0);
      expect(find.byType(Breathing), findsNothing);

      await tester.pump(
        ScreenOneMotion.skeletonWait - const Duration(milliseconds: 1),
      );
      expect(shownOf(tester), 0);

      await tester.pump(const Duration(milliseconds: 1));
      expect(shownOf(tester), 1);
      expect(find.byType(Breathing), findsOneWidget);
      expect(
        tester.widget<Breathing>(find.byType(Breathing)).faintest,
        SkeletonMetrics.faintest,
      );
    });

    testWidgets('rests, whole, after a few breaths', (tester) async {
      await onScreen(tester, const Skeleton(wait: Duration.zero, child: box));
      final breath = find.descendant(
        of: find.byType(Breathing),
        matching: find.byType(FadeTransition),
      );

      // The first frame starts the breath.
      await tester.pump();
      await tester.pump(ScreenOneMotion.skeletonBreathe ~/ 2);
      expect(
        tester.widget<FadeTransition>(breath).opacity.value,
        closeTo(SkeletonMetrics.faintest, 1e-6),
      );

      await tester.pump(
        ScreenOneMotion.skeletonBreathe * SkeletonMetrics.breaths,
      );
      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.widget<FadeTransition>(breath).opacity.value, 1);
    });

    testWidgets('shows at once when it waits for nothing', (tester) async {
      await onScreen(tester, const Skeleton(wait: Duration.zero, child: box));

      expect(shownOf(tester), 1);
    });

    testWidgets('stays still with light effects', (tester) async {
      await onScreen(
        tester,
        const Skeleton(child: box),
        level: EffectsLevel.light,
      );
      await tester.pump(ScreenOneMotion.skeletonWait);
      await tester.pumpAndSettle();

      expect(shownOf(tester), 1);
      expect(find.byType(Breathing), findsNothing);
    });

    testWidgets('stays still when the device asks for less motion', (
      tester,
    ) async {
      await onScreen(tester, const Skeleton(child: box), lessMotion: true);
      await tester.pump(ScreenOneMotion.skeletonWait);
      await tester.pumpAndSettle();

      expect(shownOf(tester), 1);
      expect(find.byType(Breathing), findsNothing);
    });

    testWidgets('gone before its wait is over, leaves nothing waiting', (
      tester,
    ) async {
      await onScreen(tester, const Skeleton(child: box));
      await onScreen(tester, const SizedBox.shrink());
      await tester.pump(ScreenOneMotion.skeletonWait);

      expect(find.byType(Skeleton), findsNothing);
    });

    testWidgets('says nothing to the screen reader', (tester) async {
      await onScreen(tester, const Skeleton(wait: Duration.zero, child: box));

      expect(
        find.descendant(
          of: find.byType(Skeleton),
          matching: find.byType(ExcludeSemantics),
        ),
        findsOneWidget,
      );
    });
  });

  group('the shapes of a skeleton', () {
    BoxDecoration decorationOf(WidgetTester tester, Finder box) =>
        tester
                .widget<DecoratedBox>(
                  find.descendant(of: box, matching: find.byType(DecoratedBox)),
                )
                .decoration
            as BoxDecoration;

    testWidgets('a box, as large as asked, in the color of skeletons', (
      tester,
    ) async {
      await onScreen(
        tester,
        const SkeletonBox(width: 300, height: 120, radius: 14),
      );

      expect(tester.getSize(find.byType(SkeletonBox)), const Size(300, 120));
      final decoration = decorationOf(tester, find.byType(SkeletonBox));
      expect(decoration.color, ScreenOneColors.skeleton);
      expect(decoration.borderRadius, BorderRadius.circular(14));
    });

    testWidgets('a disc, for a photo', (tester) async {
      await onScreen(tester, const SkeletonBox.round(diameter: 150));

      expect(tester.getSize(find.byType(SkeletonBox)), const Size(150, 150));
      expect(
        decorationOf(tester, find.byType(SkeletonBox)).borderRadius,
        BorderRadius.circular(75),
      );
    });

    testWidgets('a dimmed box, without a layer of its own', (tester) async {
      await onScreen(
        tester,
        const SkeletonBox(width: 100, height: 100, shown: 0.5),
      );

      expect(
        decorationOf(tester, find.byType(SkeletonBox)).color!.a,
        closeTo(ScreenOneColors.skeleton.a / 2, 1e-6),
      );
      expect(
        find.descendant(
          of: find.byType(SkeletonBox),
          matching: find.byType(Opacity),
        ),
        findsNothing,
      );
    });

    testWidgets('lines of text, as tall as the text, the last one shorter', (
      tester,
    ) async {
      const style = TextStyle(fontSize: 20, height: 1.5);
      await onScreen(
        tester,
        const SkeletonText(style: style, width: 300, lines: 3),
      );

      final size = tester.getSize(find.byType(SkeletonText));
      expect(size.width, 300);
      expect(size.height, closeTo(90, 1e-9));
      final bars = tester
          .widgetList<SkeletonBox>(find.byType(SkeletonBox))
          .toList();
      expect(
        [for (final bar in bars) bar.width],
        [300, 300, 300 * SkeletonMetrics.lastLine],
      );
      for (final bar in bars) {
        expect(bar.height, 20 * SkeletonMetrics.lineShare);
        expect(bar.radius, bar.height / 2);
      }
      // Each bar in the middle of its line.
      expect(
        tester.getTopLeft(find.byType(SkeletonBox).at(1)).dy,
        closeTo(30 + (30 - 20 * SkeletonMetrics.lineShare) / 2, 1e-9),
      );
    });

    testWidgets('a single line keeps its whole width', (tester) async {
      await onScreen(
        tester,
        const SkeletonText(
          style: TextStyle(fontSize: 30, height: 1.2),
          width: 200,
        ),
      );

      expect(tester.widget<SkeletonBox>(find.byType(SkeletonBox)).width, 200);
    });

    testWidgets('lines in the middle', (tester) async {
      await onScreen(
        tester,
        const SizedBox(
          width: 400,
          child: SkeletonText(
            style: TextStyle(fontSize: 20, height: 1.5),
            width: 100,
            lines: 2,
            alignment: CrossAxisAlignment.center,
          ),
        ),
      );

      expect(tester.getTopLeft(find.byType(SkeletonBox).first).dx, 150);
    });

    testWidgets('a row of items, past the edge of the screen', (tester) async {
      await onScreen(
        tester,
        const SkeletonRow(
          count: 5,
          step: 476,
          itemSize: Size(448, 252),
          item: SkeletonBox(width: 448, height: 252),
        ),
      );

      expect(tester.getSize(find.byType(SkeletonRow)).height, 252);
      final lefts = [
        for (var index = 0; index < 5; index++)
          tester.getTopLeft(find.byType(SkeletonBox).at(index)).dx,
      ];
      expect(lefts, [0, 476, 952, 1428, 1904]);
    });
  });

  group('a skeleton switch', () {
    testWidgets('shows the skeleton until what it stands for comes, then '
        'fades into it', (tester) async {
      const skeleton = Skeleton(wait: Duration.zero, child: box);
      await onScreen(tester, const SkeletonSwitch(skeleton: skeleton));

      expect(find.byType(Skeleton), findsOneWidget);

      await onScreen(
        tester,
        const SkeletonSwitch(skeleton: skeleton, child: Text('Arrivé')),
      );
      await tester.pump(ScreenOneMotion.fade ~/ 2);

      // Both, the one fading into the other.
      expect(find.byType(Skeleton), findsOneWidget);
      expect(find.text('Arrivé'), findsOneWidget);

      await tester.pump(ScreenOneMotion.fade);

      expect(find.byType(Skeleton), findsNothing);
      expect(find.text('Arrivé'), findsOneWidget);
    });

    testWidgets('shows at once what came before it', (tester) async {
      await onScreen(
        tester,
        const SkeletonSwitch(skeleton: box, child: Text('Déjà là')),
      );

      expect(find.byType(SkeletonBox), findsNothing);
      expect(
        tester
            .widget<FadeTransition>(
              find
                  .ancestor(
                    of: find.text('Déjà là'),
                    matching: find.byType(FadeTransition),
                  )
                  .first,
            )
            .opacity
            .value,
        1,
      );
    });

    testWidgets('once there, changes without fading', (tester) async {
      await onScreen(
        tester,
        const SkeletonSwitch(skeleton: box, child: Text('Saison 1')),
      );
      await onScreen(
        tester,
        const SkeletonSwitch(skeleton: box, child: Text('Saison 2')),
      );

      expect(find.text('Saison 1'), findsNothing);
      expect(find.text('Saison 2'), findsOneWidget);
    });
  });

  group('the skeletons of the page of a title', () {
    testWidgets('take the room of what they stand for', (tester) async {
      await onScreen(
        tester,
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SeasonTabs(labels: ['Saison 1'], current: 0),
            SeasonTabsSkeleton(),
            EpisodeRowSkeleton(),
            CastRowSkeleton(),
            SimilarRowSkeleton(),
          ],
        ),
      );

      expect(
        tester.getSize(find.byType(SeasonTabsSkeleton)).height,
        tester.getSize(find.byType(SeasonTabs)).height,
      );
      expect(
        tester.getSize(find.byType(EpisodeRowSkeleton)).height,
        EpisodeCard.height,
      );
      expect(
        tester.getSize(find.byType(CastRowSkeleton)).height,
        CastCard.height,
      );
      expect(
        tester.getSize(find.byType(SimilarRowSkeleton)),
        Size(
          3 * TitlePageMetrics.similarStep + TitlePageMetrics.similarCard.width,
          TitlePageMetrics.similarCard.height,
        ),
      );
    });

    testWidgets('the photos of the cast where the cards put them', (
      tester,
    ) async {
      await onScreen(
        tester,
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CastCard(name: 'Matt Damon', role: 'Ulysse'),
            CastRowSkeleton(),
          ],
        ),
      );

      final photo = tester.getRect(
        find.descendant(
          of: find.byType(CastCard),
          matching: find.byType(AnimatedContainer),
        ),
      );
      final disc = tester.getRect(find.byType(SkeletonBox).first);
      expect(disc.size, photo.size);
      expect(disc.center.dx, photo.center.dx);
      expect(disc.top - CastCard.height, photo.top);
    });

    group('the header', () {
      Widget header({String overview = '', bool waiting = false}) =>
          TitleHeader(
            title: 'L’Odyssée',
            overview: overview,
            overviewWaiting: waiting,
            buttons: [
              PrimaryButton(label: 'Lecture', selected: true, onPressed: () {}),
            ],
          );

      testWidgets('stands in for a summary on its way, at its place', (
        tester,
      ) async {
        await onScreen(tester, header(overview: 'Après la guerre de Troie.'));
        final size = tester.getSize(find.byType(TitleHeader));
        await onScreen(tester, header(waiting: true));

        expect(find.byType(SkeletonText), findsOneWidget);
        expect(tester.widget<SkeletonText>(find.byType(SkeletonText)).lines, 3);
        expect(tester.getSize(find.byType(TitleHeader)), size);
      });

      testWidgets('shows a summary had already', (tester) async {
        await onScreen(
          tester,
          header(overview: 'Après la guerre de Troie.', waiting: true),
        );

        expect(find.byType(SkeletonText), findsNothing);
        expect(find.text('Après la guerre de Troie.'), findsOneWidget);
      });

      testWidgets('shows no summary when none will come', (tester) async {
        await onScreen(tester, header());

        expect(find.byType(SkeletonText), findsNothing);
      });
    });
  });

  group('the skeletons of the showcase', () {
    testWidgets('the banner, as wide as the banner', (tester) async {
      await onScreen(tester, const ShowcaseHeroSkeleton());

      expect(
        tester.getSize(find.byType(ShowcaseHeroSkeleton)).width,
        ShowcaseMetrics.heroWidth,
      );
      expect(find.byType(SkeletonText), findsNWidgets(3));
    });

    testWidgets('the rows, their cards where the cards will be', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1920, 1080)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<void> showRows(Widget rows) => tester.pumpWidget(
        WidgetsApp(
          color: ScreenOneColors.background,
          builder: (context, _) =>
              Stack(children: [Positioned.fill(child: rows)]),
        ),
      );
      await showRows(
        ShowcaseRows(
          selected: 0,
          rows: [
            for (var row = 0; row < 2; row++)
              ShowcaseRow(
                title: 'Rangée $row',
                count: 4,
                card: (context, index, state) =>
                    const SizedBox.expand(key: ValueKey('carte')),
              ),
          ],
        ),
      );
      final cards = find.byKey(const ValueKey('carte'));
      final first = [
        for (var index = 0; index < cards.evaluate().length; index++)
          tester.getTopLeft(cards.at(index)),
      ].reduce((a, b) => a.dy < b.dy || (a.dy == b.dy && a.dx < b.dx) ? a : b);
      await showRows(const ShowcaseRowsSkeleton());
      final rows = find.byType(SkeletonRow);

      expect(rows, findsNWidgets(2));
      expect(tester.getTopLeft(rows.first), first);
      expect(
        tester.getTopLeft(rows.last).dy,
        first.dy + ShowcaseMetrics.rowStep,
      );
      // The next row dimmed, as its cards are.
      final dimmed = tester.widget<SkeletonBox>(
        find
            .descendant(of: rows.last, matching: find.byType(SkeletonBox))
            .first,
      );
      expect(dimmed.shown, ShowcaseMetrics.nextRowShown);
    });
  });

  group('a grid of posters on its way', () {
    PosterGrid grid({int count = 0, bool waiting = true}) => PosterGrid(
      title: 'Action',
      tabs: const [],
      count: count,
      selected: null,
      waiting: waiting,
      keyOf: (index) => index,
      poster: (context, index, selected) => Poster(
        title: 'Film $index',
        image: null,
        selected: selected,
        inGrid: true,
        onPressed: () {},
      ),
    );

    testWidgets('stands in for its first posters, where they will be', (
      tester,
    ) async {
      await onScreen(
        tester,
        SizedBox(width: 1920, height: 1080, child: grid(count: 1)),
      );
      final poster = tester.getTopLeft(find.byType(Poster));
      await onScreen(tester, const SizedBox.shrink());
      await onScreen(
        tester,
        SizedBox(width: 1920, height: 1080, child: grid()),
      );
      await tester.pump(ScreenOneMotion.skeletonWait);

      final boxes = find.byType(SkeletonBox);
      expect(boxes, findsNWidgets(3 * PosterGridMetrics.columns));
      expect(tester.getTopLeft(boxes.first), poster);
      expect(
        tester.getSize(boxes.first),
        const Size(Poster.width, Poster.height),
      );
    });

    testWidgets('shows none once its posters came, or when none will', (
      tester,
    ) async {
      await onScreen(
        tester,
        SizedBox(width: 1920, height: 1080, child: grid(count: 3)),
      );
      expect(find.byType(Skeleton), findsNothing);

      await onScreen(
        tester,
        SizedBox(width: 1920, height: 1080, child: grid(waiting: false)),
      );
      expect(find.byType(Skeleton), findsNothing);
    });
  });
}

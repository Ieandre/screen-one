import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  const logo = TestPicture(width: 314, height: 114);
  const still = TestPicture(width: 768, height: 432);

  /// Shown on a screen of the size of the TV, as the app does.
  Future<void> onScreen(
    WidgetTester tester,
    Widget child, {
    EffectsLevel level = EffectsLevel.full,
  }) {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      WidgetsApp(
        color: ScreenOneColors.background,
        builder: (context, _) => Effects(
          level: level,
          child: GlassBackdrop(
            background: const ColoredBox(color: ScreenOneColors.background),
            child: child,
          ),
        ),
      ),
    );
  }

  double opacityOf(WidgetTester tester, Finder child) => tester
      .widget<AnimatedOpacity>(
        find.ancestor(of: child, matching: find.byType(AnimatedOpacity)).first,
      )
      .opacity;

  group('the buttons of a title', () {
    testWidgets('show themselves selected without the focus', (tester) async {
      await show(
        tester,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PrimaryButton(label: 'Lecture', selected: false, onPressed: () {}),
            RoundButton(
              icon: ScreenOneIcons.layers,
              label: 'Version · 4K HDR · VF',
              selected: true,
              onPressed: () {},
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(textColor(tester, 'Lecture'), ScreenOneColors.onSelection);
      expect(opacityOf(tester, find.text('Version · 4K HDR · VF')), 1);
      expect(focused?.context?.widget, isNot(isA<Focus>()));
    });
  });

  group('the logo of a title', () {
    testWidgets('writes the name of the title without a logo', (tester) async {
      await onScreen(
        tester,
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TitleLogo(title: 'L’Odyssée', logo: null),
            TitleLogo.compact(title: 'Dune', logo: null),
          ],
        ),
      );

      expect(find.text('L’Odyssée'), findsOneWidget);
      expect(find.text('Dune'), findsOneWidget);
      expect(
        tester.getSize(find.byType(TitleLogo).first),
        TitlePageMetrics.logo,
      );
      expect(
        tester.getSize(find.byType(TitleLogo).last),
        TitlePageMetrics.compactLogo,
      );
    });

    testWidgets('shows the logo when there is one', (tester) async {
      await show(tester, const TitleLogo(title: 'Dune', logo: logo));
      await tester.pump();

      expect(find.byType(RawImage), findsOneWidget);
    });
  });

  group('the header of a title', () {
    testWidgets('shows its tagline, its details and its summary', (
      tester,
    ) async {
      await onScreen(
        tester,
        TitleHeader(
          title: 'L’Odyssée',
          tagline: 'Défiez les dieux.',
          info: const TitleInfoLine(
            info: '2026 · Aventure, Action · 2 h 52',
            certification: '12+',
            badges: ['4K', 'VF'],
          ),
          ratings: const [
            (brand: RatingBrand.imdb, name: 'IMDb', score: '8,3'),
            (brand: RatingBrand.tmdb, name: 'TMDB', score: '8,0'),
          ],
          overview: 'Ulysse entreprend un long voyage.',
          buttons: [PrimaryButton(label: 'Lecture', onPressed: () {})],
        ),
      );

      for (final text in [
        'Défiez les dieux.',
        '8,3',
        '8,0',
        '2026 · Aventure, Action · 2 h 52',
        '12+',
        '4K',
        'VF',
        'Ulysse entreprend un long voyage.',
        'Lecture',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('leaves out what is not known, the buttons in place', (
      tester,
    ) async {
      Future<Offset> buttonsWith({required String overview}) async {
        await onScreen(
          tester,
          TitleHeader(
            title: 'L’Odyssée',
            tagline: '',
            overview: overview,
            buttons: [PrimaryButton(label: 'Lecture', onPressed: () {})],
          ),
        );
        return tester.getTopLeft(find.text('Lecture'));
      }

      final known = await buttonsWith(overview: 'Ulysse rentre chez lui.');
      final unknown = await buttonsWith(overview: '');

      expect(find.byType(RatingsLine), findsNothing);
      expect(find.byType(VersionBadges), findsNothing);
      // The summary keeps its place: the buttons do not move when it comes.
      expect(unknown, known);
    });

    testWidgets('keeps the place of its ratings while they come', (
      tester,
    ) async {
      Future<double> buttonsTop({
        List<TitleRating> ratings = const [],
        bool waiting = false,
      }) async {
        await onScreen(
          tester,
          TitleHeader(
            title: 'L’Odyssée',
            ratings: ratings,
            ratingsWaiting: waiting,
            buttons: [PrimaryButton(label: 'Lecture', onPressed: () {})],
          ),
        );
        return tester.getTopLeft(find.text('Lecture')).dy;
      }

      final there = await buttonsTop(
        ratings: const [(brand: RatingBrand.imdb, name: 'IMDb', score: '8,3')],
      );
      expect(await buttonsTop(waiting: true), there);
      // None at all: no hole in the page.
      expect(await buttonsTop(), lessThan(there));
    });
  });

  group('a row of the page', () {
    testWidgets('builds only the items near its start', (tester) async {
      final built = <int>{};
      await onScreen(
        tester,
        TitleRow(
          count: 100,
          first: 40,
          step: 100,
          itemSize: const Size(90, 90),
          item: (context, index) {
            built.add(index);
            return Text('$index');
          },
        ),
      );

      expect(built, {for (var index = 38; index <= 46; index++) index});
    });

    testWidgets('slides to its start', (tester) async {
      Widget row(int first) => TitleRow(
        count: 10,
        first: first,
        step: 100,
        itemSize: const Size(90, 90),
        item: (context, index) => Text('$index'),
      );
      await onScreen(tester, row(0));
      final start = tester.getTopLeft(find.text('2')).dx;

      await onScreen(tester, row(2));
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(find.text('2')).dx, start - 200);
    });
  });

  group('a member of the cast', () {
    testWidgets('grows in a ring once selected', (tester) async {
      Future<void> card({required bool selected}) => show(
        tester,
        CastCard(
          name: 'Paul Durand',
          role: 'Marc',
          photo: const TestPicture(),
          selected: selected,
        ),
      );
      double scale() =>
          tester.widget<SmoothScale>(find.byType(SmoothScale)).scale;

      await card(selected: false);
      await tester.pumpAndSettle();
      expect(scale(), 1);
      expect(find.text('Marc'), findsOneWidget);

      await card(selected: true);
      await tester.pumpAndSettle();
      expect(scale(), greaterThan(1));
      expect(textColor(tester, 'Paul Durand'), ScreenOneColors.text);
    });

    testWidgets('stays dark without a photo', (tester) async {
      var presses = 0;
      await show(
        tester,
        CastCard(name: 'Léa Petit', onPressed: () => presses++),
      );

      expect(find.byType(Image), findsNothing);
      await tester.tap(find.text('Léa Petit'));
      expect(presses, 1);
    });
  });

  group('the tabs of the seasons', () {
    testWidgets('show a few seasons around the one shown', (tester) async {
      final pressed = <int>[];
      await onScreen(
        tester,
        SeasonTabs(
          labels: [for (var season = 1; season <= 12; season++) 'S$season'],
          current: 9,
          selected: true,
          info: '8 épisodes · 1 vu',
          onPressed: pressed.add,
        ),
      );

      expect(
        find.byType(SeasonTab),
        findsNWidgets(TitlePageMetrics.tabsInView),
      );
      expect(find.text('S1'), findsNothing);
      expect(find.text('S12'), findsOneWidget);
      expect(find.text('8 épisodes · 1 vu'), findsOneWidget);
      expect(textColor(tester, 'S10'), ScreenOneColors.onSelection);
      expect(textColor(tester, 'S9'), isNot(ScreenOneColors.text));

      await tester.tap(find.text('S11'));
      expect(pressed, [10]);
    });

    testWidgets('light the season shown', (tester) async {
      await show(
        tester,
        const SeasonTabs(labels: ['Saison 1', 'Saison 2'], current: 1),
      );
      await tester.pumpAndSettle();

      expect(textColor(tester, 'Saison 2'), ScreenOneColors.text);
      expect(textColor(tester, 'Saison 1'), isNot(ScreenOneColors.text));
    });
  });

  group('an episode', () {
    testWidgets('shows whether it was watched, and a play sign', (
      tester,
    ) async {
      Future<void> card({required bool selected}) => onScreen(
        tester,
        Center(
          child: EpisodeCard(
            label: 'Épisode 2 · Il reste 41 min',
            title: 'La Fête',
            image: still,
            overview: 'Une fête de quartier tourne mal.',
            progress: 0.1,
            watched: 'Vu',
            selected: selected,
          ),
        ),
      );
      final playSign = find.byWidgetPredicate(
        (widget) =>
            widget is ScreenOneIcon && widget.shape == ScreenOneIcons.play,
      );

      await card(selected: false);
      await tester.pumpAndSettle();
      expect(find.text('Vu'), findsOneWidget);
      expect(opacityOf(tester, playSign), 0);
      expect(
        textColor(tester, 'Épisode 2 · Il reste 41 min'),
        ScreenOneColors.textHint,
      );

      await card(selected: true);
      await tester.pumpAndSettle();
      expect(opacityOf(tester, playSign), 1);
      expect(
        textColor(tester, 'Épisode 2 · Il reste 41 min'),
        ScreenOneColors.champagne,
      );
    });

    testWidgets('has no chip when it was not watched', (tester) async {
      await onScreen(
        tester,
        const Center(
          child: EpisodeCard(
            label: 'Épisode 3',
            title: 'Le Départ',
            image: null,
          ),
        ),
      );

      expect(find.byType(WatchedChip), findsNothing);
      expect(tester.getSize(find.byType(EpisodeCard)).width, EpisodeCard.width);
      expect(
        tester.getSize(find.byType(EpisodeCard)).height,
        lessThanOrEqualTo(EpisodeCard.height),
      );
    });
  });

  group('the information of a title', () {
    testWidgets('shows each line in its column', (tester) async {
      await onScreen(
        tester,
        const Center(
          child: TitleSection(
            title: 'Informations',
            child: TitleInfoGrid([
              (label: 'Genres', value: 'Aventure, Drame'),
              (label: 'Réalisation', value: 'Jeanne Martin'),
            ]),
          ),
        ),
      );

      expect(find.text('Informations'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Réalisation')).dx -
            tester.getTopLeft(find.text('Genres')).dx,
        TitlePageMetrics.infoColumn + TitlePageMetrics.infoGridGap,
      );
    });
  });

  group('a panel of a title', () {
    testWidgets('shows its rows, the recommended and the chosen', (
      tester,
    ) async {
      var presses = 0;
      await onScreen(
        tester,
        Align(
          alignment: Alignment.centerRight,
          child: SizedBox(
            width: TitlePanel.width,
            child: TitlePanel(
              title: 'Versions',
              selected: 0,
              rows: [
                TitlePanelRow(
                  label: '4K HDR · VF',
                  sub: 'Audio : Français',
                  chip: 'Recommandée',
                  checked: true,
                  selected: true,
                  onPressed: () => presses++,
                ),
                const TitlePanelRow(
                  label: 'VOSTFR',
                  leading: PanelPoster(null),
                ),
                const TitlePanelLine(label: 'Vidéo', value: 'HEVC'),
                const TitlePanelLine(value: 'Rien de plus.'),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Recommandée'), findsOneWidget);
      expect(textColor(tester, '4K HDR · VF'), ScreenOneColors.onSelection);
      expect(textColor(tester, 'VOSTFR'), ScreenOneColors.text);
      final check = find.byWidgetPredicate(
        (widget) =>
            widget is ScreenOneIcon && widget.shape == ScreenOneIcons.check,
      );
      expect(check, findsOneWidget);
      expect(find.byType(PanelPoster), findsOneWidget);
      expect(find.text('Vidéo'), findsOneWidget);
      expect(find.text('Rien de plus.'), findsOneWidget);
      await tester.tap(find.text('4K HDR · VF'));
      expect(presses, 1);
    });

    testWidgets('keeps the row selected in view', (tester) async {
      Widget panel(int selected) => Align(
        alignment: Alignment.centerRight,
        child: SizedBox(
          width: TitlePanel.width,
          child: TitlePanel(
            title: 'Corriger la fiche',
            selected: selected,
            rows: [
              for (var row = 0; row < 30; row++)
                TitlePanelRow(label: 'Titre $row', selected: row == selected),
            ],
          ),
        ),
      );
      await onScreen(tester, panel(0));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Titre 25')).dy, greaterThan(1080));

      await onScreen(tester, panel(25));
      await tester.pumpAndSettle();

      final top = tester.getTopLeft(find.text('Titre 25')).dy;
      expect(top, inInclusiveRange(0, 1080));
    });
  });

  group('the page of a title', () {
    Widget page(TitlePageZone zone, {bool series = false}) => TitlePageLayout(
      zone: zone,
      series: series,
      backdrop: const ColoredBox(color: ScreenOneColors.background),
      compactLogo: const Text('petit logo'),
      header: const Text('en-tête'),
      seasons: series ? const Text('saisons') : null,
      episodes: series ? const Text('épisodes') : null,
      cast: const Text('distribution'),
      similar: series ? null : const Text('similaires'),
      info: const Text('informations'),
      notification: const Text('notification'),
      panel: const Text('panneau'),
    );

    testWidgets('shows its header at the top', (tester) async {
      await onScreen(tester, page(TitlePageZone.buttons));
      await tester.pumpAndSettle();

      expect(opacityOf(tester, find.text('en-tête')), 1);
      expect(opacityOf(tester, find.text('petit logo')), 0);
      expect(
        opacityOf(tester, find.text('distribution')),
        TitlePageMetrics.movieCastPeek,
      );
      expect(opacityOf(tester, find.text('informations')), 0);
      expect(find.text('panneau'), findsOneWidget);
      expect(find.text('notification'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('en-tête')),
        const Offset(TitlePageMetrics.left, TitlePageMetrics.headerTop),
      );
    });

    testWidgets('goes up as the selection goes down', (tester) async {
      await onScreen(tester, page(TitlePageZone.buttons));
      await tester.pumpAndSettle();
      await onScreen(tester, page(TitlePageZone.similar));
      await tester.pumpAndSettle();

      expect(opacityOf(tester, find.text('en-tête')), 0);
      expect(opacityOf(tester, find.text('petit logo')), 1);
      expect(opacityOf(tester, find.text('similaires')), 1);
      expect(opacityOf(tester, find.text('informations')), 1);
      expect(
        tester.getTopLeft(find.text('similaires')).dy,
        TitlePageMetrics.similarTop - TitlePageMetrics.similarShift,
      );
    });

    testWidgets('shows the episodes of a series, then its cast', (
      tester,
    ) async {
      await onScreen(tester, page(TitlePageZone.buttons, series: true));
      await tester.pumpAndSettle();
      expect(
        opacityOf(tester, find.text('saisons')),
        TitlePageMetrics.tabsPeek,
      );
      expect(
        opacityOf(tester, find.text('épisodes')),
        TitlePageMetrics.episodesPeek,
      );
      expect(opacityOf(tester, find.text('distribution')), 0);

      await onScreen(tester, page(TitlePageZone.episodes, series: true));
      await tester.pumpAndSettle();
      expect(opacityOf(tester, find.text('épisodes')), 1);
      expect(
        opacityOf(tester, find.text('distribution')),
        TitlePageMetrics.nearShown,
      );

      await onScreen(tester, page(TitlePageZone.cast, series: true));
      await tester.pumpAndSettle();
      expect(opacityOf(tester, find.text('distribution')), 1);
      expect(opacityOf(tester, find.text('informations')), 1);
      expect(opacityOf(tester, find.text('épisodes')), 0);
    });
  });
}

import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';
import 'package:screen_one_design_system/src/pictures.dart';

import 'helpers.dart';

void main() {
  const backdrop = TestPicture(width: 1280, height: 720);
  const other = TestPicture(width: 1280, height: 720, fails: true);

  /// Shown on a screen of the size of the TV, as the app does.
  Future<void> onScreen(
    WidgetTester tester,
    Widget child, {
    EffectsLevel level = EffectsLevel.full,
  }) async {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WidgetsApp(
        color: ScreenOneColors.background,
        builder: (context, _) => Effects(level: level, child: child),
      ),
    );
  }

  Transform zoom(WidgetTester tester) => tester.widget<Transform>(
    find.ancestor(of: find.byType(RawImage), matching: find.byType(Transform)),
  );

  group('the backdrop of a title', () {
    testWidgets('is plain without a picture, and still', (tester) async {
      await onScreen(tester, const TitleBackdrop(image: null));
      // Nothing to zoom: it settles, once faded in.
      await tester.pumpAndSettle();
      expect(find.byType(RawImage), findsNothing);
    });

    testWidgets('shows its picture under the veils, in one image', (
      tester,
    ) async {
      await onScreen(tester, const TitleBackdrop(image: backdrop));
      await tester.pump();
      await tester.pump(ScreenOneMotion.titleBackdrop);
      final image = tester.widget<RawImage>(find.byType(RawImage)).image!;
      // Decoded at most at its own size: not stretched to the screen.
      expect((image.width, image.height), (1280, 720));
      // Its veils are in it: the bottom left is dark.
      final pixels = (await tester.runAsync(image.toByteData))!;
      const bottomLeft = 719 * 1280 * 4;
      expect(pixels.getUint8(bottomLeft), lessThan(20));
    });

    testWidgets('zooms slowly, but not with light effects', (tester) async {
      await onScreen(tester, const TitleBackdrop(image: backdrop));
      await tester.pump();
      await tester.pump(ScreenOneMotion.titleBackdropZoom ~/ 2);
      expect(zoom(tester).transform.getMaxScaleOnAxis(), greaterThan(1.01));

      await onScreen(
        tester,
        const TitleBackdrop(image: backdrop),
        level: EffectsLevel.light,
      );
      await tester.pump(ScreenOneMotion.titleBackdropZoom ~/ 2);
      expect(zoom(tester).transform.getMaxScaleOnAxis(), 1);
    });

    testWidgets('fades to the next title, then lets the old one go', (
      tester,
    ) async {
      await onScreen(tester, const TitleBackdrop(image: backdrop));
      await tester.pump();
      await tester.pump(ScreenOneMotion.titleBackdrop);
      expect(find.byType(RawImage), findsOneWidget);

      // The next picture cannot be loaded: the background goes plain.
      await onScreen(tester, const TitleBackdrop(image: other));
      await tester.pump();
      expect(tester.takeException(), isStateError);
      await tester.pump(ScreenOneMotion.titleBackdrop ~/ 2);
      expect(find.byType(RawImage), findsOneWidget);
      await tester.pump(ScreenOneMotion.titleBackdrop);
      expect(find.byType(RawImage), findsNothing);
    });

    testWidgets('lays two pictures at most, when the titles go by quickly', (
      tester,
    ) async {
      const next = TestPicture(width: 1920, height: 1080);
      const last = TestPicture(width: 960, height: 540);
      await onScreen(tester, const TitleBackdrop(image: backdrop));
      await tester.pump();
      await tester.pump(ScreenOneMotion.titleBackdrop);
      await onScreen(tester, const TitleBackdrop(image: next));
      await tester.pump();
      await tester.pump(ScreenOneMotion.titleBackdrop ~/ 2);
      expect(find.byType(RawImage), findsNWidgets(2));

      // The last one comes while the next one fades in: what shows is drawn
      // in one picture, of the shape of the screen, under it.
      await onScreen(tester, const TitleBackdrop(image: last));
      await tester.pump();
      final shown = tester.widgetList<RawImage>(find.byType(RawImage));
      expect(shown, hasLength(2));
      expect(
        (shown.first.image!.width, shown.first.image!.height),
        (1920, 1080),
      );
      await tester.pump(ScreenOneMotion.titleBackdrop ~/ 2);
      await tester.pump(ScreenOneMotion.titleBackdrop);
      expect(find.byType(RawImage), findsOneWidget);
    });
  });

  group('the backdrop of a title, when its picture is late', () {
    testWidgets('keeps the last one a moment, then goes plain until it '
        'comes', (tester) async {
      await onScreen(tester, const TitleBackdrop(image: backdrop));
      await tester.pump();
      await tester.pump(ScreenOneMotion.titleBackdrop);
      final late = _LatePicture();

      await onScreen(tester, TitleBackdrop(image: late));
      await tester.pump(ScreenOneMotion.backdropWait ~/ 2);
      // Quick enough, it would take the place of the last one at once.
      expect(find.byType(RawImage), findsOneWidget);
      // Too late: the last one would lie under the text of another title.
      await tester.pump(ScreenOneMotion.backdropWait);
      await tester.pump(ScreenOneMotion.titleBackdrop ~/ 2);
      await tester.pump(ScreenOneMotion.titleBackdrop);
      expect(find.byType(RawImage), findsNothing);

      late.arrive();
      await tester.pump();
      await tester.pump(ScreenOneMotion.titleBackdrop);
      expect(find.byType(RawImage), findsOneWidget);
    });
  });

  group('the banner of a title', () {
    testWidgets('shows its name without a logo, and every detail', (
      tester,
    ) async {
      await show(
        tester,
        const ShowcaseHero(
          title: 'L’Odyssée',
          rating: '8,0',
          info: '2026 · Aventure · 2 h 52',
          badges: ['4K', 'VF'],
          overview: 'Un périple pour regagner Ithaque.',
          progress: 0.41,
          progressLabel: 'Il reste 41 min',
        ),
      );
      for (final text in [
        'L’Odyssée',
        '8,0',
        '2026 · Aventure · 2 h 52',
        '4K',
        'VF',
        'Un périple pour regagner Ithaque.',
        'Il reste 41 min',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('leaves out what it does not have', (tester) async {
      await show(tester, const ShowcaseHero(title: 'Sans note'));
      expect(find.byType(RatingLine), findsNothing);
      expect(find.byType(VersionBadges), findsNothing);
      expect(find.byType(FractionallySizedBox), findsNothing);
    });

    testWidgets('switches from one title to the next', (tester) async {
      Widget banner(String title) => ShowcaseHeroSwitch(
        id: title,
        child: ShowcaseHero(title: title),
      );
      await show(tester, banner('Premier'));
      await show(tester, banner('Second'));
      await tester.pump(ScreenOneMotion.heroLeave ~/ 2);
      expect(find.text('Premier'), findsOneWidget);
      expect(find.text('Second'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Premier'), findsNothing);
      expect(find.text('Second'), findsOneWidget);
    });

    testWidgets('fades part by part, never as a whole', (tester) async {
      Widget banner(String title) => ShowcaseHeroSwitch(
        id: title,
        child: ShowcaseHero(title: title, info: '2026', overview: 'Résumé'),
      );
      double shown(String text) => tester
          .widget<FadeTransition>(
            find
                .ancestor(
                  of: find.text(text),
                  matching: find.byType(FadeTransition),
                )
                .first,
          )
          .opacity
          .value;
      await show(tester, banner('Premier'));
      await show(tester, banner('Second'));
      await tester.pump(
        ScreenOneMotion.heroWait + ScreenOneMotion.heroFade ~/ 2,
      );
      expect(find.byType(Opacity), findsNothing);
      expect(shown('Second'), allOf(greaterThan(0), lessThan(1)));
      expect(shown('Résumé'), shown('Second'));
      expect(shown('2026'), shown('Second'));
      await tester.pumpAndSettle();
      expect(shown('Résumé'), 1);
    });
  });

  group('the rows', () {
    ShowcaseRow row(String title, {int count = 20, int column = 0}) =>
        ShowcaseRow(
          title: title,
          count: count,
          column: column,
          card: (context, index, state) => ShowcaseCard(
            key: ValueKey('$title $index'),
            title: '$title $index',
            image: null,
            state: state,
          ),
        );

    ShowcaseCardState stateOf(WidgetTester tester, String card) =>
        tester.widget<ShowcaseCard>(find.byKey(ValueKey(card))).state;

    testWidgets('build the rows near the one selected, the cards in view', (
      tester,
    ) async {
      await onScreen(
        tester,
        ShowcaseRows(
          selected: 1,
          rows: [
            for (final title in ['A', 'B', 'C', 'D', 'E']) row(title),
          ],
        ),
      );
      expect(find.text('A'), findsOneWidget);
      expect(find.text('D'), findsOneWidget);
      expect(find.text('E'), findsNothing);
      // Five cards in view at most, and those that slide in and out.
      expect(find.byKey(const ValueKey('B 4')), findsOneWidget);
      expect(find.byKey(const ValueKey('B 5')), findsNothing);
      expect(stateOf(tester, 'B 0'), ShowcaseCardState.selected);
      expect(stateOf(tester, 'B 1'), ShowcaseCardState.inRow);
      expect(stateOf(tester, 'C 0'), ShowcaseCardState.next);
    });

    testWidgets('keep the card selected in view', (tester) async {
      await onScreen(
        tester,
        ShowcaseRows(selected: 0, rows: [row('A', column: 8)]),
      );
      await tester.pumpAndSettle();
      // The card before it shows, at the left edge.
      final left = tester.getTopLeft(find.byKey(const ValueKey('A 8'))).dx;
      expect(left, ScreenOneSpace.screenMargin + ShowcaseMetrics.cardStep);
      expect(find.byKey(const ValueKey('A 5')), findsOneWidget);
      expect(find.byKey(const ValueKey('A 4')), findsNothing);
    });

    testWidgets('fade as a picture of themselves, when their cards stay', (
      tester,
    ) async {
      final rows = [
        for (final title in ['A', 'B', 'C', 'D']) row(title),
      ];
      bool asPicture(String title) => tester
          .widget<SnapshotWidget>(
            find.ancestor(
              of: find.text(title),
              matching: find.byType(SnapshotWidget),
            ),
          )
          .controller
          .allowSnapshotting;
      await onScreen(tester, ShowcaseRows(selected: 0, rows: rows));
      await tester.pumpAndSettle();
      await onScreen(tester, ShowcaseRows(selected: 1, rows: rows));
      await tester.pump(ScreenOneMotion.showcaseRowFade ~/ 2);
      // C comes into view as it was; A, its card no longer selected, goes.
      expect(asPicture('C'), isTrue);
      expect(asPicture('A'), isFalse);
      expect(asPicture('B'), isFalse);
      await tester.pumpAndSettle();
      expect(asPicture('C'), isFalse);
    });

    testWidgets('dim the row selected while the menu is in use', (
      tester,
    ) async {
      await onScreen(
        tester,
        ShowcaseRows(selected: 0, underMenu: true, rows: [row('A')]),
      );
      expect(stateOf(tester, 'A 0'), ShowcaseCardState.underMenu);
    });
  });

  group('a card', () {
    PictureCard picture(WidgetTester tester) =>
        tester.widget<PictureCard>(find.byType(PictureCard));

    testWidgets('steps forward when selected, shaded at the bottom', (
      tester,
    ) async {
      await show(
        tester,
        const ShowcaseCard(
          title: 'Dune',
          image: backdrop,
          state: ShowcaseCardState.selected,
          progress: 0.4,
        ),
      );
      expect(picture(tester).selected, isTrue);
      expect(picture(tester).shaded, isTrue);
      expect(picture(tester).progress, 0.4);
      expect(find.text('Dune'), findsOneWidget);
    });

    testWidgets('is darker in the next row', (tester) async {
      await show(
        tester,
        const ShowcaseCard(
          title: 'Dune',
          image: backdrop,
          state: ShowcaseCardState.next,
        ),
      );
      expect(picture(tester).selected, isFalse);
      expect(
        picture(tester).look.brightness,
        lessThan(PictureLook.dimmedPoster.brightness),
      );
      expect(
        textColor(tester, 'Dune')!.a,
        closeTo(ShowcaseMetrics.nextRowShown, 0.01),
      );
    });

    testWidgets('shows the logo of its title when it has one', (tester) async {
      await show(
        tester,
        const ShowcaseCard(
          title: 'Dune',
          image: backdrop,
          logo: TestPicture(width: 314, height: 114),
          state: ShowcaseCardState.inRow,
        ),
      );
      await tester.pump();
      expect(find.text('Dune'), findsNothing);
      expect(find.byType(RawImage), findsOneWidget);
    });
  });

  group('the card « Tout voir »', () {
    testWidgets('fans out three posters, and says what it does', (
      tester,
    ) async {
      await onScreen(
        tester,
        const Center(
          child: SeeAllCard(
            label: 'Tout voir',
            posters: [backdrop, backdrop],
            state: ShowcaseCardState.inRow,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tout voir'), findsOneWidget);
      // Three places, the last one dark without its poster.
      expect(find.byType(PictureCard), findsNWidgets(3));
      expect(tester.getSize(find.byType(SeeAllCard)), ShowcaseMetrics.card);
      expect(
        tester.getSemantics(find.byType(SeeAllCard)),
        isSemantics(label: 'Tout voir', isButton: true),
      );
    });

    testWidgets('turns white when selected, and dims in the next row', (
      tester,
    ) async {
      Color fill() =>
          (tester
                      .widget<DecoratedBox>(
                        find
                            .descendant(
                              of: find.byType(SeeAllCard),
                              matching: find.byType(DecoratedBox),
                            )
                            .first,
                      )
                      .decoration
                  as BoxDecoration)
              .color!;
      double shown() => tester
          .widget<Opacity>(
            find
                .descendant(
                  of: find.byType(SeeAllCard),
                  matching: find.byType(Opacity),
                )
                .first,
          )
          .opacity;
      Future<void> show(ShowcaseCardState state) async {
        await onScreen(
          tester,
          Center(
            child: SeeAllCard(
              label: 'Tout voir',
              posters: const [],
              state: state,
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await show(ShowcaseCardState.selected);
      expect(fill(), ScreenOneColors.selection);
      await show(ShowcaseCardState.inRow);
      expect(fill(), ScreenOneColors.seeAllRest);
      expect(shown(), 1);
      await show(ShowcaseCardState.next);
      expect(shown(), ShowcaseMetrics.nextRowShown);
    });
  });

  testWidgets('the showcase lays the logo and its banner over the backdrop, '
      'above the rows', (tester) async {
    await onScreen(
      tester,
      const ShowcaseLayout(
        backdrop: SizedBox.expand(key: ValueKey('backdrop')),
        logo: SizedBox(key: ValueKey('logo'), width: 10, height: 10),
        hero: SizedBox(key: ValueKey('hero'), width: 10, height: 10),
        rows: SizedBox.expand(key: ValueKey('rows')),
      ),
    );
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('logo'))),
      const Offset(ScreenOneSpace.screenMargin, ScreenOneSpace.logoTop),
    );
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('hero'))),
      const Offset(ScreenOneSpace.screenMargin, ShowcaseMetrics.heroTop),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('backdrop'))),
      const Size(1920, 1080),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('rows'))),
      const Size(1920, 1080),
    );
  });
}

/// A picture that comes only when told to.
class _LatePicture extends ImageProvider<_LatePicture> {
  final _info = Completer<ImageInfo>();

  /// The picture comes.
  void arrive() {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(
      const Rect.fromLTWH(0, 0, 64, 36),
      Paint()..color = const Color(0xFF1F3B5C),
    );
    _info.complete(
      ImageInfo(image: recorder.endRecording().toImageSync(64, 36)),
    );
  }

  @override
  Future<_LatePicture> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _LatePicture key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(_info.future);
}

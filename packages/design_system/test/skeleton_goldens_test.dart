import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// Reference images of the skeletons, in place of what is on its way: made
/// and compared under Linux only, in the CI (`flutter_test_config.dart`).
///
/// They are shown with light effects, still: they breathe in the app.
Future<void> main() async {
  if (!Platform.isLinux) {
    test('reference images of the skeletons', () {}, skip: 'Linux');
    return;
  }

  Future<void> shown(WidgetTester tester) async {
    await tester.pump(ScreenOneMotion.skeletonWait);
    await tester.pumpAndSettle();
  }

  await goldenTest(
    'the skeletons of the page of a title',
    fileName: 'skeleton_title_page',
    pumpBeforeTest: shown,
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'the header, its summary on its way',
          child: const _Still(
            TitleHeader(
              title: 'L’Odyssée',
              info: TitleInfoLine(
                info: '2026 · Aventure, Action · 2 h 52',
                certification: '12+',
              ),
              overviewWaiting: true,
              buttons: [
                PrimaryButton(
                  label: 'Lecture',
                  selected: true,
                  onPressed: _none,
                ),
              ],
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'the seasons and the episodes',
          child: const _Still(
            _Clipped(
              width: 1300,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 34,
                children: [SeasonTabsSkeleton(), EpisodeRowSkeleton()],
              ),
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'the cast',
          child: const _Still(
            _Clipped(
              width: 1300,
              child: TitleSection(
                title: 'Distribution',
                child: CastRowSkeleton(),
              ),
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'the similar titles',
          child: const _Still(
            _Clipped(
              width: 1300,
              child: TitleSection(
                title: 'Titres similaires',
                child: SimilarRowSkeleton(),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the skeletons of the screens',
    fileName: 'skeleton_screens',
    pumpBeforeTest: shown,
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'the home, its rows on their way',
          child: const _Still(
            _Screen(
              ShowcaseLayout(
                backdrop: ColoredBox(color: ScreenOneColors.background),
                logo: SizedBox.shrink(),
                hero: ShowcaseHeroSkeleton(),
                rows: ShowcaseRowsSkeleton(),
              ),
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'a grid, its posters on their way',
          child: _Still(
            _Screen(
              PosterGrid(
                title: 'Action',
                tabs: const [
                  ChoiceTab(
                    label: 'Populaires',
                    current: true,
                    selected: false,
                    onPressed: _none,
                  ),
                ],
                count: 0,
                selected: null,
                waiting: true,
                keyOf: (index) => index,
                poster: (context, index, selected) => const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

void _none() {}

/// With light effects: the skeleton stays still.
class _Still extends StatelessWidget {
  const new(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Effects(level: EffectsLevel.light, child: child);
}

/// [child], cut at [width]: a row goes past the edge of the screen.
class _Clipped extends StatelessWidget {
  const new({required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: SizedBox(
      width: width,
      child: Align(alignment: Alignment.topLeft, child: child),
    ),
  );
}

/// The screen of the TV: what goes past its edges is not seen.
class _Screen extends StatelessWidget {
  const new(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ClipRect(child: SizedBox(width: 1920, height: 1080, child: child));
}

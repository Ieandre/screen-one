import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

/// A programme of the grid, from [start] to [end] minutes.
GuideSlot slot(
  double start,
  double end,
  String title, {
  bool live = false,
  bool past = false,
  bool missing = false,
  double progress = 0,
}) => (
  start: start,
  end: end,
  title: title,
  time: missing ? '' : '$start – $end',
  missing: missing,
  live: live,
  past: past,
  progress: progress,
);

void main() {
  Future<void> onScreen(WidgetTester tester, Widget child) async {
    await tester.binding.setSurfaceSize(const Size(1920, 1080));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await show(tester, child);
  }

  test('gives logos the same area, within their bounds', () {
    const bounds = Size(150, 42);
    final wide = EvenLogo.sizeOf(4, bounds: bounds, area: 4200);
    final square = EvenLogo.sizeOf(1, bounds: bounds, area: 4200);
    final long = EvenLogo.sizeOf(10, bounds: bounds, area: 4200);

    expect(wide.width * wide.height, closeTo(4200, 1));
    expect(wide.width / wide.height, closeTo(4, 0.001));
    // Too high for the area: as high as the bounds.
    expect(square, const Size(42, 42));
    // Too wide: as wide as the bounds.
    expect(long, const Size(150, 15));
  });

  group('the hero of the guide', () {
    testWidgets('shows the programme on air, with its dot and its progress', (
      tester,
    ) async {
      await onScreen(
        tester,
        const GuideHero(
          state: 'En direct',
          live: true,
          time: '21:10 – 22:45 · 1 h 35',
          channel: 'France 2',
          channelInfo: 'n° 2',
          title: 'Rugby',
          meta: 'Top 14',
          badges: ['Inédit'],
          overview: 'Toulouse reçoit La Rochelle.',
          progress: 0.4,
          remaining: 'Il reste 58 min',
        ),
      );

      expect(tester.getSize(find.byType(GuideHero)).width, GuideHero.width);
      expect(find.byType(LiveDot), findsOneWidget);
      expect(find.text('Inédit'), findsOneWidget);
      expect(find.byType(ProgressLine), findsOneWidget);
      final title = tester.getTopLeft(find.text('Rugby'));
      final state = tester.getTopLeft(find.text('En direct'));
      expect(title.dy, greaterThan(state.dy + 34));
    });

    testWidgets('has no state while the guide is read, and no progress '
        'out of the air', (tester) async {
      await onScreen(
        tester,
        const GuideHero(state: '', channel: 'TF1', title: 'TF1'),
      );

      expect(find.byType(LiveDot), findsNothing);
      expect(
        tester
            .widget<AnimatedOpacity>(
              find.ancestor(
                of: find.byType(ProgressLine),
                matching: find.byType(AnimatedOpacity),
              ),
            )
            .opacity,
        0,
      );
    });
  });

  group('the pills', () {
    testWidgets('light the one selected, and the one shown', (tester) async {
      await onScreen(
        tester,
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GuidePill('Mes chaînes', count: '12', selected: true),
            GuidePill('Sport', count: '40', look: GuidePillLook.chosen),
            GuidePill('Info', count: '9', drill: true),
            GuidePill('Sport', look: GuidePillLook.back),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(textColor(tester, 'Mes chaînes'), ScreenOneColors.onSelection);
      expect(
        tester.widgetList<Text>(find.text('Sport')).first.style?.color,
        ScreenOneColors.champagne,
      );
      expect(find.byType(ScreenOneIcon), findsNWidgets(2));
      expect(
        tester.widget<SmoothScale>(find.byType(SmoothScale).first).scale,
        ScreenOneScale.pill,
      );
    });

    testWidgets('slide to keep the one selected in sight', (tester) async {
      Widget row(int selected) => GuidePillRow(
        selected: selected,
        pills: [
          for (var i = 0; i < 20; i++)
            GuidePill('Genre $i', count: '$i', selected: i == selected),
        ],
      );
      await onScreen(tester, row(0));
      await tester.pumpAndSettle();
      final left = tester.getTopLeft(find.byType(GuidePillRow)).dx;
      expect(tester.getTopLeft(find.text('Genre 0')).dx - left, lessThan(40));

      await onScreen(tester, row(18));
      await tester.pumpAndSettle();
      final pill = tester.getCenter(find.text('Genre 18')).dx - left;
      expect(pill, greaterThan(0));
      expect(pill, lessThan(GuidePillRow.size.width));
    });
  });

  group('a row of the guide', () {
    Widget row({int? selected, double window = 90, bool onChannel = false}) =>
        SizedBox(
          width: 1920,
          child: GuideRow(
            number: '2',
            card: GuideChannelCard(
              name: 'France 2',
              country: 'BE',
              selected: onChannel,
              rowSelected: true,
            ),
            window: window,
            rowSelected: true,
            selected: selected,
            slots: [
              slot(0, 70, 'Le journal', past: true),
              slot(70, 165, 'Rugby', live: true, progress: 0.4),
              slot(165, 190, 'Le journal de la nuit'),
              slot(190, 600, 'Programme non communiqué', missing: true),
              slot(600, 700, 'Far away'),
            ],
          ),
        );

    testWidgets('lays its programmes along the minutes, from the window', (
      tester,
    ) async {
      await onScreen(tester, row(selected: 1));
      await tester.pumpAndSettle();
      final left = tester.getTopLeft(find.byType(GuideRow)).dx;

      final rugby = tester.getTopLeft(
        find.ancestor(
          of: find.text('Rugby'),
          matching: find.byType(AnimatedContainer),
        ),
      );
      expect(
        rugby.dx - left,
        GuideMetrics.programsLeft + (70 - 90) * GuideMetrics.perMinute + 3,
      );
      expect(textColor(tester, 'Rugby'), ScreenOneColors.onSelection);
      expect(find.text('France 2'), findsOneWidget);
      expect(find.text('BE'), findsOneWidget);
      // Too far from the window to be built.
      expect(find.text('Far away'), findsNothing);
    });

    testWidgets('slides with the window', (tester) async {
      await onScreen(tester, row(window: 0));
      await onScreen(tester, row(window: 60));
      await tester.pumpAndSettle();
      final left = tester.getTopLeft(find.byType(GuideRow)).dx;

      final journal = tester.getTopLeft(
        find.ancestor(
          of: find.text('Le journal'),
          matching: find.byType(AnimatedContainer),
        ),
      );
      expect(
        journal.dx - left,
        GuideMetrics.programsLeft - 60 * GuideMetrics.perMinute + 3,
      );
    });

    testWidgets('lights its channel when the remote is on it', (tester) async {
      await onScreen(tester, row(onChannel: true));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<SmoothScale>(
              find.ancestor(
                of: find.text('France 2'),
                matching: find.byType(SmoothScale),
              ),
            )
            .scale,
        ScreenOneScale.pill,
      );
      expect(textColor(tester, 'Rugby'), ScreenOneColors.text);
    });
  });

  group('the grid', () {
    Widget grid(int rows, {int topRow = 0}) => GuideGrid(
      rowCount: rows,
      topRow: topRow,
      now: 107,
      window: 90,
      empty: 'Rien ici.',
      row: (context, index) =>
          SizedBox(height: GuideMetrics.rowHeight, child: Text('Row $index')),
    );

    testWidgets('builds the rows in sight, and a few more', (tester) async {
      await onScreen(tester, grid(40, topRow: 10));
      await tester.pumpAndSettle();

      expect(find.text('Row 7'), findsNothing);
      expect(find.text('Row 8'), findsOneWidget);
      expect(find.text('Row 16'), findsOneWidget);
      expect(find.text('Row 17'), findsNothing);
      expect(find.text('Rien ici.'), findsNothing);
    });

    testWidgets('says when it is empty', (tester) async {
      await onScreen(tester, grid(0));
      await tester.pumpAndSettle();

      expect(find.text('Rien ici.'), findsOneWidget);
    });
  });

  group('the picture of the programme', () {
    const wide = TestPicture(width: 1280, height: 720);
    const other = TestPicture(width: 1920, height: 1080);

    Future<void> show(WidgetTester tester, ImageProvider? image) async {
      await onScreen(tester, GuidePicture(image: image));
      await tester.pump();
    }

    List<ui.Image> shown(WidgetTester tester) => [
      for (final raw in tester.widgetList<RawImage>(find.byType(RawImage)))
        raw.image!,
    ];

    testWidgets('is drawn once with its veils, down to where they hide it', (
      tester,
    ) async {
      await show(tester, wide);
      await tester.pump(ScreenOneMotion.backdrop);
      final image = shown(tester).single;
      // No larger than the picture needs.
      expect(image.width, (1920 * 1280 / 1780).ceil());
      expect(image.width / image.height, closeTo(1920 / 584, 0.01));

      final pixels = (await tester.runAsync(image.toByteData))!;
      int red(int x, int y) => pixels.getUint8((y * image.width + x) * 4);
      expect(red(image.width - 10, image.height * 2 ~/ 3), greaterThan(60));
      // The text, and the grid: dark.
      expect(red(20, image.height ~/ 2), lessThan(20));
      expect(red(image.width - 10, image.height - 1), lessThan(8));
      // Up to the last column, even when it is a part of a board unit.
      expect(red(image.width - 1, image.height - 1), lessThan(8));
    });

    testWidgets('leaves the logo when there is none, or it is too small, too '
        'narrow or missing', (tester) async {
      for (final image in <TestPicture?>[
        null,
        const TestPicture(width: 320, height: 180),
        const TestPicture(width: 1000, height: 1500),
        const TestPicture(width: 1280, height: 720, fails: true),
      ]) {
        await show(tester, image);
        await tester.pumpAndSettle();
        expect(shown(tester), isEmpty, reason: '$image');
      }
    });

    testWidgets('fades over the last one, then lets it go', (tester) async {
      await show(tester, wide);
      await tester.pumpAndSettle();
      await show(tester, other);
      await tester.pump(ScreenOneMotion.backdrop ~/ 2);
      expect(shown(tester), hasLength(2));
      await tester.pumpAndSettle();
      expect(shown(tester).single.width, (1920 * 1920 / 1780).ceil());

      await show(tester, null);
      await tester.pump(ScreenOneMotion.backdrop ~/ 2);
      expect(shown(tester), hasLength(1));
      await tester.pumpAndSettle();
      expect(shown(tester), isEmpty);
    });

    testWidgets('waits for the fade under way: two pictures at most', (
      tester,
    ) async {
      const last = TestPicture(width: 960, height: 540);
      await show(tester, wide);
      await tester.pumpAndSettle();
      await show(tester, other);
      await tester.pump(ScreenOneMotion.backdrop ~/ 2);
      await show(tester, last);
      expect(shown(tester), hasLength(2));
      await tester.pumpAndSettle();
      expect(shown(tester).single.width, (1920 * 960 / 1780).ceil());
    });

    testWidgets('goes when the next one is late, until it comes', (
      tester,
    ) async {
      final late = _LatePicture();
      await show(tester, wide);
      await tester.pumpAndSettle();
      await show(tester, late);
      expect(shown(tester), hasLength(1));
      await tester.pump(ScreenOneMotion.backdropWait);
      await tester.pumpAndSettle();
      expect(shown(tester), isEmpty);

      late.arrive();
      await tester.pumpAndSettle();
      expect(shown(tester), hasLength(1));
    });
  });

  testWidgets('the layout puts each part in its place', (tester) async {
    await onScreen(
      tester,
      GuideLayout(
        backdrop: const GuideBackdrop(name: 'France 2'),
        picture: const GuidePicture(image: null),
        logo: const ScreenOneLogo.small('Screen One'),
        clock: '21:47',
        day: 'Jeudi 10 décembre',
        hero: const GuideHero(state: '', channel: 'TF1', title: 'TF1 title'),
        pills: const GuidePillRow(
          selected: 0,
          pills: [GuidePill('Mes chaînes')],
        ),
        counter: 'Chaîne 1 sur 3',
        ruler: const GuideRuler(
          ticks: ['20:00', '20:30'],
          now: 107,
          clock: '21:47',
          window: 90,
        ),
        grid: GuideGrid(
          rowCount: 0,
          topRow: 0,
          now: 107,
          window: 90,
          row: (context, index) => const SizedBox(),
        ),
        numberEntry: const LiveNumberCard(
          label: 'Mes chaînes · n°',
          number: '1 _ _',
          name: 'TF1',
          found: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.byType(GuidePicture)), Offset.zero);
    expect(tester.getTopLeft(find.byType(GuideHero)), const Offset(120, 140));
    expect(
      tester.getTopLeft(find.byType(GuidePillRow)),
      const Offset(120, 484),
    );
    expect(tester.getTopLeft(find.byType(GuideGrid)), const Offset(0, 606));
    expect(
      tester.getTopLeft(find.byType(GuideRuler)),
      const Offset(GuideMetrics.programsLeft, 556),
    );
    expect(find.text('Chaîne 1 sur 3'), findsOneWidget);
    expect(find.text('Jeudi 10 décembre'), findsOneWidget);
    expect(tester.getTopRight(find.text('21:47').first).dx, 1920 - 120);
    expect(find.byType(LiveNumberCard), findsOneWidget);
  });
}

/// A picture that comes only when told to.
class _LatePicture extends ImageProvider<_LatePicture> {
  final _info = Completer<ImageInfo>();

  /// The picture comes.
  void arrive() {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(
      const Rect.fromLTWH(0, 0, 1280, 720),
      Paint()..color = const Color(0xFF1F3B5C),
    );
    _info.complete(
      ImageInfo(image: recorder.endRecording().toImageSync(1280, 720)),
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

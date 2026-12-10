import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  Future<void> onScreen(WidgetTester tester, Widget child) async {
    await tester.binding.setSurfaceSize(const Size(1920, 1080));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await show(tester, child);
  }

  double opacityAbove(WidgetTester tester, Finder child) => tester
      .widget<AnimatedOpacity>(
        find.ancestor(of: child, matching: find.byType(AnimatedOpacity)).first,
      )
      .opacity;

  test('keeps the selection near the middle of what is in sight', () {
    expect(MiniGuideMetrics.topRow(0, 40), 0);
    expect(MiniGuideMetrics.topRow(10, 40), 7);
    expect(MiniGuideMetrics.topRow(39, 40), 33);
    expect(MiniGuideMetrics.topRow(4, 5), 0);
    expect(MiniGuideMetrics.topItem(8, 20), 3);
    expect(MiniGuideMetrics.topItem(19, 20), 9);
  });

  group('a list of the left column', () {
    testWidgets('lights up when selected', (tester) async {
      await onScreen(
        tester,
        const Column(
          children: [
            MiniGuideItem('Sport', count: '40', selected: true, drill: true),
            MiniGuideItem('Info', count: '9', current: true),
            MiniGuideItem('Cinéma', back: true),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(textColor(tester, 'Sport'), ScreenOneColors.onSelection);
      expect(textColor(tester, 'Info'), ScreenOneColors.text);
      expect(textColor(tester, 'Cinéma'), ScreenOneColors.champagne);
      expect(find.text('40'), findsOneWidget);
      // The chevrons of « Sport » and of « Cinéma ».
      expect(find.byType(ScreenOneIcon), findsNWidgets(2));
      expect(
        tester.getSize(find.byType(MiniGuideItem).first),
        MiniGuideItem.size,
      );
      final dots = tester.widgetList<Opacity>(
        find.descendant(
          of: find.byType(MiniGuideItem),
          matching: find.byType(Opacity),
        ),
      );
      // The dot of « Sport », the chevron of « Sport », the dot of « Info ».
      expect([for (final dot in dots) dot.opacity], [0, 0.6, 1]);
    });
  });

  group('a channel of the mini-guide', () {
    Widget row({
      bool selected = false,
      bool onStar = false,
      bool mine = false,
      bool muted = false,
    }) => MiniGuideRow(
      name: 'France 2',
      number: mine ? '2' : '',
      country: 'BE',
      title: muted ? 'Programme non communiqué' : 'Rugby',
      titleMuted: muted,
      time: '21:10 – 22:45',
      progress: muted ? null : 0.4,
      current: 'En cours',
      mine: mine,
      selected: selected,
      onStar: onStar,
    );

    testWidgets('lights up when selected', (tester) async {
      await onScreen(tester, row(selected: true, mine: true));
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(MiniGuideRow)), MiniGuideRow.size);
      expect(textColor(tester, 'Rugby'), ScreenOneColors.onSelection);
      expect(textColor(tester, '2'), const Color(0xFF9A7130));
      expect(find.text('BE'), findsOneWidget);
      expect(find.text('En cours'), findsOneWidget);
      expect(opacityAbove(tester, find.byType(ScreenOneIcon)), 1);
    });

    testWidgets('shows its star only when in « Mes chaînes », or selected', (
      tester,
    ) async {
      await onScreen(tester, row(muted: true));
      await tester.pumpAndSettle();

      expect(opacityAbove(tester, find.byType(ScreenOneIcon)), 0);
      final title = tester.widget<Text>(find.text('Programme non communiqué'));
      expect(title.style?.fontStyle, FontStyle.italic);
      expect(textColor(tester, '21:10 – 22:45'), const Color(0x99F5F5F7));
    });

    testWidgets('steps its star forward when the remote is on it', (
      tester,
    ) async {
      await onScreen(tester, row(selected: true, onStar: true));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<AnimatedScale>(
              find.ancestor(
                of: find.byType(ScreenOneIcon),
                matching: find.byType(AnimatedScale),
              ),
            )
            .scale,
        1.12,
      );
      // The row is not lit: the star is.
      expect(textColor(tester, 'Rugby'), ScreenOneColors.text);
    });
  });

  group('the detail of the channel selected', () {
    testWidgets('tells the programme, and the ones to come', (tester) async {
      await onScreen(
        tester,
        const MiniGuideDetail(
          name: 'France 2',
          liveLabel: 'En direct',
          time: '21:10 – 22:45 · Il reste 58 min',
          title: 'Rugby',
          meta: 'Top 14 · -10',
          overview: 'Toulouse reçoit La Rochelle.',
          nextLabel: 'À suivre',
          next: [
            (time: '22:45', title: 'Le journal de la nuit'),
            (time: '23:10', title: 'Grand format'),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('En direct'), findsOneWidget);
      // Without a picture nor a logo: the name of the channel.
      expect(find.text('France 2'), findsOneWidget);
      expect(find.text('À suivre'), findsOneWidget);
      expect(find.text('22:45'), findsOneWidget);
      expect(find.text('Grand format'), findsOneWidget);
      expect(
        tester.getSize(find.byType(MiniGuideDetail)).width,
        MiniGuideDetail.width,
      );
    });

    testWidgets('shows the picture of the programme', (tester) async {
      await onScreen(
        tester,
        const MiniGuideDetail(
          name: 'France 2',
          liveLabel: 'En direct',
          time: '',
          title: 'Rugby',
          picture: TestPicture(width: 640, height: 360),
          nextLabel: 'À suivre',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(RawImage), findsOneWidget);
      expect(find.text('France 2'), findsNothing);
      expect(find.text('À suivre'), findsNothing);
    });

    testWidgets('falls back on the logo when the picture fails', (
      tester,
    ) async {
      await onScreen(
        tester,
        const MiniGuideDetail(
          name: 'France 2',
          liveLabel: 'En direct',
          time: '',
          title: 'Rugby',
          picture: TestPicture(fails: true),
        ),
      );
      await tester.pumpAndSettle();

      // The failure is reported, never swallowed.
      expect(tester.takeException(), isA<StateError>());
      expect(find.text('France 2'), findsOneWidget);
    });
  });

  group('the mini-guide', () {
    Widget layout({
      int rows = 40,
      int row = 10,
      bool listsOpen = false,
      Widget? detail = const Text('Detail'),
    }) => MiniGuideLayout(
      title: 'Mes chaînes',
      count: '40 chaînes · 11 / 40',
      hint: 'Catégories',
      rowCount: rows,
      row: row,
      rowBuilder: (context, index) =>
          SizedBox.fromSize(size: MiniGuideRow.size, child: Text('Row $index')),
      listsOpen: listsOpen,
      items: const [
        MiniGuideItem('Mes chaînes', count: '40', current: true),
        MiniGuideItem('Récentes', count: '4', selected: true),
      ],
      item: 1,
      empty: 'Rien ici.',
      detail: detail,
    );

    testWidgets('builds the rows in sight, and a few more', (tester) async {
      await onScreen(tester, layout());
      await tester.pumpAndSettle();

      expect(find.text('Row 4'), findsNothing);
      expect(find.text('Row 5'), findsOneWidget);
      expect(find.text('Row 15'), findsOneWidget);
      expect(find.text('Row 16'), findsNothing);
      expect(tester.getTopLeft(find.text('Mes chaînes').first).dx, 96);
      expect(
        tester.getTopLeft(find.text('Row 10')).dy,
        168 + 3 * MiniGuideMetrics.rowExtent,
      );
      expect(opacityAbove(tester, find.text('Detail')), 1);
      expect(find.text('Rien ici.'), findsNothing);
    });

    testWidgets('pushes the rows aside for its left column', (tester) async {
      await onScreen(tester, layout(row: 0, listsOpen: true));
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(find.text('Row 0')).dx, 96 + 440.0);
      expect(opacityAbove(tester, find.text('Récentes')), 1);
      expect(opacityAbove(tester, find.text('Detail')), 0);
      expect(opacityAbove(tester, find.text('Catégories')), 0);
    });

    testWidgets('says when the list is empty', (tester) async {
      await onScreen(tester, layout(rows: 0, row: 0));
      await tester.pumpAndSettle();

      expect(find.text('Rien ici.'), findsOneWidget);
      expect(opacityAbove(tester, find.text('Detail')), 0);
    });

    testWidgets('slides in, then out, and is no longer built', (tester) async {
      await onScreen(tester, const MiniGuidePanel());
      expect(find.byType(MiniGuideLayout), findsNothing);

      await onScreen(tester, MiniGuidePanel(child: layout()));
      await tester.pump();
      await tester.pump(ScreenOneMotion.livePanelFade ~/ 2);
      final opacity = tester
          .widget<Opacity>(
            find
                .ancestor(
                  of: find.byType(MiniGuideLayout),
                  matching: find.byType(Opacity),
                )
                .first,
          )
          .opacity;
      expect(opacity, inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(find.text('Row 10'), findsOneWidget);

      await onScreen(tester, const MiniGuidePanel());
      await tester.pump();
      // Still there while it slides out.
      expect(find.text('Row 10'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(MiniGuideLayout), findsNothing);
    });
  });
}

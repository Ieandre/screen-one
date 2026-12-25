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
        builder: (context, _) =>
            Effects(level: EffectsLevel.light, child: child),
      ),
    );
    await tester.pumpAndSettle();
  }

  MyListPoster poster(
    int number, {
    int part = 0,
    VoidCallback? onPressed,
    ImageProvider? image = const TestPicture(),
  }) => MyListPoster(
    id: number,
    title: 'Film $number',
    image: image,
    detail: '2026 · Film',
    part: part,
    onPressed: onPressed ?? () {},
  );

  MyListFile file(List<MyListPoster> posters, {int selected = 0}) => MyListFile(
    posters: posters,
    partNames: const {0: 'À continuer', 1: 'À voir'},
    selected: selected,
    ringed: true,
    sheet: const MyListSheet.file(title: 'Dune : Troisième partie'),
    buttons: const SizedBox(key: ValueKey('two'), width: 100, height: 80),
  );

  MyListWall wall(
    List<MyListPoster> posters, {
    int columns = 6,
    int selected = 0,
  }) => MyListWall(
    posters: posters,
    columns: columns,
    selected: selected,
    ringed: true,
    sheetId: selected,
    sheet: const MyListSheet.wall(title: 'Dune'),
    buttons: const SizedBox(width: 100, height: 80),
  );

  Finder posterNamed(String name) => find.byWidgetPredicate(
    (widget) => widget is Selectable && widget.label == name,
  );

  group('the places of the file', () {
    test('the poster selected opens, and the others make room', () {
      final places = MyListMetrics.fileOf(const [0, 0, 0], 1);
      expect(places.posters, [120, 120 + 332, 120 + 332 + 992]);
      expect(places.names, [120]);
    });

    test('two parts stand apart, each under its name', () {
      final places = MyListMetrics.fileOf(const [0, 1], 0);
      expect(places.posters, [120, 120 + 960 + 72]);
      expect(places.names, places.posters);
    });

    test('it scrolls no further than its end, and the name of a part follows '
        'its posters', () {
      final places = MyListMetrics.fileOf(const [0, 0, 0, 0, 0, 1], 5);
      // The one open ends on the right margin.
      expect(places.posters.last + MyListMetrics.fileOpen, 1920 - 120);
      expect(places.names.first, 120);
      expect(places.names.last, places.posters.last);
    });
  });

  group('the scroll of the wall', () {
    double scroll(int selected, {int count = 60, int columns = 6}) =>
        MyListMetrics.wallScroll(
          count: count,
          columns: columns,
          first: selected ~/ columns - 1,
        );

    test('keeps the line above the one selected in view', () {
      expect(scroll(0), 0);
      expect(scroll(6), 0);
      expect(scroll(12), 288);
    });

    test('stops at its last line', () {
      expect(scroll(59), 10 * 288 - 26 - MyListMetrics.wallView);
    });

    test('never moves a wall that shows whole', () {
      expect(scroll(9, count: 10, columns: 5), 0);
    });
  });

  testWidgets('the file shows the sheet and the buttons beside the poster '
      'open', (tester) async {
    await onScreen(tester, file([poster(0), poster(1)]));
    expect(tester.getTopLeft(find.byType(MyListSheet)), const Offset(580, 266));
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('two'))),
      const Offset(580, MyListMetrics.buttonsTop),
    );
    expect(find.text('À continuer'), findsNothing);
  });

  testWidgets('a tap reaches the edge of the poster open', (tester) async {
    var pressed = 0;
    await onScreen(tester, file([poster(0, onPressed: () => pressed++)]));
    // 420 wide and 630 high, where it was 300 × 450 at rest.
    await tester.tapAt(const Offset(120 + 410, 266 + 620));
    expect(pressed, 1);
  });

  testWidgets('without its picture, a poster shows its name', (tester) async {
    await onScreen(tester, wall([poster(0, image: null), poster(1)]));
    expect(
      find.descendant(
        of: posterNamed('Film 0'),
        matching: find.byType(TitleName),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: posterNamed('Film 1'),
        matching: find.byType(TitleName),
      ),
      findsNothing,
    );
  });

  testWidgets('the wall lays its posters on lines, at the right of the sheet', (
    tester,
  ) async {
    await onScreen(tester, wall([for (var n = 0; n < 12; n++) poster(n)]));
    expect(
      tester.getTopLeft(posterNamed('Film 0')),
      const Offset(MyListMetrics.wallLeft, MyListMetrics.wallTop),
    );
    expect(
      tester.getTopLeft(posterNamed('Film 7')),
      const Offset(620 + 201, 212 + 288),
    );
  });

  testWidgets('a long wall builds only the lines around those in view, and a '
      'tap reaches them', (tester) async {
    String? pressed;
    await onScreen(
      tester,
      wall([
        for (var n = 0; n < 600; n++)
          poster(n, onPressed: () => pressed = 'Film $n'),
      ], selected: 300),
    );
    expect(find.byType(Selectable).evaluate().length, lessThanOrEqualTo(36));
    await tester.tap(posterNamed('Film 301'));
    expect(pressed, 'Film 301');
  });

  testWidgets('a summary never goes past its room', (tester) async {
    await onScreen(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: MyListSheet.file(
          title: 'Un titre si long qu’il lui faut deux lignes : et une suite',
          info: '2026 · 2 h 52',
          genres: 'Aventure',
          overview: 'Un long résumé. ' * 60,
          progress: 0.4,
          progressLabel: 'Il reste 1 h 12',
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('et une suite'), findsOneWidget);
    expect(
      tester.getBottomLeft(find.text('Il reste 1 h 12')).dy,
      lessThanOrEqualTo(MyListMetrics.fileSheet.height),
    );
  });

  testWidgets('a round button says more to screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      RoundButton(
        icon: ScreenOneIcons.check,
        label: 'Retirer',
        spoken: 'Retirer de Ma liste',
        selected: true,
        onPressed: () {},
      ),
    );
    expect(find.text('Retirer'), findsOneWidget);
    expect(find.bySemanticsLabel('Retirer de Ma liste'), findsOneWidget);
    semantics.dispose();
  });
}

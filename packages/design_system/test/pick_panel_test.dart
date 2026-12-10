import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

PickRow _row(
  int index, {
  bool ticked = false,
  List<String> actions = const [],
}) => (
  label: 'Pays $index',
  sub: index.isEven ? 'Europe · $index chaînes' : '',
  ticked: ticked,
  actions: actions,
);

void main() {
  Future<void> onScreen(
    WidgetTester tester,
    Widget child, {
    EffectsLevel level = EffectsLevel.full,
  }) async {
    await tester.binding.setSurfaceSize(const Size(1920, 1080));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await show(
      tester,
      SizedBox(width: PickPanel.width, height: 1080, child: child),
      level: level,
    );
    await tester.pumpAndSettle();
  }

  List<String> shown(WidgetTester tester) => [
    for (var index = 0; index < 20; index++)
      if (find.text('Pays $index').evaluate().isNotEmpty) 'Pays $index',
  ];

  testWidgets('shows seven rows at a time, the one selected fourth when it '
      'can', (tester) async {
    final rows = [for (var index = 0; index < 20; index++) _row(index)];
    Widget panel(int selected) => PickPanel(
      title: 'Pays et régions',
      rows: rows,
      selected: selected,
      footer: '20 pays et régions',
    );

    await onScreen(tester, panel(10));
    expect(PickPanel.firstShown(10, 20), 7);
    expect(shown(tester), [
      for (var index = 7; index < 14; index++) 'Pays $index',
    ]);
    expect(find.text('Pays et régions'), findsOneWidget);
    expect(find.text('20 pays et régions'), findsOneWidget);

    await onScreen(tester, panel(19));
    expect(shown(tester).first, 'Pays 13');
    await onScreen(tester, panel(1));
    expect(shown(tester).first, 'Pays 0');
    expect(PickPanel.firstShown(2, 3), 0);
  });

  testWidgets('on the row selected, its actions replace its tick', (
    tester,
  ) async {
    await onScreen(
      tester,
      PickPanel(
        title: 'Pays et régions',
        rows: [
          _row(0, ticked: true, actions: ['Ne plus afficher']),
          _row(1, ticked: true, actions: ['Ne plus afficher']),
          _row(2, actions: ['Parcourir', 'Toujours afficher']),
          _row(3, ticked: true),
        ],
        selected: 2,
        action: 1,
        footer: '',
      ),
    );

    expect(find.text('Parcourir'), findsOneWidget);
    expect(find.text('Toujours afficher'), findsOneWidget);
    expect(find.text('Ne plus afficher'), findsNothing);
    final ticks = tester
        .widgetList<ScreenOneIcon>(find.byType(ScreenOneIcon))
        .where((icon) => icon.shape == ScreenOneIcons.tick);
    expect(ticks, hasLength(3));
    expect(textColor(tester, 'Toujours afficher'), ScreenOneColors.text);
    expect(textColor(tester, 'Parcourir'), ScreenOneColors.onSelection);
    expect(textColor(tester, 'Pays 2'), ScreenOneColors.onSelection);
    expect(textColor(tester, 'Pays 0'), ScreenOneColors.text);
  });

  testWidgets('a tap reaches a row, or an action of the row selected', (
    tester,
  ) async {
    final rows = <int>[];
    final actions = <int>[];
    await onScreen(
      tester,
      PickPanel(
        title: 'Pays et régions',
        rows: [
          _row(0),
          _row(1, actions: ['Parcourir', 'Toujours afficher']),
        ],
        selected: 1,
        footer: '',
        onRowTap: rows.add,
        onActionTap: actions.add,
      ),
    );

    await tester.tap(find.text('Pays 0'));
    await tester.tap(find.text('Pays 1'));
    await tester.tap(find.text('Toujours afficher'));
    expect(rows, [0, 1]);
    expect(actions, [1]);
  });

  testWidgets('casts a shadow with full effects only', (tester) async {
    List<BoxShadow>? shadow() =>
        (tester
                    .widget<DecoratedBox>(
                      find
                          .descendant(
                            of: find.byType(PickPanel),
                            matching: find.byType(DecoratedBox),
                          )
                          .first,
                    )
                    .decoration
                as BoxDecoration)
            .boxShadow;
    const panel = PickPanel(title: '', rows: [], selected: 0, footer: '');

    await onScreen(tester, panel);
    expect(shadow(), isNotEmpty);
    await onScreen(tester, panel, level: EffectsLevel.light);
    expect(shadow(), isNull);
  });

  testWidgets('slides in as wide as it is', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1920, 1080));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await show(
      tester,
      const SizedBox(
        width: 1920,
        height: 1080,
        child: SlidingPanel(
          panelWidth: PickPanel.width,
          child: PickPanel(title: 'Pays', rows: [], selected: 0, footer: ''),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(PickPanel)).width, PickPanel.width);
    expect(
      tester.getTopLeft(find.byType(PickPanel)).dx,
      1920 - PickPanel.width,
    );
  });

  testWidgets('the pill of a visit ends with a cross, and says what it does', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      const GuidePill(
        'Brésil',
        value: 'visite',
        look: GuidePillLook.chosen,
        close: true,
        semanticsLabel: 'Terminer la visite : Brésil',
      ),
    );

    expect(
      tester.widget<ScreenOneIcon>(find.byType(ScreenOneIcon)).shape,
      ScreenOneIcons.close,
    );
    expect(
      find.bySemanticsLabel('Terminer la visite : Brésil'),
      findsOneWidget,
    );
    semantics.dispose();
  });
}

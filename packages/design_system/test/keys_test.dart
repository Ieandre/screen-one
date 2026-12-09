import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  testWidgets('a key shows its letter in capitals', (tester) async {
    final typed = <String>[];
    await show(
      tester,
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          OnScreenKey.character('é', onPressed: () => typed.add('é')),
          OnScreenKey.wide(
            'Espace',
            width: 285,
            onPressed: () => typed.add(' '),
          ),
        ],
      ),
    );

    expect(find.text('É'), findsOneWidget);
    expect(tester.getSize(find.byType(OnScreenKey).first), const Size(88, 74));
    expect(tester.getSize(find.byType(OnScreenKey).last), const Size(285, 74));

    await tester.tap(find.text('É'));
    await tester.tap(find.text('Espace'));
    expect(typed, ['é', ' ']);
  });

  testWidgets('a digit of the code turns white when selected', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    final typed = <int>[];
    await show(
      tester,
      PinKey(5, focusNode: node, onPressed: () => typed.add(5)),
    );
    expect(textColor(tester, '5'), ScreenOneColors.text);

    node.requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.select);

    expect(textColor(tester, '5'), ScreenOneColors.onSelection);
    expect(tester.getSize(find.byType(PinKey)), const Size(98, 82));
    expect(typed, [5]);
  });

  testWidgets('the dots of the code fill as digits are typed', (tester) async {
    var filled = 0;
    filled += 2;
    await show(tester, PinDots(filled: filled));
    await tester.pumpAndSettle();

    final fills = tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .map((dot) => (dot.decoration! as BoxDecoration).color)
        .toList();
    expect(fills, [
      ScreenOneColors.text,
      ScreenOneColors.text,
      ScreenOneColors.text.withAlpha(0),
      ScreenOneColors.text.withAlpha(0),
    ]);
    expect(
      tester.getSemantics(find.byType(PinDots)),
      isSemantics(value: '2 / 4'),
    );
  });
}

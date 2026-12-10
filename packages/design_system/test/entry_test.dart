import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  group('a field typed with the remote', () {
    testWidgets('shows its label and what was typed, in mono', (tester) async {
      await show(
        tester,
        TypedField(
          label: 'Adresse du serveur',
          value: 'http://tv.example.net',
          onPressed: () {},
        ),
      );

      expect(find.text('Adresse du serveur'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('http://tv.example.net')).style,
        ScreenOneFirstLaunchText.fieldValue,
      );
      expect(tester.getSize(find.byType(TypedField)).height, 112);
    });

    testWidgets('shows the end of a long address', (tester) async {
      final address = 'http://tv.example.net/${'a' * 40}/end';
      await show(
        tester,
        TypedField(label: 'Lien de la liste', value: address, onPressed: () {}),
      );

      final shown = tester.widget<Text>(find.textContaining('/end')).data!;
      expect(shown, startsWith('…'));
      expect(shown.length, 44);
      expect(address, endsWith(shown.substring(1)));
    });

    testWidgets('says what to type while empty', (tester) async {
      await show(
        tester,
        TypedField(
          label: 'Lien du guide TV',
          value: '',
          placeholder: 'Facultatif',
          onPressed: () {},
        ),
      );

      expect(find.text('Facultatif'), findsOneWidget);
    });

    testWidgets('has a caret where the keyboard types', (tester) async {
      await show(
        tester,
        TypedField(
          label: 'Nom d’utilisateur',
          value: 'alice',
          active: true,
          onPressed: () {},
        ),
      );
      expect(find.byType(FadeTransition), findsOneWidget);

      await show(
        tester,
        TypedField(
          label: 'Nom d’utilisateur',
          value: 'alice',
          onPressed: () {},
        ),
      );
      expect(find.byType(FadeTransition), findsNothing);
    });

    testWidgets('keeps its caret still with light effects', (tester) async {
      await show(
        tester,
        TypedField(
          label: 'Nom d’utilisateur',
          value: 'alice',
          active: true,
          onPressed: () {},
        ),
        level: EffectsLevel.light,
      );

      final caret = tester.widget<FadeTransition>(find.byType(FadeTransition));
      expect(caret.opacity.value, 1);
      await tester.pump(ScreenOneMotion.caret * 0.75);
      expect(caret.opacity.value, 1);
    });

    testWidgets('is pressed, to type in it', (tester) async {
      var pressed = 0;
      await show(
        tester,
        TypedField(
          label: 'Mot de passe',
          value: '',
          onPressed: () => pressed++,
        ),
      );

      await tester.tap(find.byType(TypedField));

      expect(pressed, 1);
    });
  });

  group('the keyboard of addresses', () {
    testWidgets('has keys that show case', (tester) async {
      String? typed;
      await show(
        tester,
        TypingKeyboard(
          rows: [
            [
              TypingKey('a', onPressed: () => typed = 'a'),
              TypingKey('B', onPressed: () => typed = 'B'),
            ],
          ],
        ),
      );

      expect(find.text('a'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      expect(tester.getSize(find.byType(TypingKey).first), const Size(64, 66));
      await tester.tap(find.text('B'));
      expect(typed, 'B');
    });

    testWidgets('fits eleven keys in a row, or four wide ones', (tester) async {
      await show(
        tester,
        TypingKeyboard(
          rows: [
            [
              for (var index = 0; index < 11; index++)
                TypingKey('$index', onPressed: () {}),
            ],
            [
              for (final label in ['http://', '.com', '.net', 'Tout effacer'])
                TypingKey(
                  label,
                  width: TypingKeyboard.keyWidth(4),
                  onPressed: () {},
                ),
            ],
          ],
        ),
      );

      final keyboard = tester.getRect(find.byType(TypingKeyboard));
      expect(keyboard.width, TypingKeyboard.width);
      expect(tester.getRect(find.text('10')).center.dx, closeTo(768, 1));
      expect(
        tester.getTopRight(find.byType(TypingKey).last).dx,
        closeTo(keyboard.right, 1),
      );
      expect(
        tester.getTopLeft(find.byType(TypingKey).at(11)).dy -
            tester.getTopLeft(find.byType(TypingKey).first).dy,
        76,
      );
    });

    testWidgets('has keys that draw, and say what they do', (tester) async {
      final semantics = tester.ensureSemantics();
      await show(
        tester,
        TypingKey.icon(
          ScreenOneIcons.shift,
          label: 'Majuscules',
          on: true,
          onPressed: () {},
        ),
      );

      expect(find.byType(ScreenOneIcon), findsOneWidget);
      expect(find.bySemanticsLabel('Majuscules'), findsOneWidget);
      semantics.dispose();
    });
  });

  testWidgets('« Saisir à la télécommande » places each part', (tester) async {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await show(
      tester,
      SizedBox(
        width: 1920,
        height: 1080,
        child: EntryLayout(
          title: 'Saisir à la télécommande',
          tabs: const [SizedBox(key: Key('tab'), width: 10, height: 10)],
          fields: [
            TypedField(
              label: 'Adresse du serveur',
              value: '',
              onPressed: () {},
            ),
          ],
          keyboard: const SizedBox(key: Key('keyboard'), width: 10, height: 10),
          actions: const SizedBox(key: Key('actions'), width: 10, height: 10),
          notification: const NotificationToast('Il manque', visible: true),
        ),
      ),
    );

    Offset at(Finder finder) =>
        tester.getTopLeft(finder) - tester.getTopLeft(find.byType(EntryLayout));

    expect(at(find.text('Saisir à la télécommande')), const Offset(120, 196));
    expect(at(find.byKey(const Key('tab'))), const Offset(104, 290));
    expect(at(find.byType(TypedField)), const Offset(102, 384));
    expect(tester.getSize(find.byType(TypedField)).width, 816);
    expect(at(find.byKey(const Key('keyboard'))), const Offset(1000, 300));
    expect(at(find.byKey(const Key('actions'))), const Offset(120, 930));
    expect(at(find.byType(NotificationToast)).dy, 56);
  });
}

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

/// Lays the screens out on a surface as large as the board.
Future<void> _onBoard(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(1920, 1080));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

void main() {
  Iterable<BoxDecoration> circles(WidgetTester tester, Finder of) => tester
      .widgetList<Container>(
        find.descendant(
          of: of,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Container &&
                (widget.decoration as BoxDecoration?)?.shape == BoxShape.circle,
          ),
        ),
      )
      .map((container) => container.decoration! as BoxDecoration);

  bool ringed(WidgetTester tester, Finder of) => circles(tester, of).any(
    (circle) => circle.boxShadow!.any(
      (shadow) => shadow.color == ScreenOneColors.selection,
    ),
  );

  group('the face of a profile', () {
    testWidgets('shows its initial in its color, at its size', (tester) async {
      await show(
        tester,
        const AvatarFace(name: 'léo', color: AvatarColor.teal, diameter: 168),
      );

      expect(find.text('L'), findsOneWidget);
      expect(tester.getSize(find.byType(AvatarFace)), const Size(168, 168));
      expect(
        tester.widget<Text>(find.text('L')).style?.fontSize,
        ScreenOnePictureText.initial.fontSize! * 168 / 124,
      );
      final light =
          circles(tester, find.byType(AvatarFace)).single.gradient!
              as RadialGradient;
      expect(light.colors, [AvatarColor.teal.light, AvatarColor.teal.deep]);
    });

    testWidgets('casts no shadow with light effects', (tester) async {
      await show(
        tester,
        const AvatarFace(name: 'Léo', color: AvatarColor.teal),
        level: EffectsLevel.light,
      );

      expect(
        circles(tester, find.byType(AvatarFace)).single.boxShadow,
        isEmpty,
      );
    });

    testWidgets('shows nothing for an empty name', (tester) async {
      await show(tester, const AvatarFace(name: '', color: AvatarColor.red));

      expect(find.text(''), findsOneWidget);
    });
  });

  group('the avatar of the menu', () {
    testWidgets('opens what it opens, and grows in a white ring', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final node = FocusNode();
      addTearDown(node.dispose);
      var pressed = 0;
      await show(
        tester,
        MenuAvatar(
          name: 'Camille',
          color: AvatarColor.gold,
          label: 'Changer de profil',
          focusNode: node,
          onPressed: () => pressed++,
        ),
      );

      expect(find.text('C'), findsOneWidget);
      expect(ringed(tester, find.byType(MenuAvatar)), isFalse);

      node.requestFocus();
      await tester.pumpAndSettle();
      expect(ringed(tester, find.byType(MenuAvatar)), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(pressed, 1);
      expect(find.bySemanticsLabel('Changer de profil'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('a color of the editor', () {
    testWidgets('says it is the one chosen, and is chosen when pressed', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      var pressed = 0;
      await show(
        tester,
        AvatarSwatch(
          color: AvatarColor.violet,
          label: 'Violet',
          chosen: true,
          onPressed: () => pressed++,
        ),
      );

      expect(
        tester.getSemantics(find.byType(AvatarSwatch)),
        isSemantics(label: 'Violet', isChecked: true),
      );
      // The soft ring of the color chosen, not the white one.
      expect(ringed(tester, find.byType(AvatarSwatch)), isFalse);
      expect(
        circles(tester, find.byType(AvatarSwatch)).single.boxShadow,
        isNotEmpty,
      );
      await tester.tap(find.byType(AvatarSwatch));
      expect(pressed, 1);
      semantics.dispose();
    });

    testWidgets('shows no ring when neither chosen nor selected', (
      tester,
    ) async {
      await show(
        tester,
        const AvatarSwatch(
          color: AvatarColor.green,
          label: 'Vert',
          onPressed: null,
        ),
      );

      expect(
        circles(tester, find.byType(AvatarSwatch)).single.boxShadow,
        isEmpty,
      );
    });
  });

  group('the keys of the parental code', () {
    testWidgets('type each digit, erase, and start on 5', (tester) async {
      final start = FocusNode();
      addTearDown(start.dispose);
      final typed = <int>[];
      var erased = 0;
      await show(
        tester,
        PinPad(
          onDigit: typed.add,
          onErase: () => erased++,
          eraseLabel: 'Effacer',
          start: start,
        ),
      );

      expect(tester.getSize(find.byType(PinPad)), PinPad.size);
      for (final digit in [1, 0, 9]) {
        await tester.tap(find.text('$digit'));
      }
      await tester.tap(find.bySemanticsLabel('Effacer'));
      expect(typed, [1, 0, 9]);
      expect(erased, 1);

      start.requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(typed.last, 5);
      // Laid out three in a row: 8 is under 5.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(typed.last, 8);
    });
  });

  group('the panel of the parental code', () {
    Widget panel({
      required bool open,
      int filled = 0,
      String? error,
      int attempt = 0,
    }) => SizedBox(
      width: 1920,
      height: 1080,
      child: PinPanel(
        open: open,
        title: 'Code parental',
        text: 'Tapez le code.',
        filled: filled,
        error: error,
        attempt: attempt,
        pad: PinPad(onDigit: (_) {}, onErase: () {}, eraseLabel: 'Effacer'),
      ),
    );

    testWidgets('is out of sight, and of reach, closed', (tester) async {
      await show(tester, panel(open: false));
      await tester.pumpAndSettle();

      expect(find.text('Code parental'), findsNothing);
    });

    testWidgets('shows its title, its dots and the keys, open', (tester) async {
      await show(tester, panel(open: true, filled: 3));
      await tester.pumpAndSettle();

      expect(find.text('Code parental'), findsOneWidget);
      expect(find.text('Tapez le code.'), findsOneWidget);
      expect(tester.widget<PinDots>(find.byType(PinDots)).filled, 3);
      expect(find.byType(PinKey), findsNWidgets(11));
      expect(
        tester.getTopRight(find.byType(PinPanel)).dx -
            tester.getTopLeft(find.text('Code parental')).dx,
        SidePanel.width - 64,
      );
    });

    testWidgets('says a wrong code, and shakes its dots at each', (
      tester,
    ) async {
      await show(tester, panel(open: true));
      await tester.pumpAndSettle();
      final dots = tester.getTopLeft(find.byType(PinDots));

      await show(
        tester,
        panel(open: true, error: 'Code incorrect', attempt: 1),
      );
      await tester.pump(ScreenOneMotion.pinShake * 0.1);

      expect(tester.getTopLeft(find.byType(PinDots)), isNot(dots));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byType(PinDots)), dots);
      final error = tester.widget<AnimatedOpacity>(
        find.ancestor(
          of: find.text('Code incorrect'),
          matching: find.byType(AnimatedOpacity),
        ),
      );
      expect(error.opacity, 1);
    });
  });

  group('the field of a name', () {
    testWidgets('shows the name large, with a caret while typed in', (
      tester,
    ) async {
      await show(
        tester,
        SizedBox(
          width: 600,
          child: TypedField.name(
            label: 'Nom',
            value: 'Camille',
            active: true,
            onPressed: () {},
          ),
        ),
      );
      await tester.pump();

      expect(
        tester.widget<Text>(find.text('Camille')).style,
        ScreenOneFirstLaunchText.nameValue,
      );
      expect(tester.getSize(find.byType(TypedField)).height, 112);
    });
  });

  group('the layouts', () {
    testWidgets('of the profiles lay out the title, avatars and rows', (
      tester,
    ) async {
      await _onBoard(tester);
      await show(
        tester,
        SizedBox(
          width: 1920,
          height: 1080,
          child: ProfilesLayout(
            title: 'Un profil par personne',
            avatars: [
              Avatar(
                name: 'Camille',
                color: AvatarColor.gold,
                diameter: ProfilesLayout.avatarDiameter,
                onPressed: () {},
              ),
              Avatar.add(
                label: 'Ajouter',
                diameter: ProfilesLayout.avatarDiameter,
                onPressed: () {},
              ),
            ],
            rows: [
              SettingRow(
                label: 'Contenus pour adultes',
                end: SettingEnd.lock,
                onPressed: () {},
              ),
            ],
            actions: const Text('Continuer'),
            notification: const NotificationToast('Profil créé', visible: true),
          ),
        ),
      );

      expect(tester.getTopLeft(find.text('Un profil par personne')).dx, 120);
      expect(
        tester.getTopLeft(find.text('Ajouter')).dx -
            tester.getTopLeft(find.text('Camille')).dx,
        greaterThan(ProfilesLayout.avatarDiameter),
      );
      expect(find.text('Contenus pour adultes'), findsOneWidget);
      expect(find.text('Continuer'), findsOneWidget);
      expect(find.text('Profil créé'), findsOneWidget);
    });

    testWidgets('of the editor lay out every part', (tester) async {
      await _onBoard(tester);
      await show(
        tester,
        SizedBox(
          width: 1920,
          height: 1080,
          child: ProfileEditorLayout(
            title: 'Nouveau profil',
            face: const AvatarFace(
              name: 'Léo',
              color: AvatarColor.teal,
              diameter: ProfileEditorLayout.faceDiameter,
            ),
            name: TypedField.name(label: 'Nom', value: 'Léo', onPressed: () {}),
            colorLabel: 'Couleur',
            colors: [
              for (final color in AvatarColor.values)
                AvatarSwatch(color: color, label: color.name, onPressed: () {}),
            ],
            kid: SettingRow(
              label: 'Profil enfant',
              value: 'Jusqu’à 10 ans',
              onPressed: () {},
            ),
            kidText: 'Programmes -10 ans et chaînes Jeunesse.',
            keyboard: const Text('Clavier'),
            actions: const Text('Enregistrer'),
            notification: const NotificationToast('Profil créé', visible: true),
          ),
        ),
      );

      expect(find.byType(AvatarSwatch), findsNWidgets(8));
      expect(tester.getTopLeft(find.text('Clavier')), const Offset(1000, 312));
      for (final text in [
        'Nouveau profil',
        'Couleur',
        'Profil enfant',
        'Programmes -10 ans et chaînes Jeunesse.',
        'Enregistrer',
        'Profil créé',
      ]) {
        expect(find.text(text), findsOneWidget);
      }
    });

    testWidgets('of « Qui regarde ? » center everything', (tester) async {
      await _onBoard(tester);
      await show(
        tester,
        SizedBox(
          width: 1920,
          height: 1080,
          child: WhoIsWatchingLayout(
            title: 'Qui regarde ?',
            avatars: [
              for (final name in ['Camille', 'Léo'])
                Avatar(
                  name: name,
                  color: AvatarColor.blue,
                  diameter: WhoIsWatchingLayout.avatarDiameter,
                  onPressed: () {},
                ),
            ],
            manage: const Text('Gérer les profils'),
            background: const BlurredPicture(image: null),
            notification: const NotificationToast('Bonjour', visible: true),
          ),
        ),
      );

      expect(tester.getCenter(find.text('Gérer les profils')).dx, 960);
      final first = tester.getCenter(find.byType(Avatar).first).dx;
      final last = tester.getCenter(find.byType(Avatar).last).dx;
      expect((first + last) / 2, closeTo(960, 1e-6));
      expect(find.text('Bonjour'), findsOneWidget);
    });
  });

  group('a blurred picture', () {
    testWidgets('shows the picture once blurred, and only the dark '
        'background without one', (tester) async {
      await show(
        tester,
        const SizedBox(
          width: 1920,
          height: 1080,
          child: BlurredPicture(image: TestPicture(width: 780, height: 439)),
        ),
      );
      await tester.pumpAndSettle();

      final picture = tester.renderObject<RenderImage>(find.byType(RawImage));
      expect(picture.image, isNotNull);

      await show(
        tester,
        const SizedBox(
          width: 1920,
          height: 1080,
          child: BlurredPicture(image: TestPicture(width: 400, height: 225)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RawImage), findsOneWidget);

      await show(
        tester,
        const SizedBox(
          width: 1920,
          height: 1080,
          child: BlurredPicture(image: TestPicture(fails: true)),
        ),
      );
      await tester.pumpAndSettle();
      await show(
        tester,
        const SizedBox(
          width: 1920,
          height: 1080,
          child: BlurredPicture(image: null),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BlurredPicture), findsOneWidget);
    });
  });

  group('the menu layout', () {
    testWidgets('shows its corner with the menu', (tester) async {
      await _onBoard(tester);
      Widget layout({required bool shown}) => SizedBox(
        width: 1920,
        height: 1080,
        child: MenuLayout(
          menuShown: shown,
          hintShown: false,
          hint: const UpHint('Menu'),
          menu: const Text('Accueil'),
          corner: const Text('C'),
          page: const Text('La page'),
        ),
      );
      double opacity() => tester
          .widget<AnimatedOpacity>(
            find.ancestor(
              of: find.text('C'),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity;

      await show(tester, layout(shown: false));
      await tester.pumpAndSettle();
      expect(opacity(), 0);

      await show(tester, layout(shown: true));
      await tester.pumpAndSettle();
      expect(opacity(), 1);
      expect(
        tester.getTopRight(find.text('C')).dx,
        1920 - ScreenOneSpace.screenMargin,
      );
    });
  });
}

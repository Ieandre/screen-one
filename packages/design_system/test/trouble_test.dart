import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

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
      SizedBox(width: 1920, height: 1080, child: child),
      level: level,
    );
  }

  String label(int seconds) => 'Nouvel essai automatique dans $seconds s';

  group('a trouble screen', () {
    testWidgets('says what was watched, what is happening, and what to do', (
      tester,
    ) async {
      var pressed = 0;
      await onScreen(
        tester,
        TroubleScreen(
          watched: const TroubleWatched(
            logo: ChannelLogo(name: 'TF1'),
            title: '1 · TF1',
            subtitle: 'HPI · 21:10 – 22:05',
          ),
          title: 'TF1 ne répond pas',
          text: 'Ses 3 versions ont été essayées.',
          buttons: [
            GlassButton(
              label: 'Réessayer',
              selected: true,
              onPressed: () => pressed++,
            ),
            GlassButton.discreet(
              label: 'Détails',
              selected: false,
              onPressed: () {},
            ),
          ],
          footer: const TroubleNote('Vérifié toutes les heures.'),
        ),
      );

      for (final text in [
        '1 · TF1',
        'HPI · 21:10 – 22:05',
        'TF1 ne répond pas',
        'Ses 3 versions ont été essayées.',
        'Vérifié toutes les heures.',
      ]) {
        expect(find.text(text), findsOneWidget);
      }
      expect(
        tester.getTopLeft(find.text('TF1 ne répond pas')).dx,
        ScreenOneSpace.screenMargin,
      );
      final logo = tester.getRect(find.byType(FittedBox));
      expect((logo.left, logo.top), (ScreenOneSpace.screenMargin, 64.0));
      expect(logo.size, const Size(200, 112));

      await tester.tap(find.text('Réessayer'));
      expect(pressed, 1);
    });

    testWidgets('without a programme, says the channel alone', (tester) async {
      await onScreen(
        tester,
        const TroubleScreen(
          watched: TroubleWatched(title: 'TF1', subtitle: ''),
          title: 'TF1 ne répond pas',
          text: '',
          buttons: [],
        ),
      );

      expect(find.byType(FittedBox), findsNothing);
      expect(
        find.descendant(
          of: find.byType(TroubleWatched),
          matching: find.byType(Text),
        ),
        findsOneWidget,
      );
    });
  });

  group('a button selected by its screen', () {
    testWidgets('never takes the focus; a tap presses it', (tester) async {
      var pressed = 0;
      await show(
        tester,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlassButton(
              label: 'Réessayer',
              selected: false,
              onPressed: () => pressed++,
            ),
          ],
        ),
      );

      expect(Focus.of(tester.element(find.text('Réessayer'))).hasFocus, false);
      expect(
        tester.getSemantics(find.byType(GlassButton)),
        matchesSemantics(
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          hasSelectedState: true,
          hasTapAction: true,
          label: 'Réessayer',
        ),
      );
      await tester.tap(find.text('Réessayer'));
      expect(pressed, 1);
    });

    testWidgets('looks selected when its screen says so', (tester) async {
      Widget button({required bool selected}) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlassButton(label: 'Guide TV', selected: selected, onPressed: () {}),
        ],
      );
      await show(tester, button(selected: false));
      final rest = tester.getSize(find.byType(GlassButton));

      await show(tester, button(selected: true));
      await tester.pumpAndSettle();

      final grown = tester
          .getRect(
            find
                .descendant(
                  of: find.byType(GlassButton),
                  matching: find.byType(Transform),
                )
                .first,
          )
          .size;
      expect(grown.width, greaterThanOrEqualTo(rest.width));
      expect(
        tester.getSemantics(find.byType(GlassButton)),
        matchesSemantics(
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
          label: 'Guide TV',
        ),
      );
    });
  });

  group('the countdown of a trouble', () {
    testWidgets('says the seconds left, fills its bar, then tries again', (
      tester,
    ) async {
      var done = 0;
      await show(
        tester,
        TroubleRetry(
          every: const Duration(seconds: 3),
          label: label,
          onDone: () => done++,
        ),
      );
      double fill() => tester
          .widget<AnimatedFractionallySizedBox>(
            find.byType(AnimatedFractionallySizedBox),
          )
          .widthFactor!;

      expect(find.text(label(3)), findsOneWidget);
      expect(fill(), 0);

      await tester.pump(const Duration(seconds: 1));
      expect(find.text(label(2)), findsOneWidget);
      expect(fill(), closeTo(1 / 3, 0.001));

      await tester.pump(const Duration(seconds: 2));
      expect(done, 1);
      expect(find.text(label(0)), findsOneWidget);
      expect(fill(), 1);

      // Once is enough.
      await tester.pump(const Duration(seconds: 5));
      expect(done, 1);
    });

    testWidgets('fills its bar at once with fewer effects', (tester) async {
      await show(
        tester,
        TroubleRetry(every: const Duration(seconds: 30), label: label),
        level: EffectsLevel.light,
      );

      expect(
        tester
            .widget<AnimatedFractionallySizedBox>(
              find.byType(AnimatedFractionallySizedBox),
            )
            .duration,
        Duration.zero,
      );
    });
  });

  group('the details of a trouble', () {
    const details = TroubleDetails(
      title: 'Détails',
      text: 'À transmettre à votre fournisseur si le problème dure.',
      lines: [
        (label: 'Chaîne', value: 'TF1 · 3 versions essayées'),
        (label: 'FHD', value: 'Pas de réponse'),
      ],
      hint: 'Retour pour fermer',
    );

    testWidgets('list what is known, and how to close them', (tester) async {
      await onScreen(tester, const SlidingPanel(child: details));
      await tester.pumpAndSettle();

      for (final text in [
        'Détails',
        'Chaîne',
        'TF1 · 3 versions essayées',
        'FHD',
        'Pas de réponse',
        'Retour pour fermer',
      ]) {
        expect(find.text(text), findsOneWidget);
      }
      expect(
        tester.getBottomLeft(find.text('Retour pour fermer')),
        const Offset(1920 - SlidingPanel.width + 72, 1080 - 64),
      );
    });

    testWidgets('cast their shadow with full effects only', (tester) async {
      List<BoxShadow>? shadow() =>
          (tester
                      .widget<DecoratedBox>(
                        find
                            .descendant(
                              of: find.byType(TroubleDetails),
                              matching: find.byType(DecoratedBox),
                            )
                            .first,
                      )
                      .decoration
                  as BoxDecoration)
              .boxShadow;

      await onScreen(tester, details);
      expect(shadow(), isNotEmpty);

      await onScreen(tester, details, level: EffectsLevel.light);
      expect(shadow(), isNull);
    });
  });

  group('a live channel', () {
    LiveLayout layout({Widget? trouble}) => LiveLayout(
      bannerShown: false,
      header: const SizedBox.shrink(),
      banner: const SizedBox.shrink(),
      trouble: trouble,
    );

    testWidgets('shows its trouble rising and fading in, then out', (
      tester,
    ) async {
      const trouble = TroubleScreen(
        title: 'Connexion perdue',
        text: '',
        buttons: [],
      );
      double opacity() => tester
          .widget<AnimatedOpacity>(
            find
                .ancestor(
                  of: find.byType(TroubleScreen),
                  matching: find.byType(AnimatedOpacity),
                )
                .first,
          )
          .opacity;

      await onScreen(tester, layout());
      expect(find.byType(TroubleScreen), findsNothing);

      await onScreen(tester, layout(trouble: trouble));
      expect(opacity(), 1);
      await tester.pump(ScreenOneMotion.troubleFade ~/ 2);
      final rising = tester.getTopLeft(find.text('Connexion perdue')).dy;
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('Connexion perdue')).dy,
        lessThan(rising),
      );

      await onScreen(tester, layout());
      expect(find.text('Connexion perdue'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Connexion perdue'), findsNothing);
    });
  });

  testWidgets('a trouble page lies over the background, its details and '
      'its notification over it', (tester) async {
    await onScreen(
      tester,
      const TroublePage(
        trouble: TroubleScreen(
          watched: TroubleWatched(title: 'Votre abonnement'),
          title: 'Votre abonnement a expiré',
          text: 'Renouvelez-le auprès de votre fournisseur.',
          buttons: [],
        ),
        details: SlidingPanel(),
        notification: NotificationToast(
          'L’abonnement est toujours expiré',
          visible: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Votre abonnement'), findsOneWidget);
    expect(find.text('Votre abonnement a expiré'), findsOneWidget);
    expect(find.byType(SlidingPanel), findsOneWidget);
    final toast = tester.getRect(find.byType(NotificationToast));
    expect(toast.top, 60);
    expect(toast.center.dx, 960);
    final background = tester.widget<ColoredBox>(
      find
          .descendant(
            of: find.byType(TroublePage),
            matching: find.byType(ColoredBox),
          )
          .first,
    );
    expect(background.color, ScreenOneColors.background);
  });

  testWidgets('a trouble page goes without details nor notification', (
    tester,
  ) async {
    await onScreen(
      tester,
      const TroublePage(
        trouble: TroubleScreen(title: 'Expiré', text: '', buttons: []),
      ),
    );

    expect(find.byType(SlidingPanel), findsNothing);
    expect(find.byType(NotificationToast), findsNothing);
    expect(find.text('Expiré'), findsOneWidget);
  });
}

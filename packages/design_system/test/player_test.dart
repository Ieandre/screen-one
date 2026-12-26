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

  double opacityOf(WidgetTester tester, Finder finder) => tester
      .widget<AnimatedOpacity>(
        find.ancestor(of: finder, matching: find.byType(AnimatedOpacity)).first,
      )
      .opacity;

  group('the veils of the player', () {
    testWidgets('darken the top and bottom with the controls, and the video '
        'in pause', (tester) async {
      await onScreen(tester, const PlayerShade(controls: true, paused: false));
      final veils = find.byType(AnimatedOpacity);
      expect(tester.widget<AnimatedOpacity>(veils.first).opacity, 0);
      expect(tester.widget<AnimatedOpacity>(veils.last).opacity, 1);

      await onScreen(tester, const PlayerShade(controls: false, paused: true));
      expect(tester.widget<AnimatedOpacity>(veils.first).opacity, 1);
      expect(tester.widget<AnimatedOpacity>(veils.last).opacity, 0);
    });

    testWidgets('darken towards the next episode at the end of one', (
      tester,
    ) async {
      await onScreen(tester, const EndingShade(shown: false));
      expect(
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
        0,
      );

      await onScreen(tester, const EndingShade(shown: true));
      expect(
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
        1,
      );
      // Nothing blurs the video: Android draws it under the app.
      expect(find.byType(BackdropFilter), findsNothing);
    });
  });

  group('the title of the player', () {
    testWidgets('is the name, without a logo, then the episode', (
      tester,
    ) async {
      await show(
        tester,
        const PlayerTitle(title: 'Dark', line: 'S3 · É2 · Le Pacte'),
      );
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('S3 · É2 · Le Pacte'), findsOneWidget);
    });

    testWidgets('is the logo, decoded at the size it is shown', (tester) async {
      await show(
        tester,
        const PlayerTitle(
          title: 'Dark',
          logo: TestPicture(width: 314, height: 114),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Dark'), findsNothing);
      expect(find.bySemanticsLabel('Dark'), findsOneWidget);
      final logo = tester.widget<RawImage>(find.byType(RawImage));
      expect(logo.width, 320);
      expect(logo.height, 40);
    });

    testWidgets('is the name when the logo cannot be loaded', (tester) async {
      await show(
        tester,
        const PlayerTitle(title: 'Dark', logo: TestPicture(fails: true)),
      );
      await tester.pump();

      expect(tester.takeException(), isA<StateError>());
      expect(find.text('Dark'), findsOneWidget);
    });
  });

  testWidgets('the clock tells the time, and when the title ends', (
    tester,
  ) async {
    await show(tester, const PlayerClock(time: '21:34', end: 'Fin à 22:27'));
    expect(find.text('21:34'), findsOneWidget);
    expect(find.text('Fin à 22:27'), findsOneWidget);

    await show(tester, const PlayerClock(time: '21:34'));
    expect(find.textContaining('Fin'), findsNothing);
  });

  group('the panel « Audio et sous-titres »', () {
    TrackPanel panel({
      int rows = 3,
      int? selectedAudio,
      int? selectedSubtitles,
      Widget? sync,
      VoidCallback? onPressed,
    }) => TrackPanel(
      title: 'Audio et sous-titres',
      audioTitle: 'Audio',
      subtitlesTitle: 'Sous-titres',
      selectedAudio: selectedAudio,
      selectedSubtitles: selectedSubtitles,
      audio: [
        TrackRow(
          label: 'Français',
          sub: 'Dolby Digital 5.1',
          chosen: true,
          selected: selectedAudio == 0,
          onPressed: onPressed,
        ),
        const TrackRow(label: 'Anglais', sub: 'Stéréo'),
      ],
      subtitles: [
        for (var i = 0; i < rows; i++)
          TrackRow(
            label: 'Langue $i',
            sub: 'Complets',
            selected: selectedSubtitles == i,
          ),
      ],
      sync: sync,
    );

    testWidgets('shows both columns, a check on what plays', (tester) async {
      var pressed = 0;
      await onScreen(
        tester,
        SlidingPanel(
          panelWidth: PlayerLayout.trackPanelWidth,
          child: panel(selectedAudio: 0, onPressed: () => pressed++),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Audio'), findsOneWidget);
      expect(find.text('Sous-titres'), findsOneWidget);
      expect(
        tester.getSize(find.byType(TrackPanel)).width,
        PlayerLayout.trackPanelWidth,
      );
      // A single check: the sound that plays.
      final check = find.byWidgetPredicate(
        (widget) =>
            widget is ScreenOneIcon && widget.shape == ScreenOneIcons.check,
      );
      expect(check, findsOneWidget);
      expect(
        find.ancestor(of: check, matching: find.byType(TrackRow)),
        findsOneWidget,
      );
      expect(textColor(tester, 'Français'), ScreenOneColors.onSelection);
      expect(textColor(tester, 'Anglais'), ScreenOneColors.text);

      await tester.tap(find.text('Français'));
      expect(pressed, 1);
      // A tint, never a blur, over the video.
      expect(find.byType(BackdropFilter), findsNothing);
    });

    testWidgets('a heading starts a part of the column', (tester) async {
      await onScreen(tester, const TrackHeading('En ligne'));
      expect(find.byType(Text), findsOneWidget);

      await onScreen(tester, const TrackHeading('En ligne', note: 'Aucun'));
      expect(find.text('En ligne'), findsOneWidget);
      expect(find.text('Aucun'), findsOneWidget);
    });

    testWidgets('« Synchroniser » opens something, and tells the delay', (
      tester,
    ) async {
      await onScreen(
        tester,
        SlidingPanel(
          panelWidth: PlayerLayout.trackPanelWidth,
          child: panel(
            sync: const TrackRow(
              label: 'Synchroniser',
              sub: 'Affichés 0,4 s plus tard',
              subOn: true,
              opens: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ScreenOneIcon && widget.shape == ScreenOneIcons.chevron,
        ),
        findsOneWidget,
      );
      expect(
        textColor(tester, 'Affichés 0,4 s plus tard'),
        ScreenOneColors.champagne,
      );
    });

    testWidgets('keeps the row selected in sight', (tester) async {
      await onScreen(
        tester,
        SlidingPanel(
          panelWidth: PlayerLayout.trackPanelWidth,
          child: panel(rows: 30, selectedSubtitles: 0),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Langue 0')).dy, lessThan(1080));

      await onScreen(
        tester,
        SlidingPanel(
          panelWidth: PlayerLayout.trackPanelWidth,
          child: panel(rows: 30, selectedSubtitles: 29),
        ),
      );
      await tester.pumpAndSettle();
      final last = tester.getBottomLeft(find.text('Langue 29')).dy;
      expect(last, lessThan(1080));
      expect(last, greaterThan(0));
    });
  });

  group('the synchronisation of the subtitles', () {
    test('moves the knob faster near the middle', () {
      expect(SubtitleSync.positionOf(0, 300), 0);
      expect(SubtitleSync.positionOf(300, 300), 1);
      expect(SubtitleSync.positionOf(-300, 300), -1);
      expect(SubtitleSync.positionOf(75, 300), closeTo(0.5, 1e-9));
      expect(SubtitleSync.positionOf(-75, 300), closeTo(-0.5, 1e-9));
      expect(SubtitleSync.positionOf(900, 300), 1);
      expect(SubtitleSync.positionOf(4, 0), 0);
    });

    SubtitleSync sync(double position, {bool barSelected = true}) =>
        SubtitleSync(
          title: 'Synchroniser les sous-titres',
          hint: 'Entrée pour valider · Retour pour annuler',
          earlier: 'Le texte arrive après la voix',
          later: 'Le texte arrive avant la voix',
          position: position,
          value: 'Affichés 0,4 s plus tard',
          barSelected: barSelected,
          buttons: const [GlassButton(label: 'Réécouter', onPressed: _none)],
        );

    testWidgets('lights the side that is set', (tester) async {
      await onScreen(
        tester,
        Align(alignment: Alignment.bottomCenter, child: sync(0)),
      );
      expect(
        textColor(tester, 'Affichés 0,4 s plus tard'),
        ScreenOneColors.text,
      );
      final rest = textColor(tester, 'Le texte arrive avant la voix');
      expect(textColor(tester, 'Le texte arrive après la voix'), rest);

      await onScreen(
        tester,
        Align(alignment: Alignment.bottomCenter, child: sync(0.5)),
      );
      expect(
        textColor(tester, 'Affichés 0,4 s plus tard'),
        ScreenOneColors.champagne,
      );
      expect(
        textColor(tester, 'Le texte arrive avant la voix'),
        ScreenOneColors.text,
      );
      expect(
        textColor(tester, 'Le texte arrive après la voix'),
        isNot(ScreenOneColors.text),
      );
      expect(tester.getSize(find.byType(SubtitleSync)).height, 380);
    });

    testWidgets('lays its knob from one end to the other', (tester) async {
      Future<double> knobAt(double position) async {
        await onScreen(
          tester,
          Align(alignment: Alignment.bottomCenter, child: sync(position)),
        );
        await tester.pumpAndSettle();
        final knob = find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).shape == BoxShape.circle &&
              (widget.decoration as BoxDecoration).color ==
                  ScreenOneColors.selection,
        );
        return tester.getCenter(knob).dx;
      }

      final left = await knobAt(-1);
      final middle = await knobAt(0);
      final right = await knobAt(1);
      expect(middle - left, closeTo(550, 1));
      expect(right - middle, closeTo(550, 1));
      expect(await knobAt(4), right);
    });

    testWidgets('dims its arrows when the buttons have the remote', (
      tester,
    ) async {
      await onScreen(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: sync(0, barSelected: false),
        ),
      );
      final arrow = find.byWidgetPredicate(
        (widget) =>
            widget is ScreenOneIcon && widget.shape == ScreenOneIcons.arrowBack,
      );
      expect(opacityOf(tester, arrow), lessThan(1));

      await onScreen(
        tester,
        Align(alignment: Alignment.bottomCenter, child: sync(0)),
      );
      expect(opacityOf(tester, arrow), 1);
    });
  });

  group('the drawer of the episodes', () {
    Widget drawer(int selected, List<int> built) => EpisodeDrawer(
      title: 'Saison 3',
      count: '40 épisodes',
      episodes: 40,
      selected: selected,
      episode: (context, index) {
        built.add(index);
        return EpisodeThumbnail(
          label: 'Épisode ${index + 1}',
          title: 'Titre ${index + 1}',
          image: null,
          selected: index == selected,
          onPressed: _none,
        );
      },
    );

    testWidgets('builds only the thumbnails in sight', (tester) async {
      final built = <int>[];
      await onScreen(tester, RisingPanel(child: drawer(0, built)));
      expect(find.text('Saison 3'), findsOneWidget);
      expect(find.text('40 épisodes'), findsOneWidget);
      expect(built.toSet().length, lessThan(10));
      expect(built, isNot(contains(30)));

      // It slides to the episode selected, then builds only those around it.
      await onScreen(tester, RisingPanel(child: drawer(30, built)));
      await tester.pumpAndSettle();
      expect(find.text('Épisode 1'), findsNothing);
      expect(
        find.byType(EpisodeThumbnail).evaluate().length,
        lessThanOrEqualTo(10),
      );
      final selected = tester.getTopLeft(find.text('Épisode 31'));
      expect(selected.dx, greaterThanOrEqualTo(0));
      expect(selected.dx, lessThan(1920));
    });

    testWidgets('rises from the bottom, and goes down, then is no longer '
        'built', (tester) async {
      await onScreen(tester, const RisingPanel());
      expect(find.byType(EpisodeDrawer), findsNothing);

      await onScreen(tester, RisingPanel(child: drawer(0, [])));
      await tester.pump(ScreenOneMotion.livePanelSlide ~/ 2);
      final rising = tester.getTopLeft(find.byType(EpisodeDrawer)).dy;
      expect(rising, greaterThan(1080 - EpisodeDrawer.height));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byType(EpisodeDrawer)).dy,
        1080 - EpisodeDrawer.height,
      );

      await onScreen(tester, const RisingPanel());
      await tester.pump(ScreenOneMotion.livePanelSlide ~/ 2);
      // What it showed stays while it goes down.
      expect(find.text('Saison 3'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(EpisodeDrawer), findsNothing);
    });

    testWidgets('shows its thumbnail selected without the focus', (
      tester,
    ) async {
      await show(
        tester,
        const EpisodeThumbnail(
          label: 'Épisode 2',
          title: 'Le Pacte',
          image: null,
          selected: true,
          onPressed: _none,
        ),
      );
      await tester.pumpAndSettle();
      expect(textColor(tester, 'Épisode 2'), ScreenOneColors.champagne);

      await show(
        tester,
        const EpisodeThumbnail(
          label: 'Épisode 2',
          title: 'Le Pacte',
          image: null,
          selected: false,
          onPressed: _none,
        ),
      );
      await tester.pumpAndSettle();
      expect(textColor(tester, 'Épisode 2'), ScreenOneColors.textHint);
    });
  });

  group('the end of an episode', () {
    NextEpisodeCard card({
      double countdown = 0.2,
      int selected = 0,
      VoidCallback? onPlay,
      VoidCallback? onCredits,
    }) => NextEpisodeCard(
      heading: 'Épisode suivant',
      image: const TestPicture(width: 768, height: 432),
      meta: 'S3 · É3 · 59 min',
      title: 'Le Retour',
      overview: 'Ce qui a commencé finit.',
      playLabel: 'Lire maintenant',
      count: '8 s',
      countdown: countdown,
      creditsLabel: 'Regarder le générique',
      selected: selected,
      onPlay: onPlay,
      onCredits: onCredits,
    );

    testWidgets('shows the next episode, and its two buttons', (tester) async {
      var played = 0;
      var credits = 0;
      await onScreen(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: card(onPlay: () => played++, onCredits: () => credits++),
        ),
      );
      await tester.pumpAndSettle();
      for (final text in [
        'Épisode suivant',
        'S3 · É3 · 59 min',
        'Le Retour',
        'Ce qui a commencé finit.',
        'Lire maintenant',
        '8 s',
        'Regarder le générique',
      ]) {
        expect(find.text(text), findsOneWidget);
      }
      expect(
        tester.getSize(find.byType(NextEpisodeCard)).width,
        NextEpisodeCard.width,
      );
      final play = find
          .ancestor(
            of: find.text('Lire maintenant'),
            matching: find.byType(AnimatedContainer),
          )
          .first;
      for (final text in ['Lire maintenant', '8 s']) {
        expect(
          tester.getCenter(find.text(text)).dy,
          closeTo(tester.getCenter(play).dy, 1),
          reason: '$text sits in the middle of its button',
        );
      }

      await tester.tap(find.text('Lire maintenant'));
      await tester.tap(find.text('Regarder le générique'));
      expect((played, credits), (1, 1));
      expect(textColor(tester, 'Regarder le générique'), ScreenOneColors.text);

      await onScreen(
        tester,
        Align(alignment: Alignment.topLeft, child: card(selected: 1)),
      );
      await tester.pumpAndSettle();
      expect(
        textColor(tester, 'Regarder le générique'),
        ScreenOneColors.onSelection,
      );
    });

    testWidgets('fills « Lire maintenant » as the countdown runs', (
      tester,
    ) async {
      double fill() => tester
          .getSize(
            find.byWidgetPredicate(
              (widget) =>
                  widget is ColoredBox &&
                  widget.color == const Color(0x52FFFFFF),
            ),
          )
          .width;

      await onScreen(
        tester,
        Align(alignment: Alignment.topLeft, child: card(countdown: 0)),
      );
      await tester.pumpAndSettle();
      expect(fill(), 0);

      await onScreen(
        tester,
        Align(alignment: Alignment.topLeft, child: card(countdown: 0.5)),
      );
      await tester.pump(ScreenOneMotion.countdownStep ~/ 2);
      final halfway = fill();
      expect(halfway, greaterThan(0));
      await tester.pumpAndSettle();
      expect(fill(), greaterThan(halfway));
      expect(fill(), closeTo(NextEpisodeCard.width / 2, 1));
    });

    testWidgets('tells the end credits and the episode', (tester) async {
      await show(
        tester,
        const EndCredits(label: 'Générique de fin', line: 'S3 · É2 · Le Pacte'),
      );
      expect(find.text('Générique de fin'), findsOneWidget);
      expect(find.text('S3 · É2 · Le Pacte'), findsOneWidget);
    });
  });

  group('the buttons over the video', () {
    testWidgets('are glass without blur, selected as asked', (tester) async {
      await show(
        tester,
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            RoundButton(
              icon: ScreenOneIcons.pause,
              label: 'Pause',
              size: RoundButtonSize.player,
              overVideo: true,
              selected: true,
              onPressed: _none,
            ),
            RoundButton(
              icon: ScreenOneIcons.back10,
              label: 'Reculer de 10 secondes',
              size: RoundButtonSize.player,
              overVideo: true,
              selected: false,
              onPressed: _none,
            ),
            GlassButton(
              label: 'Remettre à zéro',
              overVideo: true,
              onPressed: _none,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      for (final glass in tester.widgetList<Glass>(find.byType(Glass))) {
        expect(glass.overVideo, isTrue);
      }
      final sizes = [
        for (final button in tester.widgetList<RoundButton>(
          find.byType(RoundButton),
        ))
          tester.getSize(find.byWidget(button)),
      ];
      // The selected one widens with its label.
      expect(sizes.first.width, greaterThan(sizes.last.width));
      expect(sizes.last, const Size.square(64));
    });
  });

  group('the icons of the player', () {
    test('lie on the board, and the figures of a jump are drawn', () {
      for (final icon in [
        ScreenOneIcons.pause,
        ScreenOneIcons.back10,
        ScreenOneIcons.forward10,
        ScreenOneIcons.back5,
        ScreenOneIcons.episodes,
        ScreenOneIcons.next,
        ScreenOneIcons.more,
        ScreenOneIcons.arrowBack,
        ScreenOneIcons.arrowForward,
      ]) {
        final bounds = icon.path.getBounds();
        expect(bounds.isEmpty, isFalse);
        expect(
          const Rect.fromLTRB(0, 0, 24, 24).contains(bounds.center),
          isTrue,
        );
      }
      for (final icon in [
        ScreenOneIcons.back10,
        ScreenOneIcons.forward10,
        ScreenOneIcons.back5,
      ]) {
        expect(icon.marks, isNotNull);
        expect(icon.marks, same(icon.marks));
      }
      expect(ScreenOneIcons.pause.marks, isNull);
    });

    testWidgets('draw their figures in the color of the icon', (tester) async {
      await show(
        tester,
        const ScreenOneIcon(
          ScreenOneIcons.forward10,
          size: 48,
          color: ScreenOneColors.champagne,
        ),
      );
      final paint = find.descendant(
        of: find.byType(ScreenOneIcon),
        matching: find.byType(CustomPaint),
      );
      expect(
        tester.renderObject(paint),
        paints
          ..path(color: ScreenOneColors.champagne)
          ..path(color: ScreenOneColors.champagne),
      );
    });
  });
}

void _none() {}

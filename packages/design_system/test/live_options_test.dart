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

  const options = LiveOptions(
    title: 'Options de la chaîne',
    rows: [
      LiveOptionRow(label: 'Mes chaînes', value: 'Oui · n° 2', on: true),
      LiveOptionRow(
        label: 'Version',
        sub: 'FHD · HD · SD',
        value: 'Auto · FHD',
        selected: true,
      ),
    ],
  );

  group('the options panel', () {
    testWidgets('slides in from the right, and out, then is no longer built', (
      tester,
    ) async {
      await onScreen(tester, const LiveOptionsPanel(child: options));
      expect(find.text('Options de la chaîne'), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(LiveOptions)),
        const Offset(1920 - LiveOptions.width, 0),
      );

      await onScreen(tester, const LiveOptionsPanel());
      await tester.pump(ScreenOneMotion.livePanelSlide ~/ 2);
      // The rows it had stay while it slides out.
      expect(find.text('Version'), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(LiveOptions)).dx,
        greaterThan(1920 - LiveOptions.width),
      );
      await tester.pump(ScreenOneMotion.livePanelSlide);
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.byType(LiveOptions), findsNothing);

      await onScreen(tester, const LiveOptionsPanel(child: options));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byType(LiveOptions)).dx,
        1920 - LiveOptions.width,
      );
    });

    testWidgets('a tap on the darker screen closes it', (tester) async {
      var dismissed = 0;
      await onScreen(
        tester,
        LiveOptionsPanel(onDismiss: () => dismissed++, child: options),
      );

      await tester.tapAt(const Offset(400, 540));
      expect(dismissed, 1);
    });

    testWidgets('casts its shadow with full effects only', (tester) async {
      List<BoxShadow>? shadow() =>
          (tester
                      .widget<DecoratedBox>(
                        find
                            .descendant(
                              of: find.byType(LiveOptions),
                              matching: find.byType(DecoratedBox),
                            )
                            .first,
                      )
                      .decoration
                  as BoxDecoration)
              .boxShadow;

      await onScreen(tester, options);
      expect(shadow(), isNotEmpty);

      await onScreen(tester, options, level: EffectsLevel.light);
      expect(shadow(), isNull);
    });
  });

  group('an option', () {
    testWidgets('turns white when selected, its value in gold when it is '
        'not the usual one', (tester) async {
      await onScreen(
        tester,
        const Column(
          children: [
            LiveOptionRow(label: 'Audio', value: 'Français'),
            LiveOptionRow(label: 'Sous-titres', value: 'Anglais', on: true),
            LiveOptionRow(
              label: 'Format d’image',
              value: 'Étirer',
              on: true,
              selected: true,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(textColor(tester, 'Audio'), ScreenOneColors.text);
      expect(textColor(tester, 'Français'), const Color(0xB3F5F5F7));
      expect(textColor(tester, 'Anglais'), ScreenOneColors.champagne);
      expect(textColor(tester, 'Format d’image'), ScreenOneColors.onSelection);
      expect(textColor(tester, 'Étirer'), const Color(0xFF9A7130));
      expect(
        tester
            .widgetList<AnimatedScale>(find.byType(AnimatedScale))
            .map((scale) => scale.scale),
        [1, 1, ScreenOneScale.option],
      );
    });

    testWidgets('shows what it holds, when it holds something', (tester) async {
      await onScreen(
        tester,
        const Column(
          children: [
            LiveOptionRow(label: 'Version', sub: 'FHD · HD', value: 'HD'),
            LiveOptionRow(label: 'Mes chaînes', sub: '', value: 'Non'),
          ],
        ),
      );

      expect(find.text('FHD · HD'), findsOneWidget);
      expect(find.byType(Text), findsNWidgets(5));
      expect(
        tester.getSize(find.byType(LiveOptionRow).first).height,
        greaterThan(tester.getSize(find.byType(LiveOptionRow).last).height),
      );
    });

    testWidgets('a tap presses it', (tester) async {
      var pressed = 0;
      await onScreen(
        tester,
        LiveOptionRow(label: 'Audio', onPressed: () => pressed++),
      );

      await tester.tap(find.text('Audio'));
      expect(pressed, 1);
    });
  });

  testWidgets('the technical information shows a line by piece', (
    tester,
  ) async {
    await onScreen(
      tester,
      const Align(
        alignment: Alignment.topLeft,
        child: LiveTechCard(
          title: 'Informations techniques',
          lines: [
            (label: 'Version', value: 'FHD · 1 sur 3 · choix automatique'),
            (label: 'Vidéo', value: 'H.264 · 1920×1080 · 50 i/s'),
          ],
        ),
      ),
    );

    expect(find.text('Informations techniques'), findsOneWidget);
    expect(find.text('Vidéo'), findsOneWidget);
    expect(find.text('H.264 · 1920×1080 · 50 i/s'), findsOneWidget);
    expect(tester.getSize(find.byType(LiveTechCard)).width, LiveTechCard.width);
  });

  group('a live channel', () {
    Widget live({
      bool bannerShown = false,
      List<String> subtitles = const [],
      Widget? technical,
      Widget? options,
    }) => LiveLayout(
      bannerShown: bannerShown,
      header: const SizedBox(),
      banner: const SizedBox(width: 1728, height: 240),
      subtitles: subtitles,
      technical: technical,
      options: options,
    );

    testWidgets('shows its subtitles at the bottom, above the banner while '
        'it is shown', (tester) async {
      await onScreen(tester, live(subtitles: ['Bonsoir.', 'Asseyez-vous.']));
      await tester.pumpAndSettle();
      expect(find.text('Bonsoir.\nAsseyez-vous.'), findsOneWidget);
      expect(tester.getBottomLeft(find.byType(SubtitleLines)).dy, 1080 - 96);

      await onScreen(
        tester,
        live(bannerShown: true, subtitles: ['Bonsoir.', 'Asseyez-vous.']),
      );
      await tester.pumpAndSettle();
      expect(tester.getBottomLeft(find.byType(SubtitleLines)).dy, 1080 - 334);

      await onScreen(tester, live());
      expect(find.byType(SubtitleLines), findsNothing);
    });

    testWidgets('shows the technical information, and the options over '
        'all', (tester) async {
      const card = LiveTechCard(title: 'Informations techniques', lines: []);
      await onScreen(
        tester,
        live(
          technical: card,
          options: const LiveOptionsPanel(child: options),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.byType(LiveTechCard)),
        const Offset(96, 196),
      );
      expect(find.byType(LiveOptions), findsOneWidget);

      await onScreen(tester, live());
      await tester.pump(ScreenOneMotion.techFade ~/ 2);
      expect(find.byType(LiveTechCard), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(LiveTechCard), findsNothing);
    });
  });
}

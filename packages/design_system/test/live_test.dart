import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  Widget banner({double? progress = 0.4, List<String> badges = const []}) =>
      LiveBanner(
        logo: const ChannelLogo(name: 'France 2'),
        numberLabel: 'n° 2',
        liveLabel: 'En direct',
        time: '21:10 – 22:45',
        title: 'Rugby : Toulouse – La Rochelle',
        meta: 'Top 14 · 12e journée',
        badges: badges,
        progress: progress,
        remaining: 'Il reste 58 min',
        nextLabel: 'À suivre',
        next: const [
          (time: '22:45', title: 'Le journal de la nuit'),
          (time: '23:10', title: 'Grand format'),
          (time: '00:30', title: 'Never shown'),
        ],
      );

  group('the banner of a live channel', () {
    testWidgets('shows the programme on air, and two to come', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1920, 400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await show(tester, banner(badges: const ['-12', 'Inédit']));

      expect(tester.getSize(find.byType(LiveBanner)), LiveBanner.size);
      final left = tester.getTopLeft(find.byType(LiveBanner));
      Offset at(String text) => tester.getTopLeft(find.text(text)) - left;
      expect(at('En direct').dx, greaterThan(236 + 44));
      expect(at('Rugby : Toulouse – La Rochelle').dy, 26 + 10);
      expect(find.text('-12'), findsOneWidget);
      expect(find.byType(ProgressLine), findsOneWidget);
      expect(find.text('Le journal de la nuit'), findsOneWidget);
      expect(find.text('Never shown'), findsNothing);
      expect(at('À suivre').dx, LiveBanner.size.width - 500);
      expect(find.byType(LiveDot), findsOneWidget);
    });

    testWidgets('has no line without a programme', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1920, 400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await show(tester, banner(progress: null));

      expect(find.byType(ProgressLine), findsNothing);
      expect(find.text('Il reste 58 min'), findsNothing);
    });

    testWidgets('keeps its dot still with light effects', (tester) async {
      await show(tester, const LiveDot(), level: EffectsLevel.light);
      await tester.pump(ScreenOneMotion.liveDot ~/ 2);

      expect(
        find.descendant(
          of: find.byType(LiveDot),
          matching: find.byType(FadeTransition),
        ),
        findsNothing,
      );
    });
  });

  testWidgets('the card of a number says the channel it reaches', (
    tester,
  ) async {
    await show(
      tester,
      const LiveNumberCard(
        label: 'Mes chaînes · n°',
        number: '1 3 _',
        name: 'BFMTV',
        found: true,
      ),
    );
    expect(textColor(tester, 'BFMTV'), const Color(0xD9F5F5F7));
    expect(tester.getSize(find.byType(LiveNumberCard)).width, 260);

    await show(
      tester,
      const LiveNumberCard(
        label: 'Mes chaînes · n°',
        number: '9 9 _',
        name: 'Aucune chaîne à ce numéro',
        found: false,
      ),
    );
    expect(
      textColor(tester, 'Aucune chaîne à ce numéro'),
      const Color(0x73F5F5F7),
    );
  });

  group('until the picture comes', () {
    testWidgets('shows the name of a channel without a logo', (tester) async {
      await show(tester, const LiveFallback(name: 'Novo19'));

      expect(find.text('Novo19'), findsOneWidget);
    });

    testWidgets('shows the logo, and the name if it cannot load', (
      tester,
    ) async {
      await show(
        tester,
        const LiveFallback(
          name: 'TF1',
          logo: TestPicture(width: 160, height: 60),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RawImage), findsOneWidget);
      expect(find.text('TF1'), findsNothing);

      await show(
        tester,
        const LiveFallback(
          name: 'TF1',
          logo: TestPicture(width: 160, height: 60, fails: true),
        ),
      );
      await tester.pump();
      tester.takeException();
      await tester.pumpAndSettle();
      expect(find.text('TF1'), findsOneWidget);
    });
  });

  group('a live channel', () {
    Future<void> lay(
      WidgetTester tester, {
      required bool bannerShown,
      bool numberTyped = false,
    }) async {
      await tester.binding.setSurfaceSize(const Size(1920, 1080));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        WidgetsApp(
          color: ScreenOneColors.background,
          builder: (context, _) => LiveLayout(
            bannerShown: bannerShown,
            header: const LiveHeader(
              list: 'Mes chaînes',
              position: 'Chaîne 2 sur 31',
              clock: '21:47',
            ),
            banner: const SizedBox(
              key: Key('banner'),
              width: 1728,
              height: 240,
            ),
            fallback: const SizedBox(key: Key('fallback')),
            loading: const SizedBox(key: Key('loading'), width: 84, height: 84),
            numberEntry: numberTyped
                ? const SizedBox(key: Key('number'), width: 260, height: 140)
                : null,
            notification: const SizedBox(
              key: Key('notification'),
              width: 400,
              height: 60,
            ),
          ),
        ),
      );
    }

    Offset at(WidgetTester tester, String key) =>
        tester.getTopLeft(find.byKey(Key(key)));

    testWidgets('lays out the header, the banner and the rest', (tester) async {
      await lay(tester, bannerShown: true, numberTyped: true);
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(find.text('Mes chaînes')), const Offset(96, 60));
      expect(
        tester.getTopRight(find.text('21:47')),
        const Offset(1920 - 96, 58),
      );
      expect(at(tester, 'banner'), const Offset(96, 770));
      expect(at(tester, 'loading'), const Offset(960 - 42, 540 - 42));
      expect(tester.getTopRight(find.byKey(const Key('number'))).dx, 1920 - 96);
      expect(at(tester, 'number').dy, 124);
      expect(at(tester, 'notification').dy, 60);
      expect(find.byKey(const Key('fallback')), findsOneWidget);
    });

    testWidgets('hides the header and the banner, which sinks', (tester) async {
      await lay(tester, bannerShown: false);
      await tester.pumpAndSettle();

      final opacities = tester
          .widgetList<AnimatedOpacity>(find.byType(AnimatedOpacity))
          .map((o) => o.opacity);
      expect(opacities, everyElement(0));
      expect(at(tester, 'banner'), const Offset(96, 770 + 24));
    });
  });

  testWidgets('a notification over the video is tinted, never frosted', (
    tester,
  ) async {
    await show(
      tester,
      const NotificationToast(
        'Version FHD indisponible',
        visible: true,
        overVideo: true,
      ),
    );

    expect(tester.widget<Glass>(find.byType(Glass)).overVideo, isTrue);
  });
}

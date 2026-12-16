import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';
import 'package:screen_one_design_system/src/breathing.dart';
import 'package:screen_one_design_system/src/logo_art.dart';

import 'helpers.dart';

void main() {
  const name = 'Screen One';

  /// The opening of [screen], on a screen of the size of the TV, as the
  /// app does.
  Future<void> open(
    WidgetTester tester, {
    required bool ready,
    Widget screen = const SizedBox.expand(),
    CurtainLanding landing = CurtainLanding.top,
    CurtainWait? wait,
    EffectsLevel level = EffectsLevel.full,
    bool still = false,
  }) async {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WidgetsApp(
        color: ScreenOneColors.background,
        builder: (context, _) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: Effects(
            level: level,
            child: LaunchCurtain(
              name: name,
              landing: landing,
              ready: ready,
              wait: wait,
              child: screen,
            ),
          ),
        ),
      ),
    );
  }

  /// A frame: an animation is done the frame after its last moment.
  const frame = Duration(milliseconds: 16);

  /// Lets the name come out from behind the 1.
  Future<void> nameOut(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(ScreenOneMotion.curtainName + frame);
  }

  /// Lets the curtain go up, once it can, until the logo is in its place.
  Future<void> glide(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
    await tester.pump(ScreenOneMotion.curtainGlide);
  }

  final logo = find.byKey(LaunchCurtain.logoKey);
  final inMiddle = offsetMoreOrLessEquals(
    const Offset(960, 540),
    epsilon: 0.01,
  );
  final atTop = rectMoreOrLessEquals(CurtainLanding.top.rect!, epsilon: 0.01);
  Rect logoRect(WidgetTester tester) => tester.getRect(logo);

  /// The screen's own logo is drawn.
  bool screenLogoDrawn(WidgetTester tester) => find
      .descendant(
        of: find.byType(ScreenOneLogo),
        matching: find.byType(CustomPaint),
      )
      .evaluate()
      .isNotEmpty;

  /// The scale the screen is drawn at, under the curtain.
  double settle(WidgetTester tester) => tester
      .widget<Transform>(
        find
            .ancestor(
              of: find.byKey(const ValueKey('screen')),
              matching: find.byType(Transform),
            )
            .first,
      )
      .transform
      .getMaxScaleOnAxis();

  testWidgets('takes over from Android with S¹ alone in the middle, then '
      'the name comes out from behind the 1', (tester) async {
    await open(tester, ready: false);
    final mark = logoRect(tester);
    expect(mark.height, ScreenOneLogo.largeHeight);
    // S¹ alone is in the middle: the name, to its right, is still hidden.
    final scale = mark.height / LogoArt.height;
    expect(mark.left + LogoArt.symbolWidth * scale / 2, 960);
    expect(mark.center.dy, 540);

    await nameOut(tester);
    final lockup = logoRect(tester);
    expect(lockup.center, inMiddle);
    expect(find.bySemanticsLabel(name), findsOneWidget);
  });

  testWidgets('starts as tall as the S Android drew', (tester) async {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WidgetsApp(
        color: ScreenOneColors.background,
        builder: (context, _) => LaunchCurtain(
          name: name,
          landing: CurtainLanding.top,
          ready: false,
          markHeight: LaunchCurtain.markHeightFor(960),
          child: const SizedBox.expand(),
        ),
      ),
    );
    expect(logoRect(tester).height, CurtainMetrics.markDp * 2);
  });

  testWidgets('stays down until the screen is ready, then the logo glides '
      'to its place and the screen settles', (tester) async {
    await open(
      tester,
      ready: false,
      screen: const SizedBox.expand(
        key: ValueKey('screen'),
        child: Align(
          alignment: Alignment.topLeft,
          child: ScreenOneLogo.small(name),
        ),
      ),
    );
    await nameOut(tester);
    await tester.pump(const Duration(seconds: 5));
    expect(logoRect(tester).center, inMiddle);
    expect(screenLogoDrawn(tester), isFalse);
    expect(settle(tester), CurtainMetrics.settle);

    await open(
      tester,
      ready: true,
      screen: const SizedBox.expand(
        key: ValueKey('screen'),
        child: Align(
          alignment: Alignment.topLeft,
          child: ScreenOneLogo.small(name),
        ),
      ),
    );
    await glide(tester);
    expect(logoRect(tester), atTop);
    expect(screenLogoDrawn(tester), isFalse);

    await tester.pumpAndSettle();
    expect(logo, findsNothing);
    expect(screenLogoDrawn(tester), isTrue);
    expect(settle(tester), 1);
  });

  testWidgets('keeps a skeleton under it still until the opening is over', (
    tester,
  ) async {
    const screen = Center(
      child: Skeleton(
        wait: Duration.zero,
        child: SkeletonBox(width: 300, height: 120),
      ),
    );
    await open(tester, ready: false, screen: screen);
    await nameOut(tester);
    await tester.pump(const Duration(seconds: 5));
    expect(find.byType(Breathing), findsNothing);

    await open(tester, ready: true, screen: screen);
    await glide(tester);
    expect(find.byType(Breathing), findsNothing);

    await tester.pumpAndSettle();
    expect(logo, findsNothing);
    expect(find.byType(Breathing), findsOneWidget);
  });

  testWidgets('lands on the large logo of « Bienvenue »', (tester) async {
    await open(tester, ready: true, landing: CurtainLanding.welcome);
    await nameOut(tester);
    await glide(tester);
    expect(
      logoRect(tester),
      rectMoreOrLessEquals(
        const Rect.fromLTWH(
          ScreenOneSpace.screenMargin,
          WelcomeLayout.logoTop,
          ScreenOneLogo.largeHeight * LogoArt.width / LogoArt.height,
          ScreenOneLogo.largeHeight,
        ),
        epsilon: 0.01,
      ),
    );
    await tester.pumpAndSettle();
    expect(logo, findsNothing);
  });

  testWidgets('waits for the name to come out, even when ready at once', (
    tester,
  ) async {
    await open(tester, ready: true);
    await tester.pump();
    await tester.pump(ScreenOneMotion.curtainName ~/ 2);
    expect(logoRect(tester).center.dy, 540);
    expect(logoRect(tester).height, ScreenOneLogo.largeHeight);
    await tester.pump(ScreenOneMotion.curtainName);
    await glide(tester);
    expect(logoRect(tester), atTop);
  });

  testWidgets('fades the logo away when the screen shows none', (tester) async {
    await open(tester, ready: true, landing: CurtainLanding.none);
    await tester.pumpAndSettle();
    expect(logo, findsNothing);
  });

  testWidgets('waits for what the screen holds it for', (tester) async {
    late CurtainHold? hold;
    await open(
      tester,
      ready: true,
      screen: Builder(
        builder: (context) {
          hold = LaunchCurtain.hold(context);
          return const SizedBox.expand();
        },
      ),
    );
    expect(hold, isNotNull);
    await nameOut(tester);
    await tester.pump(const Duration(seconds: 10));
    expect(logoRect(tester).center, inMiddle);

    hold!.release();
    hold!.release();
    await glide(tester);
    expect(logoRect(tester), atTop);
    await tester.pumpAndSettle();
    expect(logo, findsNothing);
  });

  testWidgets('waits for the pictures a moment only', (tester) async {
    await open(
      tester,
      ready: true,
      screen: Builder(
        builder: (context) {
          LaunchCurtain.hold(context, picture: true);
          return const SizedBox.expand();
        },
      ),
    );
    await nameOut(tester);
    await tester.pump(ScreenOneMotion.curtainPictureWait ~/ 2);
    expect(logoRect(tester).center, inMiddle);
    await tester.pump(ScreenOneMotion.curtainPictureWait ~/ 2 + frame);
    await glide(tester);
    expect(logoRect(tester), atTop);
    await tester.pumpAndSettle();
  });

  testWidgets('holds nothing once up', (tester) async {
    await open(tester, ready: true);
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(SizedBox).last);
    expect(LaunchCurtain.hold(context), isNull);
  });

  testWidgets('keeps the remote from the hidden screen, and a press ends '
      'its going up', (tester) async {
    final pressed = <LogicalKeyboardKey>[];
    Widget screen() => Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent) pressed.add(event.logicalKey);
        return KeyEventResult.handled;
      },
      child: const SizedBox.expand(),
    );
    await open(tester, ready: false, screen: screen());
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    expect(pressed, isEmpty);

    await open(tester, ready: true, screen: screen());
    await nameOut(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(logo, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    expect(pressed, [LogicalKeyboardKey.arrowDown]);
    await tester.pump();
    await tester.pump();
    expect(logo, findsNothing);
  });

  testWidgets('says why when it takes long, with how much is done', (
    tester,
  ) async {
    const label = 'Mise à jour de Screen One';
    await open(
      tester,
      ready: false,
      wait: const CurtainWait(label: label, progress: 0.25),
    );
    await tester.pump(ScreenOneMotion.curtainLate ~/ 2);
    expect(find.text(label), findsNothing);
    await tester.pump(ScreenOneMotion.curtainLate);
    await tester.pump(ScreenOneMotion.curtainLateFade + frame);
    expect(find.text(label), findsOneWidget);
    expect(
      tester
          .widget<FractionallySizedBox>(find.byType(FractionallySizedBox))
          .widthFactor,
      0.25,
    );

    await open(
      tester,
      ready: false,
      wait: const CurtainWait(label: label, progress: 0.75),
    );
    await tester.pump();
    await tester.pump(ScreenOneMotion.curtainProgress + frame);
    expect(
      tester
          .widget<FractionallySizedBox>(find.byType(FractionallySizedBox))
          .widthFactor,
      0.75,
    );

    await open(tester, ready: true);
    await tester.pumpAndSettle();
    expect(find.text(label), findsNothing);
  });

  testWidgets('says nothing when the wait is short', (tester) async {
    const label = 'Mise à jour de Screen One';
    const wait = CurtainWait(label: label, progress: 0);
    await open(tester, ready: false, wait: wait);
    await nameOut(tester);
    await open(tester, ready: true, wait: wait);
    for (var shown = Duration.zero; shown < ScreenOneMotion.curtainLift * 2;) {
      await tester.pump(frame);
      shown += frame;
      expect(find.text(label), findsNothing);
    }
    expect(logo, findsNothing);
  });

  testWidgets('does not settle the screen with light effects', (tester) async {
    await open(
      tester,
      ready: false,
      screen: const SizedBox.expand(key: ValueKey('screen')),
      level: EffectsLevel.light,
    );
    expect(settle(tester), 1);
  });

  testWidgets('only fades without animations', (tester) async {
    await open(tester, ready: true, still: true);
    await tester.pump();
    // The name is out at once, and the logo stays in the middle.
    expect(logoRect(tester).center, inMiddle);
    await tester.pump();
    await tester.pump(ScreenOneMotion.fade ~/ 2);
    expect(logoRect(tester).center, inMiddle);
    await tester.pumpAndSettle();
    expect(logo, findsNothing);
  });

  group('holds the curtain', () {
    testWidgets('the backdrop of a title, until its picture shows', (
      tester,
    ) async {
      final picture = _LatePicture();
      await open(tester, ready: true, screen: TitleBackdrop(image: picture));
      await nameOut(tester);
      await tester.pump(const Duration(milliseconds: 600));
      expect(logoRect(tester).center, inMiddle);

      await tester.runAsync(() async {
        picture.arrive();
        await Future<void>.delayed(Duration.zero);
      });
      await glide(tester);
      expect(logoRect(tester), atTop);
      // The backdrop zooms slowly for ever: only the curtain is waited for.
      await tester.pump(ScreenOneMotion.curtainLift);
      await tester.pump();
      expect(logo, findsNothing);
    });

    testWidgets('the backdrop of a title, not when it has none', (
      tester,
    ) async {
      await open(tester, ready: true, screen: const TitleBackdrop(image: null));
      await nameOut(tester);
      await glide(tester);
      expect(logoRect(tester), atTop);
      await tester.pumpAndSettle();
    });

    testWidgets('a poster, until it is loaded or failed', (tester) async {
      final picture = _LatePicture();
      await open(
        tester,
        ready: true,
        screen: Center(
          child: Poster(title: 'Dune', image: picture, onPressed: () {}),
        ),
      );
      await nameOut(tester);
      await tester.pump(const Duration(milliseconds: 600));
      expect(logoRect(tester).center, inMiddle);

      await tester.runAsync(() async {
        picture.arrive();
        await Future<void>.delayed(Duration.zero);
      });
      await glide(tester);
      expect(logoRect(tester), atTop);
      await tester.pumpAndSettle();
    });

    testWidgets('a poster that cannot be loaded, not for long', (tester) async {
      await open(
        tester,
        ready: true,
        screen: Center(
          child: Poster(
            title: 'Dune',
            image: const TestPicture(fails: true),
            onPressed: () {},
          ),
        ),
      );
      await nameOut(tester);
      expect(tester.takeException(), isA<StateError>());
      await glide(tester);
      expect(logoRect(tester), atTop);
      await tester.pumpAndSettle();
    });
  });
}

/// A picture that comes only when told to.
class _LatePicture extends ImageProvider<_LatePicture> {
  final _info = Completer<ImageInfo>();

  /// The picture comes.
  void arrive() {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(
      const Rect.fromLTWH(0, 0, 64, 36),
      Paint()..color = const Color(0xFF1F3B5C),
    );
    _info.complete(
      ImageInfo(image: recorder.endRecording().toImageSync(64, 36)),
    );
  }

  @override
  Future<_LatePicture> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _LatePicture key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(_info.future);
}

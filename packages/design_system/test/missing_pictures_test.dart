import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';
import 'package:screen_one_design_system/src/pictures.dart';

import 'helpers.dart';

void main() {
  const poster = TestPicture();
  const broken = TestPicture(fails: true);

  Future<void> onScreen(WidgetTester tester, Widget child) async {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WidgetsApp(
        color: ScreenOneColors.background,
        builder: (context, _) =>
            Effects(level: EffectsLevel.full, child: child),
      ),
    );
  }

  /// The image of [scene], drawn at one pixel per board unit.
  Future<ui.Image> draw(WidgetTester tester, PosterScene scene) async {
    final image = await tester.runAsync(() async {
      final info = await _loaded(scene);
      return info.image;
    });
    addTearDown(image!.dispose);
    return image;
  }

  Future<ByteData> pixelsOf(WidgetTester tester, ui.Image image) async =>
      (await tester.runAsync(image.toByteData))!;

  /// How light the pixel of [image] at [x], [y] is, from 0 to 765.
  int lightAt(ByteData pixels, ui.Image image, int x, int y) {
    final at = (y * image.width + x) * 4;
    return pixels.getUint8(at) +
        pixels.getUint8(at + 1) +
        pixels.getUint8(at + 2);
  }

  group('the scene of a poster', () {
    testWidgets('fills the shape of a backdrop, no larger than one', (
      tester,
    ) async {
      final image = await draw(tester, const PosterScene.backdrop(poster));
      expect((image.width, image.height), (1280, 720));
    });

    testWidgets('fills a card, selected', (tester) async {
      final image = await draw(tester, const PosterScene.card(poster));
      expect(
        (image.width, image.height),
        (
          (ShowcaseMetrics.card.width * ScreenOneScale.card).round(),
          (ShowcaseMetrics.card.height * ScreenOneScale.card).round(),
        ),
      );
    });

    testWidgets('shows the poster sharp on the right, blurred on the left', (
      tester,
    ) async {
      final image = await draw(tester, const PosterScene.card(poster));
      final pixels = await pixelsOf(tester, image);
      // The first two bands of the poster meet at a quarter of its height:
      // (450 / 4 - 14) units under the top of the card.
      final edge = ((450 / 4 - 14) * ScreenOneScale.card).round();
      int step(int x) =>
          (lightAt(pixels, image, x, edge + 4) -
                  lightAt(pixels, image, x, edge - 4))
              .abs();
      expect(step(image.width - 10), greaterThan(100));
      expect(step(10), lessThan(40));
      // It covers the whole card: no corner is left empty.
      for (final (x, y) in [
        (0, 0),
        (0, image.height - 1),
        (image.width - 1, 0),
        (image.width - 1, image.height - 1),
      ]) {
        expect(pixels.getUint8((y * image.width + x) * 4 + 3), 255);
      }
    });

    testWidgets('is another picture for another poster, or another place', (
      tester,
    ) async {
      const other = TestPicture(width: 100, height: 150);
      const scene = PosterScene.card(poster);
      expect(scene, const PosterScene.card(TestPicture()));
      expect(scene.hashCode, const PosterScene.card(TestPicture()).hashCode);
      expect(scene, isNot(const PosterScene.card(other)));
      expect(scene, isNot(const PosterScene.backdrop(poster)));

      Future<PosterSceneKey> keyAt(double ratio) =>
          scene.obtainKey(ImageConfiguration(devicePixelRatio: ratio));
      expect(await keyAt(1), await keyAt(1));
      expect((await keyAt(1)).hashCode, (await keyAt(1)).hashCode);
      expect(await keyAt(1), isNot(await keyAt(2)));
    });
  });

  group('the ground of a title', () {
    test('is always the same for a title, and one of the mockup', () {
      final seen = <TitleGround>{};
      for (final title in [
        'Fjord',
        'Pour Emma',
        'Super Poulet',
        'Géants',
        'A',
      ]) {
        final ground = TitleGround.of(title);
        expect(ground, TitleGround.of(title));
        expect(ground.hashCode, TitleGround.of(title).hashCode);
        expect(
          ScreenOneColors.titleGrounds,
          contains((ground.light, ground.dark)),
        );
        seen.add(ground);
      }
      expect(seen.length, greaterThan(1));
    });

    testWidgets('fills the screen, still, behind a title without a picture', (
      tester,
    ) async {
      await onScreen(
        tester,
        TitleBackdrop(image: null, ground: TitleGround.of('Fjord')),
      );
      // Nothing zooms: it settles.
      await tester.pumpAndSettle();
      final image = tester.widget<RawImage>(find.byType(RawImage)).image!;
      final pixels = await pixelsOf(tester, image);
      final light = lightAt(pixels, image, image.width * 4 ~/ 5, 200);
      expect(light, greaterThan(lightAt(pixels, image, 10, 700)));

      // The next title has another ground.
      final next = [
        for (final title in ['A', 'B', 'C', 'D', 'E', 'F'])
          TitleGround.of(title),
      ].firstWhere((ground) => ground != TitleGround.of('Fjord'));
      await onScreen(tester, TitleBackdrop(image: null, ground: next));
      await tester.pumpAndSettle();
      expect(
        tester.widget<RawImage>(find.byType(RawImage)).image,
        isNot(same(image)),
      );
    });

    testWidgets('stands in for a poster that cannot be loaded', (tester) async {
      await onScreen(
        tester,
        TitleBackdrop(
          image: const PosterScene.backdrop(broken),
          ground: TitleGround.of('Fjord'),
        ),
      );
      await tester.pump();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isStateError);
      expect(find.byType(RawImage), findsOneWidget);
    });

    testWidgets('is on the card of a title, not on the one of a channel', (
      tester,
    ) async {
      for (final live in [false, true]) {
        await show(
          tester,
          ShowcaseCard(
            title: 'Fjord',
            image: null,
            live: live,
            state: ShowcaseCardState.inRow,
          ),
        );
        expect(
          tester.widget<PictureCard>(find.byType(PictureCard)).ground,
          live ? isNull : isNotNull,
        );
        expect(find.byType(TitleName), live ? findsNothing : findsOneWidget);
      }
    });
  });

  testWidgets('a card makes a scene of its poster only without a backdrop', (
    tester,
  ) async {
    const backdrop = TestPicture(width: 1280, height: 720);
    for (final (image, shown) in [
      (null, const PosterScene.card(poster)),
      (backdrop, backdrop),
    ]) {
      await show(
        tester,
        ShowcaseCard(
          title: 'Fjord',
          image: image,
          poster: poster,
          state: ShowcaseCardState.inRow,
        ),
      );
      expect(tester.widget<PictureCard>(find.byType(PictureCard)).image, shown);
    }
  });

  group('the name of a title', () {
    test('is cut at « : », or else at a dash, with spaces around', () {
      expect(TitleName.split('Noir comme neige : Chute libre'), (
        'Noir comme neige',
        'Chute libre',
      ));
      // As TMDB writes it, with a space that does not break.
      expect(TitleName.split('Dune\u00A0: Deuxième partie'), (
        'Dune',
        'Deuxième partie',
      ));
      expect(TitleName.split('Fanny - la série'), ('Fanny', 'la série'));
      expect(TitleName.split('Berserk - Partie 2 : La Bataille'), (
        'Berserk - Partie 2',
        'La Bataille',
      ));
      for (final whole in ['Spider-Man', 'Mission: Impossible', '9-1-1']) {
        expect(TitleName.split(whole), (whole, ''));
      }
    });

    double sizeOf(WidgetTester tester, String text) =>
        tester.widget<Text>(find.text(text)).style!.fontSize!;

    Future<void> hero(WidgetTester tester, String title) =>
        onScreen(tester, Center(child: ShowcaseHero(title: title)));

    testWidgets('is as large as its length allows', (tester) async {
      for (final (title, size) in [
        ('Fjord', 112.0),
        ('Violent Night 2', 92.0),
        ('Guillaume aux Pays des Mystères', 72.0),
        ('Zones d’ombre, les meurtres non élucidés', 58.0),
      ]) {
        await hero(tester, title);
        expect(sizeOf(tester, title), size, reason: title);
      }
    });

    testWidgets('gets smaller rather than cut a word, or overflow', (
      tester,
    ) async {
      await hero(tester, 'MWMWMWMWMW');
      expect(sizeOf(tester, 'MWMWMWMWMW'), lessThan(112));
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows what follows under it, and is read whole', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await hero(tester, 'Noir comme neige : Chute libre');
      expect(
        tester.getTopLeft(find.text('Chute libre')).dy,
        greaterThan(tester.getTopLeft(find.text('Noir comme neige')).dy),
      );
      expect(
        find.bySemanticsLabel(RegExp('Noir comme neige : Chute libre')),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('of a programme on air is written as it is', (tester) async {
      await onScreen(
        tester,
        const Center(
          child: ShowcaseHero(title: 'Football : PSG - OM', live: true),
        ),
      );
      expect(find.text('Football : PSG - OM'), findsOneWidget);
    });
  });
}

Future<ImageInfo> _loaded(ImageProvider image) async {
  final stream = image.resolve(const ImageConfiguration(devicePixelRatio: 1));
  ImageInfo? loaded;
  final listener = ImageStreamListener((info, _) => loaded = info);
  stream.addListener(listener);
  while (loaded == null) {
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  stream.removeListener(listener);
  return loaded!;
}

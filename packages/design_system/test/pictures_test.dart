import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';
import 'package:screen_one_design_system/src/pictures.dart';

import 'helpers.dart';

void main() {
  const picture = TestPicture();

  Widget poster({
    FocusNode? focusNode,
    bool dimmed = false,
    String? rating = '8,5',
    VoidCallback? onPressed,
  }) => Poster(
    title: 'The Dark Knight : Le Chevalier noir',
    image: picture,
    rating: rating,
    detail: '2008',
    dimmed: dimmed,
    focusNode: focusNode,
    onPressed: onPressed ?? () {},
  );

  PictureCard card(WidgetTester tester) =>
      tester.widget<PictureCard>(find.byType(PictureCard));

  group('a poster', () {
    testWidgets('shows its title, rating and year once selected', (
      tester,
    ) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await show(tester, poster(focusNode: node));
      double opacity() => tester
          .widget<AnimatedOpacity>(
            find.ancestor(
              of: find.text('The Dark Knight : Le Chevalier noir'),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity;
      expect(opacity(), 0);
      expect(card(tester).look, PictureLook.poster);

      node.requestFocus();
      await tester.pumpAndSettle();

      expect(opacity(), 1);
      expect(find.text('8,5'), findsOneWidget);
      expect(find.text('· 2008'), findsOneWidget);
      expect(card(tester).look, PictureLook.selectedPoster);
    });

    testWidgets('shows the year alone without a rating', (tester) async {
      await show(tester, poster(rating: null));

      expect(find.text('2008'), findsOneWidget);
      expect(find.byType(ScreenOneIcon), findsNothing);
    });

    testWidgets('is darker in a row that is not the selected one', (
      tester,
    ) async {
      await show(tester, poster(dimmed: true));

      expect(card(tester).look, PictureLook.dimmedPoster);
    });

    testWidgets('steps forward and up when selected', (tester) async {
      await show(tester, SelectedPreview(selected: true, child: poster()));
      await tester.pumpAndSettle();

      final transform = tester
          .widget<Transform>(
            find.descendant(
              of: find.byType(PictureCard),
              matching: find.byType(Transform),
            ),
          )
          .transform;
      expect(
        transform.getMaxScaleOnAxis(),
        closeTo(ScreenOneScale.poster, 1e-9),
      );
      expect(transform.getTranslation().y, -14);
    });

    testWidgets('is pressed with OK', (tester) async {
      var presses = 0;
      final node = FocusNode();
      addTearDown(node.dispose);
      await show(tester, poster(focusNode: node, onPressed: () => presses++));
      node.requestFocus();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.select);

      expect(presses, 1);
    });

    testWidgets('tells screen readers its title', (tester) async {
      final semantics = tester.ensureSemantics();
      await show(tester, poster());

      expect(
        find.bySemanticsLabel('The Dark Knight : Le Chevalier noir'),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('decodes its picture at the size it is shown, selected', (
      tester,
    ) async {
      await show(tester, poster());
      final ratio = tester.view.devicePixelRatio;

      final key = await ResizeImage(
        picture,
        width: (Poster.width * ScreenOneScale.poster * ratio).ceil(),
      ).obtainKey(ImageConfiguration.empty);
      expect(imageCache.containsKey(key), isTrue);
    });
  });

  group('the glint', () {
    Future<void> select(WidgetTester tester, EffectsLevel level) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await show(tester, poster(focusNode: node), level: level);
      node.requestFocus();
      await tester.pump();
      // The animations start on the next frame, and end just after their
      // duration.
      await tester.pump(ScreenOneMotion.lift);
      await tester.pump(ScreenOneMotion.lift * 2);
    }

    testWidgets('crosses a selected poster once', (tester) async {
      await select(tester, EffectsLevel.full);

      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('does not cross it with light effects', (tester) async {
      await select(tester, EffectsLevel.light);

      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('crosses a poster shown selected at once', (tester) async {
      await show(tester, SelectedPreview(selected: true, child: poster()));
      await tester.pump(ScreenOneMotion.glintDelay * 2);

      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pumpAndSettle();
    });

    testWidgets('stops as the selection leaves', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await show(tester, poster(focusNode: node));
      node.requestFocus();
      await tester.pump();
      await tester.pump(ScreenOneMotion.glintDelay * 2);

      node.unfocus();
      await tester.pump();
      await tester.pump(ScreenOneMotion.lift);
      await tester.pump(ScreenOneMotion.lift * 2);

      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('a picture', () {
    testWidgets('gives way to the name of its title when it has none', (
      tester,
    ) async {
      await show(tester, poster());
      expect(find.byType(TitleName), findsNothing);

      await show(
        tester,
        Poster(title: 'Inconnu', image: null, onPressed: () {}),
      );

      expect(find.byType(TitleName), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('that cannot be loaded is reported, and gives way too', (
      tester,
    ) async {
      await show(
        tester,
        Poster(
          title: 'Inconnu',
          image: const TestPicture(fails: true),
          onPressed: () {},
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isA<StateError>());
      expect(find.byType(TitleName), findsOneWidget);
    });

    testWidgets('changes with its picture', (tester) async {
      await show(tester, poster());
      await show(
        tester,
        Poster(
          title: 'The Dark Knight : Le Chevalier noir',
          image: const TestPicture(width: 186, height: 279),
          onPressed: () {},
        ),
      );
      await show(
        tester,
        Poster(
          title: 'The Dark Knight : Le Chevalier noir',
          image: null,
          onPressed: () {},
        ),
      );

      expect(tester.takeException(), isNull);
    });

    test('looks as CSS filters it', () {
      const plain = PictureLook(
        brightness: 1,
        saturation: 1,
        edge: ScreenOneColors.edge,
      );
      expect(plain.matrix, [
        for (var row = 0; row < 4; row++)
          for (var column = 0; column < 5; column++)
            if (row == column) 1.0 else 0.0,
      ]);

      const gray = PictureLook(
        brightness: 0.5,
        saturation: 0,
        edge: ScreenOneColors.edge,
      );
      final matrix = gray.matrix;
      for (var row = 0; row < 3; row++) {
        expect(matrix.sublist(row * 5, row * 5 + 3), [
          closeTo(0.5 * 0.213, 1e-9),
          closeTo(0.5 * 0.715, 1e-9),
          closeTo(0.5 * 0.072, 1e-9),
        ]);
      }
    });

    test('goes from one look to another', () {
      final half = PictureLook.lerp(
        PictureLook.thumbnail,
        PictureLook.selectedThumbnail,
        0.5,
      );

      expect(half.brightness, closeTo(0.87, 1e-9));
      expect(half.saturation, 1);
      expect(half, isNot(PictureLook.thumbnail));
      expect(half.hashCode, isNot(PictureLook.thumbnail.hashCode));
    });
  });

  group('an episode thumbnail', () {
    Widget thumbnail({FocusNode? focusNode}) => EpisodeThumbnail(
      label: 'Épisode 2 · En cours',
      title: 'Le Cadeau des Hommes',
      image: const TestPicture(width: 384, height: 216),
      progress: 0.41,
      focusNode: focusNode,
      onPressed: () {},
    );

    testWidgets('turns its label champagne when selected', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await show(tester, thumbnail(focusNode: node));
      expect(
        textColor(tester, 'Épisode 2 · En cours'),
        ScreenOneColors.textHint,
      );
      expect(
        textColor(tester, 'Le Cadeau des Hommes'),
        ScreenOneColors.textBody,
      );

      node.requestFocus();
      await tester.pumpAndSettle();

      expect(
        textColor(tester, 'Épisode 2 · En cours'),
        ScreenOneColors.champagne,
      );
      expect(textColor(tester, 'Le Cadeau des Hommes'), ScreenOneColors.text);
      expect(card(tester).look, PictureLook.selectedThumbnail);
      expect(card(tester).origin, Alignment.bottomCenter);
    });

    testWidgets('shows its progress', (tester) async {
      await show(tester, thumbnail());

      expect(card(tester).progress, 0.41);
    });
  });

  group('the logo of a title, over a dark backdrop', () {
    Widget logo(ImageProvider picture) => SizedBox(
      width: 600,
      height: 200,
      child: EvenLogo(
        logo: picture,
        bounds: const Size(600, 200),
        area: 60000,
        overDark: true,
        fallback: const Text('Le Voyage'),
      ),
    );

    Future<void> looked(WidgetTester tester) async {
      await tester.pump();
      // The pixels of the logo are read away from the test's clock.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();
    }

    testWidgets('shows a light logo', (tester) async {
      await show(tester, logo(const TestPicture(width: 400, height: 100)));
      await looked(tester);
      expect(find.byType(RawImage), findsOneWidget);
      expect(find.text('Le Voyage'), findsNothing);
    });

    testWidgets('shows the name in place of a dark logo', (tester) async {
      await show(tester, logo(const _PlainPicture(Color(0xFF202020))));
      await looked(tester);
      expect(find.byType(RawImage), findsNothing);
      expect(find.text('Le Voyage'), findsOneWidget);
    });

    testWidgets('shows what stands in for it while it loads', (tester) async {
      await show(
        tester,
        EvenLogo(
          logo: _LoadingPicture(),
          bounds: const Size(600, 200),
          area: 60000,
          fallback: const Text('Le Voyage'),
          meanwhile: const Text('En attendant'),
        ),
      );
      expect(find.text('En attendant'), findsOneWidget);
      expect(find.text('Le Voyage'), findsNothing);
    });

    testWidgets('takes a red logo for light: it can be read', (tester) async {
      await show(tester, logo(const _PlainPicture(Color(0xFFC81E1E))));
      await looked(tester);
      expect(find.byType(RawImage), findsOneWidget);
    });
  });

  group('a channel logo', () {
    testWidgets('shows the logo on its card', (tester) async {
      await show(
        tester,
        const ChannelLogo(
          name: 'TF1',
          logo: TestPicture(width: 314, height: 114),
        ),
      );

      expect(find.byType(RawImage), findsOneWidget);
      expect(find.text('TF1'), findsNothing);
    });

    testWidgets('shows the name without a logo', (tester) async {
      await show(tester, const ChannelLogo(name: 'Paris Première'));

      expect(
        tester.widget<Text>(find.text('Paris Première')).style,
        ScreenOnePictureText.channelName,
      );
    });

    testWidgets('shows a long name smaller', (tester) async {
      await show(
        tester,
        const ChannelLogo(name: 'Science et Vie TV Découverte'),
      );

      expect(
        tester.widget<Text>(find.text('Science et Vie TV Découverte')).style,
        ScreenOnePictureText.channelNameLong,
      );
    });

    testWidgets('shows the name if the logo cannot be loaded', (tester) async {
      await show(
        tester,
        const ChannelLogo(name: 'TF1', logo: TestPicture(fails: true)),
      );
      await tester.pump();

      expect(tester.takeException(), isA<StateError>());
      expect(find.text('TF1'), findsOneWidget);
    });

    testWidgets('casts a shadow with full effects only', (tester) async {
      List<BoxShadow>? shadows() =>
          (tester
                      .widget<Container>(
                        find.descendant(
                          of: find.byType(ChannelLogo),
                          matching: find.byType(Container),
                        ),
                      )
                      .decoration!
                  as BoxDecoration)
              .boxShadow;

      await show(tester, const ChannelLogo(name: 'TF1'));
      expect(shadows(), ScreenOneShadows.logoCard);

      await show(
        tester,
        const ChannelLogo(name: 'TF1'),
        level: EffectsLevel.light,
      );
      expect(shadows(), isNull);
    });

    testWidgets('tells screen readers the name', (tester) async {
      final semantics = tester.ensureSemantics();
      await show(tester, const ChannelLogo(name: 'TF1', logo: TestPicture()));

      expect(find.bySemanticsLabel('TF1'), findsOneWidget);
      semantics.dispose();
    });
  });
}

/// A logo of one color, [color], 300 × 100.
@immutable
class _PlainPicture extends ImageProvider<_PlainPicture> {
  const new(this.color);

  final Color color;

  @override
  Future<_PlainPicture> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _PlainPicture key,
    ImageDecoderCallback decode,
  ) {
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
        .drawRect(const Rect.fromLTWH(0, 0, 300, 100), Paint()..color = color);
    return OneFrameImageStreamCompleter(
      SynchronousFuture(
        ImageInfo(image: recorder.endRecording().toImageSync(300, 100)),
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _PlainPicture && other.color == color;

  @override
  int get hashCode => color.hashCode;
}

/// A picture that never comes.
final class _LoadingPicture extends ImageProvider<_LoadingPicture> {
  @override
  Future<_LoadingPicture> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _LoadingPicture key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(Completer<ImageInfo>().future);
}

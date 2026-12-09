import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr/qr.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  const form = 'http://192.168.1.23:8642/?code=4821';

  group('the QR code plate', () {
    BoxDecoration plate(WidgetTester tester) =>
        tester.widget<Container>(find.byType(Container)).decoration!
            as BoxDecoration;

    testWidgets('draws every module of the QR code, on white', (tester) async {
      final key = GlobalKey();
      await show(
        tester,
        RepaintBoundary(
          key: key,
          child: const QrPlate(form, semanticLabel: 'QR code'),
        ),
      );
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(key),
      );
      final picture = boundary.toImageSync();
      final width = picture.width;
      final bytes = await tester.runAsync<ByteData?>(picture.toByteData);
      picture.dispose();
      bool darkAt(double x, double y) =>
          bytes!.getUint8((y.floor() * width + x.floor()) * 4) < 128;

      final code = QrImage(QrCode(payload: QrPayload.fromString(form)));
      final count = code.moduleCount;
      const margin = 22.0;
      final module = (340 - 2 * margin) / count;
      for (var y = 0; y < count; y++) {
        for (var x = 0; x < count; x++) {
          expect(
            darkAt(margin + (x + 0.5) * module, margin + (y + 0.5) * module),
            code.isDark(y, x),
            reason: 'module ($x, $y)',
          );
        }
      }
      expect(darkAt(margin / 2, margin / 2), isFalse);
    });

    testWidgets('is 340 wide, with a shadow', (tester) async {
      await show(tester, const QrPlate(form, semanticLabel: 'QR code'));

      expect(tester.getSize(find.byType(QrPlate)), const Size.square(340));
      expect(plate(tester).color, ScreenOneColors.selection);
      expect(plate(tester).boxShadow, ScreenOneShadows.qrPlate);
    });

    testWidgets('casts no shadow with light effects', (tester) async {
      await show(
        tester,
        const QrPlate(form, semanticLabel: 'QR code'),
        level: EffectsLevel.light,
      );

      expect(plate(tester).boxShadow, isNull);
    });

    testWidgets('is read as a picture', (tester) async {
      final semantics = tester.ensureSemantics();
      await show(
        tester,
        const QrPlate(form, semanticLabel: 'QR code du formulaire'),
      );

      expect(find.bySemanticsLabel('QR code du formulaire'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('where the phone is', () {
    Color? dot(WidgetTester tester) =>
        (tester
                    .widget<DecoratedBox>(
                      find.descendant(
                        of: find.byType(PhoneStatus),
                        matching: find.byType(DecoratedBox),
                      ),
                    )
                    .decoration
                as BoxDecoration)
            .color;
    final breathing = find.descendant(
      of: find.byType(PhoneStatus),
      matching: find.byType(FadeTransition),
    );

    testWidgets('waits, its dot breathing', (tester) async {
      await show(
        tester,
        const PhoneStatus(
          'En attente du téléphone',
          connected: false,
          done: false,
        ),
      );
      final opacity = tester.widget<FadeTransition>(breathing).opacity;
      final rested = opacity.value;
      await tester.pump(ScreenOneMotion.breathe ~/ 2);

      expect(opacity.value, lessThan(rested));
      expect(dot(tester), isNot(ScreenOneColors.champagne));
      expect(
        textColor(tester, 'En attente du téléphone'),
        isNot(ScreenOneColors.text),
      );
    });

    testWidgets('turns champagne once the phone is connected', (tester) async {
      await show(
        tester,
        const PhoneStatus('Téléphone connecté', connected: true, done: false),
      );

      expect(dot(tester), ScreenOneColors.champagne);
      expect(textColor(tester, 'Téléphone connecté'), ScreenOneColors.text);
      expect(breathing, findsOneWidget);
    });

    testWidgets('stops breathing once done', (tester) async {
      await show(
        tester,
        const PhoneStatus('Reçu', connected: true, done: true),
      );

      expect(breathing, findsNothing);
    });

    testWidgets('does not breathe with light effects', (tester) async {
      await show(
        tester,
        const PhoneStatus(
          'En attente du téléphone',
          connected: false,
          done: false,
        ),
        level: EffectsLevel.light,
      );

      expect(breathing, findsNothing);
    });

    testWidgets('is read by screen readers as it changes', (tester) async {
      final semantics = tester.ensureSemantics();
      await show(
        tester,
        const PhoneStatus('Téléphone connecté', connected: true, done: false),
      );

      expect(
        tester.getSemantics(find.byType(PhoneStatus)),
        matchesSemantics(isLiveRegion: true, label: 'Téléphone connecté'),
      );
      semantics.dispose();
    });
  });

  group('a line of what the TV received', () {
    testWidgets('shows a dash until its value comes', (tester) async {
      await show(tester, const ReceivedLine('Nom d’utilisateur'));

      expect(find.text('Nom d’utilisateur'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
    });

    testWidgets('brings its value in, rising', (tester) async {
      await show(
        tester,
        const ReceivedLine('Nom d’utilisateur', value: 'salon'),
      );
      Opacity fade() => tester.widget<Opacity>(
        find.ancestor(of: find.text('salon'), matching: find.byType(Opacity)),
      );
      final low = tester.getTopLeft(find.text('salon'));

      expect(fade().opacity, 0);
      await tester.pumpAndSettle();
      expect(fade().opacity, 1);
      expect(tester.getTopLeft(find.text('salon')).dy, lessThan(low.dy));
      expect(find.text('—'), findsNothing);
    });

    testWidgets('keeps a long value on one line', (tester) async {
      await show(
        tester,
        SizedBox(
          width: 300,
          child: ReceivedLine(
            'Adresse du serveur',
            value: 'http://${'tv' * 60}.example.net:8080',
          ),
        ),
      );
      await tester.pumpAndSettle();

      final value = tester.widget<Text>(find.textContaining('example'));
      expect(value.maxLines, 1);
      expect(value.overflow, TextOverflow.ellipsis);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('a privacy note puts a padlock before its text', (tester) async {
    await show(
      tester,
      const SizedBox(
        width: 680,
        child: PrivacyNote('Vos identifiants passent par votre Wi-Fi.'),
      ),
    );

    expect(
      tester.widget<ScreenOneIcon>(find.byType(ScreenOneIcon)).shape,
      ScreenOneIcons.lock,
    );
    expect(
      tester.getTopLeft(find.byType(ScreenOneIcon)).dx,
      lessThan(tester.getTopLeft(find.textContaining('Wi-Fi')).dx),
    );
  });
}

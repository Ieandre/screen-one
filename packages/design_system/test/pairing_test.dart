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

    testWidgets('puts a long label on two lines, rather than out', (
      tester,
    ) async {
      await show(
        tester,
        const SizedBox(
          width: 300,
          child: PhoneStatus(
            'Waiting for the phone in the living room',
            connected: false,
            done: false,
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(PhoneStatus)).height,
        greaterThan(ScreenOneFirstLaunchText.status.fontSize! * 2),
      );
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

  testWidgets('a password received shows as dots, always as many', (
    tester,
  ) async {
    await show(
      tester,
      const ReceivedLine('Mot de passe', value: 's3cret', secret: true),
    );
    await tester.pumpAndSettle();
    final shown = tester.widget<Text>(find.textContaining('•')).data;

    await show(
      tester,
      const ReceivedLine('Mot de passe', value: 'a longer one', secret: true),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('s3cret'), findsNothing);
    expect(find.textContaining('longer'), findsNothing);
    expect(tester.widget<Text>(find.textContaining('•')).data, shown);
  });

  testWidgets('a phone without a camera reads the address, then the code', (
    tester,
  ) async {
    await show(
      tester,
      const PhoneDetails(
        status: PhoneStatus('Téléphone connecté', connected: true, done: true),
        openHint: 'Ou ouvrez',
        address: '192.168.1.23:8642',
        codeHint: 'puis tapez le code',
        code: '4821',
      ),
    );
    double top(String text) => tester.getTopLeft(find.text(text)).dy;

    expect(top('Téléphone connecté'), lessThan(top('Ou ouvrez')));
    expect(top('Ou ouvrez'), lessThan(top('192.168.1.23:8642')));
    expect(top('192.168.1.23:8642'), lessThan(top('puis tapez le code')));
    expect(top('puis tapez le code'), lessThan(top('4821')));
  });

  testWidgets('a code the phone shows too has no address, and may end', (
    tester,
  ) async {
    PhoneDetails details(String? code) => PhoneDetails.same(
      status: const PhoneStatus('En attente', connected: false, done: false),
      codeHint: 'Le même code',
      code: code,
    );
    await show(tester, details('4821'));
    expect(
      tester.getTopLeft(find.text('Le même code')).dy,
      lessThan(tester.getTopLeft(find.text('4821')).dy),
    );

    await show(tester, details(null));
    expect(find.text('En attente'), findsOneWidget);
    expect(find.text('Le même code'), findsNothing);
  });

  testWidgets('what the TV received spans its column, the note under it', (
    tester,
  ) async {
    await show(
      tester,
      const SizedBox(
        width: 680,
        child: ReceivedColumn(
          title: 'Reçu par la TV',
          lines: [
            ReceivedLine('Adresse du serveur'),
            ReceivedLine('Nom d’utilisateur'),
          ],
          note: 'Par votre Wi-Fi.',
        ),
      ),
    );

    for (final line in find.byType(ReceivedLine).evaluate()) {
      expect(line.size!.width, 680);
    }
    expect(
      tester.getTopLeft(find.byType(PrivacyNote)).dy,
      greaterThan(tester.getBottomLeft(find.byType(ReceivedLine).last).dy),
    );
  });

  group('the screen « Ajoutez votre abonnement »', () {
    Future<void> layOut(WidgetTester tester, PairingLayout layout) async {
      tester.view
        ..physicalSize = const Size(1920, 1080)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await show(tester, SizedBox(width: 1920, height: 1080, child: layout));
    }

    Offset at(WidgetTester tester, Finder finder) =>
        tester.getTopLeft(finder) -
        tester.getTopLeft(find.byType(PairingLayout));

    testWidgets('places each part as the mock-up does', (tester) async {
      await layOut(
        tester,
        const PairingLayout(
          title: 'Ajoutez votre abonnement',
          lead: 'Scannez ce code avec votre téléphone.',
          qrCode: SizedBox.square(key: Key('qr'), dimension: 340),
          phone: SizedBox(key: Key('phone'), height: 10),
          received: SizedBox(key: Key('received'), height: 10),
          actions: SizedBox(key: Key('actions'), width: 10, height: 10),
        ),
      );
      final phone = find.byKey(const Key('phone'));
      final received = find.byKey(const Key('received'));

      expect(
        at(tester, find.text('Ajoutez votre abonnement')),
        const Offset(120, 196),
      );
      expect(
        at(tester, find.text('Scannez ce code avec votre téléphone.')),
        const Offset(120, 294),
      );
      expect(at(tester, find.byKey(const Key('qr'))), const Offset(120, 430));
      expect(at(tester, phone), const Offset(520, 436));
      expect(tester.getSize(phone).width, 480);
      expect(at(tester, received), const Offset(1120, 436));
      expect(tester.getSize(received).width, 680);
      expect(
        at(tester, find.byKey(const Key('actions'))),
        const Offset(120, 860),
      );
    });

    testWidgets('shows only its title and lead until the rest is ready', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await layOut(
        tester,
        const PairingLayout(
          title: 'Ajoutez votre abonnement',
          lead: 'Scannez ce code avec votre téléphone.',
        ),
      );

      expect(
        find.descendant(
          of: find.byType(PairingLayout),
          matching: find.byType(Positioned),
        ),
        findsNWidgets(2),
      );
      expect(
        tester.getSemantics(find.text('Ajoutez votre abonnement')),
        matchesSemantics(isHeader: true, label: 'Ajoutez votre abonnement'),
      );
      semantics.dispose();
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

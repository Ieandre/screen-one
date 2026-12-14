import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

void main() {
  /// On the screen of the TV.
  void onTv(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  List<SettingsItem> rowsNamed(List<String> labels) => [
    for (final label in labels)
      SettingsItems.row(SettingRow(label: label, onPressed: () {})),
  ];

  group('a section of the settings', () {
    testWidgets('is white once selected, and pressed', (tester) async {
      var pressed = 0;
      await show(
        tester,
        SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SettingsSectionTab(
                'Lecture',
                current: true,
                selected: true,
                onPressed: () => pressed++,
              ),
              SettingsSectionTab('Avancé', selected: false, onPressed: () {}),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(textColor(tester, 'Lecture'), ScreenOneColors.onSelection);
      expect(textColor(tester, 'Avancé'), ScreenOneColors.sectionRest);
      await tester.tap(find.text('Lecture'));
      expect(pressed, 1);
    });

    testWidgets('shows its settings in its color when they are shown', (
      tester,
    ) async {
      await show(
        tester,
        SizedBox(
          width: 460,
          child: SettingsSectionTab(
            'Lecture',
            current: true,
            selected: false,
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(textColor(tester, 'Lecture'), ScreenOneColors.text);
    });
  });

  group('the list of the settings', () {
    testWidgets('moves up to keep the setting selected in sight', (
      tester,
    ) async {
      onTv(tester);
      final labels = [for (var i = 0; i < 20; i++) 'Réglage $i'];
      Widget list(int? selected) => SizedBox(
        width: SettingsList.panelWidth,
        height: SettingsList.height,
        child: SettingsList(items: rowsNamed(labels), selected: selected),
      );
      await show(tester, list(null));
      await tester.pumpAndSettle();
      final top = tester.getTopLeft(find.text('Réglage 0')).dy;

      // In sight: nothing moves.
      await show(tester, list(4));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Réglage 0')).dy, top);

      await show(tester, list(12));
      await tester.pumpAndSettle();
      final bottom = tester.getBottomLeft(
        find.ancestor(
          of: find.text('Réglage 12'),
          matching: find.byType(SettingRow),
        ),
      );
      final listBottom = tester.getBottomLeft(find.byType(SettingsList)).dy;
      expect(bottom.dy, lessThanOrEqualTo(listBottom));
      expect(tester.getTopLeft(find.text('Réglage 12')).dy, greaterThan(top));
    });

    testWidgets('builds only what lies near the sight', (tester) async {
      onTv(tester);
      final labels = [for (var i = 0; i < 200; i++) 'Logiciel $i'];
      await show(
        tester,
        SizedBox(
          width: SettingsList.panelWidth,
          height: SettingsList.height,
          child: SettingsList(items: rowsNamed(labels)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Logiciel 0'), findsOneWidget);
      expect(find.text('Logiciel 199'), findsNothing);
      expect(
        tester.widgetList(find.byType(SettingRow)).length,
        lessThan(labels.length),
      );
    });
  });

  testWidgets('the screen of the settings lays its parts out', (tester) async {
    onTv(tester);
    await show(
      tester,
      SizedBox(
        width: 1920,
        height: 1080,
        child: SettingsLayout(
          logo: const ScreenOneLogo.small('Screen One'),
          title: 'Paramètres',
          sections: [
            SettingsSectionTab('Abonnements', current: true, onPressed: () {}),
            SettingsSectionTab('Lecture', onPressed: () {}),
          ],
          panel: SettingsList(
            items: [
              SettingsItems.subscription(
                const SubscriptionHeader(
                  title: 'Votre abonnement',
                  address: 'tv.example.net:8080',
                  facts: 'Actif jusqu’au 14 mars 2027 · 2 écrans',
                ),
              ),
              ...rowsNamed(['Mettre à jour maintenant']),
              SettingsItems.gap,
              SettingsItems.note(const SettingsNote('Une note.')),
            ],
          ),
          sheet: const SidePanel(
            open: true,
            title: 'Informations techniques',
            choices: [
              InfoLines([
                (label: 'Version', value: '0.1.0'),
                (label: 'Système', value: 'Android'),
              ]),
            ],
          ),
          notification: const NotificationToast('Liste à jour', visible: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Paramètres'), findsOneWidget);
    expect(find.text('tv.example.net:8080'), findsOneWidget);
    expect(find.text('Une note.'), findsOneWidget);
    expect(find.text('Version'), findsOneWidget);
    expect(find.text('0.1.0'), findsOneWidget);
    expect(find.text('Liste à jour'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Abonnements')).dx,
      lessThan(tester.getTopLeft(find.text('Mettre à jour maintenant')).dx),
    );
  });

  testWidgets('a QR link in a panel keeps its code square, its address '
      'under it', (tester) async {
    onTv(tester);
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      const SizedBox(
        width: 1920,
        height: 1080,
        child: SidePanel(
          open: true,
          title: 'Confidentialité',
          text: 'Scannez ce code avec votre téléphone.',
          choices: [
            PanelQrLink(
              link: 'https://example.org/privacy/?lang=fr',
              address: 'example.org/privacy',
              semanticLabel: 'QR code de la politique',
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final code = tester.getRect(find.byType(QrPlate));
    expect(code.width, code.height);
    expect(code.width, lessThan(SidePanel.width / 2 + 1));
    final address = tester.getRect(find.text('example.org/privacy'));
    expect(address.top, greaterThan(code.bottom));
    expect(address.left, code.left);
    expect(
      find.bySemanticsLabel(RegExp('QR code de la politique')),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('« À propos » shows the logo, the version and what the app is', (
    tester,
  ) async {
    await show(
      tester,
      const SizedBox(
        width: SettingsList.panelWidth,
        child: AboutHeader(
          logo: ScreenOneLogo.about('Screen One'),
          version: 'Version 0.1.0',
          legal: 'Ne fournit aucune chaîne ni aucun contenu.',
        ),
      ),
    );
    expect(find.byType(ScreenOneLogo), findsOneWidget);
    expect(find.text('Version 0.1.0'), findsOneWidget);
    expect(
      find.text('Ne fournit aucune chaîne ni aucun contenu.'),
      findsOneWidget,
    );
  });

  testWidgets('the licenses read further down with their controller', (
    tester,
  ) async {
    onTv(tester);
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await show(
      tester,
      SizedBox(
        width: 1920,
        height: 1080,
        child: LicensesLayout(
          logo: const ScreenOneLogo.small('Screen One'),
          title: 'Logiciels utilisés',
          software: SettingsList(
            width: LicensesLayout.softwareWidth,
            selected: 0,
            items: [
              SettingsItems.tab(
                SettingsSectionTab('dio', current: true, onPressed: () {}),
              ),
            ],
          ),
          license: List.filled(300, 'Permission is hereby granted.').join(' '),
          controller: controller,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Logiciels utilisés'), findsOneWidget);
    expect(controller.position.maxScrollExtent, greaterThan(0));
    controller.jumpTo(LicensesLayout.licenseHeight);
    await tester.pump();
    expect(controller.offset, LicensesLayout.licenseHeight);
  });

  testWidgets('the subtitles are drawn at the size chosen', (tester) async {
    for (final size in SubtitleSize.values) {
      await show(tester, SubtitleLines(const ['Bonsoir.'], size: size));
      final style = tester
          .renderObject<RenderParagraph>(find.text('Bonsoir.'))
          .text
          .style;
      await show(tester, const SubtitleLines(['Bonsoir.']));
      final medium = tester
          .renderObject<RenderParagraph>(find.text('Bonsoir.'))
          .text
          .style;
      expect(style!.fontSize, medium!.fontSize! * size.scale);
    }
  });
}

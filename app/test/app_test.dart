import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'support/kept.dart';

void main() {
  testWidgets('starts and shows the app title', (tester) async {
    await openApp(tester, MemoryVault([aSubscription]));

    expect(tester.widget<Title>(find.byType(Title)).title, 'Screen One');
  });

  testWidgets('lays every screen out on the board', (tester) async {
    await openApp(tester, MemoryVault([aSubscription]));
    await tester.pumpAndSettle();

    expect(find.byType(DesignCanvas), findsOneWidget);
    expect(
      MediaQuery.sizeOf(tester.element(find.byType(MenuLayout))).width,
      DesignCanvas.width,
    );
  });

  test('shows the licenses of its fonts', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFontLicenses();

    final licenses = await LicenseRegistry.licenses.toList();
    final fonts = {
      for (final license in licenses)
        if (license.packages.length == 1) license.packages.single: license,
    };
    for (final font in ['Inter', 'Inter Tight', 'JetBrains Mono']) {
      final text = fonts[font]!.paragraphs
          .map((paragraph) => paragraph.text)
          .join(' ');
      expect(text, contains('SIL Open Font License, Version 1.1'));
    }
  });

  test('is translated into French and English', () {
    expect(
      AppLocalizations.supportedLocales.map((locale) => locale.languageCode),
      unorderedEquals(['en', 'fr']),
    );
  });
}

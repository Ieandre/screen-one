import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/app.dart';
import 'package:screen_one/l10n/app_localizations.dart';

void main() {
  testWidgets('starts and shows the app title', (tester) async {
    await tester.pumpWidget(const ScreenOneApp());

    expect(tester.widget<Title>(find.byType(Title)).title, 'Screen One');
  });

  test('is translated into French and English', () {
    expect(
      AppLocalizations.supportedLocales.map((locale) => locale.languageCode),
      unorderedEquals(['en', 'fr']),
    );
  });
}

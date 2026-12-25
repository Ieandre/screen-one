import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/first_launch/data/subscription_entry.dart';
import 'package:screen_one/first_launch/state/phone_pairing.dart';
import 'package:screen_one/first_launch/ui/add_subscription_page.dart';
import 'package:screen_one/first_launch/ui/check_page.dart';
import 'package:screen_one/first_launch/ui/remote_entry_page.dart';
import 'package:screen_one/first_launch/ui/welcome_page.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/checking.dart';
import '../support/kept.dart';
import '../support/mouse.dart';

void main() {
  // The language of the tests: English.
  final text = lookupAppLocalizations(const Locale('en'));

  /// Lets the screens move; the caret blinks, so nothing ever settles.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(ScreenOneMotion.menuSlide);
    await tester.pump(ScreenOneMotion.menuSlide);
  }

  /// Opens the app on « Saisir à la télécommande », with [start] typed.
  Future<void> openEntry(
    WidgetTester tester, {
    SubscriptionEntry? start,
  }) async {
    await openApp(
      tester,
      MemoryVault(),
      overrides: [
        ...checking(FakeChecker()),
        phoneFormOpenerProvider.overrideWithValue((_) async => null),
      ],
    );
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(WelcomePage)))
        .go(remoteEntryPath, extra: start);
    await settle(tester);
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.tap(find.text(key).last);
    await settle(tester);
  }

  TypedField field(WidgetTester tester, String label) =>
      tester.widget<TypedField>(find.widgetWithText(TypedField, label));

  bool selected(WidgetTester tester, Finder finder) =>
      Focus.of(tester.element(finder)).hasFocus;

  testWidgets('starts in the server, its caret on', (tester) async {
    await openEntry(tester);

    expect(find.text(text.entryTitle), findsOneWidget);
    expect(selected(tester, find.text(text.phoneServer)), isTrue);
    expect(field(tester, text.phoneServer).active, isTrue);
    expect(field(tester, text.phoneUsername).active, isFalse);
  });

  testWidgets('types with the keys of the screen', (tester) async {
    await openEntry(tester);

    // From the field to the keyboard, with the remote.
    await press(tester, LogicalKeyboardKey.enter);
    expect(selected(tester, find.text('1')), isTrue);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.enter);
    expect(field(tester, text.phoneServer).value, '2');

    await tap(tester, 'http://');
    for (final key in ['t', 'v', '.', 'e', 'x', 'a']) {
      await tap(tester, key);
    }
    await tap(tester, '.net');
    await tap(tester, ':');
    expect(field(tester, text.phoneServer).value, '2http://tv.exa.net:');
    // The caret stays in the field while the keyboard types.
    expect(field(tester, text.phoneServer).active, isTrue);

    await tester.tap(find.bySemanticsLabel(text.entryErase));
    await settle(tester);
    expect(field(tester, text.phoneServer).value, '2http://tv.exa.net');

    await tap(tester, text.entryClearAll);
    expect(field(tester, text.phoneServer).value, '');
  });

  testWidgets('types capitals, for a password', (tester) async {
    await openEntry(tester);
    await tester.tap(find.text(text.phonePassword));
    await settle(tester);

    await tester.tap(find.bySemanticsLabel(text.entryCapitals));
    await settle(tester);
    expect(find.text('A'), findsOneWidget);
    await tap(tester, 'A');
    await tester.tap(find.bySemanticsLabel(text.entryCapitals));
    await settle(tester);
    await tap(tester, 'b');

    // Hidden: one dot for each character.
    expect(field(tester, text.phonePassword).value, '••');
    expect(find.textContaining('Ab'), findsNothing);
  });

  testWidgets('types with a keyboard plugged in', (tester) async {
    await openEntry(tester);

    for (final key in [
      LogicalKeyboardKey.keyT,
      LogicalKeyboardKey.keyV,
      LogicalKeyboardKey.period,
      LogicalKeyboardKey.digit1,
    ]) {
      await tester.sendKeyEvent(key);
    }
    await settle(tester);
    expect(field(tester, text.phoneServer).value, 'tv.1');

    // Backspace erases, here: it does not go back.
    await press(tester, LogicalKeyboardKey.backspace);
    expect(field(tester, text.phoneServer).value, 'tv.');
    expect(find.byType(RemoteEntryPage), findsOneWidget);
  });

  testWidgets('shows the link of the list, and its guide', (tester) async {
    await openEntry(tester);

    await tap(tester, text.phoneLinkTab);

    final playlist = find.widgetWithText(TypedField, text.phonePlaylist);
    expect(playlist, findsOneWidget);
    expect(field(tester, text.phoneGuide).placeholder, text.phoneOptional);
    expect(find.text(text.phoneServer), findsNothing);
    expect(
      selected(
        tester,
        find.descendant(of: playlist, matching: find.text(text.phonePlaylist)),
      ),
      isTrue,
    );
  });

  testWidgets('says what is missing, and goes to it', (tester) async {
    await openEntry(tester);
    await tap(tester, 't');
    await tap(tester, 'v');
    await tap(tester, '.com');

    await tap(tester, text.entryVerify);

    expect(find.text(text.entryMissingUsername), findsOneWidget);
    expect(selected(tester, find.text(text.phoneUsername)), isTrue);
    expect(find.byType(CheckPage), findsNothing);
  });

  testWidgets('says when the address is not one', (tester) async {
    await openEntry(
      tester,
      start: const EnteredCredentials(
        server: 'tv',
        username: 'alice',
        password: 's3cret',
      ),
    );

    await tap(tester, text.entryVerify);

    expect(find.text(text.entryNotAnAddress), findsOneWidget);
    expect(selected(tester, find.text(text.phoneServer)), isTrue);
  });

  testWidgets('checks what was typed, and comes back to it', (tester) async {
    const typed = EnteredCredentials(
      server: 'tv.example.net',
      username: 'alice',
      password: 's3cret',
    );
    await openEntry(tester, start: typed);

    await tap(tester, text.entryVerify);
    expect(tester.widget<CheckPage>(find.byType(CheckPage)).entry, typed);

    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byType(RemoteEntryPage), findsOneWidget);
    expect(field(tester, text.phoneServer).value, 'tv.example.net');
    expect(field(tester, text.phoneUsername).value, 'alice');
  });

  testWidgets('goes back to the QR code', (tester) async {
    await openEntry(tester);

    await tap(tester, text.entryBackToQr);
    expect(find.byType(AddSubscriptionPage), findsOneWidget);

    await tap(tester, text.addRemote);
    expect(find.byType(RemoteEntryPage), findsOneWidget);

    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byType(AddSubscriptionPage), findsOneWidget);
  });

  group('on a computer', () {
    bool typedIn(WidgetTester tester, String label) =>
        field(tester, label).focusNode!.hasFocus;

    testWidgets('its fields take what is typed and pasted, without the '
        'keyboard of the screen', (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => switch (call.method) {
          'Clipboard.getData' => {'text': 'http://tv.example.net:8080'},
          'Clipboard.hasStrings' => {'value': true},
          _ => null,
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await openEntry(tester);
      expect(find.text(text.entryTitleComputer), findsOneWidget);
      expect(find.text('http://'), findsNothing);

      final paste = defaultTargetPlatform == TargetPlatform.macOS
          ? LogicalKeyboardKey.metaLeft
          : LogicalKeyboardKey.controlLeft;
      await tester.sendKeyDownEvent(paste);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(paste);
      await settle(tester);
      expect(find.text('http://tv.example.net:8080'), findsOneWidget);

      await press(tester, LogicalKeyboardKey.tab);
      tester.testTextInput.enterText('camille');
      await settle(tester);
      expect(typedIn(tester, text.phoneUsername), isTrue);
      expect(find.text('camille'), findsOneWidget);

      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(typedIn(tester, text.phoneServer), isTrue);
    }, variant: computers);

    testWidgets('it comes before the QR code', (tester) async {
      await openApp(
        tester,
        MemoryVault(),
        overrides: [
          ...checking(FakeChecker()),
          phoneFormOpenerProvider.overrideWithValue((_) async => null),
        ],
      );
      await tester.pumpAndSettle();
      await press(tester, LogicalKeyboardKey.enter);
      expect(find.byType(RemoteEntryPage), findsOneWidget);
    }, variant: computers);
  });
}

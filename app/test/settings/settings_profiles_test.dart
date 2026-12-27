import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/profiles/ui/profile_editor_page.dart';
import 'package:screen_one/profiles/ui/who_is_watching_page.dart';
import 'package:screen_one/settings/ui/settings_page.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/kept.dart';
import '../support/profiles.dart';

void main() {
  // The language of the tests: English.
  final text = lookupAppLocalizations(const Locale('en'));

  /// Lets a panel slide, and the screens move: the editor has a caret that
  /// blinks, so nothing settles while it shows.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    for (var i = 0; i < 3; i++) {
      await tester.pump(ScreenOneMotion.panel);
    }
  }

  Future<void> press(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    int times = 1,
  }) async {
    for (var i = 0; i < times; i++) {
      await tester.sendKeyEvent(key);
      await settle(tester);
    }
  }

  /// Opens « Profils » of the settings, on its avatars, with [profiles] and
  /// the parental code in [vault]: from several profiles, as the one chosen
  /// last.
  Future<void> openProfiles(
    WidgetTester tester,
    MemoryProfiles profiles,
    MemoryParentalVault vault,
  ) async {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      opening: MenuPage.settings,
      profiles: profiles,
      parental: vault,
    );
    await settle(tester);
    if (find.byType(WhoIsWatchingPage).evaluate().isNotEmpty) {
      await press(tester, LogicalKeyboardKey.select);
    }
    expect(find.byType(SettingsPage), findsOneWidget);
    await press(tester, LogicalKeyboardKey.arrowDown, times: 2);
    await press(tester, LogicalKeyboardKey.arrowRight);
  }

  /// The name under the avatar selected, if one is.
  String? selectedFace(WidgetTester tester) => tester
      .widgetList<Avatar>(find.byType(Avatar))
      .where((avatar) => avatar.selected ?? false)
      .firstOrNull
      ?.name;

  String? selectedRow(WidgetTester tester) => tester
      .widgetList<SettingRow>(find.byType(SettingRow))
      .where((row) => row.selected ?? false)
      .firstOrNull
      ?.label;

  SettingRow row(WidgetTester tester, String label) => tester
      .widgetList<SettingRow>(find.byType(SettingRow))
      .firstWhere((row) => row.label == label);

  bool codeOpen(WidgetTester tester) =>
      tester.widget<PinPanel>(find.byType(PinPanel)).open;

  /// Types [code] with the digits of the remote, and lets it be checked.
  Future<void> typeCode(WidgetTester tester, String code) async {
    for (final digit in code.split('')) {
      await tester.sendKeyEvent(
        LogicalKeyboardKey.findKeyByKeyId(
          LogicalKeyboardKey.digit0.keyId + int.parse(digit),
        )!,
      );
      await tester.pump();
    }
    await tester.pump(ScreenOneMotion.pinCheck);
    await settle(tester);
  }

  String? toast(WidgetTester tester) => tester
      .widgetList<NotificationToast>(find.byType(NotificationToast))
      .where((toast) => toast.visible)
      .firstOrNull
      ?.message;

  testWidgets('« Profiles » comes after the subscriptions, with the avatars '
      'of the device, then « Add »', (tester) async {
    await openProfiles(
      tester,
      MemoryProfiles([camille, sam, leo]),
      MemoryParentalVault(),
    );

    expect([
      for (final avatar in tester.widgetList<Avatar>(find.byType(Avatar))) ...[
        avatar.name,
      ],
    ], containsAllInOrder(['Camille', 'Sam', 'Léo', text.profileAdd]));
    expect(find.text(text.profileKidUpTo10Label), findsOneWidget);
    expect(selectedFace(tester), 'Camille');
    expect(
      row(tester, text.profileAdultContent).value,
      text.profileAdultHidden,
    );
    expect(row(tester, text.profileAdultContent).end, SettingEnd.lock);
    expect(row(tester, text.profileChangeCode).end, SettingEnd.lock);
  });

  testWidgets('← and → go through the avatars, ↓ and ↑ through the rows, '
      '← from the first avatar back to the sections', (tester) async {
    await openProfiles(
      tester,
      MemoryProfiles([camille, sam]),
      MemoryParentalVault(),
    );

    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(selectedFace(tester), 'Sam');
    await press(tester, LogicalKeyboardKey.arrowRight, times: 3);
    expect(selectedFace(tester), text.profileAdd);

    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(selectedFace(tester), isNull);
    expect(selectedRow(tester), text.profileAdultContent);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(selectedRow(tester), text.profileChangeCode);
    await press(tester, LogicalKeyboardKey.arrowUp, times: 2);
    expect(selectedFace(tester), text.profileAdd);

    await press(tester, LogicalKeyboardKey.arrowLeft, times: 2);
    expect(selectedFace(tester), 'Camille');
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(selectedFace(tester), isNull);
    final tab = tester.widget<SettingsSectionTab>(
      find.byWidgetPredicate(
        (w) =>
            w is SettingsSectionTab && w.label == text.settingsSectionProfiles,
      ),
    );
    expect(tab.selected, isTrue);
  });

  testWidgets('OK edits the profile selected, or adds one; Back comes back '
      'on it', (tester) async {
    await openProfiles(
      tester,
      MemoryProfiles([camille, sam]),
      MemoryParentalVault(),
    );

    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.enter);
    expect(find.byType(ProfileEditorPage), findsOneWidget);
    expect(find.text('Sam'), findsWidgets);
    expect(find.text(text.profileDelete), findsOneWidget);

    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byType(ProfileEditorPage), findsNothing);
    expect(selectedFace(tester), 'Sam');
    // The settings have the remote again.
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(selectedFace(tester), text.profileAdd);

    await press(tester, LogicalKeyboardKey.enter);
    expect(find.byType(ProfileEditorPage), findsOneWidget);
    expect(find.text(text.profileDelete), findsNothing);
  });

  testWidgets('from a child’s profile, a profile is edited once the code '
      'is typed', (tester) async {
    await openProfiles(
      tester,
      MemoryProfiles([camille, leo.copyWith(chosenAt: profilesMadeAt)]),
      MemoryParentalVault(code: '1234'),
    );

    await press(tester, LogicalKeyboardKey.enter);
    expect(codeOpen(tester), isTrue);
    expect(find.byType(ProfileEditorPage), findsNothing);
    // Back closes the code, back on the avatars.
    await press(tester, LogicalKeyboardKey.escape);
    expect(codeOpen(tester), isFalse);
    expect(find.byType(SettingsPage), findsOneWidget);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(selectedFace(tester), 'Léo');

    await press(tester, LogicalKeyboardKey.enter);
    await typeCode(tester, '9999');
    expect(find.byType(ProfileEditorPage), findsNothing);
    await typeCode(tester, '1234');
    expect(find.byType(ProfileEditorPage), findsOneWidget);
    expect(codeOpen(tester), isFalse);
  });

  testWidgets('the adult content is chosen once the code is typed', (
    tester,
  ) async {
    final vault = MemoryParentalVault(code: '1234');
    await openProfiles(tester, MemoryProfiles([camille]), vault);
    await press(tester, LogicalKeyboardKey.arrowDown);

    await press(tester, LogicalKeyboardKey.enter);
    expect(codeOpen(tester), isTrue);
    await typeCode(tester, '1234');
    expect(codeOpen(tester), isFalse);
    final panel = tester.widget<SidePanel>(find.byType(SidePanel));
    expect(panel.open, isTrue);
    expect(panel.title, text.profileAdultContent);
    final choices = tester
        .widgetList<PanelChoice>(find.byType(PanelChoice))
        .toList();
    expect(
      [for (final choice in choices) choice.label],
      [text.profileAdultHidden, text.profileAdultShown],
    );
    expect(choices.first.current, isTrue);

    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);

    expect(vault.adults, isTrue);
    expect(tester.widget<SidePanel>(find.byType(SidePanel)).open, isFalse);
    expect(row(tester, text.profileAdultContent).value, text.profileAdultShown);
  });

  testWidgets('the adult content makes the code first, when there is none', (
    tester,
  ) async {
    final vault = MemoryParentalVault();
    await openProfiles(tester, MemoryProfiles([camille]), vault);
    await press(tester, LogicalKeyboardKey.arrowDown);

    await press(tester, LogicalKeyboardKey.enter);
    await typeCode(tester, '2580');
    await typeCode(tester, '2580');

    expect(vault.code, '2580');
    expect(tester.widget<SidePanel>(find.byType(SidePanel)).open, isTrue);
  });

  testWidgets('the parental code is changed, and Back closes it first', (
    tester,
  ) async {
    final vault = MemoryParentalVault(code: '1234');
    await openProfiles(tester, MemoryProfiles([camille]), vault);
    await press(tester, LogicalKeyboardKey.arrowDown, times: 2);

    await press(tester, LogicalKeyboardKey.enter);
    await press(tester, LogicalKeyboardKey.escape);
    expect(codeOpen(tester), isFalse);
    expect(selectedRow(tester), text.profileChangeCode);

    await press(tester, LogicalKeyboardKey.enter);
    await typeCode(tester, '1234');
    await typeCode(tester, '5678');
    await typeCode(tester, '5678');

    expect(vault.code, '5678');
    expect(codeOpen(tester), isFalse);
    expect(toast(tester), text.profileCodeChanged);
    expect(selectedRow(tester), text.profileChangeCode);
  });
}

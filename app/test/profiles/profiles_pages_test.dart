import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/first_launch/ui/import_page.dart';
import 'package:screen_one/first_launch/ui/welcome_page.dart';
import 'package:screen_one/first_sorting/ui/last_step_page.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/profiles/ui/profiles_page.dart';
import 'package:screen_one/profiles/ui/who_is_watching_page.dart';
import 'package:screen_one/settings/ui/settings_page.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/kept.dart';
import '../support/profiles.dart';

void main() {
  // The language of the tests: English.
  final text = lookupAppLocalizations(const Locale('en'));

  /// How many times the app asked to be closed.
  var exits = 0;

  /// Lets the screens move; the caret of the name blinks, so nothing
  /// settles while it shows.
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

  /// Opens the app with a subscription, and [profiles], on the settings,
  /// or on « Qui regarde ? » from two profiles.
  Future<void> open(
    WidgetTester tester,
    MemoryProfiles profiles, {
    MemoryParentalVault? vault,
  }) async {
    exits = 0;
    final messenger = tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'SystemNavigator.pop') exits++;
        return null;
      });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await openApp(
      tester,
      MemoryVault([aSubscription]),
      opening: MenuPage.settings,
      profiles: profiles,
      parental: vault,
    );
    await tester.pumpAndSettle();
  }

  GoRouter routerOf(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Overlay).first));

  bool selected(WidgetTester tester, Finder finder) =>
      Focus.of(tester.element(finder)).hasFocus;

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

  /// Types [name] on the keyboard on screen.
  Future<void> typeName(WidgetTester tester, String name) async {
    for (final letter in name.split('')) {
      await tester.tap(find.text(letter == ' ' ? text.profileSpace : letter));
      await tester.pump();
    }
    await settle(tester);
  }

  String? toast(WidgetTester tester) {
    final toasts = tester
        .widgetList<NotificationToast>(find.byType(NotificationToast))
        .where((toast) => toast.visible);
    return toasts.firstOrNull?.message;
  }

  String? pinError(WidgetTester tester) =>
      tester.widget<PinPanel>(find.byType(PinPanel)).error;

  group('« Qui regarde ? »', () {
    testWidgets('opens the app from two profiles, on the profile watching', (
      tester,
    ) async {
      final profiles = MemoryProfiles([camille, sam]);
      await open(tester, profiles);

      expect(find.byType(WhoIsWatchingPage), findsOneWidget);
      expect(find.text(text.profileWhoIsWatching), findsOneWidget);
      expect(selected(tester, find.text('Camille')), isTrue);

      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.select);

      expect(find.byType(SettingsPage), findsOneWidget);
      expect(profiles.kept.last.chosenAt, isNotNull);
      expect(profiles.kept.first.chosenAt, isNull);
    });

    testWidgets('asks for the code to leave a child’s profile', (tester) async {
      final profiles = MemoryProfiles([
        camille,
        leo.copyWith(chosenAt: profilesMadeAt),
      ]);
      await open(tester, profiles, vault: MemoryParentalVault(code: '1234'));
      expect(selected(tester, find.text('Léo')), isTrue);

      await press(tester, LogicalKeyboardKey.arrowLeft);
      await press(tester, LogicalKeyboardKey.select);
      expect(tester.widget<PinPanel>(find.byType(PinPanel)).open, isTrue);

      await typeCode(tester, '1111');
      expect(pinError(tester), text.profileWrongCode);
      expect(find.byType(WhoIsWatchingPage), findsOneWidget);

      await typeCode(tester, '1234');
      expect(find.byType(SettingsPage), findsOneWidget);
      expect(profiles.kept.first.chosenAt, isNotNull);
    });

    testWidgets('closes the code with Back, back on the profiles', (
      tester,
    ) async {
      await open(
        tester,
        MemoryProfiles([camille, leo.copyWith(chosenAt: profilesMadeAt)]),
        vault: MemoryParentalVault(code: '1234'),
      );
      await press(tester, LogicalKeyboardKey.arrowLeft);
      await press(tester, LogicalKeyboardKey.select);

      await press(tester, LogicalKeyboardKey.escape);

      expect(tester.widget<PinPanel>(find.byType(PinPanel)).open, isFalse);
      // On the profile it was to open.
      expect(selected(tester, find.text('Camille')), isTrue);
      // Back again: out of the app, its first screen.
      await press(tester, LogicalKeyboardKey.escape);
      expect(exits, 1);
    });

    testWidgets('is opened by the avatar after the menu', (tester) async {
      await open(tester, MemoryProfiles([camille]));
      await press(tester, LogicalKeyboardKey.arrowUp);

      // From « Paramètres », the last page of the menu.
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(selected(tester, find.text('C')), isTrue);
      await press(tester, LogicalKeyboardKey.select);
      expect(find.byType(WhoIsWatchingPage), findsOneWidget);

      await press(tester, LogicalKeyboardKey.escape);
      expect(find.byType(WhoIsWatchingPage), findsNothing);
      expect(find.byType(SettingsPage), findsOneWidget);
    });

    testWidgets('down from the avatar goes back to the page', (tester) async {
      await open(tester, MemoryProfiles([camille]));
      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.arrowRight);

      await press(tester, LogicalKeyboardKey.arrowDown);

      expect(selected(tester, find.text('C')), isFalse);
      expect(
        tester.widget<MenuLayout>(find.byType(MenuLayout)).menuShown,
        isFalse,
      );
    });

    testWidgets('leads to « Gérer les profils »', (tester) async {
      await open(tester, MemoryProfiles([camille, sam]));

      await tester.tap(find.text(text.profileManage));
      await settle(tester);

      expect(find.byType(ProfilesPage), findsOneWidget);
      expect(find.text(text.profileManage), findsOneWidget);
    });
  });

  group('the first launch', () {
    Future<void> openProfiles(
      WidgetTester tester,
      MemoryProfiles profiles,
    ) async {
      await openApp(tester, MemoryVault(), profiles: profiles);
      await settle(tester);
      GoRouter.of(tester.element(find.byType(WelcomePage))).go(profilesPath);
      await settle(tester);
    }

    testWidgets('makes the first profile in the editor, then goes on', (
      tester,
    ) async {
      final profiles = MemoryProfiles();
      await openProfiles(tester, profiles);
      expect(find.text(text.profileFirstTitle), findsOneWidget);

      // Nothing typed yet.
      await tester.tap(find.text(text.profileSave));
      await settle(tester);
      expect(toast(tester), text.profileNameMissing);

      await typeName(tester, 'camille');
      expect(find.text('Camille'), findsOneWidget);
      await tester.tap(find.text(text.profileSave));
      await settle(tester);

      expect(profiles.kept.single.name, 'Camille');
      expect(find.text(text.profileListTitle), findsOneWidget);
      expect(toast(tester), text.profileCreated('Camille'));
      // On « Ajouter », to add the next one.
      expect(selected(tester, find.text(text.profileAdd)), isTrue);

      await tester.tap(find.text(text.profileContinue));
      await settle(tester);
      expect(find.byType(LastStepPage), findsOneWidget);
    });

    testWidgets('goes back to the import without a profile', (tester) async {
      await openProfiles(tester, MemoryProfiles());

      await press(tester, LogicalKeyboardKey.escape);

      expect(find.byType(ImportPage), findsOneWidget);
    });

    testWidgets('edits a profile from the list', (tester) async {
      final profiles = MemoryProfiles([camille]);
      await openProfiles(tester, profiles);
      expect(selected(tester, find.text('Camille')), isTrue);

      await press(tester, LogicalKeyboardKey.select);
      expect(find.text(text.profileEditTitle), findsOneWidget);
      // The keyboard selected, as in the mock-up.
      expect(selected(tester, find.text('a')), isTrue);
      await tester.tap(find.text(text.profileClearAll));
      await typeName(tester, 'cami');
      await press(tester, LogicalKeyboardKey.arrowDown, times: 4);
      await tester.tap(find.text(text.profileSave));
      await settle(tester);

      expect(profiles.kept.single.name, 'Cami');
      expect(toast(tester), text.profileEdited('Cami'));
      expect(find.text(text.profileListTitle), findsOneWidget);
    });
  });

  group('the editor', () {
    Future<void> openEditor(
      WidgetTester tester,
      MemoryProfiles profiles, {
      MemoryParentalVault? vault,
      ProfileId? id,
    }) async {
      await open(tester, profiles, vault: vault);
      if (find.byType(WhoIsWatchingPage).evaluate().isNotEmpty) {
        routerOf(tester).go(manageProfilesPath);
      } else {
        unawaited(routerOf(tester).push<void>(manageProfilesPath));
      }
      await settle(tester);
      final index = id == null
          ? profiles.kept.length
          : profiles.kept.indexWhere((it) => it.id == id);
      await tester.tap(find.byType(Avatar).at(index));
      await settle(tester);
    }

    testWidgets('says when the name is taken, or too long', (tester) async {
      await openEditor(tester, MemoryProfiles([camille]));
      expect(find.text(text.profileNewTitle), findsOneWidget);

      await typeName(tester, 'camille');
      await tester.tap(find.text(text.profileSave));
      await settle(tester);
      expect(toast(tester), text.profileNameTaken('Camille'));

      await typeName(tester, 'abcdefgh');
      expect(toast(tester), text.profileNameTooLong(profileNameMaxLength));
    });

    testWidgets('makes a child’s profile once the code is made', (
      tester,
    ) async {
      final profiles = MemoryProfiles([camille]);
      final vault = MemoryParentalVault();
      await openEditor(tester, profiles, vault: vault);
      await typeName(tester, 'léo');
      await tester.tap(find.text(text.profileKid));
      await settle(tester);
      expect(find.text(text.profileKidUpTo10Text), findsOneWidget);

      await tester.tap(find.text(text.profileSave));
      await settle(tester);
      expect(find.text(text.profileNewCodeTitle), findsOneWidget);
      await typeCode(tester, '1234');
      expect(find.text(text.profileConfirmCodeTitle), findsOneWidget);
      await typeCode(tester, '4321');
      expect(pinError(tester), text.profileCodesDiffer);
      expect(find.text(text.profileNewCodeTitle), findsOneWidget);
      await typeCode(tester, '1234');
      await typeCode(tester, '1234');

      expect(vault.code, '1234');
      expect(profiles.kept.last.name, 'Léo');
      expect(profiles.kept.last.kid, KidLimit.upTo10);
      expect(toast(tester), text.profileCreated('Léo'));
    });

    testWidgets('picks a color, and cycles the age limits', (tester) async {
      final profiles = MemoryProfiles([camille]);
      await openEditor(tester, profiles, vault: MemoryParentalVault(code: '1'));
      await typeName(tester, 'sam');

      await tester.tap(find.byType(AvatarSwatch).at(5));
      for (final _ in KidLimit.values) {
        await tester.tap(find.text(text.profileKid));
      }
      await settle(tester);
      await tester.tap(find.text(text.profileSave));
      await settle(tester);

      expect(profiles.kept.last.color, 5);
      expect(profiles.kept.last.kid, KidLimit.none);
    });

    testWidgets('erases with the key on screen, and with a keyboard', (
      tester,
    ) async {
      await openEditor(tester, MemoryProfiles([camille]));
      await typeName(tester, 'sam');

      await tester.tap(find.bySemanticsLabel(text.profileErase));
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await settle(tester);
      expect(find.text('S'), findsWidgets);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA, character: 'a');
      await settle(tester);
      expect(find.text('Sa'), findsOneWidget);
    });

    testWidgets('deletes a profile once asked, the question on « Annuler »', (
      tester,
    ) async {
      final profiles = MemoryProfiles([camille, sam]);
      await openEditor(tester, profiles, id: sam.id);
      final cancel = find.descendant(
        of: find.byType(SidePanel),
        matching: find.text(text.profileCancel),
      );

      await tester.tap(find.text(text.profileDelete));
      await settle(tester);
      expect(find.text(text.profileDeleteTitle('Sam')), findsOneWidget);
      expect(selected(tester, cancel), isTrue);
      await press(tester, LogicalKeyboardKey.select);
      expect(profiles.kept, hasLength(2));
      expect(tester.widget<SidePanel>(find.byType(SidePanel)).open, isFalse);

      // Back on « Supprimer », which asks again.
      await press(tester, LogicalKeyboardKey.select);
      expect(selected(tester, cancel), isTrue);
      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.select);

      expect(profiles.kept, [camille]);
      expect(profiles.deleted, [sam.id]);
      expect(find.text(text.profileManage), findsOneWidget);
      expect(toast(tester), text.profileDeleted('Sam'));
    });

    testWidgets('keeps one profile at least', (tester) async {
      await openEditor(tester, MemoryProfiles([camille]), id: camille.id);

      expect(find.text(text.profileDelete), findsNothing);
      await press(tester, LogicalKeyboardKey.escape);
      expect(find.text(text.profileManage), findsOneWidget);
    });
  });

  group('« Gérer les profils »', () {
    Future<void> openManage(
      WidgetTester tester,
      MemoryProfiles profiles,
      MemoryParentalVault vault,
    ) async {
      await open(tester, profiles, vault: vault);
      unawaited(routerOf(tester).push<void>(manageProfilesPath));
      await settle(tester);
    }

    testWidgets('shows the adult content once the code is made', (
      tester,
    ) async {
      final vault = MemoryParentalVault();
      await openManage(tester, MemoryProfiles([camille]), vault);
      expect(find.text(text.profileAdultHidden), findsOneWidget);

      await tester.tap(find.text(text.profileAdultContent));
      await settle(tester);
      await typeCode(tester, '2580');
      await typeCode(tester, '2580');
      expect(tester.widget<SidePanel>(find.byType(SidePanel)).open, isTrue);
      await tester.tap(find.text(text.profileAdultShown));
      await settle(tester);

      expect(vault.adults, isTrue);
      expect(vault.code, '2580');
      expect(tester.widget<SidePanel>(find.byType(SidePanel)).open, isFalse);
      expect(find.text(text.profileAdultShown), findsOneWidget);
    });

    testWidgets('asks for the code before the adult content', (tester) async {
      final vault = MemoryParentalVault(code: '1234', adults: true);
      await openManage(tester, MemoryProfiles([camille]), vault);

      await tester.tap(find.text(text.profileAdultContent));
      await settle(tester);
      expect(find.text(text.profileCodeTitle), findsOneWidget);
      // Back closes the code, back on the row.
      await press(tester, LogicalKeyboardKey.escape);
      expect(tester.widget<PinPanel>(find.byType(PinPanel)).open, isFalse);

      await tester.tap(find.text(text.profileAdultContent));
      await settle(tester);
      await typeCode(tester, '1234');
      await press(tester, LogicalKeyboardKey.escape);
      expect(tester.widget<SidePanel>(find.byType(SidePanel)).open, isFalse);
      expect(vault.adults, isTrue);
    });

    testWidgets('changes the code', (tester) async {
      final vault = MemoryParentalVault(code: '1234');
      await openManage(tester, MemoryProfiles([camille]), vault);

      await tester.tap(find.text(text.profileChangeCode));
      await settle(tester);
      expect(find.text(text.profileCodeTitle), findsOneWidget);
      await typeCode(tester, '1234');
      await typeCode(tester, '5678');
      await typeCode(tester, '5678');

      expect(vault.code, '5678');
      expect(toast(tester), text.profileCodeChanged);
    });

    testWidgets('erases a digit typed', (tester) async {
      final vault = MemoryParentalVault(code: '1234');
      await openManage(tester, MemoryProfiles([camille]), vault);
      await tester.tap(find.text(text.profileChangeCode));
      await settle(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.digit9);
      await tester.tap(find.bySemanticsLabel(text.profileErase).last);
      await settle(tester);
      expect(tester.widget<PinPanel>(find.byType(PinPanel)).filled, 0);
      // The keys on screen type too.
      await tester.tap(find.text('1'));
      await tester.sendKeyEvent(LogicalKeyboardKey.numpad2);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pump();
      expect(tester.widget<PinPanel>(find.byType(PinPanel)).filled, 2);
    });

    testWidgets('is behind the code on a child’s profile', (tester) async {
      await openManage(
        tester,
        MemoryProfiles([leo]),
        MemoryParentalVault(code: '1234'),
      );
      expect(find.text(text.profileCodeTitle), findsOneWidget);
      expect(find.text(text.profileManage), findsNothing);

      await typeCode(tester, '1234');

      expect(find.text(text.profileManage), findsOneWidget);
      expect(selected(tester, find.text('Léo')), isTrue);
    });

    testWidgets('leaves with Back from the code, on a child’s profile', (
      tester,
    ) async {
      await openManage(
        tester,
        MemoryProfiles([leo]),
        MemoryParentalVault(code: '1234'),
      );

      await press(tester, LogicalKeyboardKey.escape);

      expect(find.byType(ProfilesPage), findsNothing);
      expect(find.byType(SettingsPage), findsOneWidget);
    });
  });
}

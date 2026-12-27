import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/account/ui/account_pairing_page.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_launch/state/setup.dart';
import 'package:screen_one/first_launch/state/start_screen.dart';
import 'package:screen_one/first_launch/ui/import_page.dart';
import 'package:screen_one/first_sorting/ui/countries_page.dart';
import 'package:screen_one/first_sorting/ui/good_show_page.dart';
import 'package:screen_one/first_sorting/ui/last_step_page.dart';
import 'package:screen_one/first_sorting/ui/my_channels_page.dart';
import 'package:screen_one/home/ui/home_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/profiles/ui/profiles_page.dart';
import 'package:screen_one/subscriptions/data/catalog_importer.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/account.dart';
import '../support/importing.dart';
import '../support/kept.dart';
import '../support/profiles.dart';
import '../support/settings.dart';
import '../support/sorting.dart';

void main() {
  final key = SettingKeys.setup(aSubscription.id);

  /// The settings of a device whose setup was left at [step].
  MemorySettings leftAt(SetupStep step) => MemorySettings({key: step.name});

  group('the app opens', () {
    ProviderContainer containerWith(
      MemorySettings settings, {
      MemoryProfiles? profiles,
      ImportedCatalog? catalog,
    }) => ProviderContainer.test(
      overrides: [
        ...settingsOverrides(settings: settings),
        subscriptionVaultProvider.overrideWithValue(
          MemoryVault([aSubscription]),
        ),
        ...profiled(profiles: profiles),
        catalogRepositoryProvider.overrideWith(
          (ref) => catalog ?? ImportedCatalog(),
        ),
      ],
    );

    Future<(StartScreen, String?)> opening(ProviderContainer container) async {
      final start = await container.read(startScreenProvider.future);
      return (start, container.read(setupProvider));
    }

    for (final (step, path) in [
      (SetupStep.profiles, profilesPath),
      (SetupStep.sorting, lastStepPath),
      (SetupStep.countries, countriesPath),
      (SetupStep.channels, myChannelsPath),
      (SetupStep.later, lastStepPath),
    ]) {
      test('where the setup was left: ${step.name}', () async {
        // Before « Qui regarde ? » too.
        final container = containerWith(
          leftAt(step),
          profiles: MemoryProfiles([camille, sam]),
        );
        expect(await opening(container), (StartScreen.setup, path));
      });
    }

    test('on the import, when no profile was made', () async {
      final profiles = MemoryProfiles([]);
      final container = containerWith(
        leftAt(SetupStep.profiles),
        profiles: profiles,
      );
      expect(await opening(container), (StartScreen.setup, importPath));
      // « Créer les profils » makes the first one.
      expect(profiles.kept, isEmpty);
    });

    test('on the home, while the channels left for later miss', () async {
      final container = containerWith(
        leftAt(SetupStep.later),
        catalog: ImportedCatalog({}),
      );
      expect(await opening(container), (StartScreen.home, null));
    });

    test('on the home, once set up', () async {
      final container = containerWith(MemorySettings());
      expect(await opening(container), (StartScreen.home, null));
    });
  });

  group('the setup', () {
    Setup setupWith(MemorySettings settings) => ProviderContainer.test(
      overrides: [
        ...settingsOverrides(settings: settings),
        subscriptionVaultProvider.overrideWithValue(
          MemoryVault([aSubscription]),
        ),
        ...accountOverrides(),
      ],
    ).read(setupProvider.notifier);

    test('keeps each step, then nothing once over', () async {
      final settings = MemorySettings();
      final setup = setupWith(settings);

      await setup.begin(aSubscription.id, another: false);
      expect(settings.values[key], 'profiles');
      await setup.reached(SetupStep.countries);
      expect(settings.values[key], 'countries');
      await setup.finish();
      expect(settings.values, isNot(contains(key)));
      // The first sorting done again is not a setup.
      await setup.reached(SetupStep.countries);
      expect(settings.values, isNot(contains(key)));
    });

    test('of another subscription begins after the profiles', () async {
      final settings = MemorySettings();
      await setupWith(settings).begin(aSubscription.id, another: true);
      expect(settings.values[key], 'sorting');
    });
  });

  group('closed before the end, the app', () {
    Future<void> openAgain(
      WidgetTester tester,
      MemorySettings settings, {
      MemoryProfiles? profiles,
      ImportedCatalog? catalog,
      FakeImporter? importer,
    }) async {
      await openApp(
        tester,
        MemoryVault([aSubscription]),
        settings: settings,
        profiles: profiles,
        catalog: catalog,
        importer: importer,
        overrides: [
          ...sorted(
            SortedSource(
              genreCounts: const {ChannelGenre.general: 24},
              countryCounts: const {'FR': 24, 'BE': 5},
              sortedChannels: tntWithout19(),
            ),
          ),
          myChannelsRepositoryProvider.overrideWith(
            (ref) => MemoryMyChannels(),
          ),
        ],
      );
      await settle(tester);
    }

    testWidgets('goes on with the countries, to « Bonne séance »', (
      tester,
    ) async {
      final settings = leftAt(SetupStep.countries);
      await openAgain(tester, settings);
      expect(find.byType(CountriesPage), findsOneWidget);

      GoRouter.of(tester.element(find.byType(CountriesPage)))
          .go(myChannelsPath);
      await settle(tester);
      expect(settings.values[key], 'channels');

      final done = find.descendant(
        of: find.byType(MyChannelsPage),
        matching: find.byType(PrimaryButton),
      );
      tester.widget<PrimaryButton>(done).onPressed!();
      await settle(tester);
      // An account is offered, once: « Plus tard ».
      expect(find.byType(AccountPairingPage), findsOneWidget);
      expect(settings.values[SettingKeys.accountOffered], isNot('true'));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settle(tester);
      expect(find.byType(GoodShowPage), findsOneWidget);
      expect(settings.values[SettingKeys.accountOffered], 'true');
      expect(settings.values, isNot(contains(key)));
    });

    testWidgets('goes on with the import, and says that all is there', (
      tester,
    ) async {
      await openAgain(
        tester,
        leftAt(SetupStep.profiles),
        profiles: MemoryProfiles([]),
      );
      expect(find.byType(ImportPage), findsOneWidget);
      expect(
        tester
            .widgetList<ImportLine>(find.byType(ImportLine))
            .every((line) => line.state == ImportLineState.ready),
        isTrue,
      );
    });

    testWidgets('goes on with the profiles already made', (tester) async {
      await openAgain(
        tester,
        leftAt(SetupStep.profiles),
        profiles: MemoryProfiles([camille, sam]),
      );
      expect(find.byType(ProfilesPage), findsOneWidget);
    });

    testWidgets('waits again for the channels, left for later if they do '
        'not come', (tester) async {
      final settings = leftAt(SetupStep.sorting);
      final importer = FakeImporter();
      await openAgain(
        tester,
        settings,
        catalog: ImportedCatalog({}),
        importer: importer,
      );
      expect(find.byType(LastStepPage), findsOneWidget);
      expect(tester.widget<NotReady>(find.byType(NotReady)).ready, isFalse);

      importer.tell(
        const PartFailed(
          ImportPart.channels,
          SourceFailure.serverUnreachable(),
        ),
      );
      await settle(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settle(tester);
      expect(find.byType(HomePage), findsOneWidget);
      expect(settings.values[key], 'later');
    });
  });
}

/// Lets the screens move, without waiting for the import to stand still.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

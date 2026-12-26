import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one/settings/state/device_region.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one/titles/state/title_upkeep.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/settings.dart';
import '../support/titles.dart';

/// A movie in Spanish, in one version.
const Work _spanish = Work(
  key: WorkKey('el viaje|2024'),
  kind: CatalogKind.movie,
  title: 'El Viaje',
  titleKey: 'el viaje',
  year: 2024,
  languages: {'es'},
  versions: [
    WorkVersion(
      id: 601,
      tags: VersionTags(language: 'es'),
      extension: 'mkv',
    ),
  ],
);

void main() {
  /// The app on a device in [device], its interface in [interface] if
  /// given, with the sound in [sound] if chosen, and [more].
  Future<ProviderContainer> appIn({
    required String device,
    String? interface,
    String? sound,
    List<Override> more = const [],
  }) async {
    final container = ProviderContainer.test(
      overrides: [
        settingsRepositoryProvider.overrideWith(
          (ref) async => MemorySettings({SettingKeys.audioLanguage: ?sound}),
        ),
        deviceRegionProvider.overrideWithValue((
          language: device,
          country: null,
        )),
        if (interface != null)
          titleLanguageProvider.overrideWithValue(interface),
        ...more,
      ],
    );
    await container.read(appSettingsProvider.future);
    return container;
  }

  group('the language of the viewer', () {
    test('is the one of the device, when only the tracks speak it', () async {
      final app = await appIn(device: 'es', interface: 'en');

      expect(app.read(viewerLanguageProvider), 'es');
    });

    test('is the one of the interface, else', () async {
      // The interface speaks French, but the viewer chose English.
      expect(
        (await appIn(
          device: 'fr',
          interface: 'en',
        )).read(viewerLanguageProvider),
        'en',
      );
      // Japanese is not offered for the tracks.
      expect(
        (await appIn(
          device: 'ja',
          interface: 'en',
        )).read(viewerLanguageProvider),
        'en',
      );
    });
  });

  group('the preferred language', () {
    test('is the one of the sound chosen', () async {
      final app = await appIn(device: 'fr', interface: 'fr', sound: 'de');

      expect(app.read(preferredLanguageProvider), 'de');
      expect(app.read(versionChoiceProvider).language, 'de');
      expect(app.read(versionChoiceProvider).original, isFalse);
    });

    test('is the one of the viewer, else', () async {
      final original = await appIn(
        device: 'es',
        interface: 'en',
        sound: originalAudio,
      );
      expect(original.read(preferredLanguageProvider), 'es');
      expect(original.read(versionChoiceProvider).original, isTrue);

      final none = await appIn(device: 'fr', interface: 'fr');
      expect(none.read(preferredLanguageProvider), 'fr');
    });
  });

  group('the movies shown', () {
    Future<Set<String>> shown({
      required List<Work> works,
      String device = 'fr',
      String? sound,
    }) async {
      final app = await appIn(
        device: device,
        sound: sound,
        // The interface in French.
        more: TitleWorld(works: works).overrides,
      );
      return await app.read(shownLanguagesProvider(CatalogKind.movie).future);
    }

    test('are in the language of the viewer', () async {
      expect(await shown(works: [voyage, _spanish]), {'fr'});
      expect(await shown(works: [voyage, _spanish], device: 'es'), {'es'});
    });

    test('stay the same whatever the sound chosen', () async {
      expect(await shown(works: [voyage, _spanish], sound: 'es'), {'fr'});
    });

    test('are in the language of the interface, without lists in it', () async {
      expect(await shown(works: [voyage, _spanish], device: 'de'), {'fr'});
    });

    test('are in every language, without lists in either', () async {
      expect(await shown(works: [_spanish], device: 'de'), isEmpty);
    });
  });
}

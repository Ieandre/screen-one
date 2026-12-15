import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/first_sorting/state/home_country.dart';
import 'package:screen_one/settings/state/device_region.dart';

void main() {
  group('the region of the device', () {
    test('is its language and its country', () {
      expect(regionOf(const Locale('fr', 'BE')), (
        language: 'fr',
        country: 'BE',
      ));
      expect(regionOf(const Locale('en')), (language: 'en', country: null));
    });

    test('speaks Norwegian whatever its written form', () {
      expect(regionOf(const Locale('nb', 'NO')).language, 'no');
      expect(regionOf(const Locale('nn', 'NO')).language, 'no');
    });
  });

  group('the country of the device', () {
    test('is the one it is set to', () {
      expect(homeCountryOf((language: 'en', country: 'GB')), 'GB');
      expect(homeCountryOf((language: 'fr', country: 'FR')), 'FR');
    });

    test('is Quebec for a device in French in Canada', () {
      expect(homeCountryOf((language: 'fr', country: 'CA')), 'QC');
      expect(homeCountryOf((language: 'en', country: 'CA')), 'CA');
    });

    test('is the main one of its language, without a country', () {
      expect(homeCountryOf((language: 'de', country: null)), 'DE');
      // English has no main country.
      expect(homeCountryOf((language: 'en', country: null)), isNull);
      expect(homeCountryOf((language: 'ja', country: null)), isNull);
    });
  });

  test('shows its country and International before a choice', () {
    expect(defaultCountriesOf((language: 'fr', country: 'FR')), {'FR', 'INT'});
    expect(defaultCountriesOf((language: 'en', country: null)), {'INT'});
  });

  test('suggests its country, International, then its language', () {
    expect(suggestedCountriesOf((language: 'fr', country: 'FR')), [
      'FR',
      'INT',
      'BE',
      'CH',
      'QC',
    ]);
    expect(suggestedCountriesOf((language: 'de', country: 'CH')), [
      'CH',
      'INT',
      'DE',
      'AT',
    ]);
    expect(suggestedCountriesOf((language: 'ja', country: 'JP')), [
      'JP',
      'INT',
    ]);
  });

  group('the numbering of Mes chaînes', () {
    const listed = {'FR', 'BE', 'DE', 'GB', 'INT', 'MX'};

    test('is the one of the country of the device', () {
      expect(
        numberingCountryOf(
          (language: 'en', country: 'GB'),
          shown: const ['FR'],
          listed: listed,
        ),
        'GB',
      );
    });

    test('is the one of a neighbour of its language, else', () {
      expect(
        numberingCountryOf(
          (language: 'fr', country: 'BE'),
          shown: const ['BE', 'INT'],
          listed: listed,
        ),
        'FR',
      );
      expect(
        numberingCountryOf(
          (language: 'de', country: 'CH'),
          shown: const ['INT'],
          listed: listed,
        ),
        'DE',
      );
    });

    test('is the first numbered country shown, else', () {
      expect(
        numberingCountryOf(
          (language: 'es', country: 'MX'),
          shown: const ['MX', 'INT', 'GB'],
          listed: listed,
        ),
        'GB',
      );
    });

    test('skips a country the list lacks', () {
      expect(
        numberingCountryOf(
          (language: 'it', country: 'IT'),
          shown: const ['FR'],
          listed: listed,
        ),
        'FR',
      );
    });

    test('is none without a numbered country', () {
      expect(
        numberingCountryOf(
          (language: 'es', country: 'MX'),
          shown: const ['MX', 'INT'],
          listed: listed,
        ),
        isNull,
      );
    });
  });
}

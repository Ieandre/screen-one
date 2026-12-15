import 'package:screen_one/settings/state/device_region.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';

/// The countries of each language, the main one first, as the sorting
/// writes them: they are suggested after the country of the device.
const languageCountries = <String, List<String>>{
  'fr': ['FR', 'BE', 'CH', 'QC'],
  'en': ['GB', 'US', 'CA', 'IE', 'AU'],
  'de': ['DE', 'AT', 'CH'],
  'it': ['IT', 'CH'],
  'es': ['ES', 'MX', 'AR', 'CO'],
  'pt': ['PT', 'BR'],
  'nl': ['NL', 'BE'],
  'sv': ['SE'],
  'da': ['DK'],
  'no': ['NO'],
  'pl': ['PL'],
  'el': ['GR', 'CY'],
  'tr': ['TR'],
};

/// Countries without a numbering of their own, whose viewers know the one
/// of a neighbour that speaks their language: French speakers of Belgium
/// know the TNT, German speakers of Switzerland the German order.
const _neighbourNumberings = <String, Map<String, String>>{
  'BE': {'fr': 'FR', 'nl': 'NL'},
  'CH': {'fr': 'FR', 'de': 'DE', 'it': 'IT'},
  'LU': {'fr': 'FR', 'de': 'DE'},
  'MC': {'fr': 'FR'},
  'AT': {'de': 'DE'},
  'IE': {'en': 'GB'},
};

/// The country of [region], as the sorting writes it: Quebec for a device
/// in French in Canada. Without a country, the main one of its language,
/// if it has one.
String? homeCountryOf(DeviceRegion region) => switch (region) {
  (language: 'fr', country: 'CA') => 'QC',
  (language: _, :final String country) => country,
  (:final language, country: null) => switch (languageCountries[language]) {
    [final main, ...] when language != 'en' => main,
    _ => null,
  },
};

/// The countries shown before any choice, on a device of [region]: its own
/// and the channels of no country, mostly big sports events.
Set<String> defaultCountriesOf(DeviceRegion region) => {
  ?homeCountryOf(region),
  Regions.international,
};

/// The countries suggested to a device of [region], in this order: its
/// own, the channels of no country, then the other countries of its
/// language.
List<String> suggestedCountriesOf(DeviceRegion region) => {
  ?homeCountryOf(region),
  Regions.international,
  ...?languageCountries[region.language],
}.toList();

/// The country whose numbered channels begin « Mes chaînes » for a device
/// of [region], among the countries [listed] by the subscription: its own
/// if the dictionary numbers it, else the one of a neighbour that speaks
/// its language, else the first of the countries [shown] that is
/// numbered. Null when none is.
String? numberingCountryOf(
  DeviceRegion region, {
  required List<String> shown,
  required Set<String> listed,
}) {
  final home = homeCountryOf(region);
  final neighbour = _neighbourNumberings[home]?[region.language];
  return [?home, ?neighbour, ...shown]
      .where(
        (country) =>
            listed.contains(country) && countryNumbering(country).isNotEmpty,
      )
      .firstOrNull;
}

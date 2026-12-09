import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Adds the licenses of the fonts that come with the app (SIL Open Font
/// License 1.1) to those it shows.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: font, value: file) in _licenses.entries) {
      final text = await rootBundle.loadString(
        'packages/screen_one_design_system/fonts/$file',
      );
      yield LicenseEntryWithLineBreaks([font], text);
    }
  });
}

/// The license of each font, by name.
const _licenses = {
  'Inter': 'Inter-OFL.txt',
  'Inter Tight': 'InterTight-OFL.txt',
  'JetBrains Mono': 'JetBrainsMono-OFL.txt',
};

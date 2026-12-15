import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_region.g.dart';

/// What the device is set to: its `language` (ISO 639-1, in small
/// letters) and its `country` (ISO 3166-1, in capitals), null when it does
/// not say.
typedef DeviceRegion = ({String language, String? country});

/// The language and the country the device is set to, as its system
/// settings give them. Read from the platform, it needs no widget.
@Riverpod(keepAlive: true)
DeviceRegion deviceRegion(Ref ref) =>
    regionOf(PlatformDispatcher.instance.locale);

/// The region of [locale]. Norwegian is `no`, whatever its written form
/// (`nb`, `nn`).
DeviceRegion regionOf(Locale locale) {
  final language = locale.languageCode.toLowerCase();
  final country = locale.countryCode?.toUpperCase();
  return (
    language: switch (language) {
      'nb' || 'nn' => 'no',
      _ => language,
    },
    country: country == null || country.isEmpty ? null : country,
  );
}

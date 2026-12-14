// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'opening_channel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Where the last channel watched is, when the app opens on it (« Ouvrir
/// Screen One sur »); null to open on the page of the menu, as when no
/// channel was watched yet.

@ProviderFor(openingChannel)
final openingChannelProvider = OpeningChannelProvider._();

/// Where the last channel watched is, when the app opens on it (« Ouvrir
/// Screen One sur »); null to open on the page of the menu, as when no
/// channel was watched yet.

final class OpeningChannelProvider
    extends $FunctionalProvider<AsyncValue<String?>, String?, FutureOr<String?>>
    with $FutureModifier<String?>, $FutureProvider<String?> {
  /// Where the last channel watched is, when the app opens on it (« Ouvrir
  /// Screen One sur »); null to open on the page of the menu, as when no
  /// channel was watched yet.
  OpeningChannelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openingChannelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openingChannelHash();

  @$internal
  @override
  $FutureProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String?> create(Ref ref) {
    return openingChannel(ref);
  }
}

String _$openingChannelHash() => r'fe4886c88f14c4f1570096397e3328dd7ba73b5b';

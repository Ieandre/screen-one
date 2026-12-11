// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'opening_page.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The page of the menu the app opens on once a subscription is kept, and
/// where Back ends before leaving the app: Home.

@ProviderFor(openingPage)
final openingPageProvider = OpeningPageProvider._();

/// The page of the menu the app opens on once a subscription is kept, and
/// where Back ends before leaving the app: Home.

final class OpeningPageProvider
    extends $FunctionalProvider<MenuPage, MenuPage, MenuPage>
    with $Provider<MenuPage> {
  /// The page of the menu the app opens on once a subscription is kept, and
  /// where Back ends before leaving the app: Home.
  OpeningPageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openingPageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openingPageHash();

  @$internal
  @override
  $ProviderElement<MenuPage> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MenuPage create(Ref ref) {
    return openingPage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MenuPage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MenuPage>(value),
    );
  }
}

String _$openingPageHash() => r'5ab35bcd2d3b69e8b150a5f1b59d19630d44bcec';

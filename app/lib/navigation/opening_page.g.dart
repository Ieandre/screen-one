// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'opening_page.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The page of the menu the app opens on once a subscription is kept, and
/// where Back ends before leaving the app: Live TV, while Home has nothing
/// to show.

@ProviderFor(openingPage)
final openingPageProvider = OpeningPageProvider._();

/// The page of the menu the app opens on once a subscription is kept, and
/// where Back ends before leaving the app: Live TV, while Home has nothing
/// to show.

final class OpeningPageProvider
    extends $FunctionalProvider<MenuPage, MenuPage, MenuPage>
    with $Provider<MenuPage> {
  /// The page of the menu the app opens on once a subscription is kept, and
  /// where Back ends before leaving the app: Live TV, while Home has nothing
  /// to show.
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

String _$openingPageHash() => r'6960cebc9fb30aacf2f1afb29a5f57339012de13';

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'opening.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the app opens behind its curtain (`Ouverture.dc.html`): the
/// tests of the screens open without it, on the screen at once.

@ProviderFor(showsOpening)
final showsOpeningProvider = ShowsOpeningProvider._();

/// Whether the app opens behind its curtain (`Ouverture.dc.html`): the
/// tests of the screens open without it, on the screen at once.

final class ShowsOpeningProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the app opens behind its curtain (`Ouverture.dc.html`): the
  /// tests of the screens open without it, on the screen at once.
  ShowsOpeningProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'showsOpeningProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$showsOpeningHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return showsOpening(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$showsOpeningHash() => r'd4c963daf1e7c4ef17fdfe36334af4a8826eed33';

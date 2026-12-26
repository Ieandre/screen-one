// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'imdb_upkeep.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Keeps the ratings of IMDb while the app runs: downloads them every few
/// days, then finds on IMDb the titles matched with the metadata source,
/// the most popular first, a few each second (DECISIONS.md, point 5).

@ProviderFor(ImdbUpkeep)
final imdbUpkeepProvider = ImdbUpkeepProvider._();

/// Keeps the ratings of IMDb while the app runs: downloads them every few
/// days, then finds on IMDb the titles matched with the metadata source,
/// the most popular first, a few each second (DECISIONS.md, point 5).
final class ImdbUpkeepProvider extends $NotifierProvider<ImdbUpkeep, bool> {
  /// Keeps the ratings of IMDb while the app runs: downloads them every few
  /// days, then finds on IMDb the titles matched with the metadata source,
  /// the most popular first, a few each second (DECISIONS.md, point 5).
  ImdbUpkeepProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'imdbUpkeepProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$imdbUpkeepHash();

  @$internal
  @override
  ImdbUpkeep create() => ImdbUpkeep();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$imdbUpkeepHash() => r'0fd05ba8a517b90ced443e4dd876df624d353547';

/// Keeps the ratings of IMDb while the app runs: downloads them every few
/// days, then finds on IMDb the titles matched with the metadata source,
/// the most popular first, a few each second (DECISIONS.md, point 5).

abstract class _$ImdbUpkeep extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

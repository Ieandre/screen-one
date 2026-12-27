// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_exchange.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Exchanges what the device keeps with its account, while the app runs: at
/// the opening, a moment after each change, when the app is left, then now
/// and then for what the other devices changed (DECISIONS.md, point 7).
///
/// Its state is why the last exchange failed; null when it did not.

@ProviderFor(AccountExchange)
final accountExchangeProvider = AccountExchangeProvider._();

/// Exchanges what the device keeps with its account, while the app runs: at
/// the opening, a moment after each change, when the app is left, then now
/// and then for what the other devices changed (DECISIONS.md, point 7).
///
/// Its state is why the last exchange failed; null when it did not.
final class AccountExchangeProvider
    extends $NotifierProvider<AccountExchange, AccountFailure?> {
  /// Exchanges what the device keeps with its account, while the app runs: at
  /// the opening, a moment after each change, when the app is left, then now
  /// and then for what the other devices changed (DECISIONS.md, point 7).
  ///
  /// Its state is why the last exchange failed; null when it did not.
  AccountExchangeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountExchangeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountExchangeHash();

  @$internal
  @override
  AccountExchange create() => AccountExchange();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AccountFailure? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AccountFailure?>(value),
    );
  }
}

String _$accountExchangeHash() => r'd1c1bad2173584dded94553a1a8f10ce23b58c41';

/// Exchanges what the device keeps with its account, while the app runs: at
/// the opening, a moment after each change, when the app is left, then now
/// and then for what the other devices changed (DECISIONS.md, point 7).
///
/// Its state is why the last exchange failed; null when it did not.

abstract class _$AccountExchange extends $Notifier<AccountFailure?> {
  AccountFailure? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AccountFailure?, AccountFailure?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AccountFailure?, AccountFailure?>,
              AccountFailure?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The subscription a forgotten password lost, to type again
/// ([AccountExchange.lost]); null when there is none.

@ProviderFor(lostSubscription)
final lostSubscriptionProvider = LostSubscriptionProvider._();

/// The subscription a forgotten password lost, to type again
/// ([AccountExchange.lost]); null when there is none.

final class LostSubscriptionProvider
    extends
        $FunctionalProvider<
          AsyncValue<SourceId?>,
          SourceId?,
          FutureOr<SourceId?>
        >
    with $FutureModifier<SourceId?>, $FutureProvider<SourceId?> {
  /// The subscription a forgotten password lost, to type again
  /// ([AccountExchange.lost]); null when there is none.
  LostSubscriptionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lostSubscriptionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lostSubscriptionHash();

  @$internal
  @override
  $FutureProviderElement<SourceId?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<SourceId?> create(Ref ref) {
    return lostSubscription(ref);
  }
}

String _$lostSubscriptionHash() => r'3f0c5a7422dbd3418621313974bc5732bd7dcadd';

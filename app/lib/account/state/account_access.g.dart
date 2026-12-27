// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_access.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Signs the device in to its account, and out of it: what takes an exchange
/// too. Apart from [DeviceAccount], which [AccountExchange] follows.
///
/// Every method may throw an [AccountFailure], or a [VaultFailure] when the
/// session cannot be kept.

@ProviderFor(AccountAccess)
final accountAccessProvider = AccountAccessProvider._();

/// Signs the device in to its account, and out of it: what takes an exchange
/// too. Apart from [DeviceAccount], which [AccountExchange] follows.
///
/// Every method may throw an [AccountFailure], or a [VaultFailure] when the
/// session cannot be kept.
final class AccountAccessProvider
    extends $NotifierProvider<AccountAccess, void> {
  /// Signs the device in to its account, and out of it: what takes an exchange
  /// too. Apart from [DeviceAccount], which [AccountExchange] follows.
  ///
  /// Every method may throw an [AccountFailure], or a [VaultFailure] when the
  /// session cannot be kept.
  AccountAccessProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountAccessProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountAccessHash();

  @$internal
  @override
  AccountAccess create() => AccountAccess();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$accountAccessHash() => r'bf1bc88f2d54e267bdd28d787e26d82e95aa51b7';

/// Signs the device in to its account, and out of it: what takes an exchange
/// too. Apart from [DeviceAccount], which [AccountExchange] follows.
///
/// Every method may throw an [AccountFailure], or a [VaultFailure] when the
/// session cannot be kept.

abstract class _$AccountAccess extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

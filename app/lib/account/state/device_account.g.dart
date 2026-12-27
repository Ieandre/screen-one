// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_account.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The accounts, on their service. Tests have their own.

@ProviderFor(accountService)
final accountServiceProvider = AccountServiceProvider._();

/// The accounts, on their service. Tests have their own.

final class AccountServiceProvider
    extends $FunctionalProvider<AccountService, AccountService, AccountService>
    with $Provider<AccountService> {
  /// The accounts, on their service. Tests have their own.
  AccountServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountServiceHash();

  @$internal
  @override
  $ProviderElement<AccountService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AccountService create(Ref ref) {
    return accountService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AccountService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AccountService>(value),
    );
  }
}

String _$accountServiceHash() => r'c3cdc77019838ba86028b8a88738f65a227c1f8b';

/// Where the session of the account is kept, encrypted. Tests keep it in
/// memory.

@ProviderFor(accountSessionVault)
final accountSessionVaultProvider = AccountSessionVaultProvider._();

/// Where the session of the account is kept, encrypted. Tests keep it in
/// memory.

final class AccountSessionVaultProvider
    extends
        $FunctionalProvider<
          AccountSessionVault,
          AccountSessionVault,
          AccountSessionVault
        >
    with $Provider<AccountSessionVault> {
  /// Where the session of the account is kept, encrypted. Tests keep it in
  /// memory.
  AccountSessionVaultProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountSessionVaultProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountSessionVaultHash();

  @$internal
  @override
  $ProviderElement<AccountSessionVault> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AccountSessionVault create(Ref ref) {
    return accountSessionVault(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AccountSessionVault value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AccountSessionVault>(value),
    );
  }
}

String _$accountSessionVaultHash() =>
    r'82fc8b40c731389d492346ed8b1171f3f5239b25';

/// What the device remembers of its exchanges with the account.

@ProviderFor(exchangeMemory)
final exchangeMemoryProvider = ExchangeMemoryProvider._();

/// What the device remembers of its exchanges with the account.

final class ExchangeMemoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<ExchangeMemory>,
          ExchangeMemory,
          FutureOr<ExchangeMemory>
        >
    with $FutureModifier<ExchangeMemory>, $FutureProvider<ExchangeMemory> {
  /// What the device remembers of its exchanges with the account.
  ExchangeMemoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exchangeMemoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$exchangeMemoryHash();

  @$internal
  @override
  $FutureProviderElement<ExchangeMemory> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ExchangeMemory> create(Ref ref) {
    return exchangeMemory(ref);
  }
}

String _$exchangeMemoryHash() => r'9540a596155ec68317f7aac41a9570e71bd564e2';

/// The Screen One account of the device (DECISIONS.md, point 7): its session;
/// null without one.
///
/// Every method may throw an [AccountFailure], or a [VaultFailure] when the
/// session cannot be kept.

@ProviderFor(DeviceAccount)
final deviceAccountProvider = DeviceAccountProvider._();

/// The Screen One account of the device (DECISIONS.md, point 7): its session;
/// null without one.
///
/// Every method may throw an [AccountFailure], or a [VaultFailure] when the
/// session cannot be kept.
final class DeviceAccountProvider
    extends $AsyncNotifierProvider<DeviceAccount, AccountSession?> {
  /// The Screen One account of the device (DECISIONS.md, point 7): its session;
  /// null without one.
  ///
  /// Every method may throw an [AccountFailure], or a [VaultFailure] when the
  /// session cannot be kept.
  DeviceAccountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceAccountProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceAccountHash();

  @$internal
  @override
  DeviceAccount create() => DeviceAccount();
}

String _$deviceAccountHash() => r'50d81713fd77a9c930924cb63bc230275a66cd9d';

/// The Screen One account of the device (DECISIONS.md, point 7): its session;
/// null without one.
///
/// Every method may throw an [AccountFailure], or a [VaultFailure] when the
/// session cannot be kept.

abstract class _$DeviceAccount extends $AsyncNotifier<AccountSession?> {
  FutureOr<AccountSession?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AccountSession?>, AccountSession?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AccountSession?>, AccountSession?>,
              AsyncValue<AccountSession?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

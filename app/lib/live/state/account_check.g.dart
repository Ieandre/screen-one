// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_check.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Checks the subscription played (`DECISIONS.md`, point 6): at each
/// opening, then each hour while it is stopped, and when asked. When the
/// provider cannot be reached, what was known stays: the app can be
/// browsed, and a channel that does not play says why.

@ProviderFor(AccountCheck)
final accountCheckProvider = AccountCheckProvider._();

/// Checks the subscription played (`DECISIONS.md`, point 6): at each
/// opening, then each hour while it is stopped, and when asked. When the
/// provider cannot be reached, what was known stays: the app can be
/// browsed, and a channel that does not play says why.
final class AccountCheckProvider
    extends $NotifierProvider<AccountCheck, AccountState> {
  /// Checks the subscription played (`DECISIONS.md`, point 6): at each
  /// opening, then each hour while it is stopped, and when asked. When the
  /// provider cannot be reached, what was known stays: the app can be
  /// browsed, and a channel that does not play says why.
  AccountCheckProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountCheckProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountCheckHash();

  @$internal
  @override
  AccountCheck create() => AccountCheck();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AccountState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AccountState>(value),
    );
  }
}

String _$accountCheckHash() => r'668d15bdd68f0ff415cf37b447c1b55ef526ddde';

/// Checks the subscription played (`DECISIONS.md`, point 6): at each
/// opening, then each hour while it is stopped, and when asked. When the
/// provider cannot be reached, what was known stays: the app can be
/// browsed, and a channel that does not play says why.

abstract class _$AccountCheck extends $Notifier<AccountState> {
  AccountState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AccountState, AccountState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AccountState, AccountState>,
              AccountState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

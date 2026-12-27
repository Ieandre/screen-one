// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_phone.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Waits for a phone to sign the TV in, while a screen watches it.

@ProviderFor(AccountPhone)
final accountPhoneProvider = AccountPhoneProvider._();

/// Waits for a phone to sign the TV in, while a screen watches it.
final class AccountPhoneProvider
    extends $AsyncNotifierProvider<AccountPhone, PhoneWait> {
  /// Waits for a phone to sign the TV in, while a screen watches it.
  AccountPhoneProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountPhoneProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountPhoneHash();

  @$internal
  @override
  AccountPhone create() => AccountPhone();
}

String _$accountPhoneHash() => r'b5be77006406e15234b26c6b48adb481e5bb4d1b';

/// Waits for a phone to sign the TV in, while a screen watches it.

abstract class _$AccountPhone extends $AsyncNotifier<PhoneWait> {
  FutureOr<PhoneWait> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<PhoneWait>, PhoneWait>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<PhoneWait>, PhoneWait>,
              AsyncValue<PhoneWait>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'phone_pairing.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// How the form is opened: at the address of the TV on the home network.
/// Tests open it on the loopback instead.

@ProviderFor(phoneFormOpener)
final phoneFormOpenerProvider = PhoneFormOpenerProvider._();

/// How the form is opened: at the address of the TV on the home network.
/// Tests open it on the loopback instead.

final class PhoneFormOpenerProvider
    extends
        $FunctionalProvider<PhoneFormOpener, PhoneFormOpener, PhoneFormOpener>
    with $Provider<PhoneFormOpener> {
  /// How the form is opened: at the address of the TV on the home network.
  /// Tests open it on the loopback instead.
  PhoneFormOpenerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'phoneFormOpenerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$phoneFormOpenerHash();

  @$internal
  @override
  $ProviderElement<PhoneFormOpener> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PhoneFormOpener create(Ref ref) {
    return phoneFormOpener(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PhoneFormOpener value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PhoneFormOpener>(value),
    );
  }
}

String _$phoneFormOpenerHash() => r'a0161b83660236fcf44f64c8787dc387f1a02402';

/// The form the phone fills in, open while a screen watches it, in the
/// language of [locale]. Null when the TV has no address on the home
/// network: the subscription is then typed with the remote.

@ProviderFor(PhonePairing)
final phonePairingProvider = PhonePairingFamily._();

/// The form the phone fills in, open while a screen watches it, in the
/// language of [locale]. Null when the TV has no address on the home
/// network: the subscription is then typed with the remote.
final class PhonePairingProvider
    extends $AsyncNotifierProvider<PhonePairing, Pairing?> {
  /// The form the phone fills in, open while a screen watches it, in the
  /// language of [locale]. Null when the TV has no address on the home
  /// network: the subscription is then typed with the remote.
  PhonePairingProvider._({
    required PhonePairingFamily super.from,
    required Locale super.argument,
  }) : super(
         retry: null,
         name: r'phonePairingProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$phonePairingHash();

  @override
  String toString() {
    return r'phonePairingProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PhonePairing create() => PhonePairing();

  @override
  bool operator ==(Object other) {
    return other is PhonePairingProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$phonePairingHash() => r'281f7991dfb01b65b3125df3722a9a04be639969';

/// The form the phone fills in, open while a screen watches it, in the
/// language of [locale]. Null when the TV has no address on the home
/// network: the subscription is then typed with the remote.

final class PhonePairingFamily extends $Family
    with
        $ClassFamilyOverride<
          PhonePairing,
          AsyncValue<Pairing?>,
          Pairing?,
          FutureOr<Pairing?>,
          Locale
        > {
  PhonePairingFamily._()
    : super(
        retry: null,
        name: r'phonePairingProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The form the phone fills in, open while a screen watches it, in the
  /// language of [locale]. Null when the TV has no address on the home
  /// network: the subscription is then typed with the remote.

  PhonePairingProvider call(Locale locale) =>
      PhonePairingProvider._(argument: locale, from: this);

  @override
  String toString() => r'phonePairingProvider';
}

/// The form the phone fills in, open while a screen watches it, in the
/// language of [locale]. Null when the TV has no address on the home
/// network: the subscription is then typed with the remote.

abstract class _$PhonePairing extends $AsyncNotifier<Pairing?> {
  late final _$args = ref.$arg as Locale;
  Locale get locale => _$args;

  FutureOr<Pairing?> build(Locale locale);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Pairing?>, Pairing?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Pairing?>, Pairing?>,
              AsyncValue<Pairing?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

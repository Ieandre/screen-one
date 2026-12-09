// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_services.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The time, for the logic: never `DateTime.now()` itself.

@ProviderFor(clock)
final clockProvider = ClockProvider._();

/// The time, for the logic: never `DateTime.now()` itself.

final class ClockProvider extends $FunctionalProvider<Clock, Clock, Clock>
    with $Provider<Clock> {
  /// The time, for the logic: never `DateTime.now()` itself.
  ClockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clockProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clockHash();

  @$internal
  @override
  $ProviderElement<Clock> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Clock create(Ref ref) {
    return clock(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Clock value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Clock>(value),
    );
  }
}

String _$clockHash() => r'55214d6539f7396a3ae1aa23b06eea79fdac0ebe';

/// Hides addresses, credentials and server names from logs and errors. The
/// sources register what to hide in it.

@ProviderFor(redactor)
final redactorProvider = RedactorProvider._();

/// Hides addresses, credentials and server names from logs and errors. The
/// sources register what to hide in it.

final class RedactorProvider
    extends $FunctionalProvider<Redactor, Redactor, Redactor>
    with $Provider<Redactor> {
  /// Hides addresses, credentials and server names from logs and errors. The
  /// sources register what to hide in it.
  RedactorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'redactorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$redactorHash();

  @$internal
  @override
  $ProviderElement<Redactor> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Redactor create(Ref ref) {
    return redactor(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Redactor value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Redactor>(value),
    );
  }
}

String _$redactorHash() => r'4c1ffe46d11b6ebe71c93de191f9654ee1c29a84';

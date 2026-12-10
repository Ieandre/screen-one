// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_check.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Asks the provider, for the check in progress.

@ProviderFor(subscriptionChecker)
final subscriptionCheckerProvider = SubscriptionCheckerProvider._();

/// Asks the provider, for the check in progress.

final class SubscriptionCheckerProvider
    extends
        $FunctionalProvider<
          SubscriptionChecker,
          SubscriptionChecker,
          SubscriptionChecker
        >
    with $Provider<SubscriptionChecker> {
  /// Asks the provider, for the check in progress.
  SubscriptionCheckerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'subscriptionCheckerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$subscriptionCheckerHash();

  @$internal
  @override
  $ProviderElement<SubscriptionChecker> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SubscriptionChecker create(Ref ref) {
    return subscriptionChecker(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SubscriptionChecker value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SubscriptionChecker>(value),
    );
  }
}

String _$subscriptionCheckerHash() =>
    r'17dfbda7f8088f838745ea033f0d41bcc3810e91';

/// The time between two lines that tick, for each to be read.

@ProviderFor(checkPace)
final checkPaceProvider = CheckPaceProvider._();

/// The time between two lines that tick, for each to be read.

final class CheckPaceProvider
    extends $FunctionalProvider<Duration, Duration, Duration>
    with $Provider<Duration> {
  /// The time between two lines that tick, for each to be read.
  CheckPaceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'checkPaceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$checkPaceHash();

  @$internal
  @override
  $ProviderElement<Duration> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Duration create(Ref ref) {
    return checkPace(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Duration value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Duration>(value),
    );
  }
}

String _$checkPaceHash() => r'56b62f53ce61fb606f62578d93489a5793838c49';

/// « Vérification » (DECISIONS.md, point 6): the entry received is checked
/// with the provider, one line after the other, then kept when asked.

@ProviderFor(SubscriptionCheck)
final subscriptionCheckProvider = SubscriptionCheckFamily._();

/// « Vérification » (DECISIONS.md, point 6): the entry received is checked
/// with the provider, one line after the other, then kept when asked.
final class SubscriptionCheckProvider
    extends $NotifierProvider<SubscriptionCheck, CheckProgress> {
  /// « Vérification » (DECISIONS.md, point 6): the entry received is checked
  /// with the provider, one line after the other, then kept when asked.
  SubscriptionCheckProvider._({
    required SubscriptionCheckFamily super.from,
    required SubscriptionEntry super.argument,
  }) : super(
         retry: null,
         name: r'subscriptionCheckProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$subscriptionCheckHash();

  @override
  String toString() {
    return r'subscriptionCheckProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  SubscriptionCheck create() => SubscriptionCheck();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CheckProgress value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CheckProgress>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SubscriptionCheckProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$subscriptionCheckHash() => r'ed4bc14f698aaac885bf156d9b4cf900440a6c5a';

/// « Vérification » (DECISIONS.md, point 6): the entry received is checked
/// with the provider, one line after the other, then kept when asked.

final class SubscriptionCheckFamily extends $Family
    with
        $ClassFamilyOverride<
          SubscriptionCheck,
          CheckProgress,
          CheckProgress,
          CheckProgress,
          SubscriptionEntry
        > {
  SubscriptionCheckFamily._()
    : super(
        retry: null,
        name: r'subscriptionCheckProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// « Vérification » (DECISIONS.md, point 6): the entry received is checked
  /// with the provider, one line after the other, then kept when asked.

  SubscriptionCheckProvider call(SubscriptionEntry entry) =>
      SubscriptionCheckProvider._(argument: entry, from: this);

  @override
  String toString() => r'subscriptionCheckProvider';
}

/// « Vérification » (DECISIONS.md, point 6): the entry received is checked
/// with the provider, one line after the other, then kept when asked.

abstract class _$SubscriptionCheck extends $Notifier<CheckProgress> {
  late final _$args = ref.$arg as SubscriptionEntry;
  SubscriptionEntry get entry => _$args;

  CheckProgress build(SubscriptionEntry entry);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CheckProgress, CheckProgress>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CheckProgress, CheckProgress>,
              CheckProgress,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

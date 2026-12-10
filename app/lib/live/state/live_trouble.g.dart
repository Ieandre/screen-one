// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_trouble.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the provider of [source] says of the subscription, asked anew each
/// time it is read: see `XtreamClient.account`. It is asked once: the
/// trouble screen tries again itself.

@ProviderFor(liveAccount)
final liveAccountProvider = LiveAccountFamily._();

/// What the provider of [source] says of the subscription, asked anew each
/// time it is read: see `XtreamClient.account`. It is asked once: the
/// trouble screen tries again itself.

final class LiveAccountProvider
    extends
        $FunctionalProvider<
          AsyncValue<AccountInfo>,
          AccountInfo,
          FutureOr<AccountInfo>
        >
    with $FutureModifier<AccountInfo>, $FutureProvider<AccountInfo> {
  /// What the provider of [source] says of the subscription, asked anew each
  /// time it is read: see `XtreamClient.account`. It is asked once: the
  /// trouble screen tries again itself.
  LiveAccountProvider._({
    required LiveAccountFamily super.from,
    required XtreamSource super.argument,
  }) : super(
         retry: _askOnce,
         name: r'liveAccountProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$liveAccountHash();

  @override
  String toString() {
    return r'liveAccountProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<AccountInfo> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<AccountInfo> create(Ref ref) {
    final argument = this.argument as XtreamSource;
    return liveAccount(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LiveAccountProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$liveAccountHash() => r'188d1060d2c02f2cac48b24f8bbcaa66074cfb23';

/// What the provider of [source] says of the subscription, asked anew each
/// time it is read: see `XtreamClient.account`. It is asked once: the
/// trouble screen tries again itself.

final class LiveAccountFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<AccountInfo>, XtreamSource> {
  LiveAccountFamily._()
    : super(
        retry: _askOnce,
        name: r'liveAccountProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What the provider of [source] says of the subscription, asked anew each
  /// time it is read: see `XtreamClient.account`. It is asked once: the
  /// trouble screen tries again itself.

  LiveAccountProvider call(XtreamSource source) =>
      LiveAccountProvider._(argument: source, from: this);

  @override
  String toString() => r'liveAccountProvider';
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'remote_entry.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// « Saisir à la télécommande »: what is typed with the keyboard on screen,
/// or a keyboard plugged in. It starts from [start], when the entry is
/// edited after « Vérification ».

@ProviderFor(RemoteEntry)
final remoteEntryProvider = RemoteEntryFamily._();

/// « Saisir à la télécommande »: what is typed with the keyboard on screen,
/// or a keyboard plugged in. It starts from [start], when the entry is
/// edited after « Vérification ».
final class RemoteEntryProvider extends $NotifierProvider<RemoteEntry, Typing> {
  /// « Saisir à la télécommande »: what is typed with the keyboard on screen,
  /// or a keyboard plugged in. It starts from [start], when the entry is
  /// edited after « Vérification ».
  RemoteEntryProvider._({
    required RemoteEntryFamily super.from,
    required SubscriptionEntry? super.argument,
  }) : super(
         retry: null,
         name: r'remoteEntryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$remoteEntryHash();

  @override
  String toString() {
    return r'remoteEntryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  RemoteEntry create() => RemoteEntry();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Typing value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Typing>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RemoteEntryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$remoteEntryHash() => r'b2c0cec5405f9251e5ea67fd6a81c3f59456abda';

/// « Saisir à la télécommande »: what is typed with the keyboard on screen,
/// or a keyboard plugged in. It starts from [start], when the entry is
/// edited after « Vérification ».

final class RemoteEntryFamily extends $Family
    with
        $ClassFamilyOverride<
          RemoteEntry,
          Typing,
          Typing,
          Typing,
          SubscriptionEntry?
        > {
  RemoteEntryFamily._()
    : super(
        retry: null,
        name: r'remoteEntryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// « Saisir à la télécommande »: what is typed with the keyboard on screen,
  /// or a keyboard plugged in. It starts from [start], when the entry is
  /// edited after « Vérification ».

  RemoteEntryProvider call(SubscriptionEntry? start) =>
      RemoteEntryProvider._(argument: start, from: this);

  @override
  String toString() => r'remoteEntryProvider';
}

/// « Saisir à la télécommande »: what is typed with the keyboard on screen,
/// or a keyboard plugged in. It starts from [start], when the entry is
/// edited after « Vérification ».

abstract class _$RemoteEntry extends $Notifier<Typing> {
  late final _$args = ref.$arg as SubscriptionEntry?;
  SubscriptionEntry? get start => _$args;

  Typing build(SubscriptionEntry? start);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Typing, Typing>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Typing, Typing>,
              Typing,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

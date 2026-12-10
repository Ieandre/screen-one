// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_session.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the player says of the stream it plays.

@ProviderFor(livePlayback)
final livePlaybackProvider = LivePlaybackProvider._();

/// What the player says of the stream it plays.

final class LivePlaybackProvider
    extends
        $FunctionalProvider<
          AsyncValue<PlaybackState>,
          PlaybackState,
          Stream<PlaybackState>
        >
    with $FutureModifier<PlaybackState>, $StreamProvider<PlaybackState> {
  /// What the player says of the stream it plays.
  LivePlaybackProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'livePlaybackProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$livePlaybackHash();

  @$internal
  @override
  $StreamProviderElement<PlaybackState> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<PlaybackState> create(Ref ref) {
    return livePlayback(ref);
  }
}

String _$livePlaybackHash() => r'bd8d5b3eff706d24575283540ec968055aaee88b';

/// Watching live channels: one at a time, zapped through a list.

@ProviderFor(LiveSession)
final liveSessionProvider = LiveSessionFamily._();

/// Watching live channels: one at a time, zapped through a list.
final class LiveSessionProvider
    extends $AsyncNotifierProvider<LiveSession, LiveTuning?> {
  /// Watching live channels: one at a time, zapped through a list.
  LiveSessionProvider._({
    required LiveSessionFamily super.from,
    required LiveStart super.argument,
  }) : super(
         retry: null,
         name: r'liveSessionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$liveSessionHash();

  @override
  String toString() {
    return r'liveSessionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  LiveSession create() => LiveSession();

  @override
  bool operator ==(Object other) {
    return other is LiveSessionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$liveSessionHash() => r'bc86a42f3b58b7758e351e466993c556a8828d2f';

/// Watching live channels: one at a time, zapped through a list.

final class LiveSessionFamily extends $Family
    with
        $ClassFamilyOverride<
          LiveSession,
          AsyncValue<LiveTuning?>,
          LiveTuning?,
          FutureOr<LiveTuning?>,
          LiveStart
        > {
  LiveSessionFamily._()
    : super(
        retry: null,
        name: r'liveSessionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Watching live channels: one at a time, zapped through a list.

  LiveSessionProvider call(LiveStart start) =>
      LiveSessionProvider._(argument: start, from: this);

  @override
  String toString() => r'liveSessionProvider';
}

/// Watching live channels: one at a time, zapped through a list.

abstract class _$LiveSession extends $AsyncNotifier<LiveTuning?> {
  late final _$args = ref.$arg as LiveStart;
  LiveStart get start => _$args;

  FutureOr<LiveTuning?> build(LiveStart start);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<LiveTuning?>, LiveTuning?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<LiveTuning?>, LiveTuning?>,
              AsyncValue<LiveTuning?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

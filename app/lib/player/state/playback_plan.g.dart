// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playback_plan.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the player plays next: the pages of the movies and the series set
/// it, then open the player.

@ProviderFor(PlayerQueue)
final playerQueueProvider = PlayerQueueProvider._();

/// What the player plays next: the pages of the movies and the series set
/// it, then open the player.
final class PlayerQueueProvider
    extends $NotifierProvider<PlayerQueue, PlaybackPlan?> {
  /// What the player plays next: the pages of the movies and the series set
  /// it, then open the player.
  PlayerQueueProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playerQueueProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playerQueueHash();

  @$internal
  @override
  PlayerQueue create() => PlayerQueue();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlaybackPlan? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlaybackPlan?>(value),
    );
  }
}

String _$playerQueueHash() => r'7228af897797b8b0415faefa950d29845fb0faf0';

/// What the player plays next: the pages of the movies and the series set
/// it, then open the player.

abstract class _$PlayerQueue extends $Notifier<PlaybackPlan?> {
  PlaybackPlan? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PlaybackPlan?, PlaybackPlan?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PlaybackPlan?, PlaybackPlan?>,
              PlaybackPlan?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

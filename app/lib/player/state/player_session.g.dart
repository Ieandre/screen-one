// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player_session.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the player says of the video it plays.

@ProviderFor(playerPlayback)
final playerPlaybackProvider = PlayerPlaybackProvider._();

/// What the player says of the video it plays.

final class PlayerPlaybackProvider
    extends
        $FunctionalProvider<
          AsyncValue<PlaybackState>,
          PlaybackState,
          Stream<PlaybackState>
        >
    with $FutureModifier<PlaybackState>, $StreamProvider<PlaybackState> {
  /// What the player says of the video it plays.
  PlayerPlaybackProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playerPlaybackProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playerPlaybackHash();

  @$internal
  @override
  $StreamProviderElement<PlaybackState> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<PlaybackState> create(Ref ref) {
    return playerPlayback(ref);
  }
}

String _$playerPlaybackHash() => r'33a9ab2a85569dd6cd9ec21cd9444aa23bb27315';

/// The subtitles of the video played, each time they change.

@ProviderFor(playerSubtitles)
final playerSubtitlesProvider = PlayerSubtitlesProvider._();

/// The subtitles of the video played, each time they change.

final class PlayerSubtitlesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          Stream<List<String>>
        >
    with $FutureModifier<List<String>>, $StreamProvider<List<String>> {
  /// The subtitles of the video played, each time they change.
  PlayerSubtitlesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playerSubtitlesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playerSubtitlesHash();

  @$internal
  @override
  $StreamProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<String>> create(Ref ref) {
    return playerSubtitles(ref);
  }
}

String _$playerSubtitlesHash() => r'3be813e5df2dad77dbb89a388464b9af9cea9bd2';

/// Playing the [PlaybackPlan] of [playerQueueProvider]: a movie, or
/// episodes one after the other. It resumes where each was left, keeps how
/// far it was watched, chooses its tracks, and shows the end of an episode
/// with the next one.
///
/// Null when nothing was asked to play.

@ProviderFor(PlayerSession)
final playerSessionProvider = PlayerSessionProvider._();

/// Playing the [PlaybackPlan] of [playerQueueProvider]: a movie, or
/// episodes one after the other. It resumes where each was left, keeps how
/// far it was watched, chooses its tracks, and shows the end of an episode
/// with the next one.
///
/// Null when nothing was asked to play.
final class PlayerSessionProvider
    extends $AsyncNotifierProvider<PlayerSession, PlayerView?> {
  /// Playing the [PlaybackPlan] of [playerQueueProvider]: a movie, or
  /// episodes one after the other. It resumes where each was left, keeps how
  /// far it was watched, chooses its tracks, and shows the end of an episode
  /// with the next one.
  ///
  /// Null when nothing was asked to play.
  PlayerSessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playerSessionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playerSessionHash();

  @$internal
  @override
  PlayerSession create() => PlayerSession();
}

String _$playerSessionHash() => r'7e3f99326918331f4670f458a28043ee77aa59a6';

/// Playing the [PlaybackPlan] of [playerQueueProvider]: a movie, or
/// episodes one after the other. It resumes where each was left, keeps how
/// far it was watched, chooses its tracks, and shows the end of an episode
/// with the next one.
///
/// Null when nothing was asked to play.

abstract class _$PlayerSession extends $AsyncNotifier<PlayerView?> {
  FutureOr<PlayerView?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<PlayerView?>, PlayerView?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<PlayerView?>, PlayerView?>,
              AsyncValue<PlayerView?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/state/live_trouble.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';

/// The network of a device, for tests: it reaches internet unless told.
final class FakeNetwork implements NetworkStatus {
  /// What it says of internet.
  bool? internet = true;

  /// How many times its settings were opened.
  int settingsOpened = 0;

  /// What it waits for before it answers, if anything.
  Completer<void>? wait;

  @override
  Future<bool?> hasInternet() async {
    await wait?.future;
    return internet;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;
}

/// What the provider says of the subscription, for tests: it works, with
/// a screen free, unless told.
final class FakeAccount {
  /// What it says.
  AccountInfo info = const AccountInfo(
    status: AccountStatus.active,
    maxConnections: 1,
    activeConnections: 0,
  );

  /// What it throws instead, if anything.
  SourceFailure? failure;

  /// How many times it was asked.
  int asked = 0;

  Future<AccountInfo> _ask() async {
    asked++;
    final failure = this.failure;
    if (failure != null) throw failure;
    return info;
  }
}

/// The [network] of the device, and the [account] the provider tells, when
/// a stream fails.
List<Override> troubleOverrides(FakeNetwork network, FakeAccount account) => [
  networkStatusProvider.overrideWithValue(network),
  accountOverride(account),
];

/// The [account] the provider tells: at the opening, and when a stream
/// fails.
Override accountOverride(FakeAccount account) =>
    liveAccountProvider.overrideWith((ref, source) => account._ask());

/// The notices given, kept in memory.
final class MemoryNotices implements NoticeRepository {
  /// When each was given, by source and name.
  final Map<(SourceId, String), DateTime> times = {};

  @override
  Future<DateTime?> givenAt(SourceId source, String notice) async =>
      times[(source, notice)];

  @override
  Future<void> given(
    SourceId source,
    String notice, {
    required DateTime at,
  }) async => times[(source, notice)] = at;
}

/// A player that plays nothing: it keeps what it is asked, and says what
/// the test tells it.
final class FakePlayer implements MediaPlayer {
  /// What it was asked to play, in order.
  final List<MediaRequest> opened = [];

  /// How many times it was stopped.
  int stops = 0;

  /// Whether it was let go.
  bool disposed = false;

  /// How the picture fills the screen.
  PictureFit fit = PictureFit.original;

  /// The audio tracks chosen, in order.
  final List<String> audioChosen = [];

  /// The subtitles chosen, in order; null for none.
  final List<String?> subtitlesChosen = [];

  /// The places asked for, in order.
  final List<Duration> seeks = [];

  /// Whether it goes to a place as soon as it is asked: else [reaches] says
  /// when it gets there.
  bool seeksAtOnce = true;

  /// The speeds asked for, in order.
  final List<double> speeds = [];

  /// The volumes asked for, in order.
  final List<double> volumes = [];

  /// The delays of the subtitles asked for, in order.
  final List<Duration> delays = [];

  /// How many times it was asked to play.
  int playCount = 0;

  /// How many times it was asked to pause.
  int pauseCount = 0;

  /// How its engine was last set up.
  PlaybackSetup setup = const PlaybackSetup();

  /// Whether the screen takes the frame rate of the video, as last asked.
  bool? frameRateMatching;

  final _states = StreamController<PlaybackState>.broadcast();
  final _subtitles = StreamController<Subtitles>.broadcast();
  PlaybackState _state = const PlaybackState();

  /// The stream of the last request: its number in the source.
  int get streamId => streamOf(opened.last);

  /// The number in the source of the stream [request] asks for.
  static int streamOf(MediaRequest request) =>
      int.parse(request.address.pathSegments.last.split('.').first);

  /// Says [state].
  void emit(PlaybackState state) {
    _state = state;
    if (!_states.isClosed) _states.add(state);
  }

  /// The stream plays, its picture on screen.
  void plays() => emit(
    const PlaybackState(
      phase: PlaybackPhase.ready,
      playWhenReady: true,
      hasPicture: true,
    ),
  );

  /// The stream stops: by default, it cannot be reached.
  void fails([PlaybackFailure failure = const PlaybackFailure.unreachable()]) =>
      emit(PlaybackState(phase: PlaybackPhase.failed, failure: failure));

  @override
  PlaybackState get state => _state;

  @override
  Stream<PlaybackState> get states => _states.stream;

  /// Says the subtitles [lines].
  void says(List<String> lines) => _subtitles.add(Subtitles(lines));

  @override
  Stream<Subtitles> get subtitles => _subtitles.stream;

  @override
  Widget view() => const SizedBox.expand(key: Key('video'));

  @override
  Future<void> open(MediaRequest request) async {
    opened.add(request);
    // The speed holds from one stream to the next.
    emit(
      PlaybackState(
        phase: PlaybackPhase.opening,
        playWhenReady: true,
        speed: _state.speed,
      ),
    );
  }

  /// The video plays, [duration] long, at [position], with its [audio]
  /// and [subtitles] tracks.
  void playsVideo({
    Duration duration = const Duration(minutes: 50),
    Duration position = Duration.zero,
    List<MediaTrack> audio = const [],
    List<MediaTrack> subtitles = const [],
  }) => emit(
    _state.copyWith(
      phase: PlaybackPhase.ready,
      playWhenReady: true,
      hasPicture: true,
      duration: duration,
      position: position,
      audioTracks: audio,
      subtitleTracks: subtitles,
    ),
  );

  /// The video reached [position].
  void reaches(Duration position) => emit(_state.copyWith(position: position));

  @override
  Future<void> play() async {
    playCount++;
    emit(_state.copyWith(playWhenReady: true));
  }

  @override
  Future<void> pause() async {
    pauseCount++;
    emit(_state.copyWith(playWhenReady: false));
  }

  @override
  Future<void> seekTo(Duration position) async {
    seeks.add(position);
    if (seeksAtOnce) emit(_state.copyWith(position: position));
  }

  @override
  Future<void> selectAudio(String trackId) async {
    audioChosen.add(trackId);
    emit(
      _state.copyWith(
        audioTracks: [
          for (final track in _state.audioTracks)
            track.copyWith(isSelected: track.id == trackId),
        ],
      ),
    );
  }

  @override
  Future<void> selectSubtitles(String? trackId) async {
    subtitlesChosen.add(trackId);
    emit(
      _state.copyWith(
        subtitleTracks: [
          for (final track in _state.subtitleTracks)
            track.copyWith(isSelected: track.id == trackId),
        ],
      ),
    );
  }

  @override
  Future<void> setVolume(double volume) async => volumes.add(volume);

  @override
  Future<void> setSpeed(double speed) async {
    speeds.add(speed);
    emit(_state.copyWith(speed: speed));
  }

  @override
  Future<void> setSubtitleDelay(Duration delay) async => delays.add(delay);

  @override
  Future<void> setPictureFit(PictureFit fit) async => this.fit = fit;

  @override
  Future<void> setFrameRateMatching({required bool enabled}) async =>
      frameRateMatching = enabled;

  @override
  Future<void> setPlaybackSetup(PlaybackSetup setup) async =>
      this.setup = setup;

  @override
  Future<void> stop() async {
    stops++;
    emit(const PlaybackState());
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    await _states.close();
    await _subtitles.close();
  }
}

/// « Récentes », kept in memory.
final class MemoryRecentChannels implements RecentChannelsRepository {
  /// The channels watched of each source, the last first.
  final Map<SourceId, List<RecentChannel>> kept = {};

  /// What reading them throws, if anything.
  Exception? failure;

  @override
  Future<List<RecentChannel>> recent(SourceId source) async {
    if (failure case final failure?) throw failure;
    return [...?kept[source]];
  }

  @override
  Future<void> watched(
    SourceId source,
    String channel, {
    required String list,
    required DateTime at,
  }) async {
    final recent = kept.putIfAbsent(source, () => [])
      ..removeWhere((it) => it.channel == channel)
      ..insert(0, (channel: channel, list: list, watchedAt: at));
    if (recent.length > recentChannelsKept) {
      recent.removeRange(recentChannelsKept, recent.length);
    }
  }
}

/// A TV guide in memory: what [onNow] gives for each channel.
final class MemoryGuide implements GuideRepository {
  /// The programs of each channel of the guide, by order of start.
  final Map<String, List<GuideProgram>> kept = {};

  /// The times [onNow] was asked about.
  final List<DateTime> asked = [];

  @override
  Future<Map<String, List<GuideProgram>>> onNow(
    SourceId source,
    Iterable<String> channelIds, {
    required DateTime at,
    int next = 2,
  }) async {
    asked.add(at);
    return {
      for (final id in channelIds)
        id: [
          for (final program in kept[id] ?? const <GuideProgram>[])
            if (program.end?.isAfter(at) ?? true) program,
        ].take(next + 1).toList(),
    };
  }

  /// The periods [programs] was asked about.
  final List<(DateTime, DateTime)> periods = [];

  @override
  Future<Map<String, List<GuideProgram>>> programs(
    SourceId source,
    Iterable<String> channelIds, {
    required DateTime from,
    required DateTime until,
  }) async {
    periods.add((from, until));
    return {
      for (final id in channelIds)
        id: [
          for (final program in kept[id] ?? const <GuideProgram>[])
            if ((program.end?.isAfter(from) ?? true) &&
                program.start.isBefore(until))
              program,
        ],
    };
  }

  @override
  Future<GuideCoverage?> coverage(SourceId source) async => null;
}

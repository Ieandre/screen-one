import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';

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
    _states.add(state);
  }

  /// The stream plays, its picture on screen.
  void plays() => emit(
    const PlaybackState(
      phase: PlaybackPhase.ready,
      playWhenReady: true,
      hasPicture: true,
    ),
  );

  /// The stream cannot be reached.
  void fails() => emit(
    const PlaybackState(
      phase: PlaybackPhase.failed,
      failure: PlaybackFailure.unreachable(),
    ),
  );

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
    emit(
      const PlaybackState(phase: PlaybackPhase.opening, playWhenReady: true),
    );
  }

  @override
  Future<void> play() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> seekTo(Duration position) async {}

  @override
  Future<void> selectAudio(String trackId) async => audioChosen.add(trackId);

  @override
  Future<void> selectSubtitles(String? trackId) async =>
      subtitlesChosen.add(trackId);

  @override
  Future<void> setPictureFit(PictureFit fit) async => this.fit = fit;

  @override
  Future<void> setFrameRateMatching({required bool enabled}) async {}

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

  @override
  Future<List<RecentChannel>> recent(SourceId source) async => [
    ...?kept[source],
  ];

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

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/data/live_streams.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';

part 'live_session.g.dart';

/// Where watching starts: a `list`, on its channel whose key is `channel`;
/// without one, on the channel last watched, or the first of the list.
typedef LiveStart = ({LiveList list, String? channel});

/// What the player says of the stream it plays.
@riverpod
Stream<PlaybackState> livePlayback(Ref ref) async* {
  final player = ref.watch(mediaPlayerProvider);
  yield player.state;
  yield* player.states;
}

/// Something to tell the viewer, once: a notification.
@immutable
sealed class LiveNotice {
  const new();
}

/// A version did not answer: the next one plays.
final class VersionSwitched extends LiveNotice {
  /// From [from] to [to].
  const new({required this.from, required this.to});

  /// The version that did not answer.
  final ChannelVersion from;

  /// The version that plays now.
  final ChannelVersion to;
}

/// No channel of « Mes chaînes » has the [number] typed.
final class NumberMissing extends LiveNotice {
  /// No channel at [number].
  const new(this.number);

  /// The number typed.
  final int number;
}

/// No version of the channel [name] answered.
final class ChannelDown extends LiveNotice {
  /// The channel [name] is down.
  const new(this.name);

  /// The name of the channel.
  final String name;
}

/// The channel being watched, and the list it is zapped through.
@immutable
final class LiveTuning {
  /// [channel] of [list], whose channels are [channels], playing its
  /// [version].
  const new({
    required this.list,
    required this.channels,
    required this.channel,
    this.previous,
    this.version = 0,
    this.failed = false,
    this.notice,
  });

  /// The list zapped through.
  final LiveList list;

  /// Its channels, as they were when it was chosen: watching a recent
  /// channel does not reorder « Récentes » while zapping through it.
  final List<LiveChannel> channels;

  /// The channel being watched.
  final LiveChannel channel;

  /// The channel watched before, that ← goes back to.
  final LiveChannel? previous;

  /// Which of the versions of [channel] plays.
  final int version;

  /// No version of [channel] answered.
  final bool failed;

  /// What to tell the viewer, if anything new.
  final LiveNotice? notice;

  /// The place of [channel] in [channels]; null when it is not in them,
  /// reached by its number or by ←.
  int? get position {
    final key = channel.channel.key;
    final index = channels.indexWhere((c) => c.channel.key == key);
    return index < 0 ? null : index;
  }

  /// The version that plays.
  ChannelVersion get playing => channel.channel.versions[version];

  LiveTuning _with({
    LiveList? list,
    List<LiveChannel>? channels,
    LiveChannel? channel,
    LiveChannel? previous,
    int? version,
    bool? failed,
    LiveNotice? notice,
  }) => LiveTuning(
    list: list ?? this.list,
    channels: channels ?? this.channels,
    channel: channel ?? this.channel,
    previous: previous ?? this.previous,
    version: version ?? this.version,
    failed: failed ?? this.failed,
    notice: notice,
  );
}

/// Watching live channels: one at a time, zapped through a list.
@riverpod
class LiveSession extends _$LiveSession {
  LiveStreams? _streams;
  XtreamSource? _source;
  StreamSubscription<PlaybackState>? _states;

  MediaPlayer get _player => ref.read(mediaPlayerProvider);

  /// The value of [provider], kept alive until it comes: watching it would
  /// start the channel again at each change.
  Future<T> _once<T>(ProviderListenable<Future<T>> provider) async {
    final subscription = ref.listen(provider, (_, _) {});
    try {
      return await subscription.read();
    } finally {
      subscription.close();
    }
  }

  @override
  Future<LiveTuning?> build(LiveStart start) async {
    final source = await _once(liveSourceProvider.future);
    if (source == null) return null;
    final channels = await _once(liveChannelsProvider(start.list).future);
    if (channels.isEmpty) return null;
    _source = source;
    final streams = _streams = LiveStreams(
      source,
      redactor: ref.read(redactorProvider),
      clock: ref.read(clockProvider),
    );
    final player = _player;
    _states = player.states.listen(_onPlayback);
    ref.onDispose(() {
      unawaited(_states?.cancel());
      // Leaving the channel closes its stream: many subscriptions allow a
      // single connection.
      unawaited(player.stop());
      streams.close();
    });
    final wanted =
        start.channel ??
        (await (await ref.read(recentChannelsRepositoryProvider.future))
                .recent(source.id))
            .firstOrNull
            ?.channel;
    final tuning = LiveTuning(
      list: start.list,
      channels: channels,
      channel:
          channels.where((c) => c.channel.key == wanted).firstOrNull ??
          channels.first,
    );
    unawaited(_play(tuning, watched: true));
    return tuning;
  }

  /// Watches the next channel of the list, [step] after the current one,
  /// round the list: ↑ is `1`. Outside the list, its first channel.
  void zap(int step) {
    final tuning = state.value;
    if (tuning == null) return;
    final channels = tuning.channels;
    final position = tuning.position;
    _tune(
      position == null
          ? channels.first
          : channels[(position + step) % channels.length],
    );
  }

  /// Stops the stream while the app is out of sight: many subscriptions
  /// allow a single connection.
  Future<void> suspend() async {
    if (state.value == null) return;
    await _player.stop();
  }

  /// Plays again the channel stopped by [suspend], from its first version.
  void resume() {
    final tuning = state.value;
    if (tuning == null) return;
    final again = LiveTuning(
      list: tuning.list,
      channels: tuning.channels,
      channel: tuning.channel,
      previous: tuning.previous,
    );
    state = AsyncData(again);
    unawaited(_play(again, watched: false));
  }

  /// Watches again the channel watched before.
  void back() {
    final previous = state.value?.previous;
    if (previous != null) _tune(previous);
  }

  /// Watches the channel of « Mes chaînes » numbered [number], and zaps
  /// through « Mes chaînes » from it; says so when none has it.
  Future<void> tuneNumber(int number) async {
    final tuning = state.value;
    if (tuning == null) return;
    final mine = await _once(liveChannelsProvider(const MineList()).future);
    final channel = mine.where((c) => c.number == number).firstOrNull;
    if (channel == null) {
      state = AsyncData(tuning._with(notice: NumberMissing(number)));
      return;
    }
    _tune(channel, list: const MineList(), channels: mine);
  }

  void _tune(
    LiveChannel channel, {
    LiveList? list,
    List<LiveChannel>? channels,
  }) {
    final tuning = state.value;
    if (tuning == null) return;
    final same = channel.channel.key == tuning.channel.channel.key;
    if (same && !tuning.failed) {
      // Already on air: only the list may change.
      state = AsyncData(tuning._with(list: list, channels: channels));
      return;
    }
    // Another channel, or this one again after none of its versions
    // answered: from its first version.
    final next = LiveTuning(
      list: list ?? tuning.list,
      channels: channels ?? tuning.channels,
      channel: channel,
      previous: same ? tuning.previous : tuning.channel,
    );
    state = AsyncData(next);
    unawaited(_play(next, watched: !same));
  }

  Future<void> _play(LiveTuning tuning, {required bool watched}) async {
    final streams = _streams;
    if (streams == null) return;
    await _player.open(streams.request(tuning.playing));
    final source = _source;
    if (!watched || source == null || !ref.mounted) return;
    final at = ref.read(clockProvider).now();
    final recent = await ref.read(recentChannelsRepositoryProvider.future);
    await recent.watched(
      source.id,
      tuning.channel.channel.key,
      list: tuning.list.id,
      at: at,
    );
    // Watching ended meanwhile: « Récentes » are read again next time.
    if (ref.mounted) ref.invalidate(liveChannelsProvider(const RecentList()));
  }

  void _onPlayback(PlaybackState playback) {
    final tuning = state.value;
    if (tuning == null || playback.phase != PlaybackPhase.failed) return;
    if (tuning.failed) return;
    final versions = tuning.channel.channel.versions;
    final next = tuning.version + 1;
    if (next < versions.length) {
      final switched = tuning._with(
        version: next,
        notice: VersionSwitched(from: tuning.playing, to: versions[next]),
      );
      state = AsyncData(switched);
      unawaited(_play(switched, watched: false));
    } else {
      state = AsyncData(
        tuning._with(
          failed: true,
          notice: ChannelDown(tuning.channel.channel.name),
        ),
      );
    }
  }
}

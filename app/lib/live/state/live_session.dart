import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/live_trouble.dart';
import 'package:screen_one/live/state/read_once.dart';
import 'package:screen_one/player/state/player_rules.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one/settings/state/playback_settings.dart';
import 'package:screen_one/subscriptions/state/subscription_client.dart';
import 'package:screen_one/titles/state/title_source.dart';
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
  /// From [from] to [to]; [manual] when [from] was chosen by the viewer.
  const new({required this.from, required this.to, this.manual = false});

  /// The version that did not answer.
  final ChannelVersion from;

  /// The version that plays now.
  final ChannelVersion to;

  /// [from] was chosen by the viewer: [to] is in its place.
  final bool manual;
}

/// The viewer chose the [version] to play; the best one that answers when
/// null.
final class VersionChosen extends LiveNotice {
  /// [version] chosen, or the automatic choice.
  const new(this.version);

  /// The version chosen; null for the automatic choice.
  final ChannelVersion? version;
}

/// The channel has a single version: there is none to choose.
final class SingleVersion extends LiveNotice {
  /// The channel has one version.
  const new();
}

/// No channel of « Mes chaînes » has the [number] typed.
final class NumberMissing extends LiveNotice {
  /// No channel at [number].
  const new(this.number);

  /// The number typed.
  final int number;
}

/// The viewer asked to try again, and the [trouble] remains.
final class TroubleRemains extends LiveNotice {
  /// [trouble] again.
  const new(this.trouble);

  /// What still goes wrong.
  final LiveTrouble trouble;
}

/// The channel plays again, after the [trouble].
final class TroubleEnded extends LiveNotice {
  /// [trouble] is over.
  const new(this.trouble);

  /// What went wrong.
  final LiveTrouble trouble;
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
    this.manual = false,
    this.tried = const [],
    this.trouble,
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

  /// The viewer chose [version]: else, the first version that answers
  /// plays.
  final bool manual;

  /// The versions of [channel] that did not play, since it was tuned.
  final List<VersionTry> tried;

  /// What went wrong, shown instead of the channel; the app tries again
  /// after [LiveTrouble.retryEvery].
  final LiveTrouble? trouble;

  /// The channel does not play: [trouble] says why.
  bool get failed => trouble != null;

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
    bool? manual,
    List<VersionTry>? tried,
    LiveTrouble? trouble,
    LiveNotice? notice,
  }) => LiveTuning(
    list: list ?? this.list,
    channels: channels ?? this.channels,
    channel: channel ?? this.channel,
    previous: previous ?? this.previous,
    version: version ?? this.version,
    manual: manual ?? this.manual,
    tried: tried ?? this.tried,
    trouble: trouble ?? this.trouble,
    notice: notice,
  );
}

/// Watching live channels: one at a time, zapped through a list.
@riverpod
class LiveSession extends _$LiveSession {
  SubscriptionClient? _client;
  Subscription? _source;

  /// Counts the streams asked: the address of one asked before the last is
  /// of no use any more.
  var _asked = 0;

  /// The last stream opened, among those [_asked]. Until it is the last one
  /// asked, the player tells of the channel before.
  var _opened = 0;

  StreamSubscription<PlaybackState>? _states;

  /// A stream failed, and where from is being found out.
  var _diagnosing = false;

  /// The trouble the last try started after, until the channel plays.
  LiveTrouble? _retried;

  /// Whether that try was asked by the viewer.
  var _retriedByViewer = false;

  /// The unseen check of a subscription that no longer plays.
  Timer? _check;

  /// The app is out of sight: nothing plays, nothing is tried again.
  var _suspended = false;

  /// The settings of playback, read once for the session.
  var _settings = const DeviceSettings();

  /// The tracks of the stream played were chosen.
  var _tracksChosen = false;

  MediaPlayer get _player => ref.read(mediaPlayerProvider);

  @override
  Future<LiveTuning?> build(LiveStart start) async {
    final source = await ref.once(liveSourceProvider.future);
    if (source == null) return null;
    _settings = await ref.read(appSettingsProvider.future);
    final channels = _underQuality(
      await ref.once(liveChannelsProvider(start.list).future),
    );
    if (channels.isEmpty) return null;
    _source = source;
    final client = await openClient(ref, source);
    if (!ref.mounted) {
      client.close();
      return null;
    }
    _client = client;
    final player = _player;
    // The settings hold for each stream opened while watching.
    await setUpPlayer(player, _settings);
    if (!ref.mounted) return null;
    _states = player.states.listen(_onPlayback);
    listenSelf((_, next) {
      // A subscription that stopped is checked again each hour.
      final trouble = next.value?.trouble;
      if (trouble is AccountTrouble) {
        _check ??= Timer(
          AccountTrouble.checkEvery,
          () => retry(byViewer: false),
        );
      } else {
        _check?.cancel();
        _check = null;
      }
    });
    ref.onDispose(() {
      _check?.cancel();
      unawaited(_states?.cancel());
      // Leaving the channel closes its stream: many subscriptions allow a
      // single connection.
      unawaited(player.stop());
      client.close();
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
    _suspended = true;
    await _player.stop();
  }

  /// Plays again the channel stopped by [suspend], from its first version.
  void resume() {
    final tuning = state.value;
    if (tuning == null) return;
    _suspended = false;
    final again = LiveTuning(
      list: tuning.list,
      channels: tuning.channels,
      channel: tuning.channel,
      previous: tuning.previous,
    );
    state = AsyncData(again);
    unawaited(_play(again, watched: false));
  }

  /// Tries the channel again, from its first version, after a trouble:
  /// asked [byViewer], or by the app itself, when its time comes.
  void retry({bool byViewer = true}) {
    final tuning = state.value;
    final trouble = tuning?.trouble;
    if (tuning == null || trouble == null || _suspended) return;
    _check?.cancel();
    _check = null;
    _retried = trouble;
    _retriedByViewer = byViewer;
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
    final mine = await ref.once(liveChannelsProvider(const MineList()).future);
    final channel = mine.where((c) => c.number == number).firstOrNull;
    if (channel == null) {
      state = AsyncData(tuning._with(notice: NumberMissing(number)));
      return;
    }
    _tune(channel, list: const MineList(), channels: mine);
  }

  /// Watches [channel], and zaps through [list], whose channels are
  /// [channels], from it.
  void watch(
    LiveChannel channel, {
    required LiveList list,
    required List<LiveChannel> channels,
  }) => _tune(channel, list: list, channels: channels);

  /// Plays the next version of the channel, chosen by the viewer: from the
  /// automatic choice, the first version, then each one in turn, then the
  /// automatic choice again, which starts from the first version.
  void chooseVersion() {
    final tuning = state.value;
    if (tuning == null) return;
    final versions = tuning.channel.channel.versions;
    if (versions.length < 2) {
      state = AsyncData(tuning._with(notice: const SingleVersion()));
      return;
    }
    final next = !tuning.manual ? 0 : tuning.version + 1;
    final manual = next < versions.length;
    final version = manual ? next : 0;
    final chosen = LiveTuning(
      list: tuning.list,
      channels: tuning.channels,
      channel: tuning.channel,
      previous: tuning.previous,
      version: version,
      manual: manual,
      notice: VersionChosen(manual ? versions[version] : null),
    );
    state = AsyncData(chosen);
    if (version != tuning.version || tuning.failed) {
      unawaited(_play(chosen, watched: false));
    }
  }

  void _tune(
    LiveChannel wanted, {
    LiveList? list,
    List<LiveChannel>? channels,
  }) {
    final tuning = state.value;
    if (tuning == null) return;
    final [channel] = _underQuality([wanted]);
    _retried = null;
    final same = channel.channel.key == tuning.channel.channel.key;
    if (same && !tuning.failed) {
      // Already on air: only the list may change.
      state = AsyncData(
        tuning._with(
          list: list,
          channels: channels == null ? null : _underQuality(channels),
        ),
      );
      return;
    }
    // Another channel, or this one again after none of its versions
    // answered: from its first version.
    final next = LiveTuning(
      list: list ?? tuning.list,
      channels: channels == null ? tuning.channels : _underQuality(channels),
      channel: channel,
      previous: same ? tuning.previous : tuning.channel,
    );
    state = AsyncData(next);
    unawaited(_play(next, watched: !same));
  }

  Future<void> _play(LiveTuning tuning, {required bool watched}) async {
    final client = _client;
    if (client == null) return;
    _tracksChosen = false;
    final asked = ++_asked;
    final request = await client.live(tuning.playing);
    if (!ref.mounted || asked != _asked || _suspended) return;
    if (request == null) {
      // The last import took it out of the list.
      await _onFailure(tuning, const PlaybackFailure.notFound());
      return;
    }
    _opened = asked;
    await _player.open(request);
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
    if (tuning == null || _opened != _asked) return;
    if (playback.phase == PlaybackPhase.ready && !_tracksChosen) {
      _tracksChosen = true;
      unawaited(_chooseTracks(playback));
    }
    final retried = _retried;
    if (playback.phase == PlaybackPhase.ready && retried != null) {
      _retried = null;
      state = AsyncData(tuning._with(notice: TroubleEnded(retried)));
      return;
    }
    if (playback.phase != PlaybackPhase.failed) return;
    if (tuning.failed || _diagnosing) return;
    unawaited(
      _onFailure(
        tuning,
        playback.failure ?? const PlaybackFailure.other('no reason given'),
      ),
    );
  }

  /// [channels] with their versions in the order the quality chosen in the
  /// settings tries them.
  List<LiveChannel> _underQuality(List<LiveChannel> channels) =>
      _settings.quality == QualityCap.best
      ? channels
      : [
          for (final (:channel, :number) in channels)
            (channel: underQuality(channel, _settings.quality), number: number),
        ];

  /// Chooses the sound and the subtitles of the channel, as the settings
  /// say (see [chooseTracks]).
  /// Chooses the sound and the subtitles of the settings, once a version
  /// plays. A channel keeps the sound it broadcasts unless the viewer chose
  /// a language of the sound in the settings.
  Future<void> _chooseTracks(PlaybackState playback) async {
    final choice = chooseTracks(
      audio: playback.audioTracks,
      subtitles: playback.subtitleTracks,
      language: ref.read(viewerLanguageProvider),
      soundLanguage: _settings.audioLanguage ?? originalAudio,
      textLanguage: _settings.subtitlesLanguage,
      subtitlesMode: _settings.subtitles,
    );
    final player = _player;
    final heard = playback.audioTracks
        .where((track) => track.isSelected)
        .firstOrNull;
    if (choice.audio case final audio? when audio != heard?.id) {
      await player.selectAudio(audio);
    }
    final shown = playback.subtitleTracks
        .where((track) => track.isSelected)
        .firstOrNull;
    if (choice.subtitles != shown?.id) {
      await player.selectSubtitles(choice.subtitles);
    }
  }

  /// Finds out where [failure] comes from: the next version plays when it
  /// is the version's, else the trouble shows.
  Future<void> _onFailure(LiveTuning tuning, PlaybackFailure failure) async {
    final source = _source;
    if (source == null) return;
    final versions = tuning.channel.channel.versions;
    final next = tuning.version + 1;
    final tried = [
      ...tuning.tried,
      (version: tuning.playing, failure: failure),
    ];
    _diagnosing = true;
    final LiveTrouble? found;
    try {
      found = await diagnose(
        failure: failure,
        network: ref.read(networkStatusProvider),
        account: () => ref.once(liveAccountProvider(source).future),
        clock: ref.read(clockProvider),
        lastVersion: next >= versions.length,
      );
    } finally {
      _diagnosing = false;
    }
    if (!ref.mounted) return;
    final current = state.value;
    // Another channel, or another version, meanwhile: the failure is old.
    if (current == null ||
        current.failed ||
        current.channel.channel.key != tuning.channel.channel.key ||
        current.version != tuning.version) {
      return;
    }
    if (found == null && next < versions.length) {
      final switched = current._with(
        version: next,
        tried: tried,
        notice: VersionSwitched(
          from: tuning.playing,
          to: versions[next],
          manual: tuning.manual,
        ),
      );
      state = AsyncData(switched);
      unawaited(_play(switched, watched: false));
      return;
    }
    final trouble =
        found ??
        ChannelTrouble(tried: tried, at: ref.read(clockProvider).now());
    final retried = _retried;
    _retried = null;
    state = AsyncData(
      current._with(
        tried: tried,
        trouble: trouble,
        notice:
            _retriedByViewer &&
                trouble is! ChannelTrouble &&
                retried.runtimeType == trouble.runtimeType
            ? TroubleRemains(trouble)
            : null,
      ),
    );
  }
}

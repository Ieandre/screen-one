import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/state/live_session.dart';
import 'package:screen_one/live/state/live_trouble.dart';
import 'package:screen_one/live/state/read_once.dart';
import 'package:screen_one/player/state/online_subtitles.dart';
import 'package:screen_one/player/state/playback_plan.dart';
import 'package:screen_one/player/state/player_rules.dart';
import 'package:screen_one/player/state/subtitle_playhead.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one/settings/state/playback_settings.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';

part 'player_session.g.dart';

/// Something to tell the viewer, once: a notification.
@immutable
sealed class PlayerNotice {
  const new();
}

/// The video resumes [at] where it was left.
final class Resumed extends PlayerNotice {
  /// Resumed at [at].
  const new(this.at);

  /// Where it resumes.
  final Duration at;
}

/// Another episode starts: the next one by itself ([automatic]), or the one
/// chosen.
final class EpisodeStarted extends PlayerNotice {
  /// [item] starts.
  const new(this.item, {required this.automatic});

  /// The episode.
  final PlayItem item;

  /// It follows the last one by itself.
  final bool automatic;
}

/// Subtitles found online show, once asked.
final class OnlineSubtitlesShown extends PlayerNotice {
  /// Those in [language] (ISO 639-1) show.
  const new(this.language);

  /// Their language.
  final String language;
}

/// The subtitles asked cannot show.
final class OnlineSubtitlesFailed extends PlayerNotice {
  /// The service has [none] in the language asked, or could not give them.
  const new({required this.none});

  /// The service answered that it has none.
  final bool none;
}

/// The app skipped a part of the episode by itself, as the settings say.
final class SegmentSkipped extends PlayerNotice {
  /// A segment of [kind] was skipped.
  const new(this.kind);

  /// What was skipped.
  final SkipKind kind;
}

/// There is no episode after this one.
final class LastEpisode extends PlayerNotice {
  /// The last episode plays.
  const new();
}

/// A trouble of the source remains, or ended: as a live channel says it.
final class SourceNotice extends PlayerNotice {
  /// [notice], a `TroubleRemains` or a `TroubleEnded`.
  const new(this.notice);

  /// What the live channels would say.
  final LiveNotice notice;
}

/// Why the video does not play: a trouble of the source ([cause]), or the
/// video itself when null.
@immutable
final class PlayerTrouble {
  /// The video stopped on [failure] [at] that time, at [position].
  const new({
    required this.failure,
    required this.at,
    required this.position,
    this.cause,
  });

  /// The connection, the server, the subscription or the screens; null
  /// when they work and the video itself does not play.
  final LiveTrouble? cause;

  /// What the player said.
  final PlaybackFailure failure;

  /// When it stopped.
  final DateTime at;

  /// Where it resumes, once it plays again.
  final Duration position;

  /// How long until the app tries again by itself; null when it waits to
  /// be asked.
  Duration? get retryEvery => cause?.retryEvery;
}

/// What the player plays: an item of its [plan], and what goes with it.
@immutable
final class PlayerView {
  /// The item [index] of [plan].
  const new({
    required this.plan,
    required this.index,
    this.delay = Duration.zero,
    this.online = const OnlineSubtitles(),
    this.fit = PictureFit.original,
    this.speed = 1,
    this.skip,
    this.ending = false,
    this.countdown = PlayerRules.countdown,
    this.automatic = true,
    this.creditsWatched = false,
    this.done = false,
    this.trouble,
    this.notice,
    this.progress = const {},
  });

  /// What the player was asked to play.
  final PlaybackPlan plan;

  /// The item played.
  final int index;

  /// How much later the subtitles are shown; earlier when negative.
  final Duration delay;

  /// The subtitles found online for the item.
  final OnlineSubtitles online;

  /// How the picture fills the screen.
  final PictureFit fit;

  /// How fast the video plays.
  final double speed;

  /// What the viewer may skip now, if anything.
  final SkipSegment? skip;

  /// The end of the episode shows, with the next one.
  final bool ending;

  /// The seconds before the next episode starts by itself.
  final int countdown;

  /// The next episode starts by itself (Paramètres › Lecture): else the
  /// end of an episode offers it, without counting down.
  final bool automatic;

  /// The viewer chose to watch the credits: the end shows no more.
  final bool creditsWatched;

  /// The last video ended: the player leaves.
  final bool done;

  /// Why the video does not play, if it does not.
  final PlayerTrouble? trouble;

  /// What to tell the viewer, if anything new.
  final PlayerNotice? notice;

  /// The progress kept of the items, by key.
  final Map<WatchKey, WatchProgress> progress;

  /// The item played.
  PlayItem get item => plan.items[index];

  /// The item after it, if any.
  PlayItem? get next =>
      index + 1 < plan.items.length ? plan.items[index + 1] : null;

  /// An episode of a series.
  bool get isSeries => plan.kind == CatalogKind.series;

  /// Whether subtitles can be searched online: the title is matched, which
  /// makes sure they are for it.
  bool get canFindOnline =>
      plan.metadataId != null &&
      (!isSeries || (item.season != null && item.episode != null));

  PlayerView _with({
    int? index,
    Duration? delay,
    OnlineSubtitles? online,
    PictureFit? fit,
    double? speed,
    SkipSegment? skip,
    bool clearSkip = false,
    bool? ending,
    int? countdown,
    bool? creditsWatched,
    bool? done,
    PlayerTrouble? trouble,
    bool clearTrouble = false,
    PlayerNotice? notice,
    Map<WatchKey, WatchProgress>? progress,
  }) => PlayerView(
    plan: plan,
    index: index ?? this.index,
    delay: delay ?? this.delay,
    online: online ?? this.online,
    fit: fit ?? this.fit,
    speed: speed ?? this.speed,
    skip: clearSkip ? null : skip ?? this.skip,
    ending: ending ?? this.ending,
    countdown: countdown ?? this.countdown,
    automatic: automatic,
    creditsWatched: creditsWatched ?? this.creditsWatched,
    done: done ?? this.done,
    trouble: clearTrouble ? null : trouble ?? this.trouble,
    notice: notice,
    progress: progress ?? this.progress,
  );
}

/// What the player says of the video it plays.
@riverpod
Stream<PlaybackState> playerPlayback(Ref ref) async* {
  final player = ref.watch(mediaPlayerProvider);
  yield player.state;
  yield* player.states;
}

/// Where the video is at any moment, for the subtitles found online.
@riverpod
SubtitlePlayhead subtitlePlayhead(Ref ref) {
  final playhead = SubtitlePlayhead(
    ref.watch(mediaPlayerProvider),
    ref.watch(clockProvider),
  );
  ref.onDispose(playhead.dispose);
  return playhead;
}

/// The subtitles to draw, each time they change: those found online when
/// they are chosen, else those of the video.
@riverpod
Stream<List<String>> playerSubtitles(Ref ref) async* {
  final timeline = ref.watch(
    playerSessionProvider.select((it) => it.value?.online.timeline),
  );
  if (timeline != null) {
    final delay = ref.watch(
      playerSessionProvider.select((it) => it.value?.delay ?? Duration.zero),
    );
    yield* subtitlesInTime(
      timeline,
      ref.watch(subtitlePlayheadProvider),
      delay: delay,
    );
    return;
  }
  // Those found online no longer show.
  yield const [];
  yield* ref
      .watch(mediaPlayerProvider)
      .subtitles
      .map((subtitles) => subtitles.lines);
}

/// Playing the [PlaybackPlan] of [playerQueueProvider]: a movie, or
/// episodes one after the other. It resumes where each was left, keeps how
/// far it was watched, chooses its tracks, and shows the end of an episode
/// with the next one.
///
/// Null when nothing was asked to play.
@riverpod
class PlayerSession extends _$PlayerSession {
  WatchRepository? _watched;
  TitleChoiceRepository? _choices;
  Subscription? _source;
  late Clock _clock;
  StreamSubscription<PlaybackState>? _states;
  Timer? _keep;
  Timer? _countdown;

  /// The stream of the item played reached its first picture: what it
  /// plays may be kept.
  var _started = false;

  /// Where the item played is, and how long it lasts, as last played.
  Duration? _position;
  Duration? _duration;

  /// The tracks of the item played were chosen.
  var _tracksChosen = false;

  /// The segments of the item [_segmentsOf], once asked: kept only while it
  /// plays, as their source requires.
  EpisodeSegments? _segments;
  WatchKey? _segmentsOf;

  /// What was skipped by itself: gone back to, it is only offered.
  final Set<SkipSegment> _skipped = {};

  /// The segment being left: the player may still tell places within it.
  SkipSegment? _leaving;

  /// The language of the sound, and of the subtitles (`''` for none),
  /// chosen by the viewer: the next episodes keep them.
  String? _audioLanguage;
  String? _subtitlesLanguage;

  /// The subtitles found online last chosen: the next episodes look for
  /// some in the same language.
  OnlineSubtitleChoice? _onlineKept;

  /// The searches of subtitles for the item played, by language.
  final _searches = <String, Future<List<SubtitleGroup>?>>{};

  /// Counts the choices of subtitles: an answer that comes after another
  /// choice is dropped.
  var _subtitlesAsked = 0;
  late OnlineSubtitleService _onlineSubtitles;

  var _playWhenReady = false;
  var _diagnosing = false;
  var _suspended = false;

  /// The trouble the last try started after, until the video plays.
  LiveTrouble? _retried;
  var _retriedByViewer = false;

  late SegmentService _segmentService;

  /// The player, read once: it is shared, and kept alive.
  late MediaPlayer _player;

  /// The settings of playback, read once for the session.
  var _settings = const DeviceSettings();

  /// What plays, as last told: it is read as the session ends.
  PlayerView? _last;

  @override
  Future<PlayerView?> build() async {
    final plan = ref.read(playerQueueProvider);
    if (plan == null || plan.items.isEmpty) return null;
    _clock = ref.read(clockProvider);
    _player = ref.read(mediaPlayerProvider);
    _onlineSubtitles = ref.read(onlineSubtitleServiceProvider);
    _segmentService = ref.read(segmentServiceProvider);
    listenSelf((_, next) => _last = next.value ?? _last);
    final watched = await ref.read(watchRepositoryProvider.future);
    final choices = await ref.read(titleChoiceRepositoryProvider.future);
    _watched = watched;
    _choices = choices;
    _source = await ref.once(titleSourceProvider.future);
    _settings = await ref.read(appSettingsProvider.future);
    // The settings hold for each stream opened while watching.
    await setUpPlayer(_player, _settings);
    final progress = {
      for (final kept in await watched.ofWork(
        plan.source,
        plan.kind,
        plan.work,
      ))
        kept.key: kept,
    };
    final choice = await choices.choice(plan.source, plan.kind, plan.work);
    if (!ref.mounted) return null;
    _onlineKept = choice?.onlineSubtitles;
    final player = _player;
    final delay = choice?.subtitleDelay ?? Duration.zero;
    _states = player.states.listen(_onPlayback);
    _keep = Timer.periodic(PlayerRules.progressEvery, (_) {
      if (_player.state.isPlaying) unawaited(_save());
    });
    ref.onDispose(() {
      _keep?.cancel();
      _countdown?.cancel();
      unawaited(_states?.cancel());
      unawaited(_leave(player));
    });
    // The player is shared with the live channels: the speed and the delay
    // of a title are set for it alone.
    await player.setSpeed(1);
    await player.setSubtitleDelay(delay);
    await player.setPictureFit(PictureFit.original);
    final start = plan.start.clamp(0, plan.items.length - 1);
    final resume = PlayerRules.resumeAt(
      progress[plan.items[start].key],
      fromStart: plan.fromStart,
    );
    final view = PlayerView(
      plan: plan,
      index: start,
      delay: delay,
      automatic: _settings.autoNextEpisode,
      progress: progress,
      notice: resume == null ? null : Resumed(resume),
    );
    unawaited(_open(view, at: resume));
    return view;
  }

  /// Keeps where the item played is, stops the delay and the speed of the
  /// title, and the stream.
  Future<void> _leave(MediaPlayer player) async {
    final kept = _progressNow(ending: true);
    await player.stop();
    await player.setSubtitleDelay(Duration.zero);
    await player.setSpeed(1);
    if (kept != null) await kept();
  }

  Future<void> _open(PlayerView view, {Duration? at}) async {
    _started = false;
    _position = at;
    _duration = view.item.duration;
    _tracksChosen = false;
    final request = view.item.request;
    await _player.open(
      MediaRequest(
        request.address,
        format: request.format,
        userAgent: request.userAgent,
        headers: request.headers,
        startAt: at,
        audioLanguages: request.audioLanguages.isNotEmpty
            ? request.audioLanguages
            : switch (_settings.audioLanguage) {
                originalAudio => const [],
                null => [view.plan.language],
                final language => [language],
              },
        subtitleLanguages: request.subtitleLanguages,
      ),
    );
  }

  /// Plays, or pauses.
  Future<void> togglePlay() async {
    final player = _player;
    if (player.state.playWhenReady) {
      await player.pause();
    } else {
      await player.play();
    }
  }

  /// Plays, if paused.
  Future<void> play() async {
    if (!_player.state.playWhenReady) await _player.play();
  }

  /// Goes to [position], within the video.
  Future<void> seekTo(Duration position) async {
    final duration = _player.state.duration ?? _duration;
    var to = position < Duration.zero ? Duration.zero : position;
    if (duration != null && duration > Duration.zero && to >= duration) {
      to = duration - const Duration(seconds: 1);
    }
    _position = to;
    await _player.seekTo(to);
  }

  /// Plays [track]. The subtitles follow it, as the settings say, unless
  /// the viewer chose them.
  Future<void> chooseAudio(MediaTrack track) async {
    _audioLanguage = languageOfTrack(track);
    await _player.selectAudio(track.id);
    final view = state.value;
    if (view == null ||
        _subtitlesLanguage != null ||
        view.online.shown != null) {
      return;
    }
    final subtitles = _player.state.subtitleTracks;
    await _showSubtitles(
      subtitlesFor(
        playing: track,
        subtitles: subtitles,
        language: view.plan.language,
        textLanguage: _settings.subtitlesLanguage,
        subtitlesMode: _settings.subtitles,
      ),
      among: subtitles,
    );
  }

  /// Shows [track]; none when null.
  Future<void> chooseSubtitles(MediaTrack? track) async {
    _subtitlesLanguage = track == null ? '' : languageOfTrack(track) ?? '';
    _subtitlesAsked++;
    _setOnline((online) => online.showing(null, null));
    if (_onlineKept != null) unawaited(_keepOnline(null));
    await _player.selectSubtitles(track?.id);
  }

  /// Searches subtitles online for the item played, in the language of the
  /// viewer: once, unless the service could not be asked.
  Future<void> findOnline() async {
    final view = state.value;
    if (view == null || !view.canFindOnline) return;
    if (view.online.search case OnlineSearch.searching || OnlineSearch.done) {
      return;
    }
    final language = _settings.subtitlesLanguage ?? view.plan.language;
    _setOnline(
      (online) => online.copyWith(
        search: OnlineSearch.searching,
        asking: online.asking,
        fetching: online.fetching,
      ),
    );
    final found = await _findIn(language, view);
    if (!_plays(view)) return;
    _setOnline(
      (online) => online.copyWith(
        search: found == null ? OnlineSearch.failed : OnlineSearch.done,
        asking: online.asking,
        fetching: online.fetching,
      ),
    );
  }

  /// Shows the subtitles [files] found online, the first that can be read.
  Future<void> chooseOnline(List<OnlineSubtitle> files) async {
    final view = state.value;
    if (view == null) return;
    final asked = ++_subtitlesAsked;
    await _showOnline(view, files, asked, tell: true);
  }

  /// Shows the best subtitles found online in [language].
  Future<void> chooseOnlineLanguage(String language) async {
    final view = state.value;
    if (view == null || !view.canFindOnline) return;
    final asked = ++_subtitlesAsked;
    _setOnline((online) => online.copyWith(asking: language));
    final groups = await _findIn(language, view);
    if (asked != _subtitlesAsked || !_plays(view)) return;
    if (groups == null || groups.isEmpty) {
      _setOnline(
        (online) => online.copyWith(),
        notice: OnlineSubtitlesFailed(none: groups != null),
      );
      return;
    }
    await _showOnline(view, _inTurn(groups), asked, tell: true);
  }

  /// Shows the subtitles [delay] later, for now: [keepDelay] keeps it.
  Future<void> tryDelay(Duration delay) async {
    final view = state.value;
    if (view == null) return;
    state = AsyncData(view._with(delay: delay));
    await _player.setSubtitleDelay(delay);
  }

  /// Keeps the delay of the subtitles for the movie, or the whole series.
  Future<void> keepDelay() async {
    final view = state.value;
    final choices = _choices;
    if (view == null || choices == null) return;
    final plan = view.plan;
    await choices.delaySubtitles(
      plan.source,
      plan.kind,
      plan.work,
      view.delay,
      at: _clock.now(),
    );
  }

  /// How the picture fills the screen next, round: whole, the whole
  /// screen, stretched.
  Future<void> nextFit() async {
    final view = state.value;
    if (view == null) return;
    const fits = PictureFit.values;
    final fit = fits[(view.fit.index + 1) % fits.length];
    state = AsyncData(view._with(fit: fit));
    await _player.setPictureFit(fit);
  }

  /// The next speed, round [PlayerRules.speeds].
  Future<void> nextSpeed() async {
    final view = state.value;
    if (view == null) return;
    final speed = PlayerRules.nextSpeed(view.speed);
    state = AsyncData(view._with(speed: speed));
    await _player.setSpeed(speed);
  }

  /// Plays the item [index] of the plan: an episode chosen, or the next one
  /// ([automatic] when it follows by itself).
  Future<void> playItem(int index, {bool automatic = false}) async {
    final view = state.value;
    if (view == null || index < 0 || index >= view.plan.items.length) return;
    _countdown?.cancel();
    final kept = await _save();
    if (!ref.mounted) return;
    final current = state.value ?? view;
    final progress = {...current.progress, ...?kept};
    _searches.clear();
    _subtitlesAsked++;
    final item = view.plan.items[index];
    final resume = PlayerRules.resumeAt(progress[item.key]);
    final next = PlayerView(
      plan: view.plan,
      index: index,
      delay: current.delay,
      fit: current.fit,
      speed: current.speed,
      automatic: current.automatic,
      progress: progress,
      notice: EpisodeStarted(item, automatic: automatic),
    );
    _retried = null;
    state = AsyncData(next);
    await _open(next, at: resume);
  }

  /// Plays the next episode; says so when there is none.
  Future<void> playNext({bool automatic = false}) async {
    final view = state.value;
    if (view == null) return;
    if (view.next == null) {
      state = AsyncData(view._with(notice: const LastEpisode()));
      return;
    }
    await playItem(view.index + 1, automatic: automatic);
  }

  /// Skips what the viewer may skip now.
  Future<void> skip() async {
    final view = state.value;
    final skip = view?.skip;
    if (view == null || skip == null) return;
    _leaving = skip;
    state = AsyncData(view._with(clearSkip: true));
    await seekTo(skip.end);
  }

  /// Stays on the episode, for its credits: its end shows no more.
  void watchCredits() {
    final view = state.value;
    if (view == null) return;
    _countdown?.cancel();
    state = AsyncData(view._with(ending: false, creditsWatched: true));
  }

  /// Tries the video again, where it stopped: asked [byViewer], or by the
  /// app itself, when its time comes.
  Future<void> retry({bool byViewer = true}) async {
    final view = state.value;
    final trouble = view?.trouble;
    if (view == null || trouble == null || _suspended) return;
    _retried = trouble.cause;
    _retriedByViewer = byViewer;
    final again = view._with(clearTrouble: true);
    state = AsyncData(again);
    await _open(again, at: trouble.position);
  }

  /// Keeps where the video is and stops it while the app is out of sight:
  /// many subscriptions allow a single connection.
  Future<void> suspend() async {
    if (state.value == null || _suspended) return;
    _suspended = true;
    _countdown?.cancel();
    final kept = _progressNow();
    await _player.stop();
    if (kept != null) await kept();
  }

  /// Keeps where the video is, that plays on: the app may be closing.
  Future<void> keepProgress() => _save();

  /// Plays again the video stopped by [suspend], where it was.
  Future<void> resume() async {
    final view = state.value;
    if (view == null || !_suspended) return;
    _suspended = false;
    if (view.trouble != null) return;
    final again = view._with(ending: false);
    state = AsyncData(again);
    await _open(again, at: _position);
  }

  /// Keeps where the item played is; the progress kept, by key, or null
  /// when there is nothing to keep.
  Future<Map<WatchKey, WatchProgress>?> _save() async {
    final kept = _progressNow();
    if (kept == null) return null;
    return await kept();
  }

  /// What keeping the progress of the item played does, read now: the
  /// player may stop meanwhile. Null when the item has not played.
  Future<Map<WatchKey, WatchProgress>> Function()? _progressNow({
    bool ending = false,
  }) {
    final view = ending ? _last : state.value;
    final watched = _watched;
    final position = _position;
    if (view == null || watched == null || !_started || position == null) {
      return null;
    }
    final duration = _duration;
    final ended = _player.state.phase == PlaybackPhase.ended;
    final progress = WatchProgress(
      key: view.item.key,
      position: position,
      duration: duration ?? Duration.zero,
      // For an episode, reaching its end counts.
      finished:
          view.ending ||
          PlayerRules.isWatched(
            position: position,
            duration: duration,
            ended: ended,
          ),
      modifiedAt: _clock.now(),
    );
    final source = view.plan.source;
    return () async {
      await watched.save(source, progress);
      if (ref.mounted) {
        final current = state.value;
        if (current != null) {
          state = AsyncData(
            current._with(
              progress: {...current.progress, progress.key: progress},
            ),
          );
        }
      }
      return {progress.key: progress};
    };
  }

  void _onPlayback(PlaybackState playback) {
    final view = state.value;
    if (view == null || _suspended) return;
    final phase = playback.phase;
    if (phase == PlaybackPhase.failed) {
      _playWhenReady = false;
      if (view.trouble == null && !_diagnosing) {
        unawaited(
          _onFailure(
            view,
            playback.failure ?? const PlaybackFailure.other('no reason given'),
          ),
        );
      }
      return;
    }
    final playing =
        phase == PlaybackPhase.ready || phase == PlaybackPhase.buffering;
    if (playing && (playback.hasPicture || phase == PlaybackPhase.ready)) {
      _started = true;
    }
    if (_started && playing) {
      _position = playback.position;
      _duration = playback.duration ?? _duration;
    }
    final retried = _retried;
    if (phase == PlaybackPhase.ready && retried != null) {
      _retried = null;
      state = AsyncData(
        view._with(notice: SourceNotice(TroubleEnded(retried))),
      );
    }
    if (_started && !_tracksChosen && phase == PlaybackPhase.ready) {
      _tracksChosen = true;
      unawaited(_chooseTracks(view, playback));
    }
    // A pause keeps where the video is.
    if (_playWhenReady && !playback.playWhenReady && _started) {
      unawaited(_save());
    }
    _playWhenReady = playback.playWhenReady;
    if (phase == PlaybackPhase.ended) {
      unawaited(_onEnded(view));
      return;
    }
    if (phase == PlaybackPhase.ready && _started) {
      unawaited(_readSegments(view, playback));
    }
    _watchSkip(state.value ?? view, playback);
    _watchEnding(state.value ?? view, playback);
  }

  /// Asks where the parts of the episode played are, once for each. Without
  /// an answer, which the service logs, the episode plays as well.
  Future<void> _readSegments(PlayerView view, PlaybackState playback) async {
    final item = view.item;
    final duration = playback.duration;
    if (_segmentsOf == item.key || duration == null) return;
    _segmentsOf = item.key;
    _segments = null;
    _skipped.clear();
    _leaving = null;
    final series = view.plan.metadataId;
    final season = item.season;
    final episode = item.episode;
    if (_settings.skipping == SkipMode.off ||
        !view.isSeries ||
        series == null ||
        season == null ||
        episode == null) {
      return;
    }
    EpisodeSegments? found;
    try {
      found = await _segmentService.episode(
        series,
        season: season,
        episode: episode,
        duration: duration,
      );
    } on MetadataFailure {
      found = null;
    }
    if (_segmentsOf == item.key) _segments = found;
  }

  /// The segments of the item played, when they hold for its video.
  EpisodeSegments? _segmentsFor(PlayerView view, Duration? duration) {
    final segments = _segments;
    return segments != null &&
            duration != null &&
            _segmentsOf == view.item.key &&
            PlayerRules.segmentsHold(segments, duration)
        ? segments
        : null;
  }

  /// Offers to skip the recap and the intro while they play, or skips them,
  /// as the settings say.
  void _watchSkip(PlayerView view, PlaybackState playback) {
    final skips = _segmentsFor(view, playback.duration)?.skips ?? const [];
    final position = playback.position;
    final at = PlayerRules.skipAt(skips, position);
    if (at != _leaving) _leaving = null;
    final skip = _leaving == null ? at : null;
    if (skip != null &&
        _settings.skipping == SkipMode.automatic &&
        playback.isPlaying &&
        _skipped.add(skip)) {
      _leaving = skip;
      state = AsyncData(
        view._with(clearSkip: true, notice: SegmentSkipped(skip.kind)),
      );
      unawaited(seekTo(skip.end));
      return;
    }
    if (skip != view.skip) {
      state = AsyncData(view._with(skip: skip, clearSkip: skip == null));
    }
  }

  /// Shows the end of the episode in its credits, while there is a next
  /// one; hides it when the viewer goes back.
  void _watchEnding(PlayerView view, PlaybackState playback) {
    final duration = playback.duration;
    if (!view.isSeries ||
        view.next == null ||
        view.creditsWatched ||
        view.trouble != null ||
        duration == null) {
      return;
    }
    final from = PlayerRules.endingAt(
      duration: duration,
      lead: _settings.ending.lead,
      credits: _segmentsFor(view, duration)?.credits,
    );
    if (from == null) return;
    final inCredits = playback.position >= from;
    if (inCredits && !view.ending) {
      state = AsyncData(
        view._with(ending: true, countdown: PlayerRules.countdown),
      );
      // Reaching the end of an episode counts as watching it.
      unawaited(_save());
      _countdown?.cancel();
      if (!view.automatic) return;
      _countdown = Timer.periodic(const Duration(seconds: 1), (_) {
        final current = state.value;
        if (current == null || !current.ending) {
          _countdown?.cancel();
          return;
        }
        final left = current.countdown - 1;
        if (left <= 0) {
          _countdown?.cancel();
          unawaited(playNext(automatic: true));
          return;
        }
        state = AsyncData(current._with(countdown: left));
      });
    } else if (!inCredits && view.ending) {
      _countdown?.cancel();
      state = AsyncData(view._with(ending: false));
    }
  }

  /// The video ended: the next episode, or the player leaves.
  Future<void> _onEnded(PlayerView view) async {
    _countdown?.cancel();
    if (view.isSeries && view.next != null && view.automatic) {
      await playNext(automatic: true);
      return;
    }
    await _save();
    if (!ref.mounted) return;
    final current = state.value ?? view;
    state = AsyncData(current._with(done: true));
  }

  Future<void> _chooseTracks(PlayerView view, PlaybackState playback) async {
    final choice = chooseTracks(
      audio: playback.audioTracks,
      subtitles: playback.subtitleTracks,
      language: view.plan.language,
      audioLanguage: _audioLanguage,
      subtitlesLanguage: _subtitlesLanguage,
      soundLanguage: _settings.audioLanguage,
      textLanguage: _settings.subtitlesLanguage,
      subtitlesMode: _settings.subtitles,
    );
    if (choice.audio case final audio?) await _player.selectAudio(audio);
    final kept = view.canFindOnline ? _onlineKept : null;
    if (kept != null) {
      final asked = ++_subtitlesAsked;
      await _showSubtitles(null, among: playback.subtitleTracks);
      if (await _showKept(view, kept, asked)) return;
      // Those of the video, unless others were chosen meanwhile.
      if (asked != _subtitlesAsked || !_plays(view)) return;
    }
    await _showSubtitles(choice.subtitles, among: _player.state.subtitleTracks);
  }

  /// Shows the subtitles [kept] from the last time, else the best in their
  /// language: those of another episode are not for this one.
  Future<bool> _showKept(
    PlayerView view,
    OnlineSubtitleChoice kept,
    int asked,
  ) async {
    // The stream was opened again: they are still there.
    if (state.value?.online.shown?.id == kept.id) return true;
    final groups = await _findIn(kept.language, view);
    if (groups == null || asked != _subtitlesAsked || !_plays(view)) {
      return false;
    }
    final files = _inTurn(groups);
    if (files.isEmpty) return false;
    final same = files.where((file) => file.id == kept.id).firstOrNull;
    return await _showOnline(view, [?same, ...files], asked, tell: false);
  }

  /// The files of [groups], in the order to try them.
  static List<OnlineSubtitle> _inTurn(List<SubtitleGroup> groups) => [
    for (final group in groups) ...group,
  ];

  /// Whether the item of [view] is still the one played.
  bool _plays(PlayerView view) =>
      ref.mounted && state.value?.index == view.index;

  void _setOnline(
    OnlineSubtitles Function(OnlineSubtitles online) change, {
    PlayerNotice? notice,
  }) {
    final view = state.value;
    if (view == null) return;
    state = AsyncData(view._with(online: change(view.online), notice: notice));
  }

  /// What is found online in [language] for the item of [view], the best
  /// first; null when the service cannot answer, which it logs.
  Future<List<SubtitleGroup>?> _findIn(String language, PlayerView view) =>
      _searches[language] ??= _search(language, view);

  Future<List<SubtitleGroup>?> _search(String language, PlayerView view) async {
    final id = view.plan.metadataId;
    if (id == null) return const [];
    final FoundSubtitles found;
    try {
      found = await _onlineSubtitles.find(
        view.plan.kind,
        id,
        language: language,
        season: view.item.season,
        episode: view.item.episode,
      );
    } on MetadataFailure {
      if (_plays(view)) unawaited(_searches.remove(language));
      return null;
    }
    if (!_plays(view)) return null;
    final playback = _player.state;
    final groups = rankSubtitles(
      found.files,
      duration: playback.duration ?? _duration,
      frameRate: playback.video?.frameRate,
    );
    _setOnline(
      (online) => online.copyWith(
        found: {...online.found, language: groups},
        languages: {...online.languages, ...found.languages},
        asking: online.asking == language ? null : online.asking,
        fetching: online.fetching,
      ),
    );
    return groups;
  }

  /// Fetches [files] in turn, and shows the first that can be read; false
  /// when none can, or when another choice was [asked] meanwhile. What was
  /// shown until then stays when it fails.
  Future<bool> _showOnline(
    PlayerView view,
    List<OnlineSubtitle> files,
    int asked, {
    required bool tell,
  }) async {
    _setOnline((online) => online.copyWith(fetching: files.first));
    for (final file in files.take(PlayerRules.onlineTries)) {
      final List<SubtitleCue> cues;
      try {
        cues = await _onlineSubtitles.read(file);
      } on MetadataFailure catch (failure) {
        if (asked != _subtitlesAsked || !_plays(view)) return false;
        // Another file may do; another request would not.
        if (failure is MetadataUnreadable || failure is MetadataNotFound) {
          continue;
        }
        break;
      }
      if (asked != _subtitlesAsked || !_plays(view)) return false;
      final timeline = SubtitleTimeline.of(cues);
      _setOnline(
        (online) => online.showing(file, timeline),
        notice: tell ? OnlineSubtitlesShown(file.language) : null,
      );
      unawaited(_keepOnline((language: file.language, id: file.id)));
      await _showSubtitles(null, among: _player.state.subtitleTracks);
      return true;
    }
    _setOnline(
      (online) => online.copyWith(),
      notice: tell ? const OnlineSubtitlesFailed(none: false) : null,
    );
    return false;
  }

  /// Keeps [subtitles] for the movie, or the series; null for none.
  Future<void> _keepOnline(OnlineSubtitleChoice? subtitles) async {
    if (subtitles == _onlineKept) return;
    _onlineKept = subtitles;
    final plan = state.value?.plan;
    if (plan == null) return;
    await _choices?.chooseOnlineSubtitles(
      plan.source,
      plan.kind,
      plan.work,
      subtitles,
      at: _clock.now(),
    );
  }

  /// Shows the subtitles [id] of [among], none when null, unless they
  /// already show.
  Future<void> _showSubtitles(
    String? id, {
    required List<MediaTrack> among,
  }) async {
    final shown = among.where((track) => track.isSelected).firstOrNull;
    if (id != shown?.id) await _player.selectSubtitles(id);
  }

  /// Finds out where [failure] comes from: the connection, the server, the
  /// subscription, or the video itself.
  Future<void> _onFailure(PlayerView view, PlaybackFailure failure) async {
    final kept = _progressNow();
    _started = false;
    if (kept != null) unawaited(kept());
    final source = _source;
    _diagnosing = true;
    LiveTrouble? cause;
    try {
      if (source != null) {
        cause = await diagnose(
          failure: failure,
          network: ref.read(networkStatusProvider),
          account: () => ref.once(liveAccountProvider(source).future),
          clock: _clock,
          lastVersion: true,
        );
      }
    } finally {
      _diagnosing = false;
    }
    if (!ref.mounted) return;
    final current = state.value;
    // Another item meanwhile: the failure is old.
    if (current == null ||
        current.trouble != null ||
        current.index != view.index) {
      return;
    }
    _countdown?.cancel();
    final retried = _retried;
    _retried = null;
    state = AsyncData(
      current._with(
        ending: false,
        trouble: PlayerTrouble(
          cause: cause,
          failure: failure,
          at: _clock.now(),
          position: _position ?? Duration.zero,
        ),
        notice:
            _retriedByViewer &&
                cause != null &&
                retried.runtimeType == cause.runtimeType
            ? SourceNotice(TroubleRemains(cause))
            : null,
      ),
    );
  }
}

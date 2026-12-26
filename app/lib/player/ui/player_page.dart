import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/device/computer.dart';
import 'package:screen_one/device/device_text.dart';
import 'package:screen_one/device/state/full_screen.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/live_programs.dart';
import 'package:screen_one/live/state/live_trouble.dart';
import 'package:screen_one/live/ui/live_text.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/pictures/data/network_picture.dart';
import 'package:screen_one/player/state/online_subtitles.dart';
import 'package:screen_one/player/state/playback_plan.dart';
import 'package:screen_one/player/state/player_rules.dart';
import 'package:screen_one/player/state/player_session.dart';
import 'package:screen_one/player/state/sound_volume.dart';
import 'package:screen_one/player/state/subtitle_rows.dart';
import 'package:screen_one/player/ui/player_text.dart';
import 'package:screen_one/player/ui/video_mouse.dart';
import 'package:screen_one/settings/state/playback_settings.dart';
import 'package:screen_one/settings/ui/subtitle_size.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';
import 'package:screen_one_player/screen_one_player.dart';

/// The keys that press what is selected.
final Set<LogicalKeyboardKey> _okKeys = {
  LogicalKeyboardKey.enter,
  LogicalKeyboardKey.numpadEnter,
  LogicalKeyboardKey.select,
  LogicalKeyboardKey.gameButtonA,
};

/// The keys that go back; the Back button of the remote pops the route,
/// which the page catches.
final Set<LogicalKeyboardKey> _backKeys = {
  LogicalKeyboardKey.escape,
  LogicalKeyboardKey.backspace,
};

/// Where the remote is, over the video, while the controls show.
enum _Zone { skip, bar, buttons }

/// The panel open over the video.
enum _Panel { none, tracks, options, episodes, sync }

/// The round buttons under the bar, in their order.
enum _Button {
  playPause,
  back,
  forward,
  volume,
  episodes,
  tracks,
  next,
  options,
  fullScreen,
}

/// The buttons at the left of the row.
const Set<_Button> _left = {
  _Button.playPause,
  _Button.back,
  _Button.forward,
  _Button.volume,
};

/// The rows of the panel « Options de lecture ».
enum _Option { format, speed, technical }

/// A button of a trouble screen, and what it does.
typedef _TroubleAction = ({String label, VoidCallback onPressed});

/// A movie or an episode on the whole screen (`Lecteur.dc.html`), from the
/// [PlaybackPlan] of [playerQueueProvider].
///
/// The controls hide after a while: any arrow shows them again, OK pauses.
/// On the bar, ← and → move through the video, further at each press; ↓
/// goes to the buttons. While an intro plays, OK skips it, or ↑ from the
/// bar once the controls show. Back closes a panel, then hides the
/// controls, then leaves the player.
class PlayerPage extends ConsumerStatefulWidget {
  /// The player.
  const new({super.key});

  @override
  ConsumerState<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends ConsumerState<PlayerPage> {
  var _controls = true;
  Timer? _hideControls;
  _Zone _zone = _Zone.bar;
  var _button = 0;
  _Panel _panel = _Panel.none;

  /// In the panel « Audio et sous-titres »: the column, and the row of each.
  var _trackColumn = 0;
  (int, int) _trackRows = (0, 0);

  /// The other languages of the subtitles found online show.
  var _othersOpen = false;

  _Option _option = _Option.format;
  var _technical = false;
  var _episode = 0;

  /// The synchronisation of the subtitles: what has the remote (0 the bar,
  /// 1 « Réécouter », 2 « Remettre à zéro »), the delay before it opened,
  /// and the delay now, in tenths of a second.
  var _syncFocus = 0;
  Duration _syncBefore = Duration.zero;
  var _syncTenths = 0;
  final _syncSteps = SyncSteps();

  /// Moving through the video: where the remote aims, and the last jump.
  final _seekSteps = SeekSteps();
  Duration? _aim;
  String? _jump;
  Timer? _seek;
  Timer? _bubble;

  /// The button of the end of the episode selected: 0 « Lire maintenant ».
  var _endButton = 0;

  var _troubleButton = 0;
  var _details = false;

  var _message = '';
  var _messageShown = false;
  Timer? _hideMessage;
  late final AppLifecycleListener _lifecycle;

  PlayerSession get _session => ref.read(playerSessionProvider.notifier);

  MediaPlayer get _player => ref.read(mediaPlayerProvider);

  PlayerView? get _view => ref.read(playerSessionProvider).value;

  @override
  void initState() {
    super.initState();
    ref.listenManual(playerSessionProvider, (previous, next) {
      // Nothing to play: back where the player was opened from.
      if (next case AsyncData(value: null) || AsyncError()) {
        _leaveSoon();
        return;
      }
      final view = next.value;
      if (view == null) return;
      final before = previous?.value;
      if (view.done && !(before?.done ?? false)) {
        _leaveSoon();
        return;
      }
      if (!identical(view.trouble, before?.trouble)) {
        // A new trouble: its first button, its details closed.
        _troubleButton = 0;
        _details = false;
        if (view.trouble != null) _panel = _Panel.none;
      }
      if (view.ending && !(before?.ending ?? false)) {
        _endButton = 0;
        _panel = _Panel.none;
        _controls = false;
      }
      if (view.index != before?.index) {
        _episode = view.index;
        _aim = null;
        _jump = null;
        _seekSteps.reset();
      }
      if (before != null && !identical(view.online, before.online)) {
        _keepSubtitleRow(before, view);
      }
      final notice = view.notice;
      if (notice != null && !identical(notice, before?.notice)) {
        final message = AppLocalizations.of(context).playerNoticeOf(notice);
        if (message != null) _say(message);
      }
    });
    // The video stops while the app is out of sight: many subscriptions
    // allow a single connection. On a computer, a window covered or put
    // away goes on playing.
    _lifecycle = AppLifecycleListener(
      onHide: () =>
          unawaited(onComputer ? _session.keepProgress() : _session.suspend()),
      onShow: onComputer ? null : () => unawaited(_session.resume()),
    );
    _waitToHide();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _hideControls?.cancel();
    _hideMessage?.cancel();
    _seek?.cancel();
    _bubble?.cancel();
    super.dispose();
  }

  /// Back where the player was opened from.
  void _leave() {
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(MenuPage.home.path);
    }
  }

  void _leaveSoon() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) _leave();
  });

  void _say(String message) {
    setState(() {
      _message = message;
      _messageShown = true;
    });
    _hideMessage?.cancel();
    _hideMessage = Timer(ScreenOneMotion.notification, () {
      if (mounted) setState(() => _messageShown = false);
    });
  }

  /// The controls hide after a while, while the video plays and no panel
  /// is open.
  void _waitToHide() {
    _hideControls?.cancel();
    _hideControls = Timer(PlayerRules.controlsShown, () {
      if (!mounted || _panel != _Panel.none) return;
      if (!_player.state.playWhenReady) return;
      setState(() {
        _controls = false;
        _zone = _Zone.bar;
      });
    });
  }

  void _showControls({_Zone? zone}) {
    setState(() {
      _controls = true;
      if (zone != null) _zone = zone;
    });
    _waitToHide();
  }

  /// The mouse moved: the controls show, and wait again to go.
  void _moved() => _controls ? _waitToHide() : _showControls();

  /// A click on the video: pauses or resumes it, or closes what is open.
  void _clicked() {
    final view = _view;
    if (view == null || view.trouble != null) return;
    if (_panel != _Panel.none) return _back();
    if (!view.ending) _togglePlay(showControls: true);
  }

  void _sayVolume() => _say(volumeSaid(context, ref));

  void _hide() {
    _hideControls?.cancel();
    setState(() {
      _controls = false;
      _zone = _Zone.bar;
    });
  }

  /// The buttons under the bar, for [view].
  List<_Button> _buttonsOf(PlayerView view) => [
    _Button.playPause,
    _Button.back,
    _Button.forward,
    if (onComputer) _Button.volume,
    if (view.isSeries) _Button.episodes,
    _Button.tracks,
    if (view.isSeries && view.next != null) _Button.next,
    _Button.options,
    if (onComputer) _Button.fullScreen,
  ];

  /// Back, Escape: closes the panel, hides the controls, then leaves.
  void _back() {
    final view = _view;
    if (view == null) {
      _leave();
      return;
    }
    if (view.trouble != null) {
      if (_details) {
        setState(() => _details = false);
      } else {
        _leave();
      }
      return;
    }
    switch (_panel) {
      case _Panel.sync:
        _cancelSync();
        return;
      case _Panel.tracks || _Panel.options || _Panel.episodes:
        _closePanel();
        return;
      case _Panel.none:
    }
    if (view.ending) {
      _session.watchCredits();
      return;
    }
    final paused = !_player.state.playWhenReady;
    if (!_controls || paused) {
      _leave();
      return;
    }
    if (_zone == _Zone.buttons) {
      setState(() => _zone = _Zone.bar);
    }
    _hide();
  }

  void _closePanel() {
    setState(() => _panel = _Panel.none);
    _showControls();
  }

  void _togglePlay({bool showControls = false}) {
    final pausing = _player.state.playWhenReady;
    unawaited(_session.togglePlay());
    if (pausing || showControls) {
      _showControls();
    }
  }

  /// A press of the remote on the bar, [direction] 1 forward, −1 back.
  void _seekStep(int direction) {
    final step = _seekSteps.press(direction, ref.read(clockProvider).now());
    _seekBy(
      step * direction,
      AppLocalizations.of(context).jumpOf(step, direction),
    );
  }

  /// Aims [delta] further than the place aimed at, or the place played,
  /// and goes there once the presses stop; the bubble says [jump].
  void _seekBy(Duration delta, String jump) {
    final playback = _player.state;
    final duration = playback.duration;
    var to = (_aim ?? playback.position) + delta;
    if (to < Duration.zero) to = Duration.zero;
    if (duration != null && duration > Duration.zero && to >= duration) {
      to = duration - const Duration(seconds: 1);
    }
    _aimAt(to, jump: jump, wait: PlayerRules.seekWait);
  }

  /// Goes to [to] after [wait]: the presses of a remote add up.
  void _aimAt(Duration to, {required Duration wait, String? jump}) {
    setState(() {
      _aim = to;
      _jump = jump;
    });
    _seek?.cancel();
    _seek = Timer(wait, () => unawaited(_session.seekTo(to)));
    _bubble?.cancel();
    _bubble = Timer(PlayerRules.bubbleShown, () {
      if (!mounted) return;
      setState(() {
        _aim = null;
        _jump = null;
      });
    });
    _showControls();
  }

  /// A click on the bar, at [share] of the video.
  void _seekToShare(double share) {
    final duration = _player.state.duration;
    if (duration == null || duration <= Duration.zero) return;
    final last = duration - const Duration(seconds: 1);
    final to = duration * share;
    _aimAt(to > last ? last : to, wait: Duration.zero);
  }

  void _press(PlayerView view, _Button button) {
    final text = AppLocalizations.of(context);
    switch (button) {
      case _Button.playPause:
        _togglePlay(showControls: true);
      case _Button.back:
        _seekBy(
          -PlayerRules.buttonStep,
          text.jumpOf(PlayerRules.buttonStep, -1),
        );
      case _Button.forward:
        _seekBy(PlayerRules.buttonStep, text.jumpOf(PlayerRules.buttonStep, 1));
      case _Button.volume:
        ref.read(soundVolumeProvider.notifier).toggleMute();
      case _Button.fullScreen:
        unawaited(ref.read(fullScreenProvider.notifier).toggle());
      case _Button.episodes:
        setState(() {
          _episode = view.index;
          _panel = _Panel.episodes;
        });
      case _Button.tracks:
        _openTracks();
      case _Button.next:
        unawaited(_session.playNext());
        _showControls(zone: _Zone.bar);
      case _Button.options:
        setState(() {
          _option = _Option.format;
          _panel = _Panel.options;
        });
    }
  }

  /// Skips the intro, or the recap; a move aimed at before is dropped.
  void _skip() {
    _seek?.cancel();
    _bubble?.cancel();
    setState(() {
      _aim = null;
      _jump = null;
      if (_zone == _Zone.skip) _zone = _Zone.bar;
    });
    _seekSteps.reset();
    unawaited(_session.skip());
  }

  /// Where the remote is, for [view]: on the bar once there is nothing left
  /// to skip.
  _Zone _zoneOf(PlayerView view) =>
      _zone == _Zone.skip && view.skip == null ? _Zone.bar : _zone;

  /// The sounds the panel shows: those the device plays.
  List<MediaTrack> get _audio => [
    for (final track in _player.state.audioTracks)
      if (track.isSupported) track,
  ];

  /// The subtitles the panel shows, after « Désactivés ».
  List<MediaTrack> get _subtitles =>
      textSubtitles(_player.state.subtitleTracks);

  /// The rows of the column « Sous-titres », for [view].
  List<SubtitleRow> _subtitleRowsOf(PlayerView? view) => subtitleRows(
    _subtitles,
    view?.online ?? const OnlineSubtitles(),
    othersOpen: _othersOpen,
  );

  /// The remote stays on its row while others come or go around it; from a
  /// language, it goes to the subtitles found in it.
  void _keepSubtitleRow(PlayerView before, PlayerView view) {
    final rows = _subtitleRowsOf(before);
    if (_panel != _Panel.tracks || _trackRows.$2 >= rows.length) return;
    final on = rows[_trackRows.$2];
    final now = _subtitleRowsOf(view);
    var row = now.indexOf(on);
    if (row < 0 && on is OnlineLanguageRow) {
      row = now.indexWhere(
        (it) => it is OnlineSubtitlesRow && it.language == on.language,
      );
    }
    setState(() {
      _trackRows = (
        _trackRows.$1,
        row < 0 ? _trackRows.$2.clamp(0, now.length - 1) : row,
      );
    });
  }

  void _openTracks() {
    final audio = _audio.indexWhere((track) => track.isSelected);
    final online = _view?.online.shown;
    setState(() {
      _trackColumn = 0;
      _othersOpen = false;
      _trackRows = (
        max(0, audio),
        max(
          0,
          _subtitleRowsOf(_view).indexWhere(
            (row) => switch (row) {
              VideoSubtitlesRow(:final track) =>
                online == null && track.isSelected,
              OnlineSubtitlesRow(:final files) => files.contains(online),
              _ => false,
            },
          ),
        ),
      );
      _panel = _Panel.tracks;
    });
    unawaited(_session.findOnline());
  }

  /// What [key] does in the panel « Audio et sous-titres ».
  VoidCallback? _inTracks(LogicalKeyboardKey key) {
    final audio = _audio;
    final subtitles = _subtitleRowsOf(_view);
    final rows = (audio.length, subtitles.length);
    void move(int step) => setState(() {
      _trackRows = _trackColumn == 0
          ? (
              (_trackRows.$1 + step).clamp(0, max(0, rows.$1 - 1)),
              _trackRows.$2,
            )
          : (_trackRows.$1, (_trackRows.$2 + step).clamp(0, rows.$2 - 1));
    });
    return switch (key) {
      LogicalKeyboardKey.arrowUp => () => move(-1),
      LogicalKeyboardKey.arrowDown => () => move(1),
      LogicalKeyboardKey.arrowLeft => () {
        if (_trackColumn == 0) {
          _closePanel();
        } else {
          setState(() => _trackColumn = 0);
        }
      },
      LogicalKeyboardKey.arrowRight => () => setState(() => _trackColumn = 1),
      _ when _okKeys.contains(key) => () => _pressTrack(audio, subtitles),
      _ => null,
    };
  }

  /// The mouse is on the row [row] of the column [column].
  void _pointTrack(int column, int row) {
    final rows = column == 0 ? (row, _trackRows.$2) : (_trackRows.$1, row);
    if (column == _trackColumn && rows == _trackRows) return;
    setState(() {
      _trackColumn = column;
      _trackRows = rows;
    });
  }

  void _pressTrack(List<MediaTrack> audio, List<SubtitleRow> subtitles) {
    final text = AppLocalizations.of(context);
    if (_trackColumn == 0) {
      if (audio.isEmpty) return;
      final index = min(_trackRows.$1, audio.length - 1);
      final track = audio[index];
      unawaited(_session.chooseAudio(track));
      _say(text.playerAudioChosen(text.trackLabelOf(track, number: index + 1)));
      return;
    }
    switch (subtitles[min(_trackRows.$2, subtitles.length - 1)]) {
      case NoSubtitlesRow():
        unawaited(_session.chooseSubtitles(null));
        _say(text.playerSubtitlesOff);
      case VideoSubtitlesRow(:final track, :final number):
        unawaited(_session.chooseSubtitles(track));
        _say(
          text.playerSubtitlesChosen(
            text.subtitlesNamed(track, number: number),
          ),
        );
      case OnlineSubtitlesRow(:final files):
        unawaited(_session.chooseOnline(files));
      case OtherLanguagesRow():
        setState(() => _othersOpen = !_othersOpen);
      case OnlineLanguageRow(:final language):
        unawaited(_session.chooseOnlineLanguage(language));
      case SyncSubtitlesRow():
        _openSync();
    }
  }

  void _openSync() {
    final delay = _view?.delay ?? Duration.zero;
    setState(() {
      _syncBefore = delay;
      _syncTenths = delay.inMilliseconds ~/ 100;
      _syncFocus = 0;
      _panel = _Panel.sync;
    });
    // The video goes on, to hear the voice.
    unawaited(_session.play());
  }

  void _syncStep(int direction) {
    final tenths = _syncSteps.press(
      _syncTenths,
      direction,
      ref.read(clockProvider).now(),
    );
    setState(() => _syncTenths = tenths);
    unawaited(_session.tryDelay(Duration(milliseconds: tenths * 100)));
  }

  /// Enter: the delay is kept for the movie, or the series.
  void _keepSync() {
    final view = _view;
    if (view == null) return;
    unawaited(_session.keepDelay());
    setState(() {
      _panel = _Panel.none;
      _zone = _Zone.bar;
    });
    _showControls();
    _say(
      AppLocalizations.of(
        context,
      ).syncKeptOf(Duration(milliseconds: _syncTenths * 100), view.plan.kind),
    );
  }

  /// Back: the delay before, and the panel « Audio et sous-titres » again,
  /// on « Synchroniser ».
  void _cancelSync() {
    unawaited(_session.tryDelay(_syncBefore));
    setState(() {
      _syncTenths = _syncBefore.inMilliseconds ~/ 100;
      _panel = _Panel.tracks;
      _trackColumn = 1;
      _trackRows = (
        _trackRows.$1,
        max(0, _subtitleRowsOf(_view).indexOf(const SyncSubtitlesRow())),
      );
    });
  }

  /// What [key] does on the bar of the subtitles.
  VoidCallback? _inSync(LogicalKeyboardKey key) {
    final ok = _okKeys.contains(key);
    if (_syncFocus == 0) {
      return switch (key) {
        LogicalKeyboardKey.arrowLeft => () => _syncStep(-1),
        LogicalKeyboardKey.arrowRight => () => _syncStep(1),
        LogicalKeyboardKey.arrowDown => () => setState(() => _syncFocus = 1),
        _ when ok => _keepSync,
        _ => null,
      };
    }
    return switch (key) {
      LogicalKeyboardKey.arrowUp => () => setState(() => _syncFocus = 0),
      LogicalKeyboardKey.arrowLeft => () => setState(() => _syncFocus = 1),
      LogicalKeyboardKey.arrowRight => () => setState(() => _syncFocus = 2),
      _ when ok => () => _pressSync(_syncFocus),
      _ => null,
    };
  }

  void _pressSync(int button) {
    if (button == 1) {
      final position = _player.state.position - PlayerRules.replay;
      unawaited(_session.seekTo(position));
      return;
    }
    setState(() => _syncTenths = 0);
    unawaited(_session.tryDelay(Duration.zero));
  }

  /// What [key] does in the panel « Options de lecture ».
  VoidCallback? _inOptions(LogicalKeyboardKey key) {
    const options = _Option.values;
    void move(int step) => setState(
      () => _option =
          options[(_option.index + step).clamp(0, options.length - 1)],
    );
    return switch (key) {
      LogicalKeyboardKey.arrowUp => () => move(-1),
      LogicalKeyboardKey.arrowDown => () => move(1),
      _ when _okKeys.contains(key) => () => _pressOption(_option),
      LogicalKeyboardKey.arrowLeft => _closePanel,
      _ => null,
    };
  }

  void _pressOption(_Option option) {
    setState(() => _option = option);
    switch (option) {
      case _Option.format:
        unawaited(_session.nextFit());
      case _Option.speed:
        unawaited(_session.nextSpeed());
      case _Option.technical:
        setState(() => _technical = !_technical);
    }
  }

  /// The items of the season of the item played, by their place in the
  /// plan.
  List<int> _seasonOf(PlayerView view) {
    final season = view.item.season;
    return [
      for (final (index, item) in view.plan.items.indexed)
        if (item.season == season) index,
    ];
  }

  /// What [key] does in the drawer of the episodes.
  VoidCallback? _inEpisodes(PlayerView view, LogicalKeyboardKey key) {
    final season = _seasonOf(view);
    final at = max(0, season.indexOf(_episode));
    void move(int step) => setState(
      () => _episode = season[(at + step).clamp(0, season.length - 1)],
    );
    return switch (key) {
      LogicalKeyboardKey.arrowLeft => () => move(-1),
      LogicalKeyboardKey.arrowRight => () => move(1),
      LogicalKeyboardKey.arrowUp => _closePanel,
      _ when _okKeys.contains(key) => () => _pressEpisode(view, _episode),
      _ => null,
    };
  }

  void _pressEpisode(PlayerView view, int index) {
    setState(() {
      _episode = index;
      _panel = _Panel.none;
    });
    if (index != view.index) unawaited(_session.playItem(index));
    _showControls(zone: _Zone.bar);
  }

  /// What [key] does at the end of an episode.
  VoidCallback? _inEnding(LogicalKeyboardKey key) => switch (key) {
    LogicalKeyboardKey.arrowUp => () => setState(() => _endButton = 0),
    LogicalKeyboardKey.arrowDown => () => setState(() => _endButton = 1),
    _ when _okKeys.contains(key) => () => _pressEnding(_endButton),
    _ => null,
  };

  void _pressEnding(int button) {
    setState(() => _endButton = button);
    if (button == 0) {
      unawaited(_session.playNext());
    } else {
      _session.watchCredits();
    }
  }

  /// The buttons of the screen of [trouble]: « Détails » last.
  List<_TroubleAction> _troubleActions(
    AppLocalizations text,
    PlayerTrouble trouble,
  ) {
    void retry() => unawaited(_session.retry());
    final back = (label: text.playerTroubleBack, onPressed: _leave);
    final details = (
      label: text.troubleDetails,
      onPressed: () => setState(() => _details = true),
    );
    return switch (trouble.cause) {
      null || ChannelTrouble() => [
        (label: text.troubleRetry, onPressed: retry),
        back,
        details,
      ],
      ConnectionTrouble() => [
        (label: text.troubleRetryNow, onPressed: retry),
        (
          label: text.troubleNetworkSettings,
          onPressed: () =>
              unawaited(ref.read(networkStatusProvider).openSettings()),
        ),
        back,
        details,
      ],
      ServerTrouble() => [
        (label: text.troubleRetry, onPressed: retry),
        back,
        details,
      ],
      AccountTrouble() => [
        (label: text.troubleCheckAgain, onPressed: retry),
        (
          label: text.troubleChangeSubscription,
          onPressed: () => context.go(MenuPage.settings.path),
        ),
        details,
      ],
      ScreensTrouble(:final cut) => [
        (
          label: cut ? text.troubleResumeHere : text.troubleRetry,
          onPressed: retry,
        ),
        back,
        details,
      ],
    };
  }

  /// What [key] does on the screen of [trouble].
  VoidCallback? _inTrouble(PlayerTrouble trouble, LogicalKeyboardKey key) {
    if (_details) {
      return key == LogicalKeyboardKey.arrowLeft ||
              key == LogicalKeyboardKey.arrowRight ||
              _okKeys.contains(key)
          ? () => setState(() => _details = false)
          : null;
    }
    final actions = _troubleActions(AppLocalizations.of(context), trouble);
    final selected = min(_troubleButton, actions.length - 1);
    return switch (key) {
      LogicalKeyboardKey.arrowLeft => () => setState(
        () => _troubleButton = max(0, selected - 1),
      ),
      LogicalKeyboardKey.arrowRight => () => setState(
        () => _troubleButton = min(actions.length - 1, selected + 1),
      ),
      _ when _okKeys.contains(key) => actions[selected].onPressed,
      _ => null,
    };
  }

  /// What [key] does on the video, the controls shown or not.
  VoidCallback? _onVideo(PlayerView view, LogicalKeyboardKey key) {
    if (onComputer && key == LogicalKeyboardKey.space) {
      return () => _togglePlay(showControls: true);
    }
    final ok = _okKeys.contains(key);
    final skips = view.skip != null;
    if (!_controls) {
      if (ok) return skips ? _skip : _togglePlay;
      return () => _showControls(zone: _Zone.bar);
    }
    final zone = _zoneOf(view);
    if (zone == _Zone.skip) {
      return switch (key) {
        LogicalKeyboardKey.arrowDown => () => _showControls(zone: _Zone.bar),
        _ when ok => _skip,
        _ => _showControls,
      };
    }
    if (zone == _Zone.bar) {
      return switch (key) {
        LogicalKeyboardKey.arrowUp when skips => () => _showControls(
          zone: _Zone.skip,
        ),
        LogicalKeyboardKey.arrowLeft => () => _seekStep(-1),
        LogicalKeyboardKey.arrowRight => () => _seekStep(1),
        LogicalKeyboardKey.arrowDown => () => _showControls(
          zone: _Zone.buttons,
        ),
        _ when ok => () => _togglePlay(showControls: true),
        _ => _showControls,
      };
    }
    final buttons = _buttonsOf(view);
    final selected = min(_button, buttons.length - 1);
    return switch (key) {
      LogicalKeyboardKey.arrowLeft => () {
        setState(() => _button = max(0, selected - 1));
        _showControls();
      },
      LogicalKeyboardKey.arrowRight => () {
        setState(() => _button = min(buttons.length - 1, selected + 1));
        _showControls();
      },
      LogicalKeyboardKey.arrowUp => () => _showControls(zone: _Zone.bar),
      _ when ok => () {
        _showControls();
        _press(view, buttons[selected]);
      },
      _ => _showControls,
    };
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (_panel == _Panel.none) {
      if (videoKey(ref, key, onVolume: _sayVolume) case final action?) {
        if (event is KeyDownEvent) action();
        return KeyEventResult.handled;
      }
    }
    if (_backKeys.contains(key)) {
      if (event is KeyDownEvent) _back();
      return KeyEventResult.handled;
    }
    final view = _view;
    if (view == null) return KeyEventResult.ignored;
    final trouble = view.trouble;
    final action = switch (_panel) {
      _ when trouble != null => _inTrouble(trouble, key),
      _Panel.sync => _inSync(key),
      _Panel.tracks => _inTracks(key),
      _Panel.options => _inOptions(key),
      _Panel.episodes => _inEpisodes(view, key),
      _Panel.none when view.ending => _inEnding(key),
      _Panel.none => _onVideo(view, key),
    };
    if (action == null) return KeyEventResult.ignored;
    // A key held down goes on moving through the video, the lists and the
    // delay of the subtitles; it presses nothing.
    final held = event is KeyRepeatEvent;
    final moves =
        key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowDown;
    final goesOn =
        trouble == null &&
        moves &&
        (_panel != _Panel.none || (_controls && _zone == _Zone.bar));
    if (!held || goesOn) action();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(playerSessionProvider).value;
    final player = ref.watch(mediaPlayerProvider);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: VideoMouse(
          arrowShown:
              _controls ||
              _panel != _Panel.none ||
              view?.trouble != null ||
              (view?.ending ?? false),
          onMove: _moved,
          onClick: _clicked,
          onTouch: _showControls,
          onVolume: _sayVolume,
          child: WithBackButton(
            onBack: _controls || view?.trouble != null ? _leave : null,
            overVideo: true,
            child: Stack(
              fit: StackFit.expand,
              children: [
                player.view(),
                if (view == null)
                  Center(
                    child: LoadingRing(
                      label: AppLocalizations.of(context).liveConnecting,
                    ),
                  )
                else if (view.trouble case final trouble?)
                  _troubleOf(view, trouble)
                else
                  _screen(view),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The picture of [url], decoded at the size it is shown.
  ImageProvider? _picture(Uri? url) => switch (url) {
    null => null,
    final url => NetworkPicture(
      url,
      cache: ref.watch(pictureCacheProvider.future),
    ),
  };

  Widget _screen(PlayerView view) {
    final text = AppLocalizations.of(context);
    final item = view.item;
    final controls =
        _controls &&
        !view.ending &&
        _panel != _Panel.episodes &&
        _panel != _Panel.sync;
    final next = view.next;
    final line = text.episodeLineOf(item);
    return Stack(
      fit: StackFit.expand,
      children: [
        _Shade(controls: controls, ending: view.ending),
        EndingShade(shown: view.ending),
        const _Loading(),
        _SubtitlesView(
          shown: !view.ending,
          bottom: _panel == _Panel.sync
              ? PlayerLayout.subtitlesAboveSync
              : controls
              ? PlayerLayout.subtitlesAboveControls
              : PlayerLayout.subtitlesBottom,
        ),
        if (_technical && !view.ending)
          Positioned(
            left: PlayerLayout.margin,
            top: PlayerLayout.techTop,
            child: _TechView(title: text.liveTechTitle),
          ),
        IgnorePointer(
          ignoring: !controls,
          child: AnimatedOpacity(
            opacity: controls ? 1 : 0,
            duration: ScreenOneMotion.fade,
            curve: ScreenOneMotion.ease,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  left: PlayerLayout.margin,
                  top: PlayerLayout.titleTop,
                  child: PlayerTitle(
                    title: item.title,
                    logo: _picture(view.plan.logo),
                    line: line,
                  ),
                ),
                const Positioned(
                  right: PlayerLayout.margin,
                  top: PlayerLayout.clockTop,
                  child: _ClockView(),
                ),
                Positioned(
                  left: PlayerLayout.margin,
                  right: PlayerLayout.margin,
                  top: PlayerLayout.barTop,
                  child: _BarView(
                    selected: controls && _zoneOf(view) == _Zone.bar,
                    aim: _aim,
                    jump: _jump,
                    onSeek: _seekToShare,
                  ),
                ),
                ..._buttonRows(view),
              ],
            ),
          ),
        ),
        Positioned(
          right: PlayerLayout.margin,
          top: PlayerLayout.skipTop,
          child: _skipOf(view, controls: controls),
        ),
        if (view.ending && next != null) ...[
          Positioned(
            left: PlayerLayout.margin,
            top: EndCredits.top,
            child: EndCredits(
              label: text.playerEndCredits,
              line: line ?? item.title,
            ),
          ),
          Positioned(
            left: NextEpisodeCard.left,
            top: NextEpisodeCard.top,
            child: _endingOf(view, next),
          ),
        ],
        SlidingPanel(
          panelWidth: PlayerLayout.trackPanelWidth,
          onDismiss: _closePanel,
          child: _panel == _Panel.tracks ? _tracksPanel(view) : null,
        ),
        SlidingPanel(
          onDismiss: _closePanel,
          child: _panel == _Panel.options ? _optionsPanel(view) : null,
        ),
        RisingPanel(child: _panel == _Panel.episodes ? _drawerOf(view) : null),
        RisingPanel(
          height: SubtitleSync.height,
          child: _panel == _Panel.sync ? _syncOf() : null,
        ),
        Positioned(
          left: 0,
          right: 0,
          top: PlayerLayout.toastTop,
          child: Center(
            child: NotificationToast(
              _message,
              visible: _messageShown,
              overVideo: true,
            ),
          ),
        ),
      ],
    );
  }

  /// « Passer l'intro », while it plays: OK presses it while the controls
  /// are hidden.
  Widget _skipOf(PlayerView view, {required bool controls}) {
    final skip = view.ending || _panel != _Panel.none ? null : view.skip;
    return AnimatedSwitcher(
      duration: ScreenOneMotion.fade,
      switchInCurve: ScreenOneMotion.ease,
      switchOutCurve: ScreenOneMotion.ease,
      child: skip == null
          ? const SizedBox.shrink()
          : Pointed(
              key: ValueKey(skip.kind),
              onPoint: () {
                if (_zone != _Zone.skip) setState(() => _zone = _Zone.skip);
              },
              child: GlassButton(
                label: AppLocalizations.of(context).skipOf(skip.kind),
                icon: ScreenOneIcons.next,
                overVideo: true,
                selected: !controls || _zoneOf(view) == _Zone.skip,
                onPressed: _skip,
              ),
            ),
    );
  }

  /// The round buttons under the bar, left and right.
  List<Widget> _buttonRows(PlayerView view) {
    final text = AppLocalizations.of(context);
    final buttons = _buttonsOf(view);
    final selected = min(_button, buttons.length - 1);
    final playing = ref.watch(
      playerPlaybackProvider.select((it) => it.value?.playWhenReady ?? true),
    );
    Widget button(int index, _Button button) {
      final (icon, label) = switch (button) {
        _Button.playPause when playing => (
          ScreenOneIcons.pause,
          text.playerPause,
        ),
        _Button.playPause => (ScreenOneIcons.play, text.playerPlay),
        _Button.back => (ScreenOneIcons.back10, text.playerBack),
        _Button.forward => (ScreenOneIcons.forward10, text.playerForward),
        _Button.episodes => (ScreenOneIcons.episodes, text.playerEpisodes),
        _Button.tracks => (ScreenOneIcons.subtitles, text.playerTracks),
        _Button.next => (ScreenOneIcons.next, text.playerNext),
        _Button.options => (ScreenOneIcons.more, text.playerOptions),
        // They have their own look.
        _Button.volume || _Button.fullScreen => (ScreenOneIcons.more, ''),
      };
      final on = _zone == _Zone.buttons && index == selected;
      return Pointed(
        onPoint: () {
          if (!on) {
            setState(() {
              _zone = _Zone.buttons;
              _button = index;
            });
          }
        },
        child: switch (button) {
          _Button.volume => SoundControl(selected: on),
          _Button.fullScreen => FullScreenButton(selected: on),
          _ => RoundButton(
            icon: icon,
            label: label,
            size: RoundButtonSize.player,
            overVideo: true,
            selected: on,
            onPressed: () {
              setState(() {
                _zone = _Zone.buttons;
                _button = index;
              });
              _showControls();
              _press(view, button);
            },
          ),
        },
      );
    }

    final indexed = buttons.indexed;
    return [
      Positioned(
        left: PlayerLayout.margin,
        top: PlayerLayout.buttonsTop,
        child: Row(
          spacing: PlayerLayout.buttonGap,
          children: [
            for (final (index, it) in indexed)
              if (_left.contains(it)) button(index, it),
          ],
        ),
      ),
      Positioned(
        right: PlayerLayout.margin,
        top: PlayerLayout.buttonsTop,
        child: Row(
          spacing: PlayerLayout.buttonGap,
          children: [
            for (final (index, it) in indexed)
              if (!_left.contains(it)) button(index, it),
          ],
        ),
      ),
    ];
  }

  Widget _tracksPanel(PlayerView view) {
    final text = AppLocalizations.of(context);
    final audio = [
      for (final track in ref.watch(
        playerPlaybackProvider.select(
          (it) => it.value?.audioTracks ?? const <MediaTrack>[],
        ),
      ))
        if (track.isSupported) track,
    ];
    final subtitles = textSubtitles(
      ref.watch(
        playerPlaybackProvider.select(
          (it) => it.value?.subtitleTracks ?? const <MediaTrack>[],
        ),
      ),
    );
    final rows = subtitleRows(subtitles, view.online, othersOpen: _othersOpen);
    bool on(int column, int row) =>
        _trackColumn == column &&
        (column == 0 ? _trackRows.$1 : _trackRows.$2) == row;
    final syncs = rows.last is SyncSubtitlesRow;
    return TrackPanel(
      title: text.playerTracks,
      audioTitle: text.playerAudioColumn,
      subtitlesTitle: text.playerSubtitlesColumn,
      selectedAudio: _trackColumn == 0 ? _trackRows.$1 : null,
      selectedSubtitles: _trackColumn == 1 ? _trackRows.$2 : null,
      audio: [
        for (final (index, track) in audio.indexed)
          Pointed(
            onPoint: () => _pointTrack(0, index),
            child: TrackRow(
              label: text.trackLabelOf(track, number: index + 1),
              sub: text.audioFormatOf(track),
              chosen: track.isSelected,
              selected: on(0, index),
              onPressed: () {
                setState(() {
                  _trackColumn = 0;
                  _trackRows = (index, _trackRows.$2);
                });
                _pressTrack(audio, rows);
              },
            ),
          ),
      ],
      subtitles: [
        for (final (index, row) in rows.indexed)
          if (row is! SyncSubtitlesRow)
            _withHeading(
              view,
              rows,
              index,
              _subtitleRowOf(view, rows, index, selected: on(1, index)),
            ),
      ],
      sync: syncs
          ? _subtitleRowOf(
              view,
              rows,
              rows.length - 1,
              selected: on(1, rows.length - 1),
            )
          : null,
    );
  }

  /// [child], the row [index] of [rows], with « En ligne » where it starts:
  /// above its first row, or under the last row before it while it has none.
  Widget _withHeading(
    PlayerView view,
    List<SubtitleRow> rows,
    int index,
    Widget child,
  ) {
    if (!view.canFindOnline) return child;
    bool isOnline(SubtitleRow row) => switch (row) {
      OnlineSubtitlesRow() ||
      OtherLanguagesRow() ||
      OnlineLanguageRow() => true,
      NoSubtitlesRow() || VideoSubtitlesRow() || SyncSubtitlesRow() => false,
    };
    final first = rows.indexWhere(isOnline);
    final heading = TrackHeading(
      AppLocalizations.of(context).playerOnline,
      note: AppLocalizations.of(context).onlineNoteOf(view.online),
    );
    if (first == index) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [heading, child],
      );
    }
    final last = rows.lastIndexWhere((row) => row is! SyncSubtitlesRow);
    if (first < 0 && index == last) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [child, heading],
      );
    }
    return child;
  }

  /// The row [index] of [rows], in the column « Sous-titres ».
  Widget _subtitleRowOf(
    PlayerView view,
    List<SubtitleRow> rows,
    int index, {
    required bool selected,
  }) {
    final text = AppLocalizations.of(context);
    final online = view.online;
    void press() {
      setState(() {
        _trackColumn = 1;
        _trackRows = (_trackRows.$1, index);
      });
      _pressTrack(_audio, rows);
    }

    return Pointed(
      onPoint: () => _pointTrack(1, index),
      child: switch (rows[index]) {
        NoSubtitlesRow() => TrackRow(
          label: text.playerSubtitlesNone,
          chosen:
              online.shown == null &&
              !rows.any((it) => it is VideoSubtitlesRow && it.track.isSelected),
          selected: selected,
          onPressed: press,
        ),
        VideoSubtitlesRow(:final track, :final number) => TrackRow(
          label: text.trackLabelOf(track, number: number),
          sub: text.subtitleVariantOf(track),
          chosen: track.isSelected && online.shown == null,
          selected: selected,
          onPressed: press,
        ),
        final OnlineSubtitlesRow row => TrackRow(
          label: text.onlineLanguageOf(row.language),
          sub: row.files.contains(online.fetching)
              ? text.playerOnlineLoading
              : text.onlineVariantOf(row),
          chosen: row.files.contains(online.shown),
          selected: selected,
          onPressed: press,
        ),
        OtherLanguagesRow() => TrackRow(
          label: text.playerOnlineOthers,
          opens: true,
          selected: selected,
          onPressed: press,
        ),
        OnlineLanguageRow(:final language) => TrackRow(
          label: text.onlineLanguageOf(language),
          sub: online.asking == language ? text.playerOnlineLoading : null,
          selected: selected,
          onPressed: press,
        ),
        SyncSubtitlesRow() => TrackRow(
          label: text.playerSync,
          sub: text.syncOf(view.delay),
          subOn: view.delay != Duration.zero,
          opens: true,
          selected: selected,
          onPressed: _openSync,
        ),
      },
    );
  }

  Widget _optionsPanel(PlayerView view) {
    final text = AppLocalizations.of(context);
    Widget row(_Option option, String label, String value) => Pointed(
      onPoint: () {
        if (option != _option) setState(() => _option = option);
      },
      child: LiveOptionRow(
        label: label,
        value: value,
        on: true,
        selected: _option == option,
        onPressed: () => _pressOption(option),
      ),
    );
    return LiveOptions(
      title: text.playerOptions,
      rows: [
        row(
          _Option.format,
          text.playerOptionFormat,
          text.pictureFitName(view.fit),
        ),
        row(
          _Option.speed,
          text.playerOptionSpeed,
          text.playerSpeedValue(view.speed),
        ),
        row(
          _Option.technical,
          text.liveTechTitle,
          _technical ? text.liveOptionShown : text.liveOptionHidden,
        ),
      ],
    );
  }

  Widget _drawerOf(PlayerView view) {
    final text = AppLocalizations.of(context);
    final season = _seasonOf(view);
    final selected = max(0, season.indexOf(_episode));
    final number = view.item.season ?? 1;
    return EpisodeDrawer(
      title: text.playerSeason(number),
      count: text.playerEpisodeCount(season.length),
      episodes: season.length,
      selected: selected,
      episode: (context, at) {
        final index = season[at];
        final item = view.plan.items[index];
        final kept = view.progress[item.key];
        final current = index == view.index;
        final duration = item.duration;
        final state = kept != null && kept.finished && !current
            ? text.playerEpisodeWatched
            : current
            ? text.playerEpisodeWatching
            : duration == null
            ? null
            : text.durationOf(duration);
        final episode = item.episode ?? at + 1;
        final keptDuration = kept?.duration ?? Duration.zero;
        return Pointed(
          onPoint: () {
            if (index != _episode) setState(() => _episode = index);
          },
          child: EpisodeThumbnail(
            label: state == null
                ? text.playerEpisodeNumber(episode)
                : text.playerEpisodeLabel(episode, state),
            title: item.episodeTitle ?? item.title,
            image: _picture(item.picture),
            selected: index == _episode,
            progress: kept == null
                ? null
                : kept.finished
                ? 1
                : keptDuration > Duration.zero
                ? kept.position.inSeconds / keptDuration.inSeconds
                : null,
            onPressed: () => _pressEpisode(view, index),
          ),
        );
      },
    );
  }

  Widget _syncOf() {
    final text = AppLocalizations.of(context);
    final delay = Duration(milliseconds: _syncTenths * 100);
    return SubtitleSync(
      title: text.playerSyncTitle,
      hint: text.syncHintHere,
      onStep: _syncStep,
      earlier: text.playerSyncEarlierSide,
      later: text.playerSyncLaterSide,
      position: SubtitleSync.positionOf(_syncTenths, SyncSteps.most),
      value: text.syncOf(delay),
      barSelected: _syncFocus == 0,
      buttons: [
        GlassButton(
          icon: ScreenOneIcons.back5,
          label: text.playerSyncReplay,
          selected: _syncFocus == 1,
          overVideo: true,
          onPressed: () {
            setState(() => _syncFocus = 1);
            _pressSync(1);
          },
        ),
        Opacity(
          opacity: _syncTenths == 0 ? SubtitleSync.idleButtonOpacity : 1,
          child: GlassButton(
            label: text.playerSyncZero,
            selected: _syncFocus == 2,
            overVideo: true,
            onPressed: () {
              setState(() => _syncFocus = 2);
              _pressSync(2);
            },
          ),
        ),
        if (onComputer)
          GlassButton(
            label: text.playerSyncKeep,
            selected: false,
            overVideo: true,
            onPressed: _keepSync,
          ),
      ],
    );
  }

  Widget _endingOf(PlayerView view, PlayItem next) {
    final text = AppLocalizations.of(context);
    final season = next.season;
    final episode = next.episode;
    final duration = next.duration;
    return NextEpisodeCard(
      heading: text.playerNext,
      image: _picture(next.picture),
      meta: [
        if (season != null && episode != null)
          text.playerEpisodeShort(season, episode),
        if (duration != null) text.durationOf(duration),
      ].join(' · '),
      title: next.episodeTitle ?? next.title,
      overview: next.overview ?? '',
      playLabel: text.playerPlayNow,
      count: view.automatic ? text.playerCountdown(view.countdown) : null,
      countdown: view.automatic
          ? 1 - view.countdown / PlayerRules.countdown
          : 0,
      creditsLabel: text.playerWatchCredits,
      selected: _endButton,
      onPlay: () => _pressEnding(0),
      onCredits: () => _pressEnding(1),
    );
  }

  /// The screen of [trouble], in place of the video of [view].
  Widget _troubleOf(PlayerView view, PlayerTrouble trouble) {
    final text = AppLocalizations.of(context);
    final item = view.item;
    final says = text.playerTroubleOf(trouble, item, view.plan.kind);
    final actions = _troubleActions(text, trouble);
    final selected = min(_troubleButton, actions.length - 1);
    final every = trouble.retryEvery;
    final note = says.note;
    final line = text.episodeLineOf(item);
    void tap(int index, _TroubleAction action) {
      if (index == _troubleButton) {
        action.onPressed();
      } else {
        setState(() => _troubleButton = index);
      }
    }

    return TroublePage(
      trouble: TroubleScreen(
        key: ObjectKey(trouble),
        watched: TroubleWatched(
          title: item.title,
          subtitle: [
            ?line,
            if (trouble.position > Duration.zero)
              text.playerResumed(text.timeOf(trouble.position)),
          ].join(' · '),
        ),
        title: says.title,
        text: says.text,
        buttons: [
          for (final (index, action) in actions.indexed)
            Pointed(
              onPoint: () {
                if (index != _troubleButton) {
                  setState(() => _troubleButton = index);
                }
              },
              child: index == actions.length - 1
                  ? GlassButton.discreet(
                      label: action.label,
                      selected: index == selected,
                      onPressed: () => tap(index, action),
                    )
                  : GlassButton(
                      label: action.label,
                      selected: index == selected,
                      onPressed: () => tap(index, action),
                    ),
            ),
        ],
        footer: every != null
            ? TroubleRetry(
                key: ObjectKey(trouble),
                every: every,
                label: text.troubleRetryIn,
                onDone: () => unawaited(_session.retry(byViewer: false)),
              )
            : note == null
            ? null
            : TroubleNote(note),
      ),
      details: SlidingPanel(
        onDismiss: () => setState(() => _details = false),
        child: _details
            ? TroubleDetails(
                title: text.troubleDetails,
                text: text.troubleDetailsText,
                lines: says.details,
                hint: text.detailsHintHere,
              )
            : null,
      ),
      notification: NotificationToast(_message, visible: _messageShown),
    );
  }
}

/// The veils over the video: they follow the pause, not the position.
class _Shade extends ConsumerWidget {
  const new({required this.controls, required this.ending});

  final bool controls;
  final bool ending;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paused = ref.watch(
      playerPlaybackProvider.select((it) => !(it.value?.playWhenReady ?? true)),
    );
    return PlayerShade(controls: controls, paused: paused && !ending);
  }
}

/// The ring, while the video opens or waits for data.
class _Loading extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waiting = ref.watch(
      playerPlaybackProvider.select(
        (it) => switch (it.value?.phase) {
          PlaybackPhase.opening ||
          PlaybackPhase.buffering ||
          PlaybackPhase.idle ||
          null => true,
          _ => false,
        },
      ),
    );
    if (!waiting) return const SizedBox.shrink();
    return Center(
      child: LoadingRing(label: AppLocalizations.of(context).liveConnecting),
    );
  }
}

/// The subtitles, [bottom] above the bottom of the screen.
class _SubtitlesView extends ConsumerWidget {
  const new({required this.shown, required this.bottom});

  final bool shown;
  final double bottom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lines = ref.watch(playerSubtitlesProvider).value ?? const [];
    final size = ref.watch(subtitlesSizeProvider);
    return AnimatedPositioned(
      left: 0,
      right: 0,
      bottom: bottom,
      duration: ScreenOneMotion.subtitlesMove,
      curve: ScreenOneMotion.curve,
      child: IgnorePointer(
        child: Center(
          child: shown && lines.isNotEmpty
              ? SubtitleLines(lines, size: subtitleSizeOf(size))
              : const SizedBox.shrink(),
        ),
      ),
    );
  }
}

/// The technical information, as the player tells it.
class _TechView extends ConsumerWidget {
  const new({required this.title});

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playback =
        ref.watch(playerPlaybackProvider).value ?? const PlaybackState();
    return LiveTechCard(
      title: title,
      lines: AppLocalizations.of(context)
          .playerTechOf(playback, ref.watch(titleSourceProvider).value),
    );
  }
}

/// The time, and when the video ends at the speed it plays.
class _ClockView extends ConsumerWidget {
  const new();

  /// The end is worked out again this often, as the video plays.
  static const _every = 10;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    ref.watch(minuteProvider);
    final (duration, _, speed) = ref.watch(
      playerPlaybackProvider.select((it) {
        final playback = it.value;
        return (
          playback?.duration,
          (playback?.position.inSeconds ?? 0) ~/ _every,
          playback?.speed ?? 1,
        );
      }),
    );
    final now = ref.read(clockProvider).now();
    final position = ref.read(mediaPlayerProvider).state.position;
    return PlayerClock(
      time: text.clockOf(now),
      end: duration == null || duration <= Duration.zero
          ? null
          : text.playerEndsAt(
              text.clockOf(PlayerRules.endsAt(now, duration - position, speed)),
            ),
    );
  }
}

/// The playback bar: it alone follows the position, twice a second.
class _BarView extends ConsumerWidget {
  const new({
    required this.selected,
    required this.onSeek,
    this.aim,
    this.jump,
  });

  final bool selected;
  final Duration? aim;
  final String? jump;
  final ValueChanged<double> onSeek;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final (position, buffered, duration) = ref.watch(
      playerPlaybackProvider.select((it) {
        final playback = it.value;
        return (
          playback?.position ?? Duration.zero,
          playback?.buffered ?? Duration.zero,
          playback?.duration,
        );
      }),
    );
    final aim = this.aim;
    final at = aim ?? position;
    final length = duration ?? Duration.zero;
    double share(Duration part) => length > Duration.zero
        ? part.inMilliseconds / length.inMilliseconds
        : 0;
    return PlaybackBar(
      played: share(at),
      buffered: share(position + buffered),
      elapsed: text.timeOf(at),
      remaining: text.playerLeft(
        text.timeOf(length > at ? length - at : Duration.zero),
      ),
      selected: selected,
      aim: aim == null ? null : text.timeOf(aim),
      jump: jump,
      onSeek: length > Duration.zero ? onSeek : null,
      timeAt: (share) => text.timeOf(length * share),
    );
  }
}

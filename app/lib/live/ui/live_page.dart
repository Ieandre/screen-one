import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/device/computer.dart';
import 'package:screen_one/device/device_text.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/guide_focus.dart';
import 'package:screen_one/live/state/guide_lists.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/live_options.dart';
import 'package:screen_one/live/state/live_programs.dart';
import 'package:screen_one/live/state/live_session.dart';
import 'package:screen_one/live/state/live_trouble.dart';
import 'package:screen_one/live/state/mini_guide.dart';
import 'package:screen_one/live/ui/live_text.dart';
import 'package:screen_one/live/ui/mini_guide_view.dart';
import 'package:screen_one/live/ui/number_typing.dart';
import 'package:screen_one/live/ui/trouble_text.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/pictures/data/network_picture.dart';
import 'package:screen_one/player/ui/video_mouse.dart';
import 'package:screen_one/settings/state/playback_settings.dart';
import 'package:screen_one/settings/ui/subtitle_size.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';
import 'package:screen_one_player/screen_one_player.dart';

/// A button of a trouble screen, and what it does.
typedef _TroubleAction = ({String label, VoidCallback onPressed});

/// The keys that press what is selected.
final Set<LogicalKeyboardKey> _okKeys = {
  LogicalKeyboardKey.enter,
  LogicalKeyboardKey.numpadEnter,
  LogicalKeyboardKey.select,
  LogicalKeyboardKey.gameButtonA,
};

/// The keys that move in the mini-guide and the options: held down, they
/// go on.
final Set<LogicalKeyboardKey> _moves = {
  LogicalKeyboardKey.arrowUp,
  LogicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.pageUp,
  LogicalKeyboardKey.pageDown,
  LogicalKeyboardKey.channelUp,
  LogicalKeyboardKey.channelDown,
};

/// A live channel on the whole screen (`Direct.dc.html`): ↑ and ↓ zap
/// through the list, ← goes back to the channel watched before, OK opens
/// the mini-guide, → the options, and figures go to a number of « Mes
/// chaînes ». The banner says what is on air, and leaves after a while.
///
/// In the options, ↑ and ↓ move, OK changes the option selected, and ← or
/// Back close them.
///
/// In the mini-guide, ↑ and ↓ move through the channels of the list, OK
/// watches the one selected and zaps through the list from it; → goes to
/// its star, which adds it to « Mes chaînes » or takes it out; ← opens
/// the genres, or the lists of the genre shown.
class LivePage extends ConsumerStatefulWidget {
  /// Watching from [start].
  const new({required this.start, super.key});

  /// Where watching starts.
  final LiveStart start;

  @override
  ConsumerState<LivePage> createState() => _LivePageState();
}

class _LivePageState extends ConsumerState<LivePage> {
  var _bannerShown = true;
  Timer? _hideBanner;
  late final _number = NumberTyping(
    onChanged: () => setState(() {}),
    onTyped: (number) {
      final mine = ref.read(liveChannelsProvider(const MineList())).value;
      if (mine?.any((live) => live.number == number) ?? false) {
        _miniGuide.close();
        _options.close();
      }
      unawaited(_session.tuneNumber(number));
      _showBanner();
    },
  );
  var _technical = false;

  /// The button selected on the trouble screen.
  var _troubleButton = 0;

  /// The details of the trouble are open.
  var _details = false;
  var _message = '';
  var _messageShown = false;
  Timer? _hideMessage;
  late final AppLifecycleListener _lifecycle;

  LiveSession get _session =>
      ref.read(liveSessionProvider(widget.start).notifier);

  MiniGuide get _miniGuide => ref.read(miniGuideProvider.notifier);

  LiveOptionsFocus get _options => ref.read(liveOptionsFocusProvider.notifier);

  @override
  void initState() {
    super.initState();
    _waitToHideBanner();
    ref.listenManual(liveSessionProvider(widget.start), (previous, next) {
      // Nothing to watch: the TV guide.
      if (next case AsyncData(value: null) || AsyncError()) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) context.go(MenuPage.live.path);
        });
        return;
      }
      final trouble = next.value?.trouble;
      if (!identical(trouble, previous?.value?.trouble)) {
        // A new trouble: its first button, its details closed.
        _troubleButton = 0;
        _details = false;
        if (trouble != null) _options.close();
      }
      final notice = next.value?.notice;
      if (notice != null && !identical(notice, previous?.value?.notice)) {
        final message = AppLocalizations.of(context).noticeOf(notice);
        if (message != null) _say(message);
      }
    }, fireImmediately: true);
    // The stream stops while the app is out of sight: many subscriptions
    // allow a single connection. On a computer, a window covered or put
    // away goes on playing.
    _lifecycle = AppLifecycleListener(
      onHide: onComputer ? null : () => unawaited(_session.suspend()),
      onShow: onComputer ? null : () => _session.resume(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _hideBanner?.cancel();
    _number.dispose();
    _hideMessage?.cancel();
    super.dispose();
  }

  void _waitToHideBanner() {
    _hideBanner?.cancel();
    _hideBanner = Timer(ScreenOneMotion.liveBannerShown, () {
      if (mounted) setState(() => _bannerShown = false);
    });
  }

  void _showBanner() {
    _waitToHideBanner();
    if (!_bannerShown) setState(() => _bannerShown = true);
  }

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

  /// The mouse moved: the banner shows, and waits again to go.
  void _moved() => _bannerShown ? _waitToHideBanner() : _showBanner();

  void _sayVolume() => _say(volumeSaid(context, ref));

  void _zap(int step) {
    _session.zap(step);
    _showBanner();
  }

  /// Where ↑ zaps: to the next number, unless the settings say otherwise.
  int get _upStep => switch (ref.read(zapDirectionProvider)) {
    ZapDirection.upIsHigher => 1,
    ZapDirection.upIsLower => -1,
  };

  /// Back, Escape: forgets the number typed; in the mini-guide, goes back
  /// from its left column, or closes it; closes the options; else hides the
  /// banner, else leaves for the TV guide.
  void _goBack() {
    if (_number.forget()) return;
    if (ref.read(liveOptionsFocusProvider) != null) {
      _closeOptions();
      return;
    }
    if (_details) {
      _closeDetails();
      return;
    }
    final focus = ref.read(miniGuideProvider);
    if (focus != null) {
      if (focus.listsOpen) {
        _miniGuide.back(ref.read(guideShelfProvider));
      } else {
        _closeMiniGuide();
      }
      return;
    }
    if (ref.read(liveSessionProvider(widget.start)).value?.failed ?? false) {
      // From a trouble, Back shows the other channels.
      _openMiniGuide();
      return;
    }
    if (_bannerShown) {
      _hideBanner?.cancel();
      setState(() => _bannerShown = false);
    } else {
      _toGuide();
    }
  }

  /// The buttons of the screen of [trouble], while watching [tuning]:
  /// « Détails » last.
  List<_TroubleAction> _troubleActions(
    AppLocalizations text,
    LiveTuning tuning,
    LiveTrouble trouble,
  ) {
    final retry = (label: text.troubleRetry, onPressed: _session.retry);
    final guide = (label: text.troubleGuide, onPressed: _toGuide);
    final details = (label: text.troubleDetails, onPressed: _openDetails);
    final previous = tuning.previous;
    return switch (trouble) {
      ChannelTrouble() => [
        retry,
        if (previous != null)
          (
            label: text.troubleBackTo(previous.channel.name),
            onPressed: _session.back,
          ),
        guide,
        details,
      ],
      ConnectionTrouble() => [
        (label: text.troubleRetryNow, onPressed: _session.retry),
        (
          label: text.troubleNetworkSettings,
          onPressed: () =>
              unawaited(ref.read(networkStatusProvider).openSettings()),
        ),
        guide,
        details,
      ],
      ServerTrouble() => [
        retry,
        (label: text.troubleBrowse, onPressed: _toGuide),
        details,
      ],
      AccountTrouble() => [
        (label: text.troubleCheckAgain, onPressed: _session.retry),
        (
          label: text.troubleChangeSubscription,
          onPressed: () => context.go(MenuPage.settings.path),
        ),
        details,
      ],
      ScreensTrouble(:final cut) => [
        if (cut)
          (label: text.troubleResumeHere, onPressed: _session.retry)
        else
          retry,
        (label: text.troubleBackToGuide, onPressed: _toGuide),
        details,
      ],
    };
  }

  /// The buttons of the trouble of the channel watched; none without one.
  List<_TroubleAction> get _troubleActionsNow {
    final tuning = ref.read(liveSessionProvider(widget.start)).value;
    final trouble = tuning?.trouble;
    if (tuning == null || trouble == null) return const [];
    return _troubleActions(AppLocalizations.of(context), tuning, trouble);
  }

  /// What [key] does on a trouble screen: ← and → move from button to
  /// button, OK presses; the details open, most keys close them.
  VoidCallback? _inTrouble(LogicalKeyboardKey key) {
    final actions = _troubleActionsNow;
    if (actions.isEmpty) return null;
    if (_details) {
      return key == LogicalKeyboardKey.arrowLeft ||
              key == LogicalKeyboardKey.arrowRight ||
              key == LogicalKeyboardKey.escape ||
              key == LogicalKeyboardKey.backspace ||
              _okKeys.contains(key)
          ? _closeDetails
          : null;
    }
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

  /// To the TV guide, on the channel being watched.
  void _toGuide() {
    final tuning = ref.read(liveSessionProvider(widget.start)).value;
    if (tuning != null) {
      unawaited(
        ref
            .read(guideNavigatorProvider.notifier)
            .showWatched(
              tuning.channel.channel,
              list: tuning.list,
              position: tuning.position,
              channels: tuning.channels.length,
            ),
      );
    }
    context.go(MenuPage.live.path);
  }

  void _openDetails() => setState(() => _details = true);

  void _closeDetails() => setState(() => _details = false);

  /// The key of the channel being watched.
  String? get _watching =>
      ref.read(liveSessionProvider(widget.start)).value?.channel.channel.key;

  void _openMiniGuide() {
    final tuning = ref.read(liveSessionProvider(widget.start)).value;
    if (tuning == null) return;
    _hideBanner?.cancel();
    unawaited(
      _miniGuide.open(tuning.list, watching: tuning.channel.channel.key),
    );
  }

  void _closeMiniGuide() {
    _miniGuide.close();
    _showBanner();
  }

  /// What [key] does in the mini-guide, where the remote is at [focus].
  VoidCallback? _inMiniGuide(MiniGuideFocus focus, LogicalKeyboardKey key) {
    final guide = _miniGuide;
    final shelf = ref.read(guideShelfProvider);
    final rows =
        ref.read(liveChannelsProvider(focus.list)).value ??
        const <LiveChannel>[];
    final watching = _watching ?? '';
    void press() => unawaited(guide.itemPress(shelf, watching: watching));
    if (focus.listsOpen) {
      return switch (key) {
        LogicalKeyboardKey.arrowUp => () => guide.itemStep(-1, shelf),
        LogicalKeyboardKey.arrowDown => () => guide.itemStep(1, shelf),
        LogicalKeyboardKey.arrowRight => press,
        _ when _okKeys.contains(key) => press,
        // Among the genres, ← goes no further.
        LogicalKeyboardKey.arrowLeft => () {
          if (focus.opened != null) guide.back(shelf);
        },
        LogicalKeyboardKey.escape || LogicalKeyboardKey.backspace => _goBack,
        _ => null,
      };
    }
    void step(int step) => guide.step(step, rows: rows.length);
    const page = MiniGuideMetrics.rowsShown;
    return switch (key) {
      LogicalKeyboardKey.arrowUp => () => step(-1),
      LogicalKeyboardKey.arrowDown => () => step(1),
      LogicalKeyboardKey.pageUp ||
      LogicalKeyboardKey.channelUp => () => step(-page),
      LogicalKeyboardKey.pageDown ||
      LogicalKeyboardKey.channelDown => () => step(page),
      LogicalKeyboardKey.arrowRight => () => guide.toStar(rows: rows.length),
      LogicalKeyboardKey.arrowLeft => () => guide.left(shelf),
      _ when _okKeys.contains(key) => () => _pressInMiniGuide(focus, rows),
      LogicalKeyboardKey.escape || LogicalKeyboardKey.backspace => _goBack,
      _ => null,
    };
  }

  /// OK in the mini-guide, at [focus], on its [rows]: on the star, adds
  /// the channel to « Mes chaînes » or takes it out; else watches it.
  void _pressInMiniGuide(MiniGuideFocus focus, List<LiveChannel> rows) {
    if (rows.isEmpty) return;
    _pressRow(focus.list, min(focus.row, rows.length - 1), star: focus.onStar);
  }

  /// A click in the mini-guide, on the channel at [row] of [list] or on its
  /// star.
  void _pressRow(LiveList list, int row, {bool star = false}) {
    final rows = ref.read(liveChannelsProvider(list)).value ?? const [];
    if (row >= rows.length) return;
    final live = rows[row];
    if (star) {
      unawaited(_toggleMine(live.channel, by: _miniGuide.toggleMine));
      return;
    }
    _session.watch(live, list: list, channels: rows);
    _closeMiniGuide();
  }

  Future<void> _toggleMine(
    SortedChannel channel, {
    required Future<MineChange?> Function(SortedChannel) by,
  }) async {
    final change = await by(channel);
    if (change == null || !mounted) return;
    final text = AppLocalizations.of(context);
    _say(
      change.added
          ? text.guideAdded(change.number, channel.name)
          : text.guideRemoved(change.number, channel.name),
    );
  }

  void _openOptions() {
    if (ref.read(liveSessionProvider(widget.start)).value == null) return;
    _hideBanner?.cancel();
    _options.open();
  }

  void _closeOptions() {
    _options.close();
    _showBanner();
  }

  /// What [key] does in the options, where [selected] is selected.
  VoidCallback? _inOptions(LiveOption selected, LogicalKeyboardKey key) =>
      switch (key) {
        LogicalKeyboardKey.arrowUp => () => _options.step(-1),
        LogicalKeyboardKey.arrowDown => () => _options.step(1),
        _ when _okKeys.contains(key) => () => _pressOption(selected),
        LogicalKeyboardKey.arrowLeft ||
        LogicalKeyboardKey.escape ||
        LogicalKeyboardKey.backspace => _closeOptions,
        _ => null,
      };

  /// Changes [option]: in « Mes chaînes » or not, the next version, audio
  /// track, subtitles or picture format; the technical information shown
  /// or hidden.
  void _pressOption(LiveOption option) {
    final tuning = ref.read(liveSessionProvider(widget.start)).value;
    if (tuning == null) return;
    switch (option) {
      case LiveOption.mine:
        unawaited(_toggleMine(tuning.channel.channel, by: _options.toggleMine));
      case LiveOption.version:
        _session.chooseVersion();
      case LiveOption.audio:
        unawaited(_nextAudio());
      case LiveOption.subtitles:
        unawaited(_nextSubtitles());
      case LiveOption.picture:
        ref.read(livePictureProvider.notifier).next();
      case LiveOption.technical:
        setState(() => _technical = !_technical);
    }
  }

  /// The number of [track] among [tracks], from 1.
  static int _numberOf(MediaTrack track, List<MediaTrack> tracks) =>
      tracks.indexWhere((other) => other.id == track.id) + 1;

  Future<void> _nextAudio() async {
    final track = await _options.nextAudio();
    if (!mounted) return;
    final text = AppLocalizations.of(context);
    if (track == null) {
      _say(text.liveAudioSingle);
      return;
    }
    final tracks = ref.read(mediaPlayerProvider).state.audioTracks;
    _say(
      text.liveAudioChosen(
        text.trackName(track, number: _numberOf(track, tracks)),
      ),
    );
  }

  Future<void> _nextSubtitles() async {
    final change = await _options.nextSubtitles();
    if (!mounted) return;
    final text = AppLocalizations.of(context);
    final tracks = ref.read(mediaPlayerProvider).state.subtitleTracks;
    _say(switch (change) {
      null => text.liveSubtitlesNone,
      (shown: null) => text.liveSubtitlesOff,
      (shown: final track?) => text.liveSubtitlesChosen(
        text.trackName(track, number: _numberOf(track, tracks)),
      ),
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final figure = numberFigures[key];
    final focus = ref.read(miniGuideProvider);
    final option = ref.read(liveOptionsFocusProvider);
    final failed =
        ref.read(liveSessionProvider(widget.start)).value?.failed ?? false;
    final trouble = failed ? _inTrouble(key) : null;
    final onVideo = focus == null && option == null && !_details;
    final action = switch (key) {
      _ when onVideo && videoKey(ref, key, onVolume: _sayVolume) != null =>
        videoKey(ref, key, onVolume: _sayVolume),
      _ when _details && focus == null => trouble,
      _ when figure != null => () => _number.type(figure),
      _ when !_number.isEmpty && _okKeys.contains(key) => _number.finish,
      _ when focus != null => _inMiniGuide(focus, key),
      _ when option != null => _inOptions(option, key),
      _ when trouble != null => trouble,
      // The settings may turn ↑ and ↓ round; never the keys of channels.
      LogicalKeyboardKey.arrowUp => () => _zap(_upStep),
      LogicalKeyboardKey.arrowDown => () => _zap(-_upStep),
      LogicalKeyboardKey.pageUp ||
      LogicalKeyboardKey.channelUp => () => _zap(1),
      LogicalKeyboardKey.pageDown ||
      LogicalKeyboardKey.channelDown => () => _zap(-1),
      LogicalKeyboardKey.arrowLeft => () {
        _session.back();
        _showBanner();
      },
      _ when _okKeys.contains(key) => _openMiniGuide,
      LogicalKeyboardKey.arrowRight => _openOptions,
      LogicalKeyboardKey.escape || LogicalKeyboardKey.backspace => _goBack,
      _ => null,
    };
    if (action == null) return KeyEventResult.ignored;
    // A key held down does nothing more, but move in the mini-guide or the
    // options: zapping waits for each press.
    final panel = focus != null || option != null;
    if (event is KeyDownEvent || (panel && _moves.contains(key))) {
      action();
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final tuning = ref.watch(liveSessionProvider(widget.start)).value;
    final player = ref.watch(mediaPlayerProvider);
    final onVideo =
        ref.watch(miniGuideProvider) == null &&
        ref.watch(liveOptionsFocusProvider) == null &&
        !_details;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack();
      },
      child: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: VideoMouse(
          arrowShown: _bannerShown || !onVideo || (tuning?.failed ?? false),
          onMove: _moved,
          onClick: () {
            if (ref.read(miniGuideProvider) != null) _closeMiniGuide();
          },
          onTouch: () {
            if (ref.read(miniGuideProvider) == null) {
              _showBanner();
            } else {
              _closeMiniGuide();
            }
          },
          onVolume: _sayVolume,
          child: WithBackButton(
            onBack: _bannerShown && onVideo ? _toGuide : null,
            overVideo: true,
            child: Stack(
              children: [
                Positioned.fill(child: player.view()),
                if (tuning != null) Positioned.fill(child: _channel(tuning)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _channel(LiveTuning tuning) {
    final text = AppLocalizations.of(context);
    final (:channel, number: _) = tuning.channel;
    final playback =
        ref.watch(livePlaybackProvider).value ?? const PlaybackState();
    final now =
        ref.watch(minuteProvider).value ?? ref.read(clockProvider).now();
    final programs = ref.watch(liveProgramsProvider(channel)).value;
    final countries =
        ref.watch(liveCountriesProvider).value ?? {channel.country};
    final logo = switch (channel.logo) {
      null => null,
      final logo => NetworkPicture(
        logo,
        cache: ref.watch(pictureCacheProvider.future),
      ),
    };
    final position = tuning.position;
    final miniGuide = ref.watch(miniGuideProvider);
    final option = ref.watch(liveOptionsFocusProvider);
    final fit = ref.watch(livePictureProvider);
    final trouble = tuning.trouble;
    // A stream that failed is waited for too, while where from is found
    // out.
    final waiting =
        trouble == null &&
        (playback.phase == PlaybackPhase.opening ||
            playback.phase == PlaybackPhase.buffering ||
            playback.phase == PlaybackPhase.idle ||
            playback.phase == PlaybackPhase.failed);
    return LiveLayout(
      bannerShown:
          _bannerShown &&
          miniGuide == null &&
          option == null &&
          trouble == null,
      header: LiveHeader(
        list: text.listName(tuning.list),
        position: position == null
            ? text.liveOutside
            : text.livePosition(position + 1, tuning.channels.length),
        clock: text.clockOf(now),
      ),
      banner: _banner(text, tuning, programs, now, logo, countries),
      buttons: onComputer ? _buttons(text, tuning) : null,
      fallback: playback.hasPicture
          ? null
          : LiveFallback(
              key: ValueKey(channel.key),
              name: channel.name,
              logo: logo,
            ),
      loading: waiting ? LoadingRing(label: text.liveConnecting) : null,
      subtitles: trouble != null
          ? const []
          : ref.watch(liveSubtitlesProvider).value ?? const [],
      subtitleSize: subtitleSizeOf(ref.watch(subtitlesSizeProvider)),
      technical: _technical && trouble == null
          ? LiveTechCard(
              title: text.liveTechTitle,
              lines: text.techOf(
                tuning,
                playback,
                ref.watch(liveSourceProvider).value,
              ),
            )
          : null,
      panel: MiniGuidePanel(
        child: miniGuide == null
            ? null
            : MiniGuideView(
                focus: miniGuide,
                watching: channel.key,
                onWatch: (row) => _pressRow(miniGuide.list, row),
                onStar: (row) => _pressRow(miniGuide.list, row, star: true),
              ),
      ),
      trouble: trouble == null || miniGuide != null
          ? null
          : _troubleOf(text, tuning, trouble, logo, programs),
      options: SlidingPanel(
        onDismiss: option == null ? _closeDetails : _closeOptions,
        child: switch ((option, trouble)) {
          (final option?, _) => _optionsOf(
            text,
            tuning,
            playback,
            fit,
            selected: option,
          ),
          (null, final trouble?) when _details => _detailsOf(
            text,
            tuning,
            trouble,
          ),
          _ => null,
        },
      ),
      numberEntry: _number.isEmpty
          ? null
          : _number.card(
              text,
              ref.watch(liveChannelsProvider(const MineList())).value ??
                  const [],
            ),
      notification: NotificationToast(
        _message,
        visible: _messageShown,
        overVideo: true,
      ),
    );
  }

  /// What the keys of the remote do, for a mouse.
  Widget _buttons(AppLocalizations text, LiveTuning tuning) {
    final previous = tuning.previous;
    return Row(
      spacing: PlayerLayout.buttonGap,
      children: [
        const SoundControl(lineFirst: true),
        VideoButton(
          icon: ScreenOneIcons.channels,
          label: text.liveChannelList,
          onPressed: _openMiniGuide,
        ),
        if (previous != null)
          VideoButton(
            icon: ScreenOneIcons.arrowBack,
            label: text.troubleBackTo(previous.channel.name),
            onPressed: () {
              _session.back();
              _showBanner();
            },
          ),
        VideoButton(
          icon: ScreenOneIcons.chevronBack,
          label: text.liveChannelBefore,
          onPressed: () => _zap(-1),
        ),
        VideoButton(
          icon: ScreenOneIcons.chevron,
          label: text.liveChannelAfter,
          onPressed: () => _zap(1),
        ),
        VideoButton(
          icon: ScreenOneIcons.more,
          label: text.liveOptionsTitle,
          onPressed: _openOptions,
        ),
        const FullScreenButton(),
      ],
    );
  }

  /// The screen of [trouble], over the channel of [tuning], whose [logo]
  /// and [programs] say what was watched.
  Widget _troubleOf(
    AppLocalizations text,
    LiveTuning tuning,
    LiveTrouble trouble,
    ImageProvider? logo,
    LivePrograms? programs,
  ) {
    final channel = tuning.channel.channel;
    final says = text.troubleOf(trouble, channel);
    final actions = _troubleActions(text, tuning, trouble);
    final selected = min(_troubleButton, actions.length - 1);
    final program = programs?.now;
    final shown = text.programOf(channel, program);
    final every = trouble.retryEvery;
    final note = says.note;
    return TroubleScreen(
      key: ObjectKey(trouble),
      watched: TroubleWatched(
        logo: ChannelLogo(name: channel.name, logo: logo),
        title: text.watchedOf(channel, tuning.channel.number),
        subtitle: program == null
            ? null
            : text.troubleWatchedProgram(shown.title, shown.time),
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
                    onPressed: () => _tapTrouble(index, action),
                  )
                : GlassButton(
                    label: action.label,
                    selected: index == selected,
                    onPressed: () => _tapTrouble(index, action),
                  ),
          ),
      ],
      footer: every != null
          ? TroubleRetry(
              key: ObjectKey(trouble),
              every: every,
              label: text.troubleRetryIn,
              onDone: () => _session.retry(byViewer: false),
            )
          : note == null
          ? null
          : TroubleNote(note),
    );
  }

  /// A tap on the button [index]: it is selected, and pressed when it
  /// already was.
  void _tapTrouble(int index, _TroubleAction action) {
    if (index == _troubleButton) {
      action.onPressed();
    } else {
      setState(() => _troubleButton = index);
    }
  }

  /// The details of [trouble], while watching [tuning].
  Widget _detailsOf(
    AppLocalizations text,
    LiveTuning tuning,
    LiveTrouble trouble,
  ) => TroubleDetails(
    title: text.troubleDetails,
    text: text.troubleDetailsText,
    lines: text.troubleOf(trouble, tuning.channel.channel).details,
    hint: text.detailsHintHere,
  );

  /// The options of the channel of [tuning], [selected] among them.
  Widget _optionsOf(
    AppLocalizations text,
    LiveTuning tuning,
    PlaybackState playback,
    PictureFit fit, {
    required LiveOption selected,
  }) {
    final channel = tuning.channel.channel;
    final number = ref.watch(myNumbersProvider).value?[channel.key];
    final versions = text.versionNames(channel.versions);
    final version = versions[tuning.version];
    final subtitles = text.selectedTrackName(playback.subtitleTracks);
    Widget row(
      LiveOption option,
      String label, {
      String? value,
      String? sub,
      bool on = false,
    }) => Pointed(
      onPoint: () => _options.tap(option),
      child: LiveOptionRow(
        label: label,
        sub: sub,
        value: value,
        on: on,
        selected: option == selected,
        onPressed: () {
          if (_options.tap(option)) _pressOption(option);
        },
      ),
    );
    return LiveOptions(
      title: text.liveOptionsTitle,
      rows: [
        row(
          LiveOption.mine,
          text.liveListMine,
          value: number == null
              ? text.liveOptionNo
              : text.liveOptionMineYes(number),
          on: number != null,
        ),
        row(
          LiveOption.version,
          text.liveOptionVersion,
          sub: versions.length > 1 ? versions.join(' · ') : null,
          value: tuning.manual ? version : text.liveOptionVersionAuto(version),
          on: tuning.manual,
        ),
        row(
          LiveOption.audio,
          text.liveOptionAudio,
          value: text.selectedTrackName(playback.audioTracks),
        ),
        row(
          LiveOption.subtitles,
          text.liveOptionSubtitles,
          value: subtitles ?? text.liveOptionSubtitlesOff,
          on: subtitles != null,
        ),
        row(
          LiveOption.picture,
          text.liveOptionPicture,
          value: text.pictureFitName(fit),
          on: fit != PictureFit.original,
        ),
        row(
          LiveOption.technical,
          text.liveTechTitle,
          value: _technical ? text.liveOptionShown : text.liveOptionHidden,
          on: _technical,
        ),
      ],
    );
  }

  Widget _banner(
    AppLocalizations text,
    LiveTuning tuning,
    LivePrograms? programs,
    DateTime now,
    ImageProvider? logo,
    Set<String> countries,
  ) {
    final channel = tuning.channel.channel;
    final program = programs?.now;
    final shown = text.programOf(channel, program);
    final next = programs?.next.take(2).toList() ?? const <TimedProgram>[];
    return LiveBanner(
      logo: ChannelLogo(name: channel.name, logo: logo),
      numberLabel: text.placeOf(tuning.channel, countries),
      liveLabel: text.liveOnAir,
      time: shown.time,
      title: shown.title,
      titleMuted: shown.muted,
      meta: shown.meta,
      badges: shown.badges,
      progress: text.progressOf(program, now),
      remaining: text.remainingOf(program, now),
      nextLabel: next.isEmpty ? '' : text.liveNext,
      next: [
        for (final program in next)
          (
            time: text.clockOf(program.program.start),
            title: program.program.title,
          ),
      ],
    );
  }
}

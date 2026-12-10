import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/guide_lists.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/live_programs.dart';
import 'package:screen_one/live/state/live_session.dart';
import 'package:screen_one/live/state/mini_guide.dart';
import 'package:screen_one/live/ui/live_text.dart';
import 'package:screen_one/live/ui/mini_guide_view.dart';
import 'package:screen_one/live/ui/number_typing.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/pictures/data/network_picture.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';
import 'package:screen_one_player/screen_one_player.dart';

/// The keys that press what is selected.
final Set<LogicalKeyboardKey> _okKeys = {
  LogicalKeyboardKey.enter,
  LogicalKeyboardKey.numpadEnter,
  LogicalKeyboardKey.select,
  LogicalKeyboardKey.gameButtonA,
};

/// The keys that move in the mini-guide: held down, they go on.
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
/// the mini-guide, and figures go to a number of « Mes chaînes ». The
/// banner says what is on air, and leaves after a while.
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
      }
      unawaited(_session.tuneNumber(number));
      _showBanner();
    },
  );
  var _message = '';
  var _messageShown = false;
  Timer? _hideMessage;
  late final AppLifecycleListener _lifecycle;

  LiveSession get _session =>
      ref.read(liveSessionProvider(widget.start).notifier);

  MiniGuide get _miniGuide => ref.read(miniGuideProvider.notifier);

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
      final notice = next.value?.notice;
      if (notice != null && !identical(notice, previous?.value?.notice)) {
        _say(AppLocalizations.of(context).noticeOf(notice));
      }
    }, fireImmediately: true);
    // The stream stops while the app is out of sight: many subscriptions
    // allow a single connection.
    _lifecycle = AppLifecycleListener(
      onHide: () => unawaited(_session.suspend()),
      onShow: () => _session.resume(),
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

  void _zap(int step) {
    _session.zap(step);
    _showBanner();
  }

  /// Back, Escape: forgets the number typed; in the mini-guide, goes back
  /// from its left column, or closes it; else hides the banner, else
  /// leaves for the TV guide.
  void _goBack() {
    if (_number.forget()) return;
    final focus = ref.read(miniGuideProvider);
    if (focus != null) {
      if (focus.listsOpen) {
        _miniGuide.back(ref.read(guideShelfProvider));
      } else {
        _closeMiniGuide();
      }
      return;
    }
    if (_bannerShown) {
      _hideBanner?.cancel();
      setState(() => _bannerShown = false);
    } else {
      context.go(MenuPage.live.path);
    }
  }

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
    final live = rows[min(focus.row, rows.length - 1)];
    if (focus.onStar) {
      unawaited(_toggleMine(live.channel));
      return;
    }
    _session.watch(live, list: focus.list, channels: rows);
    _closeMiniGuide();
  }

  Future<void> _toggleMine(SortedChannel channel) async {
    final change = await _miniGuide.toggleMine(channel);
    if (change == null || !mounted) return;
    final text = AppLocalizations.of(context);
    _say(
      change.added
          ? text.guideAdded(change.number, channel.name)
          : text.guideRemoved(change.number, channel.name),
    );
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final figure = numberFigures[key];
    final focus = ref.read(miniGuideProvider);
    final action = switch (key) {
      _ when figure != null => () => _number.type(figure),
      _ when !_number.isEmpty && _okKeys.contains(key) => _number.finish,
      _ when focus != null => _inMiniGuide(focus, key),
      LogicalKeyboardKey.arrowUp ||
      LogicalKeyboardKey.pageUp ||
      LogicalKeyboardKey.channelUp => () => _zap(1),
      LogicalKeyboardKey.arrowDown ||
      LogicalKeyboardKey.pageDown ||
      LogicalKeyboardKey.channelDown => () => _zap(-1),
      LogicalKeyboardKey.arrowLeft => () {
        _session.back();
        _showBanner();
      },
      _ when _okKeys.contains(key) => _openMiniGuide,
      LogicalKeyboardKey.arrowRight => _showBanner,
      LogicalKeyboardKey.escape || LogicalKeyboardKey.backspace => _goBack,
      _ => null,
    };
    if (action == null) return KeyEventResult.ignored;
    // A key held down does nothing more, but move in the mini-guide:
    // zapping waits for each press.
    if (event is KeyDownEvent || (focus != null && _moves.contains(key))) {
      action();
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final tuning = ref.watch(liveSessionProvider(widget.start)).value;
    final player = ref.watch(mediaPlayerProvider);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack();
      },
      child: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (ref.read(miniGuideProvider) == null) {
              _showBanner();
            } else {
              _closeMiniGuide();
            }
          },
          child: Stack(
            children: [
              Positioned.fill(child: player.view()),
              if (tuning != null) Positioned.fill(child: _channel(tuning)),
            ],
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
    final waiting =
        !tuning.failed &&
        (playback.phase == PlaybackPhase.opening ||
            playback.phase == PlaybackPhase.buffering ||
            playback.phase == PlaybackPhase.idle);
    return LiveLayout(
      bannerShown: _bannerShown && miniGuide == null,
      header: LiveHeader(
        list: text.listName(tuning.list),
        position: position == null
            ? text.liveOutside
            : text.livePosition(position + 1, tuning.channels.length),
        clock: text.clockOf(now),
      ),
      banner: _banner(text, tuning, programs, now, logo, countries),
      fallback: playback.hasPicture
          ? null
          : LiveFallback(
              key: ValueKey(channel.key),
              name: channel.name,
              logo: logo,
            ),
      loading: waiting ? LoadingRing(label: text.liveConnecting) : null,
      panel: MiniGuidePanel(
        child: miniGuide == null
            ? null
            : MiniGuideView(focus: miniGuide, watching: channel.key),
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

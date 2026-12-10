import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/live_programs.dart';
import 'package:screen_one/live/state/live_session.dart';
import 'package:screen_one/live/ui/live_text.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/pictures/data/network_picture.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';
import 'package:screen_one_player/screen_one_player.dart';

/// The figures a number is typed with, on a remote or a keyboard.
final Map<LogicalKeyboardKey, int> _figures = {
  for (final (figure, key) in const [
    LogicalKeyboardKey.digit0,
    LogicalKeyboardKey.digit1,
    LogicalKeyboardKey.digit2,
    LogicalKeyboardKey.digit3,
    LogicalKeyboardKey.digit4,
    LogicalKeyboardKey.digit5,
    LogicalKeyboardKey.digit6,
    LogicalKeyboardKey.digit7,
    LogicalKeyboardKey.digit8,
    LogicalKeyboardKey.digit9,
  ].indexed)
    key: figure,
  for (final (figure, key) in const [
    LogicalKeyboardKey.numpad0,
    LogicalKeyboardKey.numpad1,
    LogicalKeyboardKey.numpad2,
    LogicalKeyboardKey.numpad3,
    LogicalKeyboardKey.numpad4,
    LogicalKeyboardKey.numpad5,
    LogicalKeyboardKey.numpad6,
    LogicalKeyboardKey.numpad7,
    LogicalKeyboardKey.numpad8,
    LogicalKeyboardKey.numpad9,
  ].indexed)
    key: figure,
};

/// The most figures a number of « Mes chaînes » has.
const _numberLength = 3;

/// A live channel on the whole screen (`Direct.dc.html`): ↑ and ↓ zap
/// through the list, ← goes back to the channel watched before, and
/// figures go to a number of « Mes chaînes ». The banner says what is on
/// air, and leaves after a while.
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
  var _digits = '';
  Timer? _numberTyped;
  var _message = '';
  var _messageShown = false;
  Timer? _hideMessage;
  late final AppLifecycleListener _lifecycle;

  LiveSession get _session =>
      ref.read(liveSessionProvider(widget.start).notifier);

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
    _numberTyped?.cancel();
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

  void _type(int figure) {
    if (_digits.length >= _numberLength) return;
    setState(() => _digits += '$figure');
    _numberTyped?.cancel();
    _numberTyped = Timer(
      _digits.length < _numberLength
          ? ScreenOneMotion.numberWait
          : ScreenOneMotion.numberLastWait,
      _goToNumber,
    );
  }

  void _goToNumber() {
    _numberTyped?.cancel();
    final digits = _digits;
    if (digits.isEmpty || !mounted) return;
    setState(() => _digits = '');
    unawaited(_session.tuneNumber(int.parse(digits)));
    _showBanner();
  }

  /// Back, Escape: forgets the number typed, else hides the banner, else
  /// leaves for the TV guide.
  void _goBack() {
    if (_digits.isNotEmpty) {
      _numberTyped?.cancel();
      setState(() => _digits = '');
    } else if (_bannerShown) {
      _hideBanner?.cancel();
      setState(() => _bannerShown = false);
    } else {
      context.go(MenuPage.live.path);
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final figure = _figures[key];
    final action = switch (key) {
      _ when figure != null => () => _type(figure),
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
      LogicalKeyboardKey.enter ||
      LogicalKeyboardKey.numpadEnter ||
      LogicalKeyboardKey.select ||
      LogicalKeyboardKey.gameButtonA => () {
        if (_digits.isEmpty) {
          _showBanner();
        } else {
          _goToNumber();
        }
      },
      LogicalKeyboardKey.arrowRight => _showBanner,
      LogicalKeyboardKey.escape || LogicalKeyboardKey.backspace => _goBack,
      _ => null,
    };
    if (action == null) return KeyEventResult.ignored;
    // A key held down does nothing more: zapping waits for each press.
    if (event is KeyDownEvent) action();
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
          onTap: _showBanner,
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
    final waiting =
        !tuning.failed &&
        (playback.phase == PlaybackPhase.opening ||
            playback.phase == PlaybackPhase.buffering ||
            playback.phase == PlaybackPhase.idle);
    return LiveLayout(
      bannerShown: _bannerShown,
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
      numberEntry: _digits.isEmpty ? null : _numberCard(text),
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
    final end = program?.end;
    final length = end?.difference(program!.program.start);
    final timed = end != null && length! <= LiveWording.allDay;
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
      progress: timed
          ? (now.difference(program!.program.start).inSeconds /
                    length.inSeconds)
                .clamp(0.0, 1.0)
          : null,
      remaining: timed
          ? text.liveRemaining(
              text.durationOf(
                Duration(
                  minutes:
                      (end.difference(now).inSeconds /
                              Duration.secondsPerMinute)
                          .ceil()
                          .clamp(0, length.inMinutes),
                ),
              ),
            )
          : '',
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

  Widget _numberCard(AppLocalizations text) {
    final number = int.parse(_digits);
    final mine =
        ref.watch(liveChannelsProvider(const MineList())).value ??
        const <LiveChannel>[];
    final found = mine.where((c) => c.number == number).firstOrNull;
    return LiveNumberCard(
      label: text.liveNumberCard,
      // « 1 _ _ »: the figures typed, then room for the others.
      number: _digits.padRight(_numberLength, '_').split('').join(' '),
      name: found?.channel.name ?? text.liveNumberNone,
      found: found != null,
    );
  }
}

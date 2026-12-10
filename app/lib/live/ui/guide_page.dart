import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_sorting/ui/channel_text.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/guide_focus.dart';
import 'package:screen_one/live/state/guide_grid.dart';
import 'package:screen_one/live/state/guide_lists.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/live_programs.dart';
import 'package:screen_one/live/ui/guide_text.dart';
import 'package:screen_one/live/ui/live_text.dart';
import 'package:screen_one/live/ui/number_typing.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/pictures/data/network_picture.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// What the guide shows, as last built: what the keys act on.
typedef _GuideView = ({
  GuideFocus focus,
  DateTime now,
  List<LiveChannel> rows,
  int row,
  GuideShelf shelf,
  List<GuideTimeSlot> slots,
});

/// The keys that press what is selected.
final Set<LogicalKeyboardKey> _okKeys = {
  LogicalKeyboardKey.enter,
  LogicalKeyboardKey.numpadEnter,
  LogicalKeyboardKey.select,
  LogicalKeyboardKey.gameButtonA,
};

/// The TV guide (`GuideTV.dc.html`), the page « Direct » of the menu: a
/// row of pills for the lists of channels and the genres, and the grid of
/// their programmes.
///
/// With the remote:
/// - on the pills, ← and → change the list at once, OK opens the
///   subgroups of a genre or goes down to its channels;
/// - in the grid, ← and → move from programme to programme, then to the
///   channel; ↑ and ↓ from row to row, keeping the time;
/// - OK on a programme watches its channel; on a channel, adds it to « Mes
///   chaînes » or takes it out;
/// - figures go to a number of « Mes chaînes »;
/// - Back goes back to now, then to the menu.
class GuidePage extends ConsumerStatefulWidget {
  /// The guide.
  const new({super.key});

  @override
  ConsumerState<GuidePage> createState() => _GuidePageState();
}

class _GuidePageState extends ConsumerState<GuidePage> {
  late final _number = NumberTyping(
    onChanged: () => setState(() {}),
    onTyped: _goToNumber,
  );
  var _message = '';
  var _messageShown = false;
  Timer? _hideMessage;

  /// The channel behind the guide, and the one it waits to show.
  SortedChannel? _backdrop;
  SortedChannel? _backdropNext;
  Timer? _backdropWait;

  late _GuideView _view;

  GuideNavigator get _navigator => ref.read(guideNavigatorProvider.notifier);

  @override
  void initState() {
    super.initState();
    // Opened again, or back from a channel: at now, unless the viewer went
    // to another time.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _navigator.follow(ref.read(clockProvider).now());
    });
  }

  @override
  void dispose() {
    _number.dispose();
    _hideMessage?.cancel();
    _backdropWait?.cancel();
    super.dispose();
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

  /// Behind the guide, [channel], once the remote stops on it a while.
  void _follow(SortedChannel? channel) {
    if (channel == _backdropNext) return;
    _backdropNext = channel;
    _backdropWait?.cancel();
    if (_backdrop == null) {
      _backdrop = channel;
      return;
    }
    _backdropWait = Timer(ScreenOneMotion.backdropWait, () {
      if (mounted) setState(() => _backdrop = _backdropNext);
    });
  }

  void _goToNumber(int number) {
    final mine =
        ref.read(liveChannelsProvider(const MineList())).value ?? const [];
    final row = mine.indexWhere((channel) => channel.number == number);
    if (row < 0) {
      _say(AppLocalizations.of(context).liveNumberMissing(number));
      return;
    }
    _navigator.showRow(const MineList(), row, rows: mine.length);
  }

  Future<void> _toggleMine(SortedChannel channel) async {
    final text = AppLocalizations.of(context);
    final result = await _navigator.toggleMine(channel);
    if (result == null || !mounted) return;
    _say(
      result.added
          ? text.guideAdded(result.number, channel.name)
          : text.guideRemoved(result.number, channel.name),
    );
  }

  /// Back: forgets the number typed, else goes out of a genre or back to
  /// now. False when the menu is to answer.
  bool _back() {
    if (_number.forget()) return true;
    final (:focus, :now, :rows, :shelf, :slots, row: _) = _view;
    return switch (focus.zone) {
      GuideZone.pills => _navigator.pillBack(shelf, rows: rows.length),
      GuideZone.grid => rows.isNotEmpty && _navigator.backToNow(slots, now),
    };
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final pressed = event is KeyDownEvent;
    if (numberFigures[key] case final figure?) {
      if (pressed) _number.type(figure);
      return KeyEventResult.handled;
    }
    if (_okKeys.contains(key) && !_number.isEmpty) {
      if (pressed) _number.finish();
      return KeyEventResult.handled;
    }
    final action = switch (_view.focus.zone) {
      GuideZone.pills => _onPills(key),
      GuideZone.grid when _view.rows.isEmpty => _onEmptyGrid(key),
      GuideZone.grid => _onGrid(key),
    };
    if (action == null) return KeyEventResult.ignored;
    // OK waits for each press; the arrows go on while held.
    if (pressed || !_okKeys.contains(key)) action();
    return KeyEventResult.handled;
  }

  VoidCallback? _onPills(LogicalKeyboardKey key) {
    final shelf = _view.shelf;
    return switch (key) {
      LogicalKeyboardKey.arrowLeft => () => _navigator.pillStep(-1, shelf),
      LogicalKeyboardKey.arrowRight => () => _navigator.pillStep(1, shelf),
      LogicalKeyboardKey.arrowDown => () => _navigator.toGrid(
        rows: _view.rows.length,
      ),
      _ when _okKeys.contains(key) => () => _navigator.pillPress(shelf),
      // Up: to the menu.
      _ => null,
    };
  }

  VoidCallback? _onEmptyGrid(LogicalKeyboardKey key) => switch (key) {
    LogicalKeyboardKey.arrowLeft ||
    LogicalKeyboardKey.arrowRight ||
    LogicalKeyboardKey.arrowUp ||
    LogicalKeyboardKey.arrowDown => () => _navigator.toPills(_view.shelf),
    _ when _okKeys.contains(key) => () => _navigator.toPills(_view.shelf),
    _ => null,
  };

  VoidCallback? _onGrid(LogicalKeyboardKey key) {
    final (:focus, :now, :rows, :row, :shelf, :slots) = _view;
    void rows_(int step) =>
        _navigator.rowStep(step, rows: rows.length, shelf: shelf);
    return switch (key) {
      LogicalKeyboardKey.arrowLeft => () => _navigator.step(-1, slots, now),
      LogicalKeyboardKey.arrowRight => () => _navigator.step(1, slots, now),
      LogicalKeyboardKey.arrowUp => () => rows_(-1),
      LogicalKeyboardKey.arrowDown => () => rows_(1),
      LogicalKeyboardKey.pageUp ||
      LogicalKeyboardKey.channelUp => () => rows_(-min(row, GuideFocus.shown)),
      LogicalKeyboardKey.pageDown ||
      LogicalKeyboardKey.channelDown => () => rows_(GuideFocus.shown),
      _ when _okKeys.contains(key) => () {
        final channel = rows[row].channel;
        if (focus.onChannel) {
          unawaited(_toggleMine(channel));
        } else {
          context.go(watchLocation(list: focus.list.id, channel: channel.key));
        }
      },
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final focus = ref.watch(guideNavigatorProvider);
    final now =
        ref.watch(minuteProvider).value ?? ref.read(clockProvider).now();
    final listed = ref.watch(liveChannelsProvider(focus.list)).value;
    final rows = listed ?? const <LiveChannel>[];
    final mine =
        ref.watch(liveChannelsProvider(const MineList())).value ??
        const <LiveChannel>[];
    final shelf = (
      mine: mine.length,
      recent:
          ref.watch(liveChannelsProvider(const RecentList())).value?.length ??
          0,
      genres: ref.watch(guideGenresProvider).value ?? const <GuideGenre>[],
    );
    final home = ref.watch(liveCountriesProvider).value?.firstOrNull ?? '';
    final row = rows.isEmpty ? -1 : min(focus.row, rows.length - 1);
    final selected = row < 0 ? null : rows[row];
    final programs = selected == null
        ? null
        : ref
              .watch(
                guideRowProvider(
                  selected.channel,
                  focus.gridStart,
                  focus.gridEnd,
                ),
              )
              .value;
    final slots = selected == null || programs == null
        ? const <GuideTimeSlot>[]
        : slotsOf(
            selected.channel,
            programs,
            from: focus.gridStart,
            until: focus.gridEnd,
          );
    _view = (
      focus: focus,
      now: now,
      rows: rows,
      row: row,
      shelf: shelf,
      slots: slots,
    );
    _follow(selected?.channel);
    final inGrid = focus.zone == GuideZone.grid && rows.isNotEmpty;
    double minutes(DateTime time) =>
        GuideTimes.minutesBetween(focus.gridStart, time);
    final backdrop = _backdrop;
    return Actions(
      actions: {
        GoBackIntent: CallbackAction<GoBackIntent>(
          onInvoke: (_) {
            if (!_back()) {
              Actions.maybeInvoke(this.context, const GoBackIntent());
            }
            return null;
          },
        ),
      },
      child: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: GuideLayout(
          backdrop: GuideBackdrop(
            name: backdrop?.name ?? '',
            logo: _logoOf(backdrop),
          ),
          logo: ScreenOneLogo.small(text.appTitle),
          clock: text.clockOf(now),
          day: text.dayOf(now),
          hero: selected == null
              ? const SizedBox(width: GuideHero.width)
              : _hero(text, selected, slots, programs == null, home),
          pills: _pills(text, focus, shelf),
          counter: inGrid
              ? text.livePosition(row + 1, rows.length)
              : listed == null
              ? ''
              : text.guideChannels(rows.length),
          ruler: GuideRuler(
            ticks: [
              for (
                var time = focus.gridStart;
                time.isBefore(focus.gridEnd);
                time = time.add(GuideTimes.step)
              )
                text.clockOf(time),
            ],
            now: minutes(now),
            clock: text.clockOf(now),
            window: minutes(focus.window),
          ),
          grid: GuideGrid(
            rowCount: rows.length,
            topRow: focus.topRow,
            now: minutes(now),
            window: minutes(focus.window),
            empty: listed == null ? '' : text.emptyOf(focus.list),
            row: (context, index) => _GuideLine(
              live: rows[index],
              focus: focus,
              now: now,
              home: home,
              rowSelected: inGrid && index == row,
            ),
          ),
          numberEntry: _number.isEmpty ? null : _number.card(text, mine),
          notification: NotificationToast(_message, visible: _messageShown),
        ),
      ),
    );
  }

  ImageProvider? _logoOf(SortedChannel? channel) => switch (channel?.logo) {
    null => null,
    final logo => NetworkPicture(
      logo,
      cache: ref.watch(pictureCacheProvider.future),
    ),
  };

  Widget _hero(
    AppLocalizations text,
    LiveChannel live,
    List<GuideTimeSlot> slots,
    bool loading,
    String home,
  ) {
    final channel = live.channel;
    final info = text.channelInfoOf(live, home);
    if (loading || slots.isEmpty) {
      return GuideHero(
        state: '',
        channel: channel.name,
        channelInfo: info,
        title: channel.name,
        titleMuted: true,
      );
    }
    final (:focus, :now, rows: _, row: _, shelf: _, slots: _) = _view;
    final slot =
        slots[focus.onChannel
            ? slotAt(slots, now)
            : focus.selectedIn(slots, now)];
    final hero = text.heroOf(live, slot, now: now, home: home);
    return GuideHero(
      state: hero.state,
      live: hero.live,
      stateMuted: hero.stateMuted,
      time: hero.time,
      channel: channel.name,
      channelInfo: info,
      title: hero.title,
      titleMuted: hero.titleMuted,
      meta: hero.meta,
      badges: hero.badges,
      overview: hero.overview,
      progress: hero.progress,
      remaining: hero.remaining,
    );
  }

  Widget _pills(AppLocalizations text, GuideFocus focus, GuideShelf shelf) {
    final pills = pillsOf(shelf, opened: focus.opened);
    final inPills = focus.zone == GuideZone.pills;
    final selected = inPills ? focus.pill : chosenPill(pills, focus.list);
    return GuidePillRow(
      selected: min(selected, pills.length - 1),
      pills: [
        for (final (index, pill) in pills.indexed)
          switch (pill) {
            BackPill(:final genre) => GuidePill(
              text.genreName(genre),
              look: GuidePillLook.back,
              selected: inPills && index == focus.pill,
            ),
            ListPill() => GuidePill(
              text.pillName(pill, focus.list),
              count: '${_countOf(pill, focus.list)}',
              look: pill.holds(focus.list)
                  ? GuidePillLook.chosen
                  : GuidePillLook.rest,
              selected: inPills && index == focus.pill,
              drill: pill.opens && focus.opened == null,
            ),
          },
      ],
    );
  }

  /// The channels of [pill]: those of the part of its genre shown, if it
  /// is one.
  static int _countOf(ListPill pill, LiveList shown) {
    if (pill.genre case final genre? when pill.holds(shown)) {
      for (final (:list, :count) in genre.lists) {
        if (list == shown) return count;
      }
    }
    return pill.count;
  }
}

/// A row of the guide: a channel and its programmes, read as it comes into
/// sight.
class _GuideLine extends ConsumerWidget {
  const new({
    required this.live,
    required this.focus,
    required this.now,
    required this.home,
    required this.rowSelected,
  });

  final LiveChannel live;
  final GuideFocus focus;
  final DateTime now;
  final String home;
  final bool rowSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final (:channel, :number) = live;
    final programs = ref
        .watch(guideRowProvider(channel, focus.gridStart, focus.gridEnd))
        .value;
    final slots = programs == null
        ? const <GuideTimeSlot>[]
        : slotsOf(
            channel,
            programs,
            from: focus.gridStart,
            until: focus.gridEnd,
          );
    return GuideRow(
      number: number == null ? '' : '$number',
      card: GuideChannelCard(
        name: channel.name,
        logo: switch (channel.logo) {
          null => null,
          final logo => NetworkPicture(
            logo,
            cache: ref.watch(pictureCacheProvider.future),
          ),
        },
        country: channel.country == home ? null : channel.country,
        selected: rowSelected && focus.onChannel,
        rowSelected: rowSelected,
      ),
      slots: [
        for (final slot in slots)
          text.cellOf(channel, slot, gridStart: focus.gridStart, now: now),
      ],
      window: GuideTimes.minutesBetween(focus.gridStart, focus.window),
      rowSelected: rowSelected,
      selected: rowSelected && !focus.onChannel && slots.isNotEmpty
          ? focus.selectedIn(slots, now)
          : null,
    );
  }
}

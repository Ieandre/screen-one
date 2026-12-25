import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_sorting/ui/channel_text.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/account_check.dart';
import 'package:screen_one/live/state/guide_focus.dart';
import 'package:screen_one/live/state/guide_grid.dart';
import 'package:screen_one/live/state/guide_lists.dart';
import 'package:screen_one/live/state/guide_panels.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/live_programs.dart';
import 'package:screen_one/live/ui/guide_text.dart';
import 'package:screen_one/live/ui/live_text.dart';
import 'package:screen_one/live/ui/number_typing.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/pictures/data/network_picture.dart';
import 'package:screen_one/search/state/search_session.dart';
import 'package:screen_one/subscriptions/state/catalog_import.dart';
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

/// What lies behind the guide: a channel, and the picture of the programme
/// selected on it, if any.
typedef _Behind = ({SortedChannel channel, Uri? picture});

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
/// - on the pills, ← and → change the list at once, each one where it was
///   left, OK opens the search or the subgroups of a genre, or goes down to
///   its channels;
/// - in the grid, ← and → move from programme to programme, then to the
///   channel; ↑ and ↓ from row to row, keeping the time;
/// - OK on a programme watches its channel; on a channel, adds it to « Mes
///   chaînes » or takes it out;
/// - figures go to a number of « Mes chaînes »;
/// - OK on « Pays et régions » or « Listes du fournisseur » opens its
///   panel: ↑ and ↓ move from row to row, ← and → from action to action,
///   ← past the first one closes it, OK does the action lit, and a letter
///   goes to the next country whose name starts with it;
/// - Back closes the panel, goes back to now, then to the pills, then to
///   the menu.
///
/// It opens on the last channel watched, and comes back from a channel on
/// it.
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

  /// What lies behind the guide, and what it waits to show.
  _Behind? _backdrop;
  _Behind? _backdropNext;
  Timer? _backdropWait;

  late _GuideView _view;

  /// The panel open, if any; the country or the list the remote is on in
  /// it, and the action lit.
  GuidePanel? _panel;
  String? _panelKey;
  var _panelAction = 0;

  /// The rows of the panel open, as last built.
  List<CountryRow> _countryRows = const [];
  List<ProviderCategory> _categories = const [];

  /// The rows in sight.
  int get _inSight => GuideMetrics.rowsIn(MediaQuery.sizeOf(context).height);

  GuideNavigator get _navigator => ref.read(guideNavigatorProvider.notifier);

  @override
  void initState() {
    super.initState();
    // Opened again, or back from a channel: at now, unless the viewer went
    // to another time.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _navigator.follow(ref.read(clockProvider).now());
      unawaited(_navigator.openOnLastWatched());
    });
    // The first import brings the programmes last: their rows say meanwhile
    // that they are not known.
    final import = ref.read(catalogImportProvider);
    if (import != null &&
        import.awaits(ImportPart.guide) &&
        !import.awaits(ImportPart.channels)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _say(AppLocalizations.of(context).guideComing);
      });
    }
    // At the opening, once a day: « Votre abonnement expire dans 5 jours ».
    ref.listenManual(accountCheckProvider.select((it) => it.endsIn), (_, days) {
      if (days == null) return;
      // Said once the page is built: it may not be yet.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _say(AppLocalizations.of(context).accountEndsSoon(days));
        unawaited(ref.read(accountCheckProvider.notifier).endsSoonSaid());
      });
    }, fireImmediately: true);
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

  /// Behind the guide, [behind], once the remote stops on it a while.
  void _follow(_Behind? behind) {
    if (behind == _backdropNext) return;
    _backdropNext = behind;
    _backdropWait?.cancel();
    if (_backdrop == null) {
      _backdrop = behind;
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

  /// Back: closes the panel, forgets the number typed, else goes back to
  /// now, to the pills, and out of a genre. False when the menu is to
  /// answer.
  bool _back() {
    if (_panel != null) {
      _closePanel();
      return true;
    }
    if (_number.forget()) return true;
    final (:focus, :now, :rows, :shelf, :slots, row: _) = _view;
    return switch (focus.zone) {
      GuideZone.pills => _navigator.pillBack(shelf),
      // Without a channel, nothing is selected there: the menu.
      GuideZone.grid when rows.isEmpty => false,
      GuideZone.grid => _backInGrid(slots, now, shelf),
    };
  }

  /// Back in the grid: to now, else to the pills.
  bool _backInGrid(List<GuideTimeSlot> slots, DateTime now, GuideShelf shelf) {
    if (!_navigator.backToNow(slots, now)) _navigator.toPills(shelf);
    return true;
  }

  /// Opens the search, on the live channels first.
  void _openSearch() {
    ref.read(searchOpeningProvider.notifier).fromGuide();
    context.go(MenuPage.search.path);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final pressed = event is KeyDownEvent;
    if (_panel != null) {
      final action = _onPanel(key, event.character);
      if (action == null) return KeyEventResult.ignored;
      if (pressed || !_okKeys.contains(key)) action();
      return KeyEventResult.handled;
    }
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
      _ when _okKeys.contains(key) => _pressPill,
      // Up: to the menu.
      _ => null,
    };
  }

  /// OK on the pill selected: the search or a panel opens, the visit ends,
  /// or the navigator answers. A click says which one, [index]: the view was
  /// built before it.
  void _pressPill([int? index]) {
    final (:focus, :shelf, now: _, rows: _, row: _, slots: _) = _view;
    final pills = guidePillsOf(shelf, opened: focus.opened);
    switch (pills.elementAtOrNull(index ?? focus.pill)) {
      case OpenSearchPill():
        _openSearch();
      case VisitPill():
        unawaited(_endVisit());
      case CountriesPill():
        _openPanel(GuidePanel.countries);
      case CategoriesPill():
        _openPanel(GuidePanel.categories);
      case _:
        _navigator.pillPress(shelf);
    }
  }

  // ---------- The panels

  void _openPanel(GuidePanel panel) {
    final list = _view.focus.list;
    setState(() {
      _panel = panel;
      _panelAction = 0;
      _panelKey = switch (panel) {
        GuidePanel.countries => ref.read(countryVisitProvider),
        GuidePanel.categories => list is ProviderList ? list.categoryId : null,
      };
    });
  }

  void _closePanel() => setState(() => _panel = null);

  /// The row the remote is on, in the panel open.
  int get _panelRow => max(0, switch (_panel) {
    GuidePanel.countries => _countryRows.indexWhere(
      (row) => row.code == _panelKey,
    ),
    GuidePanel.categories => _categories.indexWhere(
      (category) => category.id == _panelKey,
    ),
    null => 0,
  });

  int get _panelCount => switch (_panel) {
    GuidePanel.countries => _countryRows.length,
    GuidePanel.categories => _categories.length,
    null => 0,
  };

  String _panelKeyAt(int index) => switch (_panel) {
    GuidePanel.countries => _countryRows[index].code,
    _ => _categories[index].id,
  };

  /// The actions of the row the remote is on.
  List<CountryAction> get _panelActions => switch (_panel) {
    GuidePanel.countries when _countryRows.isNotEmpty => actionsOf(
      _countryRows[_panelRow],
    ),
    _ => const [],
  };

  void _panelTo(int index) => setState(() {
    _panelKey = _panelKeyAt(index);
    _panelAction = 0;
  });

  VoidCallback? _onPanel(LogicalKeyboardKey key, String? character) {
    final count = _panelCount;
    final row = _panelRow;
    final actions = _panelActions.length;
    return switch (key) {
      LogicalKeyboardKey.arrowUp => () {
        if (row > 0) _panelTo(row - 1);
      },
      LogicalKeyboardKey.arrowDown => () {
        if (row < count - 1) _panelTo(row + 1);
      },
      LogicalKeyboardKey.arrowRight => () {
        if (_panelAction < actions - 1) setState(() => _panelAction++);
      },
      LogicalKeyboardKey.arrowLeft when _panelAction > 0 => () => setState(
        () => _panelAction--,
      ),
      LogicalKeyboardKey.arrowLeft => _closePanel,
      _ when _okKeys.contains(key) => _runPanel,
      _ when _panel == GuidePanel.countries && _isLetter(character) => () {
        final text = AppLocalizations.of(context);
        final index = countryStartingWith(
          _countryRows,
          character!,
          from: row,
          nameOf: text.countryName,
        );
        if (index != null) _panelTo(index);
      },
      // Back closes the panel, through the navigation.
      _ => null,
    };
  }

  static final _letter = RegExp(r'^[\p{L}\p{N}]$', unicode: true);

  static bool _isLetter(String? character) =>
      character != null && _letter.hasMatch(character);

  /// A click on a row of the panel, or a tap: a finger selects it first,
  /// where a mouse is already on it.
  void _tapPanelRow(int index) {
    if (index == _panelRow) {
      _runPanel();
    } else {
      _panelTo(index);
    }
  }

  void _tapPanelAction(int action) {
    if (action == _panelAction) {
      _runPanel();
    } else {
      setState(() => _panelAction = action);
    }
  }

  void _pointPanelRow(int index) {
    if (index != _panelRow) _panelTo(index);
  }

  void _pointPanelAction(int action) {
    if (action != _panelAction) setState(() => _panelAction = action);
  }

  /// OK in the panel: the action lit on a country, or the list shown.
  void _runPanel() {
    switch (_panel) {
      case GuidePanel.countries when _countryRows.isNotEmpty:
        final row = _countryRows[_panelRow];
        final actions = actionsOf(row);
        unawaited(
          _runCountry(row, actions[min(_panelAction, actions.length - 1)]),
        );
      case GuidePanel.categories when _categories.isNotEmpty:
        final category = _categories[_panelRow];
        _closePanel();
        _navigator.showCategory(category, _view.shelf);
        _say(AppLocalizations.of(context).guideCategoryShown(category.name));
      case _:
        return;
    }
  }

  Future<void> _runCountry(CountryRow row, CountryAction action) async {
    final text = AppLocalizations.of(context);
    final name = text.countryName(row.code);
    switch (action) {
      case CountryAction.browse:
        _closePanel();
        await _navigator.visit(row.code);
        if (mounted) _say(text.guideVisitStarted(name));
      case CountryAction.endVisit:
        _closePanel();
        await _endVisit();
      case CountryAction.show:
        final shown = await _navigator.showCountry(row.code);
        if (!mounted || !shown) return;
        setState(() => _panelAction = 0);
        _say(text.guideCountryAdded(name));
      case CountryAction.hide:
        final hidden = await _navigator.hideCountry(row.code);
        if (!mounted) return;
        setState(() => _panelAction = 0);
        _say(hidden ? text.guideCountryRemoved(name) : text.guideLastCountry);
    }
  }

  Future<void> _endVisit() async {
    final text = AppLocalizations.of(context);
    await _navigator.endVisit();
    if (!mounted) return;
    final shown = await ref.read(shownCountriesProvider.future);
    if (mounted) _say(text.guideVisitEnded(text.countryNamesOf(shown)));
  }

  Widget? _pickPanel(AppLocalizations text, LiveList shown, String? visit) {
    switch (_panel) {
      case null:
        return null;
      case GuidePanel.countries:
        return PickPanel(
          title: text.guideCountries,
          rows: [for (final row in _countryRows) text.countryRowOf(row)],
          selected: _panelRow,
          action: _panelAction,
          footer: text.guideCountriesCount(_countryRows.length),
          onRowTap: _tapPanelRow,
          onRowPoint: _pointPanelRow,
          onActionTap: _tapPanelAction,
          onActionPoint: _pointPanelAction,
        );
      case GuidePanel.categories:
        final countries = visit == null
            ? ref.watch(shownCountriesProvider).value ?? const <String>[]
            : [visit];
        return PickPanel(
          title: text.guideCategories,
          rows: [
            for (final category in _categories)
              text.categoryRowOf(
                category,
                current:
                    shown is ProviderList && shown.categoryId == category.id,
              ),
          ],
          selected: _panelRow,
          footer: text.guideCategoriesCount(
            _categories.length,
            text.countryNamesOf(countries),
          ),
          onRowTap: _tapPanelRow,
          onRowPoint: _pointPanelRow,
        );
    }
  }

  VoidCallback? _onEmptyGrid(LogicalKeyboardKey key) => switch (key) {
    LogicalKeyboardKey.arrowLeft ||
    LogicalKeyboardKey.arrowRight ||
    LogicalKeyboardKey.arrowUp ||
    LogicalKeyboardKey.arrowDown => () => _navigator.toPills(_view.shelf),
    _ when _okKeys.contains(key) => () => _navigator.toPills(_view.shelf),
    _ => null,
  };

  void _watch(SortedChannel channel) => context.go(
    watchLocation(list: _view.focus.list.id, channel: channel.key),
  );

  /// A right click on the channel at [row], at [place] on the screen.
  void _openMenu(int row, Offset place) {
    final text = AppLocalizations.of(context);
    final channel = _view.rows[row].channel;
    final mine =
        ref.read(liveChannelsProvider(const MineList())).value ?? const [];
    showContextMenu(
      context,
      at: place,
      items: [
        (label: text.guideWatch, onPressed: () => _watch(channel)),
        (
          label: mine.any((live) => live.channel.key == channel.key)
              ? text.guideRemoveMine
              : text.guideAddMine,
          onPressed: () => unawaited(_toggleMine(channel)),
        ),
      ],
    );
  }

  /// The wheel, unless a panel covers the guide.
  void _scrollRows(int step) {
    if (_panel == null) _navigator.scrollRows(step, rows: _view.rows.length);
  }

  void _scrollTime(int step) {
    if (_panel == null) _navigator.scrollTime(step, _view.now);
  }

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
      LogicalKeyboardKey.channelUp => () => rows_(-min(row, _inSight)),
      LogicalKeyboardKey.pageDown ||
      LogicalKeyboardKey.channelDown => () => rows_(_inSight),
      _ when _okKeys.contains(key) => () {
        final channel = rows[row].channel;
        if (focus.onChannel) {
          unawaited(_toggleMine(channel));
        } else {
          _watch(channel);
        }
      },
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    _navigator.showsRows(_inSight);
    final focus = ref.watch(guideNavigatorProvider);
    final now =
        ref.watch(minuteProvider).value ?? ref.read(clockProvider).now();
    final listed = ref.watch(liveChannelsProvider(focus.list)).value;
    final rows = listed ?? const <LiveChannel>[];
    final mine =
        ref.watch(liveChannelsProvider(const MineList())).value ??
        const <LiveChannel>[];
    final shelf = ref.watch(guideShelfProvider);
    final home = ref.watch(liveCountriesProvider).value?.firstOrNull ?? '';
    final visit = ref.watch(countryVisitProvider);
    switch (_panel) {
      case GuidePanel.countries:
        _countryRows = countryRowsOf(
          ref.watch(liveCountryCountsProvider).value ?? const {},
          shown: ref.watch(shownCountriesProvider).value ?? const [],
          visit: visit,
          nameOf: text.countryName,
        );
      case GuidePanel.categories:
        _categories =
            ref.watch(providerCategoriesProvider).value ??
            const <ProviderCategory>[];
      case null:
        break;
    }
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
    // While its programmes are read, what lies behind waits.
    if (selected == null) {
      _follow(null);
    } else if (programs != null) {
      _follow((
        channel: selected.channel,
        picture: _slotOf(focus, slots, now)?.program?.program.image,
      ));
    }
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
        child: WheelSteps(
          onVertical: _scrollRows,
          onHorizontal: _scrollTime,
          child: GuideLayout(
            backdrop: GuideBackdrop(
              name: backdrop?.channel.name ?? '',
              logo: _picture(backdrop?.channel.logo),
            ),
            picture: GuidePicture(image: _picture(backdrop?.picture)),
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
              topRow: min(focus.topRow, max(0, rows.length - _inSight)),
              now: minutes(now),
              window: minutes(focus.window),
              empty: listed == null
                  ? ''
                  : text.emptyDuring(
                      ref.watch(catalogImportProvider),
                      focus.list,
                    ),
              row: (context, index) => _GuideLine(
                live: rows[index],
                focus: focus,
                now: now,
                home: home,
                rowSelected: inGrid && index == row,
                onPoint: (at) => _navigator.point(index, at: at),
                onPointChannel: () => _navigator.point(index, onChannel: true),
                onPressed: () => _watch(rows[index].channel),
                onMenu: (place) => _openMenu(index, place),
              ),
            ),
            numberEntry: _number.isEmpty ? null : _number.card(text, mine),
            panel: SlidingPanel(
              panelWidth: PickPanel.width,
              onDismiss: _closePanel,
              child: _pickPanel(text, focus.list, visit),
            ),
            notification: NotificationToast(_message, visible: _messageShown),
            onTime: _scrollTime,
          ),
        ),
      ),
    );
  }

  /// The picture at [address].
  ImageProvider? _picture(Uri? address) => address == null
      ? null
      : NetworkPicture(address, cache: ref.watch(pictureCacheProvider.future));

  /// The cell of [slots] the guide tells about at the top: the one selected,
  /// or the one on air while the remote is on the channel.
  static GuideTimeSlot? _slotOf(
    GuideFocus focus,
    List<GuideTimeSlot> slots,
    DateTime now,
  ) => slots.isEmpty
      ? null
      : slots[focus.onChannel
            ? slotAt(slots, now)
            : focus.selectedIn(slots, now)];

  Widget _hero(
    AppLocalizations text,
    LiveChannel live,
    List<GuideTimeSlot> slots,
    bool loading,
    String home,
  ) {
    final channel = live.channel;
    final info = text.channelInfoOf(live, home);
    final (:focus, :now, rows: _, row: _, shelf: _, slots: _) = _view;
    final slot = _slotOf(focus, slots, now);
    if (loading || slot == null) {
      return GuideHero(
        state: '',
        channel: channel.name,
        channelInfo: info,
        title: channel.name,
        titleMuted: true,
      );
    }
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
    final pills = guidePillsOf(shelf, opened: focus.opened);
    final inPills = focus.zone == GuideZone.pills;
    final selected = inPills ? focus.pill : chosenPill(pills, focus.list);
    return GuidePillRow(
      selected: min(selected, pills.length - 1),
      pills: [
        for (final (index, pill) in pills.indexed)
          Pointed(
            onPoint: () => _navigator.pointPill(index),
            onPressed: () {
              _navigator.pointPill(index);
              _pressPill(index);
            },
            child: switch (pill) {
              OpenSearchPill() => GuidePill.icon(
                ScreenOneIcons.search,
                label: text.menuSearch,
                selected: inPills && index == focus.pill,
              ),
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
              VisitPill(:final country) => GuidePill(
                text.countryName(country),
                value: text.guideVisit,
                look: GuidePillLook.chosen,
                selected: inPills && index == focus.pill,
                close: true,
                semanticsLabel: text.guideEndVisitOf(text.countryName(country)),
              ),
              CountriesPill(:final countries) => GuidePill(
                text.guideCountries,
                value: text.countriesValueOf(countries),
                selected: inPills && index == focus.pill,
              ),
              CategoriesPill(:final count) => switch (focus.list) {
                ProviderList(:final name) => GuidePill(
                  text.guideCategory,
                  value: name,
                  look: GuidePillLook.chosen,
                  selected: inPills && index == focus.pill,
                ),
                _ => GuidePill(
                  text.guideCategories,
                  count: '$count',
                  selected: inPills && index == focus.pill,
                ),
              },
            },
          ),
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
    required this.onPoint,
    required this.onPointChannel,
    required this.onPressed,
    required this.onMenu,
  });

  final LiveChannel live;
  final GuideFocus focus;
  final DateTime now;
  final String home;
  final bool rowSelected;

  /// The mouse is on the programme that starts then; null for the one now.
  final ValueChanged<DateTime?> onPoint;

  /// The mouse is on the channel.
  final VoidCallback onPointChannel;

  /// A click on the line: the channel is watched.
  final VoidCallback onPressed;

  /// A right click, at this place on the screen.
  final ValueChanged<Offset> onMenu;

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
      card: Pointed(
        onPoint: onPointChannel,
        onPressed: onPressed,
        onMenu: onMenu,
        child: GuideChannelCard(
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
      ),
      around: (index, cell) => Pointed(
        onPoint: () =>
            onPoint(index == slotAt(slots, now) ? null : slots[index].start),
        onPressed: onPressed,
        onMenu: onMenu,
        child: cell,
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
